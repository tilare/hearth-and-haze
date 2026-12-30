class_name Interactor
extends RayCast3D
## Finds the interactable the player is looking at. World geometry blocks the ray.

## Tiny wizards can reach over the edge of a table they cannot see past.
const TINY_ENOUGH: float = 0.3
## In the small house and the club an arm is as long as it looks, and walls are walls.
const SMALL_ARM: float = 0.3
## Whoever is smaller than this can stand inside the shape of a thing, where the ray misses it.
const FITS_INSIDE: float = 0.5
## How far to the side of its middle they may look then.
const TOWARD_IT: float = deg_to_rad(55.0)
## The ray itself goes this far, for the few things that can be used from a chair.
const FARTHEST: float = 7.0
## Holding the key this long counts. Long enough to see the ring around it fill, and to change
## one's mind.
const HOLD_SECONDS: float = 0.9
## Only a press shorter than this is a tap, which does the ordinary thing. The ring appears after
## it: whoever has seen the ring and lets go too early gets neither.
const TAP_SECONDS: float = 0.22

var focused: Interactable

var _leaning: bool = false
var _reading: bool = false
var _covered: bool = false
## Far from the room, where nothing can be reached.
var _adrift: bool = false
## On something that drives: what goes by is not for using, only for looking at.
var _riding: bool = false
var _shown_prompt: String = ""
## What the key is being held down for, and for how long.
var _pressed: Interactable
var _pressed_for: float = 0.0

@onready var _usual_mask: int = collision_mask
@onready var _arm: float = -target_position.z


func _ready() -> void:
	target_position.z = -FARTHEST
	Events.lean_changed.connect(func(lean: LeanIn) -> void: _leaning = lean != null)
	Events.reading_changed.connect(func(reading: bool) -> void: _reading = reading)
	Events.adrift_changed.connect(func(adrift: bool) -> void: _adrift = adrift)
	Events.seated_changed.connect(func(seat: Seat) -> void: _riding = seat != null and seat.turns_along)
	Events.view_covered_changed.connect(func(covered: bool) -> void: _covered = covered)


func _physics_process(delta: float) -> void:
	collision_mask = Interactable.LAYER if Trips.amount(&"shrink") > TINY_ENOUGH and not Trips.keep_small else _usual_mask
	var found: Interactable = get_collider() as Interactable if is_colliding() else null
	if found and (not found.enabled or global_position.distance_to(get_collision_point()) > _reach_to(found)):
		found = null
	if _leaning or _reading or _covered or _adrift:
		found = null
	else:
		found = _stood_in(found)
		# With the cat on the lap, a cushion further off does not come before the cat.
		if not found or found.is_in_group(Interactable.SEATS):
			var close: Interactable = _nearly_looked_at()
			found = close if close else found
	if _riding and found and not found.owner is Guest:
		# Other passengers can still be handed something.
		found = null
	var prompt: String = found.shown_prompt() if found else ""
	# Prompts can change while looked at, e.g. when the fire goes out.
	if found != focused or prompt != _shown_prompt:
		focused = found
		_shown_prompt = prompt
		Events.focus_changed.emit(focused)
	_wait_for_hold(delta)


func _reach_to(thing: Interactable) -> float:
	return SMALL_ARM if Trips.keep_small else maxf(thing.reach, _arm)


func _wait_for_hold(delta: float) -> void:
	if not _pressed:
		return
	_pressed_for += delta
	if _pressed != focused or Party.in_menu:
		_pressed = null
		Events.hold_changed.emit(0.0)
	elif _pressed_for >= HOLD_SECONDS:
		_pressed = null
		Events.hold_changed.emit(1.0)
		focused.hold()
	elif not Input.is_action_pressed("interact"):
		_pressed = null
		Events.hold_changed.emit(0.0)
		if _pressed_for <= TAP_SECONDS:
			focused.interact()
	else:
		Events.hold_changed.emit(maxf(inverse_lerp(TAP_SECONDS, HOLD_SECONDS, _pressed_for), 0.0))


## The ray does not see a shape it begins in. So whoever is tiny and close to a large thing
## finds it by looking toward its middle, unless the ray has `found` something nearer.
func _stood_in(found: Interactable) -> Interactable:
	var player: Player = Party.own_player()
	if not player or player.size > FITS_INSIDE or found and found.owner is Guest:
		return found
	var query: PhysicsPointQueryParameters3D = PhysicsPointQueryParameters3D.new()
	query.position = global_position
	query.collision_mask = Interactable.LAYER
	query.collide_with_areas = true
	query.collide_with_bodies = false
	var best: Interactable = found
	var nearest: float = global_position.distance_to(get_collision_point()) if found else INF
	var ahead: Vector3 = -global_basis.z
	for hit: Dictionary in get_world_3d().direct_space_state.intersect_point(query):
		var thing: Interactable = hit["collider"] as Interactable
		if not thing or not thing.enabled:
			continue
		var shape: Node3D = thing.shape_owner_get_owner(thing.shape_find_owner(int(hit["shape"]))) as Node3D
		var toward: Vector3 = shape.global_position - global_position
		# Its middle may be far above somebody who looks straight ahead.
		var aside: float = Vector2(ahead.x, ahead.z).angle_to(Vector2(toward.x, toward.z))
		if absf(aside) < TOWARD_IT and toward.length() < nearest:
			best = thing
			nearest = toward.length()
	return best


## Something close by that does not need to be aimed at exactly, or null.
func _nearly_looked_at() -> Interactable:
	var best: Interactable = null
	var best_angle: float = PI
	for node: Node in get_tree().get_nodes_in_group(Interactable.FORGIVING):
		var near: Interactable = node as Interactable
		var toward: Vector3 = near.global_position - global_position
		var angle: float = toward.angle_to(-global_basis.z)
		if near.enabled and angle < minf(near.leeway, best_angle) and toward.length() < _reach_to(near):
			best = near
			best_angle = angle
	return best


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and is_instance_valid(focused):
		# Keeps the same key press from also ending what it starts.
		get_viewport().set_input_as_handled()
		if focused.held_prompt and not focused.taken:
			_pressed = focused
			_pressed_for = 0.0
			return
		focused.interact()

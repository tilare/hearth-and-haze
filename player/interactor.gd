class_name Interactor
extends RayCast3D
## Finds the interactable the player is looking at. World geometry blocks the ray.

## Tiny wizards can reach over the edge of a table they cannot see past.
const TINY_ENOUGH: float = 0.3
## The ray itself goes this far, for the few things that can be used from a chair.
const FARTHEST: float = 7.0

var focused: Interactable

var _leaning: bool = false
var _reading: bool = false
var _covered: bool = false
## Far from the room, where nothing can be reached.
var _adrift: bool = false
var _shown_prompt: String = ""

@onready var _usual_mask: int = collision_mask
@onready var _arm: float = -target_position.z


func _ready() -> void:
	target_position.z = -FARTHEST
	Events.lean_changed.connect(func(lean: LeanIn) -> void: _leaning = lean != null)
	Events.reading_changed.connect(func(reading: bool) -> void: _reading = reading)
	Events.adrift_changed.connect(func(adrift: bool) -> void: _adrift = adrift)
	Events.view_covered_changed.connect(func(covered: bool) -> void: _covered = covered)


func _physics_process(_delta: float) -> void:
	collision_mask = Interactable.LAYER if Trips.amount(&"shrink") > TINY_ENOUGH else _usual_mask
	var found: Interactable = get_collider() as Interactable if is_colliding() else null
	if found and (not found.enabled or global_position.distance_to(get_collision_point()) > maxf(found.reach, _arm)):
		found = null
	if _leaning or _reading or _covered or _adrift:
		found = null
	elif not found:
		found = _nearly_looked_at()
	var prompt: String = found.shown_prompt() if found else ""
	# Prompts can change while looked at, e.g. when the fire goes out.
	if found != focused or prompt != _shown_prompt:
		focused = found
		_shown_prompt = prompt
		Events.focus_changed.emit(focused)


## Something close by that does not need to be aimed at exactly, or null.
func _nearly_looked_at() -> Interactable:
	var best: Interactable = null
	var best_angle: float = PI
	for node: Node in get_tree().get_nodes_in_group(Interactable.FORGIVING):
		var near: Interactable = node as Interactable
		var toward: Vector3 = near.global_position - global_position
		var angle: float = toward.angle_to(-global_basis.z)
		if near.enabled and angle < minf(near.leeway, best_angle) and toward.length() < maxf(near.reach, _arm):
			best = near
			best_angle = angle
	return best


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and is_instance_valid(focused):
		# Keeps the same key press from also ending what it starts.
		get_viewport().set_input_as_handled()
		focused.interact()

class_name Breakthrough
extends ColorRect
## The far side of Toad Venom. When the effect "breakthrough" is strong enough the room
## gives way, and the wizard travels through five places without moving a foot: the flower
## first, the warm light last, and between them three of the others. Those not seen for the
## longest come first, and nothing that is understood there is understood twice until all
## of it has been. There is no way out but through; it is short enough to wait for.

## How strong the effect must be for the tear to open, and for the room to be gone.
const OPENS: float = 0.42
const FULL: float = 0.8
## Beyond this the body has sat down and only looks and leans.
const LETS_GO: float = 0.12
## Parts of the peak at which each place gives way to the next.
const TURNS: Array[Vector2] = [Vector2(0.09, 0.15), Vector2(0.32, 0.38), Vector2(0.55, 0.61), Vector2(0.79, 0.88)]
const STOPS: int = 3
const SLOTS: int = 8
const PLACES_DIR: String = "res://trips/places"
const WAITING_KEY: String = "venom_waiting"
const THOUGHTS_KEY: String = "venom_thoughts"
const EFFECT: StringName = &"breakthrough"
## Seconds after arriving at which something is understood: once per place, no more, and
## nothing else is written meanwhile.
const REVELATION_AT: float = 8.0
const REVELATION_SECONDS: float = 10.0
## How long the first words back in the room stand alone before anybody comments.
const QUIET_RETURN: float = 8.0
const REVELATION_IN: float = 2.2
const REVELATION_OUT: float = 1.8
const PETALS: Array[float] = [8.0, 10.0, 12.0, 14.0]
const TRAVEL_SPEED: float = 1.5
const LEAN_RATE: float = 1.6
const CAME_BACK: StringName = &"came_back"

@export var player: Player

var cover: float = 0.0
## The places of this trip, in order.
var route: Array[TripPlace] = []

var _travel: float = 0.0
var _wander: Vector2 = Vector2.ZERO
## Which way the wizard was looking when the room opened.
var _way_in: Basis = Basis.IDENTITY
var _was_through: bool = false
var _all: Array[TripPlace] = []
## Middle places still to be seen, by id, before any comes again.
var _waiting: Array = []
## Numbers of the revelations not had yet, by place.
var _unthought: Dictionary = {}
var _stop: int = -1
var _understood: bool = false
var _thinking: Tween
## What the camera saw before, while it is spared the hidden room.
var _usual_layers: int = 0

@onready var _place: ShaderMaterial = material
@onready var _thought: Label = %Thought
@onready var _thought_look: ShaderMaterial = _thought.material


func _ready() -> void:
	hide()
	_thought.hide()
	for file: String in ResourceLoader.list_directory(PLACES_DIR):
		_all.append(load(PLACES_DIR.path_join(file)) as TripPlace)
	_waiting = Progress.recall(WAITING_KEY, _first_waiting())
	_unthought = Progress.recall(THOUGHTS_KEY, {})
	Progress.saving.connect(_remember)
	Events.trip_started.connect(_on_trip_started)
	Events.trip_ended.connect(func(_trip: TripData) -> void: _forget_thought())
	Settings.quality_changed.connect(_apply_quality)
	_apply_quality()


func _process(delta: float) -> void:
	_speak()
	cover = smoothstep(OPENS, FULL, Trips.amount(&"breakthrough"))
	var gone: bool = cover > LETS_GO
	if gone != player.adrift:
		player.set_adrift(gone)
	if cover > 0.0 and not visible:
		_begin()
	visible = cover > 0.0
	_spare_the_room(cover >= 1.0)
	if not visible:
		_end()
		return
	_was_through = _was_through or cover >= 0.99
	var lean: Vector2 = Input.get_vector("move_left", "move_right", "move_back", "move_forward") if not Party.in_menu else Vector2.ZERO
	_wander = _wander.lerp(Vector2(lean.x, 0.0), 1.0 - exp(-LEAN_RATE * delta))
	_travel += delta * TRAVEL_SPEED * (1.0 + 0.6 * lean.y)
	_show()


func _begin() -> void:
	_travel = 0.0
	_wander = Vector2.ZERO
	_way_in = Basis(Vector3.UP, player.get_viewport_camera().global_rotation.y)


func _end() -> void:
	if not _was_through:
		return
	_was_through = false
	_forget_thought()
	# Turning the trip intensity down is not the same as coming back.
	if Trips.stage == Trips.Stage.AFTERGLOW:
		if Trips.current.keepsakes:
			Events.remarked.emit(Trips.current.keepsakes.pick_random())
		await get_tree().create_timer(QUIET_RETURN, false).timeout
		Events.happened.emit(CAME_BACK)


func _show() -> void:
	var camera: Camera3D = player.get_viewport_camera()
	var back: Basis = _way_in.inverse()
	var along: float = Trips.peak_progress()
	var share: PackedFloat32Array = PackedFloat32Array()
	share.resize(SLOTS)
	for index: int in route.size():
		var here: float = 1.0
		if index > 0:
			here *= smoothstep(TURNS[index - 1].x, TURNS[index - 1].y, along)
		if index < TURNS.size():
			here *= 1.0 - smoothstep(TURNS[index].x, TURNS[index].y, along)
		share[route[index].slot] += here
	_place.set_shader_parameter("places", share)
	var stop: int = maxi(stop_at(along), 1)
	var from: float = TURNS[stop - 1].x
	var to: float = TURNS[stop].y if stop < TURNS.size() else 1.0
	_place.set_shader_parameter("stay", clampf(inverse_lerp(from, to, along), 0.0, 1.0))
	_place.set_shader_parameter("cover", cover)
	_place.set_shader_parameter("look", back * camera.global_basis.orthonormalized())
	_place.set_shader_parameter("lens", tan(deg_to_rad(camera.fov) * 0.5))
	_place.set_shader_parameter("travel", _travel)
	_place.set_shader_parameter("wander", _wander)


## Which stop of the route this part of the peak belongs to.
func stop_at(along: float) -> int:
	var stop: int = 0
	while stop < TURNS.size() and along >= (TURNS[stop].x + TURNS[stop].y) * 0.5:
		stop += 1
	return stop


## Chooses the places of a trip. Those that have waited longest go first, in any order.
func plan() -> void:
	follow_plan(make_plan())


## Places, colors and petals of a trip that has not begun. Several may travel by the same one.
func make_plan() -> Dictionary:
	var waiting: Array[String] = []
	var others: Array[String] = []
	for place: TripPlace in _part(TripPlace.Part.MIDDLE):
		(waiting if String(place.id) in _waiting else others).append(String(place.id))
	waiting.shuffle()
	others.shuffle()
	var chosen: Array[String] = waiting + others
	chosen = chosen.slice(0, STOPS)
	chosen.shuffle()
	return {"places": chosen, "palette": randf(), "petals": PETALS.pick_random()}


## What another computer sent, or nothing if it makes no sense.
static func checked_plan(sent: Dictionary) -> Dictionary:
	if not sent.get("places") is Array or not sent.get("palette") is float or not sent.get("petals") is float:
		return {}
	var places: Array = sent["places"]
	for place: Variant in places:
		if not place is String or places.count(place) > 1 or not ResourceLoader.exists(PLACES_DIR.path_join("%s.tres" % (place as String).get_file())):
			return {}
	if places.size() != STOPS or not is_finite(sent["palette"] as float) or sent["petals"] not in PETALS:
		return {}
	return sent


func follow_plan(made: Dictionary) -> void:
	var chosen: Array[TripPlace] = []
	var ran_out: bool = false
	for id: String in made["places"]:
		chosen.append(find(StringName(id)))
		ran_out = ran_out or id not in _waiting
		_waiting.erase(id)
	if ran_out and _waiting.is_empty():
		for place: TripPlace in _part(TripPlace.Part.MIDDLE):
			if place not in chosen:
				_waiting.append(String(place.id))
	set_route(chosen)
	_place.set_shader_parameter("palette", made["palette"])
	_place.set_shader_parameter("petals", made["petals"])


## Also for tests: the places between the opening and the light.
func set_route(middle: Array[TripPlace]) -> void:
	route.assign(_part(TripPlace.Part.OPENING) + middle + _part(TripPlace.Part.CLOSING))
	_stop = -1


func find(id: StringName) -> TripPlace:
	for place: TripPlace in _all:
		if place.id == id:
			return place
	return null


func _part(part: TripPlace.Part) -> Array[TripPlace]:
	return _all.filter(func(place: TripPlace) -> bool: return place.part == part)


## Whoever traveled before there were more places has seen the first two already.
func _first_waiting() -> Array:
	var ids: Array = []
	for place: TripPlace in _part(TripPlace.Part.MIDDLE):
		if place.slot > 3 or not Progress.has("codex/toad_venom"):
			ids.append(String(place.id))
	return ids


func _remember() -> void:
	Progress.remember(WAITING_KEY, _waiting)
	Progress.remember(THOUGHTS_KEY, _unthought)


func _on_trip_started(trip: TripData) -> void:
	if not trip.effects.has(EFFECT):
		return
	follow_plan(Trips.shared_plan if Trips.shared_plan else make_plan())


## Every place has one thing to say.
func _speak() -> void:
	if Trips.stage != Trips.Stage.PEAK or route.is_empty() or not Trips.current.effects.has(EFFECT):
		return
	var along: float = Trips.peak_progress()
	var stop: int = stop_at(along)
	if stop != _stop:
		_stop = stop
		_understood = false
	var began: float = (TURNS[stop - 1].x + TURNS[stop - 1].y) * 0.5 if stop > 0 else 0.0
	var seconds: float = (along - began) * Trips.current.peak_seconds
	var place: TripPlace = route[stop]
	if not _understood and seconds >= REVELATION_AT and place.revelations:
		_understood = true
		_reveal(_next_revelation(place))


func _next_revelation(place: TripPlace) -> String:
	var key: String = String(place.id)
	var left: Array = _unthought.get(key, [])
	left = left.filter(func(number: int) -> bool: return number < place.revelations.size())
	if left.is_empty():
		left = range(place.revelations.size())
	left.shuffle()
	var number: int = left.pop_back()
	_unthought[key] = left
	return place.revelations[number]


## Letters gather out of the light, stay a while, and go back to it.
func _reveal(text: String) -> void:
	_forget_thought()
	if cover < FULL:
		return
	_thought.text = text
	_thought_look.set_shader_parameter("gone", 0.0)
	_set_thought(0.0)
	_thought.show()
	_thinking = create_tween()
	_thinking.tween_method(_set_thought, 0.0, 1.0, REVELATION_IN).set_trans(Tween.TRANS_SINE)
	_thinking.tween_interval(REVELATION_SECONDS - REVELATION_IN - REVELATION_OUT)
	_thinking.tween_method(func(gone: float) -> void:
		_thought_look.set_shader_parameter("gone", gone)
		_place.set_shader_parameter("quiet", 1.0 - gone), 0.0, 1.0, REVELATION_OUT).set_trans(Tween.TRANS_SINE)
	_thinking.tween_callback(_thought.hide)


func _set_thought(shown: float) -> void:
	_thought_look.set_shader_parameter("shown", shown)
	_place.set_shader_parameter("quiet", shown)


func _forget_thought() -> void:
	if _thinking:
		_thinking.kill()
	_thought.hide()
	_place.set_shader_parameter("quiet", 0.0)


## Nothing of the room shows, so nothing of it needs to be drawn.
func _spare_the_room(hidden: bool) -> void:
	var camera: Camera3D = player.get_viewport_camera()
	if hidden and _usual_layers == 0:
		_usual_layers = camera.cull_mask
		camera.cull_mask = 0
	elif not hidden and _usual_layers != 0:
		camera.cull_mask = _usual_layers
		_usual_layers = 0


func _apply_quality() -> void:
	_place.set_shader_parameter("passage_steps", Graphics.PASSAGE_STEPS[Settings.smoke])

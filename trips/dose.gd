class_name Dose
extends Node3D
## Starts a trip: a morsel floats to the player's mouth and the trip begins.
## Place it where the morsel rests, with the morsel as its child. How the morsel is come by
## is up to whoever extends this: see VenomDose and TabDose.

const GROUP: StringName = &"doses"
const OFFER: String = "Offer it to everyone"
const FLIGHT_SECONDS: float = 1.1
## Whoever is further from the table gets theirs out of the air before them.
const ARM: float = 2.4
const BEFORE_EYES: float = 0.9
const REGROW_SECONDS: float = 6.0

@export var trip: TripData
@export var interactable: Interactable
@export var morsel: Node3D
## A morsel that shows at rest, such as a mushroom, grows back after the trip.
@export var shows_at_rest: bool = false

@onready var _home: Transform3D = morsel.transform
@onready var _sound: AudioStreamPlayer = $Sound


func _ready() -> void:
	add_to_group(GROUP)
	morsel.visible = shows_at_rest
	interactable.interacted.connect(take)
	interactable.held.connect(func() -> void: Party.circle.offer(trip))
	Party.changed.connect(_offer_company)
	_offer_company()
	Events.trip_ended.connect(_on_trip_ended)


## It can be offered around as soon as there is somebody to offer it to.
func _offer_company() -> void:
	interactable.held_prompt = OFFER if Party.in_company() else ""


## One for everybody who wants one, at the same moment. `with` are the others who take it.
func hand_out(with: Array[Guest], for_player: bool, plan: Dictionary) -> void:
	for guest: Guest in with:
		_send_to(guest)
	if for_player and interactable.enabled:
		take(plan, true)


func take(plan: Dictionary = {}, together: bool = false) -> void:
	if not Trips.offer(trip):
		return
	interactable.enabled = false
	await _fetch()
	var from: Vector3 = _start_for(get_viewport().get_camera_3d().global_transform)
	var flight: Tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	flight.tween_method(_fly.bind(from), 0.0, 1.0, FLIGHT_SECONDS)
	await flight.finished
	morsel.hide()
	interactable.enabled = true
	# Something else may have been swallowed during the flight.
	if not Trips.offer(trip):
		_take_back()
		return
	_sound.play()
	Events.remarked.emit(trip.taken_line)
	Trips.begin(trip, plan, together)


## Whether a wizard with their eyes there is asked when it is offered around.
func reaches(_eyes: Vector3) -> bool:
	return true


## Said if that leaves nobody.
func why_nobody() -> String:
	return ""


## The table is too far away for some, and there may be a wall in between.
func _start_for(eyes: Transform3D) -> Vector3:
	if morsel.global_position.distance_to(eyes.origin) < ARM:
		return morsel.global_position
	return eyes * Vector3(0.0, -0.12, -BEFORE_EYES)


## What another wizard swallows is only a picture of it.
func _send_to(guest: Guest) -> void:
	var one: Node3D = morsel.duplicate() as Node3D
	one.visible = false
	add_child(one)
	await get_tree().create_timer(_fetch_seconds()).timeout
	if not is_instance_valid(guest):
		one.queue_free()
		return
	one.transform = _home
	var eyes: Transform3D = guest.hands.global_transform
	var from: Vector3 = one.global_position if one.global_position.distance_to(eyes.origin) < ARM else eyes * Vector3(0.0, -0.12, -BEFORE_EYES)
	one.show()
	var flight: Tween = one.create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	flight.tween_method(func(along: float) -> void:
		if is_instance_valid(guest):
			one.global_position = from.lerp(guest.mouth(), along) + Vector3.UP * sin(along * PI) * 0.16
			one.scale = _home.basis.get_scale() * _size_in_flight(along, from), 0.0, 1.0, FLIGHT_SECONDS)
	flight.tween_callback(one.queue_free)


## How long _fetch() takes.
func _fetch_seconds() -> float:
	return 0.0


## Smaller toward the mouth, and out of nothing where it did not come from the table.
func _size_in_flight(along: float, from: Vector3) -> float:
	var appears: float = 1.0 if from.distance_to(global_position) < ARM else smoothstep(0.0, 0.25, along)
	return maxf((1.0 - 0.65 * smoothstep(0.7, 1.0, along)) * appears, 0.01)


## Brings the morsel to where it leaves for the mouth.
func _fetch() -> void:
	morsel.transform = _home
	morsel.show()


## It was not wanted after all.
func _take_back() -> void:
	_regrow()


func _fly(progress: float, from: Vector3) -> void:
	var camera: Camera3D = get_viewport().get_camera_3d()
	var mouth: Vector3 = camera.global_position + camera.global_basis * Vector3(0.0, -0.09, -0.1)
	morsel.global_position = from.lerp(mouth, progress) + Vector3.UP * sin(progress * PI) * 0.16
	morsel.rotation.y = _home.basis.get_euler().y + progress * TAU
	morsel.scale = _home.basis.get_scale() * _size_in_flight(progress, from)


func _on_trip_ended(ended: TripData) -> void:
	if ended == trip:
		_regrow()


func _regrow() -> void:
	if not shows_at_rest:
		return
	morsel.transform = _home
	morsel.show()
	create_tween().tween_property(morsel, "scale", _home.basis.get_scale(), REGROW_SECONDS) \
			.from(Vector3.ONE * 0.01).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

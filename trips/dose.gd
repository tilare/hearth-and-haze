class_name Dose
extends Node3D
## Starts a trip: a morsel floats to the player's mouth and the trip begins.
## Place it where the morsel rests, with the morsel as its child. How the morsel is come by
## is up to whoever extends this: see VenomDose and TabDose.

const FLIGHT_SECONDS: float = 1.1
const REGROW_SECONDS: float = 6.0

@export var trip: TripData
@export var interactable: Interactable
@export var morsel: Node3D
## A morsel that shows at rest, such as a mushroom, grows back after the trip.
@export var shows_at_rest: bool = false

@onready var _home: Transform3D = morsel.transform
@onready var _sound: AudioStreamPlayer = $Sound


func _ready() -> void:
	morsel.visible = shows_at_rest
	interactable.interacted.connect(_on_interacted)
	Events.trip_ended.connect(_on_trip_ended)


func _on_interacted() -> void:
	if not Trips.offer(trip):
		return
	interactable.enabled = false
	await _fetch()
	var from: Vector3 = morsel.global_position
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
	Trips.begin(trip)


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
	morsel.scale = _home.basis.get_scale() * (1.0 - 0.65 * smoothstep(0.7, 1.0, progress))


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

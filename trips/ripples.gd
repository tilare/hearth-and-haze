class_name TripRipples
extends Node
## Makes sound visible: every footstep and every note of the lute sends out a ring of light,
## which shaders read as trip_ripple. What a record sends out are notes, see MusicNotes.

const LIFE: float = 1.3
const SPEED: float = 2.3

var _center: Vector2 = Vector2.ZERO
var _age: float = INF


func _ready() -> void:
	Events.stepped.connect(_on_sound)
	Events.note_played.connect(func(_string: int, from: Vector3) -> void: _on_sound(from))


func _process(delta: float) -> void:
	if Trips.amount(&"ripples") <= 0.0:
		return
	_age += delta
	var left: float = clampf(1.0 - _age / LIFE, 0.0, 1.0)
	RenderingServer.global_shader_parameter_set(&"trip_ripple",
			Vector4(_center.x, _center.y, minf(_age, 9.0) * SPEED, left))


func _on_sound(place: Vector3) -> void:
	_center = Vector2(place.x, place.z)
	_age = 0.0

class_name SmallCloud
extends Node3D
## A cloud nobody has claimed. It hovers, and rains when it feels like it,
## more often when it can hear rain outside.

const BOB: float = 0.035
const RAIN_SECONDS: Vector2 = Vector2(9.0, 18.0)
const DRY_SECONDS: Vector2 = Vector2(30.0, 80.0)

var raining: bool = false

var _time: float = 0.0
var _left: float = 8.0

@onready var _puffs: Node3D = %Puffs
@onready var _rain: GPUParticles3D = %Rain


func _ready() -> void:
	_rain.emitting = false


func _process(delta: float) -> void:
	_time += delta
	_puffs.position = Vector3(sin(_time * 0.31) * BOB, sin(_time * 0.47) * BOB, cos(_time * 0.23) * BOB)
	_left -= delta * (2.5 if Climate.air.rain > 0.2 and not raining else 1.0)
	if _left <= 0.0:
		raining = not raining
		_left = randf_range(RAIN_SECONDS.x, RAIN_SECONDS.y) if raining else randf_range(DRY_SECONDS.x, DRY_SECONDS.y)
	_rain.emitting = raining and is_visible_in_tree()

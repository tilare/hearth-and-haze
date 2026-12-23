class_name Weathervane
extends Node3D
## Points into the wind, with some hesitation. The arrow is `turning`, facing -Z.

const PULL: float = 5.0
const DAMPING: float = 1.1

@export var turning: Node3D

var _speed: float = 0.0
var _time: float = 0.0


func _process(delta: float) -> void:
	_time += delta
	var wind: Vector3 = Wind.at(global_position)
	var strength: float = clampf(Vector2(wind.x, wind.z).length(), 0.1, 2.0)
	var goal: float = atan2(wind.x, wind.z) + 0.3 * sin(_time * 0.7) + 0.16 * sin(_time * 1.9) * strength
	var step: float = minf(delta, 0.05)
	_speed += (angle_difference(turning.global_rotation.y, goal) * PULL * strength - _speed * DAMPING) * step
	turning.rotate_y(_speed * step)

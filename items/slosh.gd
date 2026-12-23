class_name Slosh
extends RefCounted
## Something liquid in something held. It wants to stand square to gravity and to whatever
## pushes the vessel, but it gets there by swinging past. The shaders do the drawing.

const MOST_LEAN: float = 0.42
const GRAVITY: float = 9.8
## Faster than this it was put somewhere, not moved.
const JUMP: float = 0.6

## How far the surface leans, along the world's X and Z.
var lean: Vector2
var lean_speed: Vector2
## Small waves, from 0 to 1.
var stir: float = 0.0
## How quickly it swings, and how soon that ends.
var swing: float
var damping: float

var _was_at: Vector3
var _speed: Vector3


func _init(start: Vector3, how_quick: float, how_damped: float) -> void:
	_was_at = start
	swing = how_quick
	damping = how_damped


func move(place: Vector3, delta: float) -> void:
	var step: Vector3 = place - _was_at
	_was_at = place
	if delta <= 0.0 or step.length() > JUMP:
		_speed = Vector3.ZERO
		return
	var speed: Vector3 = _speed.lerp(step / delta, 1.0 - exp(-25.0 * delta))
	var push: Vector3 = (speed - _speed) / delta
	_speed = speed
	var goal: Vector2 = (Vector2(push.x, push.z) / GRAVITY).limit_length(MOST_LEAN)
	lean_speed += ((goal - lean) * swing * swing - lean_speed * damping) * delta
	lean = (lean + lean_speed * delta).limit_length(MOST_LEAN)
	stir = maxf(stir - delta * 1.4, minf(lean_speed.length() * 0.10, 0.6))


func show_in(material: ShaderMaterial, level: float) -> void:
	material.set_shader_parameter("level", level)
	material.set_shader_parameter("slosh", lean)
	material.set_shader_parameter("stir", stir)

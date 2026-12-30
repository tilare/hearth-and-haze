class_name RollingCloud
extends MeshInstance3D
## What was under the dome, once it is popped: it slumps, pours over the railing on the side of
## the valley, falls, and glides out over the woods as a bank of light that slowly comes apart.
##
## A number of soft balls, each on a way of its own; the shader rolls and tears them.

## Has to be the same in the shader.
const BALLS: int = 18
const SECONDS: float = 44.0
## Away from the tower, in the space of the tub.
const OUT: Vector3 = Vector3(0.631, 0.0, -0.775)
## How far out, how high, and how large, at certain seconds.
const TIMES: Array[float] = [0.0, 1.6, 3.4, 5.2, 7.6, 11.0, 17.0, 27.0, 44.0]
const AWAY: Array[float] = [0.0, 0.7, 1.75, 2.75, 3.9, 8.0, 20.0, 42.0, 85.0]
const HEIGHT: Array[float] = [1.60, 1.25, 1.20, 0.50, -2.4, -4.6, -5.4, -7.5, -20.0]
const SIZE: Array[float] = [0.85, 0.85, 0.80, 0.98, 1.60, 2.7, 5.0, 8.5, 13.0]
## The last ball sets off so much later than the first.
const QUEUE: float = 2.6
## Degrees to either side in which they leave the terrace, and meters between them far out.
const FAN: float = 62.0
const BREADTH: float = 0.42
const LAMP: float = 2.2

var _time: float = -1.0
var _strength: float = 0.0
var _color: Color = Color.WHITE
var _balls: PackedVector4Array = PackedVector4Array()
var _turns: PackedFloat32Array = PackedFloat32Array()
var _numbers: RandomNumberGenerator = RandomNumberGenerator.new()
var _own: Array[Vector4] = []

@onready var _look: ShaderMaterial = material_override
@onready var _light: OmniLight3D = $Light
@onready var _sound: AudioStreamPlayer3D = $Sound


func _ready() -> void:
	_balls.resize(BALLS)
	_turns.resize(BALLS)
	hide()
	_light.hide()


## `amount` from 0 to 1.
func release(amount: float, color: Color) -> void:
	_time = 0.0
	_strength = amount
	_color = color
	_own.clear()
	# The same on every computer.
	_numbers.seed = 7
	for index: int in BALLS:
		var share: float = (index + 0.5) / BALLS
		# Side, delay, height in the dome, size.
		_own.append(Vector4(_numbers.randf_range(-1.0, 1.0), share, _numbers.randf_range(-1.0, 1.0), _numbers.randf_range(0.82, 1.2)))
	_look.set_shader_parameter("tint", color)
	_light.light_color = color
	_sound.volume_db = lerpf(-14.0, -4.0, amount)
	_sound.play()
	show()
	_light.show()
	_move()


## How much of it is still around the tub, from 0 to 1.
func hangs_here() -> float:
	return _strength * (1.0 - smoothstep(2.5, 6.0, _time)) if _time >= 0.0 else 0.0


func _process(delta: float) -> void:
	if _time < 0.0:
		return
	_time += delta
	if _time >= SECONDS:
		_time = -1.0
		hide()
		_light.hide()
		return
	_move()


func _move() -> void:
	var box: AABB = AABB()
	var middle: Vector3 = Vector3.ZERO
	for index: int in BALLS:
		var ball: Vector4 = _place(index)
		_balls[index] = ball
		var at: Vector3 = Vector3(ball.x, ball.y, ball.z)
		var around: AABB = AABB(at - Vector3.ONE * ball.w, Vector3.ONE * ball.w * 2.0)
		box = around if index == 0 else box.merge(around)
		middle += at / BALLS
		# They turn over forward as they go.
		_turns[index] = _own[index].x * 3.0 + _along(AWAY, maxf(_time - _own[index].y * QUEUE, 0.0)) * 0.9 / maxf(ball.w, 0.6)
	# The mesh is a box of one meter; the shader walks in the space of the tub.
	position = box.get_center()
	scale = box.size
	custom_aabb = AABB(Vector3.ONE * -0.5, Vector3.ONE)
	_look.set_shader_parameter("box_middle", position)
	_look.set_shader_parameter("box_scale", scale)
	_look.set_shader_parameter("balls", _balls)
	_look.set_shader_parameter("turns", _turns)
	_look.set_shader_parameter("age", _time)
	_look.set_shader_parameter("strength", _strength * smoothstep(0.0, 0.5, _time) * (1.0 - smoothstep(SECONDS * 0.55, SECONDS, _time)))
	_look.set_shader_parameter("sky", Climate.seen_look.horizon_color.lerp(Climate.seen_look.top_color, 0.4))
	_look.set_shader_parameter("daylight", Climate.seen_look.daylight)
	_light.position = (middle - position) / scale
	_light.omni_range = clampf(3.0 + _time * 0.8, 3.0, 26.0)
	_light.light_energy = LAMP * _strength * (1.0 - smoothstep(8.0, 26.0, _time)) / (1.0 + Climate.seen_look.daylight) * clampf(_time * 0.5, 1.0, 6.0)


## Where one ball is now, and its radius.
func _place(index: int) -> Vector4:
	var own: Vector4 = _own[index]
	var time: float = maxf(_time - own.y * QUEUE, 0.0)
	var away: float = _along(AWAY, time)
	var size: float = _along(SIZE, time) * own.w
	var way: Vector3 = OUT.normalized().rotated(Vector3.UP, deg_to_rad(FAN) * own.x * (1.0 - smoothstep(3.0, 14.0, away) * 0.55))
	# In the dome they fill it, one above the other.
	var start: Vector3 = Vector3.FORWARD.rotated(Vector3.UP, index * 2.4) * 0.62 * sqrt(own.y)
	var place: Vector3 = start * exp(-away * 1.4) + way * away
	place.y = _along(HEIGHT, time) + own.z * (0.48 * exp(-time * 0.9) + size * 0.16 * smoothstep(5.0, 12.0, time))
	place += OUT.normalized().cross(Vector3.UP) * own.x * BREADTH * smoothstep(3.0, 30.0, away) * away * 0.35
	# The later ones trail far behind out there.
	place -= OUT.normalized() * own.y * smoothstep(6.0, 40.0, away) * away * 0.30
	return Vector4(place.x, place.y, place.z, size)


## A smooth way through a list of numbers.
func _along(values: Array[float], time: float) -> float:
	var index: int = 0
	while index < TIMES.size() - 2 and time > TIMES[index + 1]:
		index += 1
	var share: float = clampf(inverse_lerp(TIMES[index], TIMES[index + 1], time), 0.0, 1.0)
	return cubic_interpolate_in_time(values[index], values[index + 1], values[maxi(index - 1, 0)], values[mini(index + 2, values.size() - 1)], share,
			TIMES[index + 1] - TIMES[index], TIMES[maxi(index - 1, 0)] - TIMES[index] if index > 0 else -1.0,
			TIMES[mini(index + 2, values.size() - 1)] - TIMES[index] if index + 2 < values.size() else TIMES[index + 1] - TIMES[index] + 1.0)

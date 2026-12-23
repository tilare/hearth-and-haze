class_name NoteMotes
extends MultiMeshInstance3D
## A small light rises from every plucked string and drifts off with the air.
## Lives in world space, so it stays behind when the lute moves on.

const COUNT: int = 40
const LIFE: float = 2.8
const RISE: float = 0.13

var _places: Array[Vector3] = []
var _speeds: Array[Vector3] = []
var _left: PackedFloat32Array = PackedFloat32Array()
var _next: int = 0


func _ready() -> void:
	multimesh.instance_count = COUNT
	_places.resize(COUNT)
	_speeds.resize(COUNT)
	_left.resize(COUNT)
	for index: int in COUNT:
		_show(index)


func _process(delta: float) -> void:
	global_transform = Transform3D.IDENTITY
	for index: int in COUNT:
		if _left[index] <= 0.0:
			continue
		_left[index] -= delta / LIFE
		_speeds[index] = _speeds[index].lerp(Wind.at(_places[index]) + Vector3.UP * RISE, 1.0 - exp(-1.5 * delta))
		_places[index] += _speeds[index] * delta
		_show(index)


func release(from: Vector3, speed: Vector3, color: Color) -> void:
	_places[_next] = from
	_speeds[_next] = speed
	_left[_next] = 1.0
	multimesh.set_instance_color(_next, color)
	_next = (_next + 1) % COUNT


## Swells quickly, then shrinks away.
func _show(index: int) -> void:
	var left: float = maxf(_left[index], 0.0)
	var size: float = smoothstep(1.0, 0.93, left) * sqrt(left)
	multimesh.set_instance_transform(index, Transform3D(Basis.from_scale(Vector3.ONE * maxf(size, 0.0001)), _places[index]))

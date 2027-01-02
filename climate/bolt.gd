class_name Bolt
extends MeshInstance3D
## One bolt of lightning: a channel that breaks up again and again, with branches that break up in turn. Drawn anew for
## each strike from a seed, so that everybody in the tower sees the same one.

## How often a channel is broken in the middle, and by what share of its length.
const BREAKS: int = 6
const SWAY: float = 0.13
const MOST_DEPTH: int = 3
## Half the width of its glow, as a share of the distance.
const WIDTH: float = 0.016
const LEAST_WIDTH: float = 0.42

var _tool: SurfaceTool
var _dice: RandomNumberGenerator = RandomNumberGenerator.new()
var _vertices: int = 0
var _width: float = 1.0
## Breaks up more often, for one seen from close by.
var _finer: int = 0

@onready var _material: ShaderMaterial = material_override as ShaderMaterial


func _ready() -> void:
	# A real one from the start, so that the warm-up screen prepares for it (ui/warm_up.gd).
	strike(Vector3.UP * 60.0, Vector3.DOWN * 60.0, 1)
	hide()


## From the clouds to a place on the ground.
func strike(from: Vector3, to: Vector3, lot: int, finer: int = 0) -> void:
	_finer = finer
	_begin(from.lerp(to, 0.6).length(), lot)
	_grow(from, to, 0, 0.0, 1.0, 1.0)
	_finish()


## Across the clouds, both ways from `middle`, without touching the ground.
func crawl(middle: Vector3, along: Vector3, lot: int) -> void:
	_finer = 0
	_begin(middle.length(), lot)
	for way: float in [-1.0, 1.0]:
		_grow(middle, middle + along * way * _dice.randf_range(0.8, 1.15), 0, 0.0, 1.0, 1.15)
		_grow(middle, middle + along.rotated(Vector3.UP, _dice.randf_range(0.4, 0.8) * way) * way * 0.6 + Vector3.UP * _dice.randf_range(-12.0, 22.0), 1, 0.05, 0.8, 0.8)
	_finish()


## How far it has come, from 0 to 1, and how bright it is.
func set_shown(reach: float, bright: float) -> void:
	visible = bright > 0.01
	_material.set_shader_parameter("reach", reach)
	_material.set_shader_parameter("bright", bright)


func _begin(away: float, lot: int) -> void:
	_dice.seed = lot
	_vertices = 0
	_width = maxf(away * WIDTH, LEAST_WIDTH)
	_tool = SurfaceTool.new()
	_tool.begin(Mesh.PRIMITIVE_TRIANGLES)


func _finish() -> void:
	mesh = _tool.commit()
	_tool = null


## `starts` and `ends` say when the strike gets there, as a share of its time.
func _grow(from: Vector3, to: Vector3, depth: int, starts: float, ends: float, light: float) -> void:
	var points: PackedVector3Array = _broken(from, to, BREAKS + _finer - depth)
	var count: int = points.size()
	_ribbon(points, depth, starts, ends, light)
	if depth >= MOST_DEPTH - 1:
		return
	var way: Vector3 = to - from
	for branch: int in (_dice.randi_range(5, 8) if depth == 0 else _dice.randi_range(1, 3)):
		var at: float = _dice.randf_range(0.10, 0.82)
		var start: Vector3 = points[int(at * count)]
		# They lean away to one side and go on in the same way, never as far as the channel itself.
		var aside: Vector3 = way.cross(Vector3(_dice.randf_range(-1.0, 1.0), _dice.randf_range(-0.3, 0.3), _dice.randf_range(-1.0, 1.0))).normalized()
		var length: float = way.length() * (1.0 - at) * _dice.randf_range(0.25, 0.62)
		var end: Vector3 = start + (way.normalized() + aside * _dice.randf_range(0.45, 1.0)).normalized() * length
		var when: float = lerpf(starts, ends, at)
		_grow(start, end, depth + 1, when, minf(when + (ends - starts) * 0.4, 1.0), light * 0.62)


func _broken(from: Vector3, to: Vector3, times: int) -> PackedVector3Array:
	var points: PackedVector3Array = [from, to]
	var sway: float = from.distance_to(to) * SWAY
	for time: int in times:
		var finer: PackedVector3Array = []
		for index: int in points.size() - 1:
			finer.append(points[index])
			var off: Vector3 = Vector3(_dice.randfn(), _dice.randfn() * 0.5, _dice.randfn()) * 0.5
			finer.append(points[index].lerp(points[index + 1], _dice.randf_range(0.4, 0.6)) + off * sway)
		finer.append(points[points.size() - 1])
		points = finer
		sway *= 0.55
	return points


## One strip without seams: where two pieces overlap, the glow would be twice as bright.
func _ribbon(points: PackedVector3Array, depth: int, starts: float, ends: float, light: float) -> void:
	var last: int = points.size() - 1
	for index: int in points.size():
		var along: float = float(index) / last
		# Seen from any side, it is turned to the eyes by its shader.
		var tangent: Vector3 = (points[mini(index + 1, last)] - points[maxi(index - 1, 0)]).normalized()
		var fades: float = smoothstep(0.0, 0.10, along) if depth == 0 else 1.0 - 0.9 * along
		for side: float in [-1.0, 1.0]:
			_tool.set_normal(tangent)
			_tool.set_uv(Vector2(side, lerpf(starts, ends, along)))
			_tool.set_uv2(Vector2(_width * (1.0 if depth == 0 else 0.72 - 0.16 * depth), light * fades))
			_tool.add_vertex(points[index])
		if index < last:
			for corner: int in [0, 1, 2, 2, 1, 3]:
				_tool.add_index(_vertices + index * 2 + corner)
	_vertices += points.size() * 2

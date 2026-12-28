class_name Firework
extends MeshInstance3D
## One firework, from the ground to its last spark. Fireworks keeps a few of these and uses them
## again and again. Its light lies on the village for a moment, rising and fading softly.

enum Shape { PEONY, RING, WILLOW, PALM, HEART, STAR, MOON, HAT, CAT }

## How many sparks each has, and how many bends its ribbons need.
const SPARKS: Dictionary[Shape, int] = {
	Shape.PEONY: 150, Shape.RING: 72, Shape.WILLOW: 90, Shape.PALM: 27,
	Shape.HEART: 84, Shape.STAR: 90, Shape.MOON: 90, Shape.HAT: 120, Shape.CAT: 150,
}
const BENDS: int = 9
## Seconds they live, share of a second their tails are long, meters they reach, meters per second they sink.
const NATURE: Dictionary[Shape, Vector4] = {
	Shape.PEONY: Vector4(2.6, 0.34, 27.0, 2.6), Shape.RING: Vector4(2.4, 0.22, 24.0, 2.0),
	Shape.WILLOW: Vector4(6.0, 1.9, 23.0, 6.5), Shape.PALM: Vector4(3.6, 1.1, 26.0, 5.5),
	Shape.HEART: Vector4(3.2, 0.14, 22.0, 1.0), Shape.STAR: Vector4(3.2, 0.14, 22.0, 1.0),
	Shape.MOON: Vector4(3.4, 0.14, 22.0, 1.0), Shape.HAT: Vector4(3.6, 0.12, 25.0, 0.9),
	Shape.CAT: Vector4(3.8, 0.12, 25.0, 0.9),
}
## All of them, larger than life, since they are far away.
const REACH: float = 1.3
const FLASH_ENERGY: float = 26.0

static var _meshes: Dictionary[Shape, ArrayMesh] = {}

var seconds: float = -1.0
var climb: float = 1.7

var _life: float = 0.0
var _burst: bool = false
var _look: ShaderMaterial = ShaderMaterial.new()
var _light: OmniLight3D = OmniLight3D.new()


func _init() -> void:
	_look.shader = preload("res://climate/firework.gdshader")
	_look.render_priority = -2
	material_override = _look
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	custom_aabb = AABB(Vector3(-80.0, -130.0, -80.0), Vector3(160.0, 205.0, 160.0))
	_light.omni_range = 210.0
	_light.omni_attenuation = 0.8
	_light.light_specular = 0.2
	_light.light_volumetric_fog_energy = 0.0
	_light.visible = false
	add_child(_light)
	hide()


func is_free() -> bool:
	return not visible


## Sets one off whose burst will be here. `late` seconds of it have passed already.
func launch(shape: Shape, first: Color, second: Color, from: Vector3, scale_: float, late: float) -> void:
	var nature: Vector4 = NATURE[shape]
	mesh = _mesh_of(shape)
	seconds = late
	_life = nature.x
	_burst = late > climb + 0.3
	_look.set_shader_parameter("climb", climb)
	_look.set_shader_parameter("ground", from - global_position)
	_look.set_shader_parameter("life", nature.x)
	_look.set_shader_parameter("tail", nature.y)
	_look.set_shader_parameter("spread", nature.z * REACH * scale_)
	_look.set_shader_parameter("fall", nature.w)
	_look.set_shader_parameter("drag", 1.5 if shape in [Shape.WILLOW, Shape.PALM] else 2.4)
	_look.set_shader_parameter("first", first)
	_look.set_shader_parameter("second", second)
	_look.set_shader_parameter("last", Color(1.0, 0.55, 0.2) if shape in [Shape.WILLOW, Shape.PALM] else first.lerp(Color(1.0, 0.75, 0.5), 0.35))
	_look.set_shader_parameter("glitter", 0.75 if shape in [Shape.WILLOW, Shape.PEONY] else 0.25)
	_look.set_shader_parameter("thick", 1.55 if shape >= Shape.HEART else 1.3 if shape == Shape.PALM else 1.0)
	_light.light_color = first.lerp(Color.WHITE, 0.25)
	show()
	_draw_now()


## Returns true at the moment it bursts.
func advance(delta: float, wind: Vector3) -> bool:
	seconds += delta
	_look.set_shader_parameter("wind", wind)
	_draw_now()
	if seconds > climb + _life:
		hide()
		_light.visible = false
	if _burst or seconds < climb:
		return false
	_burst = true
	return true


func put_out() -> void:
	hide()
	_light.visible = false


func _draw_now() -> void:
	_look.set_shader_parameter("seconds", seconds)
	var since: float = seconds - climb
	_light.visible = since > 0.0 and since < 1.8
	if _light.visible:
		# Up within a fifth of a second and slowly down again: a glow, not a flash.
		_light.light_energy = FLASH_ENERGY * smoothstep(0.0, 0.2, since) * pow(1.0 - since / 1.8, 1.8)


## Where the sparks of a shape are thrown, as directions of about unit length. Pictures face +Z.
static func throws(shape: Shape) -> PackedVector3Array:
	var ways: PackedVector3Array = PackedVector3Array()
	var count: int = SPARKS[shape]
	var dice: RandomNumberGenerator = RandomNumberGenerator.new()
	dice.seed = 11 + shape
	match shape:
		Shape.PEONY, Shape.WILLOW:
			for index: int in count:
				var height: float = 1.0 - 2.0 * (index + 0.5) / count
				var angle: float = index * 2.39996
				var way: Vector3 = Vector3(cos(angle) * sqrt(1.0 - height * height), height, sin(angle) * sqrt(1.0 - height * height))
				# A smaller flower in the middle of a large one.
				ways.append(way * (0.55 if index % 3 == 0 and shape == Shape.PEONY else dice.randf_range(0.93, 1.05)))
		Shape.RING:
			for index: int in count:
				var angle: float = index * TAU / 48.0
				ways.append(Vector3(cos(angle), sin(angle) * 0.42, sin(angle) * 0.9).rotated(Vector3.BACK, 0.35) if index < 48
						else Vector3(cos(angle * 2.0), sin(angle * 2.0), 0.0) * 0.32)
		Shape.PALM:
			for index: int in count:
				var angle: float = index * TAU / 9.0 + (0.35 if index >= 9 else 0.0)
				ways.append(Vector3(cos(angle), 0.75 if index < 9 else 0.25 if index < 18 else 1.6, sin(angle)).normalized() * dice.randf_range(0.9, 1.1))
		_:
			for point: Vector2 in _along(_outline(shape), count):
				ways.append(Vector3(point.x, point.y, dice.randf_range(-0.03, 0.03)))
	return ways


## Lines to be drawn in sparks, each a list of points.
static func _outline(shape: Shape) -> Array[PackedVector2Array]:
	var lines: Array[PackedVector2Array] = []
	match shape:
		Shape.HEART:
			lines.append(_curve(func(t: float) -> Vector2:
				var a: float = t * TAU
				return Vector2(16.0 * pow(sin(a), 3.0), 13.0 * cos(a) - 5.0 * cos(2.0 * a) - 2.0 * cos(3.0 * a) - cos(4.0 * a) + 2.0) / 16.0))
		Shape.STAR:
			var points: PackedVector2Array = PackedVector2Array()
			for index: int in 11:
				points.append(Vector2.from_angle(PI * 0.5 + index * PI / 5.0) * (1.0 if index % 2 == 0 else 0.45))
			lines.append(points)
		Shape.MOON:
			lines.append(_curve(func(t: float) -> Vector2: return Vector2.from_angle(0.75 + t * (TAU - 1.5))))
			lines.append(_curve(func(t: float) -> Vector2: return Vector2(0.42, 0.0) + Vector2.from_angle(1.155 + t * (TAU - 2.31)) * 0.745))
		Shape.HAT:
			lines.append(_curve(func(t: float) -> Vector2: return Vector2(cos(t * TAU) * 1.05, sin(t * TAU) * 0.20 - 0.45)))
			lines.append(PackedVector2Array([Vector2(-0.55, -0.36), Vector2(-0.36, 0.12), Vector2(-0.14, 0.62), Vector2(0.10, 0.92), Vector2(0.42, 0.98), Vector2(0.30, 0.76), Vector2(0.32, 0.40), Vector2(0.44, 0.02), Vector2(0.55, -0.36)]))
			lines.append(PackedVector2Array([Vector2(-0.48, -0.16), Vector2(0.0, -0.24), Vector2(0.49, -0.16)]))
		Shape.CAT:
			lines.append(PackedVector2Array([Vector2(-0.80, 0.10), Vector2(-0.86, 0.95), Vector2(-0.42, 0.62), Vector2(0.0, 0.66), Vector2(0.42, 0.62), Vector2(0.86, 0.95), Vector2(0.80, 0.10), Vector2(0.66, -0.36), Vector2(0.34, -0.66), Vector2(0.0, -0.74), Vector2(-0.34, -0.66), Vector2(-0.66, -0.36), Vector2(-0.80, 0.10)]))
			for side: float in [-1.0, 1.0]:
				lines.append(_curve(func(t: float) -> Vector2: return Vector2(side * 0.36 + cos(t * TAU) * 0.12, 0.12 + sin(t * TAU) * 0.17)))
				lines.append(PackedVector2Array([Vector2(0.0, -0.24), Vector2(side * 0.10, -0.38), Vector2(side * 0.26, -0.34)]))
				for whisker: float in [-0.12, 0.10]:
					lines.append(PackedVector2Array([Vector2(side * 0.52, -0.20 + whisker * 0.4), Vector2(side * 1.18, -0.16 + whisker * 1.6)]))
	return lines


static func _curve(of: Callable) -> PackedVector2Array:
	var points: PackedVector2Array = PackedVector2Array()
	for index: int in 49:
		points.append(of.call(index / 48.0) as Vector2)
	return points


## `count` places at equal distances along all lines together.
static func _along(lines: Array[PackedVector2Array], count: int) -> PackedVector2Array:
	var whole: float = 0.0
	for line: PackedVector2Array in lines:
		for index: int in line.size() - 1:
			whole += line[index].distance_to(line[index + 1])
	var places: PackedVector2Array = PackedVector2Array()
	var step: float = whole / count
	var due: float = step * 0.5
	for line: PackedVector2Array in lines:
		for index: int in line.size() - 1:
			var length: float = line[index].distance_to(line[index + 1])
			while due <= length and places.size() < count:
				places.append(line[index].lerp(line[index + 1], due / length))
				due += step
			due -= length
	while places.size() < count:
		places.append(places[0])
	return places


static func _mesh_of(shape: Shape) -> ArrayMesh:
	if _meshes.has(shape):
		return _meshes[shape]
	var ways: PackedVector3Array = throws(shape)
	var dice: RandomNumberGenerator = RandomNumberGenerator.new()
	dice.seed = 5 + shape
	var points: PackedVector3Array = PackedVector3Array()
	var uvs: PackedVector2Array = PackedVector2Array()
	var colors: PackedColorArray = PackedColorArray()
	var thrown: PackedFloat32Array = PackedFloat32Array()
	var faces: PackedInt32Array = PackedInt32Array()
	for index: int in ways.size() + 1:
		var way: Vector3 = ways[index] if index < ways.size() else Vector3.ZERO
		# Flowers have a heart of another color, everything else mixes the two.
		var other: bool = way.length() < 0.7 if shape in [Shape.PEONY, Shape.RING] else index % 4 == 0
		var chance: Color = Color(dice.randf(), dice.randf(), 1.0 if other else 0.0)
		for bend: int in BENDS + 1:
			for side: float in [-1.0, 1.0]:
				points.append(way)
				uvs.append(Vector2(side, float(bend) / BENDS))
				colors.append(chance)
				thrown.append_array([way.x, way.y, way.z, 1.0 if index == ways.size() else 0.0])
			if bend > 0:
				var at: int = points.size() - 4
				faces.append_array([at, at + 1, at + 2, at + 1, at + 3, at + 2])
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_CUSTOM0] = thrown
	arrays[Mesh.ARRAY_INDEX] = faces
	var made: ArrayMesh = ArrayMesh.new()
	made.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	_meshes[shape] = made
	return made

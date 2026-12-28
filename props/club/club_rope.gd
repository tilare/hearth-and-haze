class_name ClubRope
extends MeshInstance3D
## The rope before the door of the club. It stays tied to the post beside the bouncer, at the origin,
## and reaches along +Z to the other one. Unhooked, it hangs down from its post, with its end on the floor
## well clear of the doorway.

const LENGTH: float = 0.104
const HIGH: float = 0.0545
const SAG: float = 0.020
const RADIUS: float = 0.0036
const RINGS: int = 28
const SIDES: int = 10
## Where the hook goes: over to the middle of the landing, then down.
const DOWN: Array[Vector3] = [
	Vector3(0.0, 0.0545, 0.0), Vector3(0.0065, 0.044, 0.002), Vector3(0.0080, 0.022, 0.003), Vector3(0.0120, 0.0055, 0.004),
	Vector3(0.026, 0.0038, 0.0065), Vector3(0.040, 0.0038, 0.001), Vector3(0.036, 0.0038, -0.010),
]
const PLAIN: Color = Color(0.60, 0.07, 0.15, 0.0)
const LIGHT: Color = Color(0.92, 0.26, 0.32, 0.0)
const BRASS: Color = Color(0.95, 0.70, 0.28, 0.0)

## From 0, across the door, to 1, down.
var let_down: float = 0.0:
	set(value):
		let_down = value
		_build()

var _shape: ArrayMesh = ArrayMesh.new()
var _hang: Curve3D = Curve3D.new()


func _ready() -> void:
	for index: int in DOWN.size():
		var before: Vector3 = DOWN[maxi(index - 1, 0)]
		var after: Vector3 = DOWN[mini(index + 1, DOWN.size() - 1)]
		var way: Vector3 = (after - before) / 6.0
		_hang.add_point(DOWN[index], -way, way)
	_hang.bake_interval = 0.001
	mesh = _shape
	custom_aabb = AABB(Vector3(-0.03, -0.01, -0.03), Vector3(0.11, 0.09, 0.16))
	var look: ShaderMaterial = ShaderMaterial.new()
	look.shader = load("res://materials/smooth.gdshader")
	material_override = look
	_build()


func _place(along: float) -> Vector3:
	var across: Vector3 = Vector3(0.0, HIGH - SAG * sin(along * PI), along * LENGTH)
	var down: Vector3 = _hang.sample_baked(along * _hang.get_baked_length())
	# The end is let go first, and swings out over the landing on its way.
	var share: float = smoothstep(0.0, 1.0, let_down)
	return across.lerp(down, share) + Vector3.RIGHT * sin(share * PI) * 0.022 * along


func _build() -> void:
	if not is_node_ready() and _hang.point_count == 0:
		return
	var places: PackedVector3Array = PackedVector3Array()
	var normals: PackedVector3Array = PackedVector3Array()
	var colors: PackedColorArray = PackedColorArray()
	var uvs: PackedVector2Array = PackedVector2Array()
	var corners: PackedInt32Array = PackedInt32Array()
	var side: Vector3 = Vector3.RIGHT
	for ring: int in RINGS + 1:
		var along: float = float(ring) / RINGS
		var here: Vector3 = _place(along)
		var way: Vector3 = (_place(minf(along + 0.01, 1.0)) - _place(maxf(along - 0.01, 0.0))).normalized()
		side = (side - way * side.dot(way)).normalized()
		var other: Vector3 = way.cross(side)
		# Hooks of brass at both ends.
		var end: float = maxf(1.0 - along * 16.0, 1.0 - (1.0 - along) * 16.0)
		var thick: float = RADIUS * (1.0 + 0.35 * clampf(end * 2.0, 0.0, 1.0))
		if ring == 0 or ring == RINGS:
			thick = 0.0002
		for corner: int in SIDES:
			var turn: float = corner * TAU / SIDES
			var outward: Vector3 = side * cos(turn) + other * sin(turn)
			places.append(here + outward * thick)
			normals.append(outward)
			var strand: float = 0.5 + 0.5 * sin(turn * 2.0 + along * 95.0)
			colors.append(BRASS if end > 0.0 else PLAIN.lerp(LIGHT, strand))
			uvs.append(Vector2(turn, along))
			if ring < RINGS:
				var a: int = ring * SIDES + corner
				var b: int = ring * SIDES + (corner + 1) % SIDES
				corners.append_array([a, a + SIDES, b, b, a + SIDES, b + SIDES])
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = places
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = corners
	_shape.clear_surfaces()
	_shape.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)

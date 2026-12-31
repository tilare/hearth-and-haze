class_name WeatherNear
extends Node3D
## Weather where one can touch it: drops that burst on stone, snow that piles up on railings and roof,
## icicles, diamond dust on a cold morning, and a whirl of leaves on the terrace.

## Diamond dust needs a calm this deep, and stands while the sun is low in the morning (times of the clock).
const CALM: Vector2 = Vector2(1.4, 0.7)
const COLD_MORNING: Vector4 = Vector4(0.0, 0.05, 0.17, 0.24)
## Seconds between whirls of leaves, and how long one dances and lies there afterwards.
const WHIRL_GAP: Vector2 = Vector2(35.0, 95.0)
const WHIRL_SECONDS: float = 10.0
const WHIRL_LIES: float = 5.0
const WHIRL_LEAVES: int = 36
const WHIRL_HIGH: float = 1.35
## The terrace, and how far from its middle there is room between tub and railing.
const TERRACE: Vector3 = Vector3(-4.73, 0.02, -7.123)
const WHIRL_WAY: float = 1.72
const LEAF_COLORS: Array[Color] = [Color(0.85, 0.47, 0.17), Color(0.69, 0.26, 0.18), Color(0.88, 0.66, 0.23), Color(0.62, 0.36, 0.16)]
const LEAF_MESHES: Array[Mesh] = [preload("res://assets/weather/leaf_maple.res"), preload("res://assets/weather/leaf_oak.res"),
		preload("res://assets/weather/leaf_birch.res")]

var _whirl_in: float = 20.0
## Seconds into the present one, or -1.
var _whirl: float = -1.0
var _from: float = 0.0
var _to: float = 1.0
var _whirling: Array[MultiMeshInstance3D] = []

@onready var _splashes: GPUParticles3D = %Splashes
@onready var _rails: MeshInstance3D = %SnowRails
@onready var _roof: MeshInstance3D = %SnowRoof
@onready var _icicles: MeshInstance3D = %Icicles
@onready var _dust: GPUParticles3D = %DiamondDust


func _ready() -> void:
	_splashes.draw_pass_1 = _splash_mesh(_splashes.material_override)
	var host_only: Array[StringName] = [&"whirl"]
	Party.room.share(self, {&"whirl": [TYPE_FLOAT, TYPE_FLOAT]}, host_only)
	for mesh: Mesh in LEAF_MESHES:
		var many: MultiMesh = MultiMesh.new()
		many.transform_format = MultiMesh.TRANSFORM_3D
		many.use_colors = true
		many.mesh = mesh
		many.instance_count = WHIRL_LEAVES / LEAF_MESHES.size()
		for index: int in many.instance_count:
			many.set_instance_color(index, LEAF_COLORS[(index * 7 + _whirling.size()) % LEAF_COLORS.size()].srgb_to_linear())
		var some: MultiMeshInstance3D = MultiMeshInstance3D.new()
		some.multimesh = many
		some.material_override = preload("res://climate/whirl_leaf.tres")
		some.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		some.custom_aabb = AABB(TERRACE - Vector3(3.0, 0.5, 3.0), Vector3(6.0, 3.5, 6.0))
		some.hide()
		add_child(some)
		_whirling.append(some)


func _process(delta: float) -> void:
	var air: WeatherData = Climate.seen_air
	var look: TimePhase = Climate.seen_look
	var light: Color = WeatherEffects.light_of_air(look, air)
	_splashes.emitting = air.rain > 0.05
	_splashes.amount_ratio = clampf(air.rain * lerpf(0.7, 1.1, Climate.gust), 0.02, 1.0)
	(_splashes.material_override as ShaderMaterial).set_shader_parameter("tint", Color(light.lightened(0.25), 0.75))
	_rails.visible = Climate.snow_cover > 0.02
	var there: float = 1.0 - smoothstep(0.0, 0.3, Trips.opened())
	_roof.visible = _rails.visible and there > 0.0
	(_roof.material_override as ShaderMaterial).set_shader_parameter("there", there)
	_icicles.visible = Climate.ice > 0.02 and there > 0.5
	(_icicles.material_override as ShaderMaterial).set_shader_parameter("ice", Climate.ice * there)
	var dust: float = diamond_dust(air)
	_dust.emitting = dust > 0.03
	_dust.amount_ratio = clampf(dust, 0.03, 1.0)
	(_dust.material_override as ShaderMaterial).set_shader_parameter("tint", look.sun_color.lerp(Color.WHITE, 0.45) * smoothstep(0.0, 0.3, dust))
	_dance(delta, air)


## Ice in the air on calm mornings while snow lies.
func diamond_dust(air: WeatherData) -> float:
	var morning: float = smoothstep(COLD_MORNING.x, COLD_MORNING.y, Climate.clock) * (1.0 - smoothstep(COLD_MORNING.z, COLD_MORNING.w, Climate.clock))
	return morning * smoothstep(0.15, 0.6, Climate.snow_cover) * smoothstep(CALM.x, CALM.y, air.wind) * (1.0 - air.rain)


func perform(_action: StringName, args: Array, _mine: bool) -> void:
	_from = args[0]
	_to = args[1]
	_whirl = 0.0


## Sends a whirl along the outer side of the terrace, one way or the other.
func send_whirl() -> void:
	var outward: float = atan2(TERRACE.x, TERRACE.z)
	var side: float = [-1.0, 1.0].pick_random()
	Party.room.ask(self, &"whirl", [outward - side * randf_range(0.7, 1.2), outward + side * randf_range(0.6, 1.1)])


func _dance(delta: float, air: WeatherData) -> void:
	if not Party.is_visiting() and _whirl < 0.0:
		_whirl_in -= delta * Climate.air.leaves
		if _whirl_in <= 0.0:
			_whirl_in = randf_range(WHIRL_GAP.x, WHIRL_GAP.y)
			send_whirl()
	if _whirl < 0.0:
		return
	_whirl += delta
	# Under the dome there is no wind.
	var is_over: bool = _whirl > WHIRL_SECONDS + WHIRL_LIES or Wind.calm.w > 0.0 or air.rain > 0.3
	for some: MultiMeshInstance3D in _whirling:
		some.visible = not is_over
	if is_over:
		_whirl = -1.0
		return
	for kind: int in _whirling.size():
		var many: MultiMesh = _whirling[kind].multimesh
		for index: int in many.instance_count:
			many.set_instance_transform(index, _leaf_at(index * LEAF_MESHES.size() + kind))


## Where one leaf of the whirl is now.
func _leaf_at(index: int) -> Transform3D:
	var lot: float = fposmod(index * 0.618, 1.0)
	var other: float = fposmod(index * 0.381 + 0.2, 1.0)
	var strength: float = smoothstep(0.0, 2.2, _whirl - other * 1.2) * (1.0 - smoothstep(WHIRL_SECONDS - 3.0, WHIRL_SECONDS, _whirl + other))
	var along: float = smoothstep(0.0, WHIRL_SECONDS, minf(_whirl, WHIRL_SECONDS - 1.0))
	var angle: float = lerpf(_from, _to, along)
	var middle: Vector3 = TERRACE + Vector3(sin(angle), 0.0, cos(angle)) * (WHIRL_WAY + 0.06 * sin(_whirl * 1.7))
	var high: float = strength * WHIRL_HIGH * pow(lot, 1.3) * (0.85 + 0.15 * sin(_whirl * 2.3 + index))
	# Slim at its foot, wide on top; whatever falls out lands around it.
	var wide: float = lerpf(0.10 + 0.22 * other, 0.07 + 0.27 * lot, strength)
	var turn: float = minf(_whirl, WHIRL_SECONDS - 1.0) * lerpf(7.5, 4.6, lot) + index * 2.399
	var lean: Vector3 = Vector3(sin(_whirl * 1.3), 0.0, cos(_whirl * 1.1)) * 0.10 * high
	var place: Vector3 = middle + Vector3(cos(turn) * wide, high, sin(turn) * wide) + lean
	var basis_now: Basis = Basis(Vector3.UP, -turn + index) * Basis(Vector3.RIGHT, strength * (0.9 + sin(_whirl * 5.0 + index * 1.7))) \
			* Basis(Vector3.BACK, strength * 0.8 * sin(_whirl * 3.7 + index))
	var size: float = 1.15 * smoothstep(0.0, 0.7, _whirl - other * 1.2) * (1.0 - smoothstep(WHIRL_SECONDS + WHIRL_LIES - 2.0, WHIRL_SECONDS + WHIRL_LIES, _whirl + other))
	return Transform3D(basis_now.scaled(Vector3.ONE * maxf(size, 0.001)), place)


## A ring that lies on the stone, and four beads that jump up from it; the shader does the rest.
func _splash_mesh(material: Material) -> ArrayMesh:
	var tool: SurfaceTool = SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for part: int in 5:
		for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			tool.set_uv(corner * 0.5 + Vector2(0.5, 0.5))
			tool.set_uv2(Vector2(minf(part, 1.0), part * 0.25))
			tool.add_vertex(Vector3(corner.x, corner.y, 0.0))
	tool.set_material(material)
	return tool.commit()

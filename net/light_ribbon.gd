class_name LightRibbon
extends MeshInstance3D
## A few bands of warm light that drift between the chests of two wizards.

const LOOK: Shader = preload("res://net/light_ribbon.gdshader")
const BANDS: int = 4
const PARTS: int = 40
## From the eyes down to the chest, in the measures of a grown wizard.
const CHEST: float = 0.42
const RATE: float = 1.4

static var _bands: ArrayMesh

var _shown: float = 0.0
var _look: ShaderMaterial = ShaderMaterial.new()


func _init() -> void:
	if not _bands:
		_bands = _weave()
	mesh = _bands
	_look.shader = LOOK
	material_override = _look
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# The shader puts them where they belong.
	custom_aabb = AABB(Vector3.ONE * -1.5, Vector3.ONE * 3.0)


func follow(one: WizardState, other: WizardState, flow: float, delta: float) -> void:
	_shown = move_toward(_shown, flow, delta * RATE)
	var size: float = maxf(one.size, other.size)
	var from: Vector3 = one.eyes + Vector3.DOWN * CHEST * one.size
	var to: Vector3 = other.eyes + Vector3.DOWN * CHEST * other.size
	global_position = (from + to) * 0.5
	_look.set_shader_parameter("from", from)
	_look.set_shader_parameter("to", to)
	_look.set_shader_parameter("thick", size)
	_look.set_shader_parameter("strength", smoothstep(0.0, 1.0, _shown))


func fade(delta: float) -> void:
	_shown = move_toward(_shown, 0.0, delta * RATE)
	_look.set_shader_parameter("strength", smoothstep(0.0, 1.0, _shown))


func is_gone() -> bool:
	return _shown <= 0.0


## Flat bands: UV.x along, UV.y across, UV2.x which one.
static func _weave() -> ArrayMesh:
	var tool: SurfaceTool = SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for band: int in BANDS:
		for part: int in PARTS:
			for corner: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(0, 1)] as Array[Vector2]:
				tool.set_uv(Vector2((part + corner.x) / PARTS, corner.y))
				tool.set_uv2(Vector2(float(band) / BANDS, 0.0))
				tool.add_vertex(Vector3.ZERO)
	return tool.commit()

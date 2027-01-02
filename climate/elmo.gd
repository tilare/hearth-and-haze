class_name Elmo
extends MeshInstance3D
## One flame of Saint Elmo's fire. It burns while the air is full of a thunderstorm, and only under the open sky.

const SHADER: Shader = preload("res://climate/elmo.gdshader")
## Slower than the strength itself, or they would all go out in one frame.
const FADES: float = 2.5
## The open arch is a little further in than the wall.
const OUTDOORS_Z: float = -5.5

## Above it there is only the roof of the tower.
const ROOF: float = 12.0

## By how much more it burns than the others, like the tip of a wand that calls.
var extra: float = 0.0

var _shown: float = 0.0

## How much there is everywhere, set by climate/storm_near.gd.
static var strength: float = 0.0
static var _shared: QuadMesh


static func make(size: float) -> Elmo:
	if not _shared:
		var paint: ShaderMaterial = ShaderMaterial.new()
		paint.shader = SHADER
		_shared = QuadMesh.new()
		_shared.material = paint
	var flame: Elmo = Elmo.new()
	flame.mesh = _shared
	flame.scale = Vector3.ONE * size
	flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	flame.visible = false
	return flame


func _ready() -> void:
	set_instance_shader_parameter(&"lot", randf())


func _process(delta: float) -> void:
	var target: float = maxf(strength, extra) if global_position.z < OUTDOORS_Z or global_position.y > ROOF else 0.0
	_shown = move_toward(_shown, target, delta * FADES)
	visible = _shown > 0.02
	if visible:
		set_instance_shader_parameter(&"strength", _shown)

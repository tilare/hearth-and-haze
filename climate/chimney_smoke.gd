class_name ChimneySmoke
extends MultiMeshInstance3D
## Smoke that rises out of chimney pots, wherever `pots` says their mouths are. Every household
## has habits of its own: some always have a fire going, others only when it is cold or evening.
## Everything moves in climate/chimney_smoke.gdshader; this only tells it about the weather.

const PUFFS: int = 26
## Snow and rain press the smoke down and thin it out.
const DRIFT: float = 0.85

## Mouths of the chimney pots, in the space of this node.
@export var pots: PackedVector3Array = PackedVector3Array()
## Somebody's own fire instead of a village: `strength` alone decides then.
@export var single: bool = false
@export var mouth: float = 0.20
@export var widest: float = 2.6
@export var thickness: float = 0.8

## How strongly it smokes, from 0 to 1. Whoever owns the fire may change it.
var strength: float = 1.0

var _air: ShaderMaterial = ShaderMaterial.new()
var _seconds: float = 100.0


func _ready() -> void:
	_air.shader = preload("res://climate/chimney_smoke.gdshader")
	# Before the haze under the dome (-1), which lies in front of it.
	_air.render_priority = -2
	_air.set_shader_parameter("mouth", mouth)
	_air.set_shader_parameter("widest", widest)
	material_override = _air
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	# Made here, because a MultiMesh cannot be saved without a window.
	var puffs: MultiMesh = MultiMesh.new()
	puffs.transform_format = MultiMesh.TRANSFORM_3D
	puffs.use_colors = true
	puffs.use_custom_data = true
	puffs.mesh = QuadMesh.new()
	puffs.instance_count = pots.size() * PUFFS
	var dice: RandomNumberGenerator = RandomNumberGenerator.new()
	dice.seed = 7
	var bounds: AABB = AABB(pots[0], Vector3.ZERO)
	for index: int in pots.size():
		# Spread evenly from 0 to 1, but in no order that shows.
		var fond: float = fposmod((index + 0.5) * 0.618034, 1.0)
		var late: float = dice.randf()
		bounds = bounds.expand(pots[index])
		for puff: int in PUFFS:
			var slot: int = index * PUFFS + puff
			puffs.set_instance_transform(slot, Transform3D(Basis.IDENTITY, pots[index]))
			puffs.set_instance_color(slot, Color(dice.randf(), dice.randf(), dice.randf(), dice.randf()))
			puffs.set_instance_custom_data(slot, Color(fposmod(late + (puff + dice.randf() * 0.4) / PUFFS, 1.0), 0.0 if single else fond, 0.0, 0.0))
	multimesh = puffs
	custom_aabb = bounds.grow(40.0)


func _process(delta: float) -> void:
	_seconds += delta
	var look: TimePhase = Climate.seen_look
	var air: WeatherData = Climate.seen_air
	visible = strength > 0.01
	_air.set_shader_parameter("seconds", _seconds)
	_air.set_shader_parameter("wind", Vector3(0.42, 0.0, -0.12) * air.wind * DRIFT * 2.0)
	_air.set_shader_parameter("rise", 1.35 - 0.5 * minf(air.wind / 4.0, 1.0) - 0.3 * air.rain)
	_air.set_shader_parameter("thickness", thickness * strength * (1.0 - 0.35 * maxf(air.snow, air.rain)))
	# Breakfast, supper and cold days. By night the embers are left to themselves.
	var hearths: float = clampf(0.42 + 0.35 * look.village_lights + 0.6 * air.cold - 0.25 * look.stars, 0.25, 1.0)
	_air.set_shader_parameter("busy", 1.0 if single else hearths)
	var gray: Color = look.fog_color.lerp(look.cloud_color, 0.6)
	var sun: Color = gray.lerp(look.sun_color, 0.35 * air.sunlight * (1.0 - look.stars))
	_air.set_shader_parameter("bright", sun.lightened(0.18 * (1.0 - look.stars)))
	_air.set_shader_parameter("dark", gray.darkened(0.30))

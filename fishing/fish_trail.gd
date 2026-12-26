class_name FishTrail
extends GPUParticles3D
## What some fish leave behind in the water. Drawn without blending (fishing/mote.gdshader),
## because the glass of the aquarium only shows what is solid.

enum Kind { EMBERS, CRYSTALS, SPARKS, WISPS }

const SHADER: Shader = preload("res://fishing/mote.gdshader")
## Color, light, size in meters, seconds, how many, speed upward, and shape (0 soft, 1 a crystal).
const LOOKS: Dictionary = {
	Kind.EMBERS: [Color(1.0, 0.50, 0.16), 2.2, 0.0055, 2.2, 14, 0.022, 0.0],
	Kind.CRYSTALS: [Color(0.80, 0.94, 1.0), 0.7, 0.0075, 3.6, 12, -0.010, 1.0],
	Kind.SPARKS: [Color(0.62, 0.84, 1.0), 2.6, 0.0050, 0.9, 16, 0.004, 1.0],
	Kind.WISPS: [Color(0.80, 0.89, 0.94), 0.35, 0.0420, 4.5, 12, 0.003, 0.0],
}


## Hangs on the tail of `fish` and stays behind in the water.
static func make(kind: Kind, fish: Fish) -> FishTrail:
	var look: Array = LOOKS[kind]
	var trail: FishTrail = FishTrail.new()
	var process: ParticleProcessMaterial = ParticleProcessMaterial.new()
	process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	process.emission_box_extents = Vector3(0.012, 0.016, fish.length() * (0.42 if kind == Kind.SPARKS else 0.22))
	process.direction = Vector3.UP
	process.spread = 40.0
	process.initial_velocity_min = 0.002
	process.initial_velocity_max = 0.008
	process.gravity = Vector3.UP * look[5]
	process.scale_min = 0.5
	process.scale_max = 1.2
	process.angle_max = 180.0
	var fade: Curve = Curve.new()
	fade.add_point(Vector2(0.0, 0.0))
	fade.add_point(Vector2(0.2, 1.0))
	fade.add_point(Vector2(1.0, 0.0))
	var over_time: CurveTexture = CurveTexture.new()
	over_time.curve = fade
	process.alpha_curve = over_time
	trail.process_material = process
	var quad: QuadMesh = QuadMesh.new()
	quad.size = Vector2.ONE * float(look[2])
	var paint: ShaderMaterial = ShaderMaterial.new()
	paint.shader = SHADER
	paint.set_shader_parameter("color", look[0])
	paint.set_shader_parameter("energy", look[1])
	paint.set_shader_parameter("crystal", look[6])
	quad.material = paint
	trail.draw_pass_1 = quad
	trail.amount = look[4]
	trail.lifetime = look[3]
	trail.local_coords = false
	trail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	trail.visibility_aabb = AABB(Vector3.ONE * -0.5, Vector3.ONE)
	fish.add_child(trail)
	trail.position.z = fish.length() * (0.0 if kind == Kind.SPARKS else 0.3)
	return trail

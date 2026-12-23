class_name Valley
extends Node3D
## Slow life far below: chimney smoke, a windmill, morning mist and somebody's balloon.

const SMOKE_RISE: float = 1.9
const MILL_SPEED: float = 0.35
const BALLOON_SECONDS: float = 900.0
## Half the width of the balloon's path, and its height above the valley floor.
const BALLOON_REACH: float = 260.0
const BALLOON_HEIGHT: float = 92.0
const BALLOON_DISTANCE: float = -270.0

@export var chimneys: Array[GPUParticles3D] = []
@export var mill: Node3D
@export var balloon: Node3D
@export var balloon_glow: ShaderMaterial
@export var smoke_material: StandardMaterial3D
@export var mist: ShaderMaterial
@export var water: ShaderMaterial

var _time: float = 0.0
## Where the balloon is on its way, from 0 to 1.
var _journey: float = 0.35
var _aloft: float = 1.0


func _ready() -> void:
	_settle()
	Events.slow_changes_skipped.connect(_settle)


func _process(delta: float) -> void:
	_time += delta
	var look: TimePhase = Climate.look
	var air: WeatherData = Climate.air
	mill.rotate_object_local(Vector3.BACK, delta * MILL_SPEED * clampf(air.wind, 0.2, 4.0))
	_show_smoke(look, air)
	_fly(delta, look, air)
	mist.set_shader_parameter("amount", maxf(look.valley_mist * (1.0 - air.overcast * 0.6), air.fog_on_sky * 0.5))
	mist.set_shader_parameter("color", look.fog_color.lerp(look.horizon_color, 0.45))
	mist.set_shader_parameter("drift", _time * 0.004)
	water.set_shader_parameter("sky_color", look.horizon_color.lerp(look.top_color, 0.4) * (1.0 - 0.35 * air.overcast))
	water.set_shader_parameter("sun_color", look.sun_color if look.stars < 0.5 else Color(0.75, 0.82, 1.0))
	water.set_shader_parameter("glitter", air.sunlight * lerpf(1.0, 0.45, look.stars))
	water.set_shader_parameter("seconds", _time)


func _show_smoke(look: TimePhase, air: WeatherData) -> void:
	var drift: Vector3 = Vector3(air.wind * 0.9, SMOKE_RISE, -air.wind * 0.2)
	var process: ParticleProcessMaterial = chimneys[0].process_material as ParticleProcessMaterial
	process.direction = drift.normalized()
	process.initial_velocity_min = drift.length() * 0.8
	process.initial_velocity_max = drift.length() * 1.1
	var shade: Color = look.fog_color.lerp(look.cloud_color, 0.5)
	smoke_material.albedo_color = Color(shade, 0.42 * (1.0 - 0.7 * air.snow))


## The balloon crosses the valley in fair weather and stays home otherwise.
func _fly(delta: float, look: TimePhase, air: WeatherData) -> void:
	_aloft = move_toward(_aloft, _wanted(), delta / 40.0)
	_journey = fposmod(_journey + delta / BALLOON_SECONDS, 1.0)
	var along: float = sin(_journey * TAU)
	balloon.visible = _aloft > 0.0
	balloon.position = Vector3(
			along * BALLOON_REACH,
			lerpf(2.0, BALLOON_HEIGHT, smoothstep(0.0, 1.0, _aloft)) + sin(_time * 0.21) * 3.0,
			BALLOON_DISTANCE + cos(_journey * TAU) * 45.0)
	balloon.rotation.y = _time * 0.02
	# The burner, now and then.
	var burn: float = smoothstep(0.8, 1.0, sin(_time * 0.55)) * lerpf(0.25, 1.0, look.village_lights)
	balloon_glow.set_shader_parameter("emission_energy", burn * 1.1)


## How high the balloon would like to be, from 0 to 1.
func _wanted() -> float:
	var air: WeatherData = Climate.air
	return 1.0 if air.wind < 1.6 and air.overcast < 0.5 and Climate.look.stars < 0.6 else 0.0


func _settle() -> void:
	_aloft = _wanted()

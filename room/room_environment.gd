class_name RoomEnvironment
extends Node3D
## Sky, sun, moon and fog, following Climate. Also applies the quality preset.

## Where the sun and moon are during the day: clock, compass angle east of north,
## and height above the horizon, the last two in degrees.
const SUN_PATH: Array[Vector3] = [
	Vector3(0.0, 44.0, -5.0), Vector3(0.08, 34.0, 15.0), Vector3(0.32, 6.0, 56.0),
	Vector3(0.52, -24.0, 13.0), Vector3(0.61, -36.0, -6.0), Vector3(0.8, -90.0, -50.0), Vector3(1.0, 44.0, -5.0),
]
const MOON_PATH: Array[Vector3] = [
	Vector3(0.0, -44.0, -6.0), Vector3(0.1, -60.0, -40.0), Vector3(0.52, 60.0, -40.0),
	Vector3(0.63, 40.0, 3.0), Vector3(0.8, 13.0, 31.0), Vector3(0.94, -30.0, 12.0), Vector3(1.0, -44.0, -6.0),
]
const MOON_ENERGY: float = 0.55
const WINDOW_GLOW: float = 11.0
const CLOUD_SPEED: float = 0.006
## How much a fully overcast sky darkens its clouds and the fog.
const GLOOM: float = 0.42

@export var village_windows: ShaderMaterial

var _cloud_drift: float = 0.0
var _seconds: float = 0.0

@onready var _world: WorldEnvironment = $WorldEnvironment
@onready var _environment: Environment = _world.environment
## Also read by the star dome.
@onready var sky: ShaderMaterial = _environment.sky.sky_material
@onready var _sun: DirectionalLight3D = $Sun
@onready var _moon: DirectionalLight3D = $Moon
@onready var _haze: FogMaterial = ($RoomHaze as FogVolume).material


func _ready() -> void:
	Settings.quality_changed.connect(_apply_quality)
	Events.lightning_flashed.connect(_on_lightning)
	Events.meteor_passed.connect(_on_meteor)
	_apply_quality()


func _process(delta: float) -> void:
	_seconds += delta
	_cloud_drift += delta * CLOUD_SPEED * Climate.air.wind
	_update_lights()
	_update_sky()
	_update_air()
	village_windows.set_shader_parameter("emission_energy", WINDOW_GLOW * Climate.look.village_lights)


func _update_lights() -> void:
	var clear: float = Climate.air.sunlight
	var sun_at: Vector2 = _along(SUN_PATH)
	_sun.light_color = Climate.look.sun_color
	_sun.light_energy = Climate.look.sun_energy * clear * smoothstep(-1.0, 8.0, sun_at.y)
	_aim(_sun, sun_at)
	var moon_at: Vector2 = _along(MOON_PATH)
	_moon.light_energy = MOON_ENERGY * clear * smoothstep(0.0, 14.0, moon_at.y) * Climate.look.stars
	_aim(_moon, moon_at)


func _aim(light: DirectionalLight3D, at: Vector2) -> void:
	light.visible = light.light_energy > 0.01
	light.global_basis = Basis.looking_at(-_direction(at))


func _update_sky() -> void:
	var look: TimePhase = Climate.look
	var air: WeatherData = Climate.air
	var gray: float = air.overcast * 0.75
	var cloud: Color = _gloomy(look.cloud_color)
	_tint("top_color", look.top_color, cloud, gray)
	_tint("horizon_color", look.horizon_color, cloud, gray)
	_tint("ground_color", look.ground_color, cloud, gray * 0.4)
	_tint("ground_horizon_color", look.ground_horizon_color, cloud, gray)
	sky.set_shader_parameter("cloud_color", cloud)
	sky.set_shader_parameter("sun_color", look.sun_color)
	var sun_at: Vector2 = _along(SUN_PATH)
	sky.set_shader_parameter("sun_energy", look.sun_energy * smoothstep(-5.0, 3.0, sun_at.y))
	sky.set_shader_parameter("sun_direction", _direction(sun_at))
	sky.set_shader_parameter("moon_direction", _direction(_along(MOON_PATH)))
	sky.set_shader_parameter("moon", look.stars)
	sky.set_shader_parameter("stars", look.stars)
	sky.set_shader_parameter("overcast", air.overcast)
	sky.set_shader_parameter("clouds", air.clouds)
	sky.set_shader_parameter("aurora", air.aurora)
	sky.set_shader_parameter("meteors", air.meteors)
	sky.set_shader_parameter("cloud_drift", _cloud_drift)
	sky.set_shader_parameter("seconds", _seconds)
	sky.set_shader_parameter("star_frame", StarDome.turned().inverse())


func _update_air() -> void:
	var look: TimePhase = Climate.look
	var air: WeatherData = Climate.air
	_environment.ambient_light_color = look.ambient_color
	_environment.ambient_light_energy = look.ambient_energy * air.ambient
	_environment.fog_light_color = _gloomy(look.fog_color)
	_environment.fog_density = air.fog_density
	_environment.fog_sky_affect = air.fog_on_sky
	_haze.density = look.haze


func _tint(parameter: String, color: Color, cloud: Color, gray: float) -> void:
	sky.set_shader_parameter(parameter, color.lerp(cloud, gray))


func _gloomy(color: Color) -> Color:
	var dim: float = 1.0 - GLOOM * Climate.air.overcast
	return Color(color.r * dim, color.g * dim, color.b * dim)


## Turns a compass angle and a height into a direction.
func _direction(at: Vector2) -> Vector3:
	var compass: float = deg_to_rad(at.x)
	var height: float = deg_to_rad(at.y)
	return Vector3(sin(compass) * cos(height), sin(height), -cos(compass) * cos(height))


func _along(path: Array[Vector3]) -> Vector2:
	var next: int = 1
	while path[next].x < Climate.clock:
		next += 1
	var from: Vector3 = path[next - 1]
	var to: Vector3 = path[next]
	var weight: float = inverse_lerp(from.x, to.x, Climate.clock)
	return Vector2(lerpf(from.y, to.y, weight), lerpf(from.z, to.z, weight))


func _on_lightning(direction: Vector3, strength: float) -> void:
	sky.set_shader_parameter("flash_direction", direction)
	sky.set_shader_parameter("flash", strength)


func _on_meteor(head: Vector3, tail: Vector3, strength: float) -> void:
	sky.set_shader_parameter("fireball_head", head)
	sky.set_shader_parameter("fireball_tail", tail)
	sky.set_shader_parameter("fireball", strength)


func _apply_quality() -> void:
	var beauty: bool = Settings.quality == Settings.Quality.MAX_BEAUTY
	_environment.ssil_enabled = beauty
	_environment.ssr_enabled = beauty

	RenderingServer.gi_set_use_half_resolution(not beauty)
	RenderingServer.environment_set_sdfgi_ray_count(
			RenderingServer.ENV_SDFGI_RAY_COUNT_64 if beauty else RenderingServer.ENV_SDFGI_RAY_COUNT_16)
	RenderingServer.environment_set_volumetric_fog_volume_size(160 if beauty else 96, 128 if beauty else 64)
	RenderingServer.directional_shadow_atlas_set_size(4096, true)
	var filter: RenderingServer.ShadowQuality = (
			RenderingServer.SHADOW_QUALITY_SOFT_HIGH if beauty else RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM)
	RenderingServer.directional_soft_shadow_filter_set_quality(filter)
	RenderingServer.positional_soft_shadow_filter_set_quality(filter)

	var viewport: Viewport = get_viewport()
	viewport.positional_shadow_atlas_size = 4096
	viewport.msaa_3d = Viewport.MSAA_4X if beauty else Viewport.MSAA_2X

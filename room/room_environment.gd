class_name RoomEnvironment
extends Node3D
## Sky, sun, moon and fog, following Climate. Also applies the graphics settings.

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
const LEAST_MOONLIGHT: float = 0.6
const WINDOW_GLOW: float = 11.0
## Windows and lanterns of the valley. They go dark one by one between these times of the clock (past 1 is after midnight).
const HOMES: ShaderMaterial = preload("res://materials/village_window.tres")
const BEDTIME: Vector2 = Vector2(0.80, 1.04)
## What is left of the light in the clouds of a thunderstorm.
const STORM_CLOUD: Color = Color(0.40, 0.45, 0.52)
const CLOUD_SPEED: float = 0.006
## How much a fully overcast sky darkens its clouds and the fog.
const GLOOM: float = 0.42
## How much less lights may bloom on Bliss Bombs by broad daylight, in the room and outside.
const DAY_HOLDS_BACK: Vector2 = Vector2(0.35, 0.85)
const OUTSIDE: Vector2 = Vector2(4.6, 7.0)

## What is left of the light in the shade of the valley, by sun and by moon.
const SUN_SHADE: Color = Color(0.36, 0.41, 0.55)
const MOON_SHADE: Color = Color(0.42, 0.48, 0.64)
## How strong shadows in the valley are while the sun is low.
const LOW_SUN: float = 0.62
## Where the outdoor fog is as thick as it gets, in meters, and the curve toward that.
const CLEAR_FOG: Vector2 = Vector2(1150.0, 0.95)
const THICK_FOG: Vector2 = Vector2(230.0, 0.55)
const LULL: Vector2 = Vector2(520.0, 0.8)
const WHITEOUT: Vector2 = Vector2(95.0, 0.6)
## How far the shadows of clouds drift, in meters, for each unit the clouds in the sky do.
const CLOUD_METERS: float = 420.0
## The light on the highest summits while the sun comes up and goes down.
const PEAK_GLOW: Color = Color(1.0, 0.36, 0.30)
const EVENING_PEAK_GLOW: Color = Color(1.9, 0.34, 0.12)
## While the sun stands between these heights, in degrees, the sky burns: coming down, and after it has set.
const FIRE_BEGINS: Vector2 = Vector2(27.0, 13.0)
const FIRE_ENDS: Vector2 = Vector2(-40.0, -22.0)
const EVENING_CLOUD: Color = Color(1.0, 0.45, 0.28)
## Between these heights an evening turns from red to night.
const DUSK: Vector2 = Vector2(-4.0, -24.0)
## Mornings are gentler than evenings.
const MORNING_FIRE: float = 0.42
## How much of the sun hangs in the haze before the mountains, as a rule and while the sky burns.
const HAZE_LIGHT: Vector2 = Vector2(0.04, 0.11)

## The light water mirrors: how bright the sun's is at its strongest, and what the burning sky makes of its color.
const ON_WATER: float = 0.40
## How dark everything gets behind the dark glass of the telescope.
const GLASS_DIMS: float = 0.03
const WATER_GOLD: Color = Color(1.0, 0.44, 0.09)
## The lower the sun, in degrees, the more of that.
const WATER_TURNS_GOLD: Vector2 = Vector2(46.0, 14.0)
## What brass and glass in the room mirror of the burning sky.
const GLEAM: Color = Color(1.0, 0.40, 0.09)
## Degrees over the ridge at which water sees all of a light, and none of it.
const CLEARS_RIDGE: Vector2 = Vector2(1.5, -2.0)

@export var village_windows: ShaderMaterial

var _cloud_drift: float = 0.0
var _seconds: float = 0.0
var _halo: TripHalo
## What the moon is like tonight. Also read by the telescope.
var moon: Moon = Moon.new()
## And the sun today.
var sun: Sun = Sun.new()
## And the northern lights.
var aurora: Aurora = Aurora.new()
## The dark glass of the telescope, from 0 to 1. Set by the telescope.
var dark_glass: float = 0.0
var _glass_was: float = 0.0
## In the club of the mice there is neither sun nor moon.
var _below: bool = false
var _skyline: Skyline
## What was last told to everything that mirrors, since shader globals cannot be read back.
var mirrored: Dictionary[StringName, Vector4] = {}

@onready var _world: WorldEnvironment = $WorldEnvironment
@onready var _environment: Environment = _world.environment
## Also read by the star dome.
@onready var sky: ShaderMaterial = _environment.sky.sky_material
@onready var _sun: DirectionalLight3D = $Sun
@onready var _exposure: float = _environment.tonemap_exposure
@onready var _glow: float = _environment.glow_intensity
@onready var _moon: DirectionalLight3D = $Moon
@onready var _moon_color: Color = _moon.light_color
@onready var _land_shadow: LandShadow = $LandShadow
@onready var _haze: FogMaterial = ($RoomHaze as FogVolume).material


func _ready() -> void:
	add_to_group(&"room_environment")
	_halo = TripHalo.new(_environment)
	Settings.quality_changed.connect(_apply_quality)
	Events.lightning_flashed.connect(_on_lightning)
	Events.meteor_passed.connect(_on_meteor)
	Events.club_changed.connect(func(inside: bool) -> void: _below = inside)
	_skyline = Skyline.new(_land_shadow.range_tops)
	sky.set_shader_parameter("skyline", _skyline.texture)
	_apply_quality()
	Settings.changed.connect(func(key: StringName) -> void:
		if key == &"brightness":
			_apply_brightness())
	_apply_brightness()


func _process(delta: float) -> void:
	_seconds += delta
	_cloud_drift += delta * CLOUD_SPEED * Climate.seen_air.wind
	aurora.update(delta, Climate.seen_air.aurora * Climate.seen_look.stars, _below)
	aurora.announce(Climate.phase.id == Climate.NIGHT and Climate.air.aurora > 0.5)
	_update_lights()
	_update_sky()
	_update_air()
	_look_through_glass()
	village_windows.set_shader_parameter("emission_energy", WINDOW_GLOW * Climate.seen_look.village_lights)
	HOMES.set_shader_parameter("village_dusk", Climate.seen_look.village_lights)
	HOMES.set_shader_parameter("village_late", clampf(inverse_lerp(BEDTIME.x, BEDTIME.y, Climate.clock + (1.0 if Climate.clock < 0.3 else 0.0)), 0.0, 1.0))


func _update_lights() -> void:
	var clear: float = Climate.seen_air.sunlight
	var sun_at: Vector2 = _along(SUN_PATH)
	sun.update(sun_at.x, sun_at.y, _skyline)
	sun.announce(sun_at.y > -3.0 and Climate.seen_air.overcast < 0.4 and Climate.seen_look.stars < 0.7)
	_sun.light_color = Climate.seen_look.sun_color
	_sun.light_energy = Climate.seen_look.sun_energy * clear * smoothstep(-1.0, 8.0, sun_at.y) * (1.0 - sun.covered)
	_aim(_sun, sun_at)
	var moon_at: Vector2 = _along(MOON_PATH)
	moon.update(moon_at.y)
	moon.announce(moon_at.y > 2.0 and Climate.phase.id == Climate.NIGHT and Climate.air.overcast < 0.4)
	_moon.light_color = _moon_color * moon.light
	_moon.light_energy = MOON_ENERGY * _moonlight() * clear * smoothstep(0.0, 14.0, moon_at.y) * Climate.seen_look.stars
	_aim(_moon, moon_at)
	_shade_land(sun_at, moon_at)
	_light_peaks(sun_at)
	_light_water(sun_at, moon_at)


## Whichever of the two shines brighter throws the shadows in the valley.
func _shade_land(sun_at: Vector2, moon_at: Vector2) -> void:
	var by_sun: float = clampf(_sun.light_energy / 1.6, 0.0, 1.0)
	var by_moon: float = clampf(_moon.light_energy / MOON_ENERGY, 0.0, 1.0) * lerpf(1.0, Moon.DIMMEST, moon.covered)
	var is_day: bool = by_sun >= by_moon * 0.5
	var clouds: float = clampf(Climate.seen_air.clouds * 1.4, 0.0, 0.55) * by_sun
	# A low sun leaves the sky as the brighter light, so its long shadows are soft.
	by_sun *= lerpf(LOW_SUN, 1.0, smoothstep(8.0, 35.0, sun_at.y))
	_land_shadow.cast(
			_direction(sun_at if is_day else moon_at),
			by_sun if is_day else by_moon * 0.8,
			SUN_SHADE if is_day else MOON_SHADE,
			Vector3(_cloud_drift * CLOUD_METERS, _cloud_drift * CLOUD_METERS * 0.4, clouds))


## Long after the valley lies in shade, and before it wakes, the summits glow.
func _light_peaks(sun_at: Vector2) -> void:
	var glow: Color = (EVENING_PEAK_GLOW if _is_evening() else PEAK_GLOW) * smoothstep(-8.0, -1.0, sun_at.y) * smoothstep(17.0, 5.0, sun_at.y) * Climate.seen_air.sunlight
	RenderingServer.global_shader_parameter_set(&"peak_glow", Vector4(glow.r, glow.g, glow.b, deg_to_rad(sun_at.x)))


static func _is_evening() -> bool:
	return Climate.clock > 0.3 and Climate.clock < 0.9


## How much the sky burns with the sun at this height. Nothing of it under the stars of Star Tincture.
static func fire(height: float) -> float:
	var much: float = smoothstep(FIRE_BEGINS.x, FIRE_BEGINS.y, height) * smoothstep(FIRE_ENDS.x, FIRE_ENDS.y, height)
	return much * (1.0 if _is_evening() else MORNING_FIRE) * smoothstep(0.98, 0.72, Climate.seen_look.stars)


## 0 while the sun stands over the land, 1 once it is well below.
static func afterglow(height: float) -> float:
	return smoothstep(5.0, -7.0, height)


static func dusk(height: float) -> float:
	return smoothstep(DUSK.x, DUSK.y, height)


## What the burning sky makes of the color of a cloud, for clouds that are not part of the sky.
static func evening(color: Color) -> Color:
	var at: float = _along(SUN_PATH).y
	var much: float = fire(at) * Climate.seen_air.sunlight
	return color.lerp(EVENING_CLOUD, 0.65 * much * (1.0 - 0.8 * dusk(at))) * lerpf(1.0, lerpf(0.55, 0.60, dusk(at)), afterglow(at) * much)


## Sun and moon for everything that mirrors them (climate/heaven.gdshaderinc, climate/evening.gdshaderinc).
func _light_water(sun_at: Vector2, moon_at: Vector2) -> void:
	var look: TimePhase = Climate.seen_look
	var clear: float = 0.0 if _below else Climate.seen_air.sunlight * (1.0 - Climate.seen_air.overcast)
	var burning: float = fire(sun_at.y)
	var gold: Color = look.sun_color.lerp(WATER_GOLD, smoothstep(WATER_TURNS_GOLD.x, WATER_TURNS_GOLD.y, sun_at.y)) * look.sun_energy * ON_WATER
	_share_light(&"sun_way", &"sun_shine", sun_at, Sun.SIZE, gold * (1.0 - sun.covered) * clear * _over_ridge(sun_at), 1.0)
	_share_light(&"moon_way", &"moon_shine", moon_at, moon.size, moon.light * moon.light * moon.light * (1.0 + 1.6 * moon.covered) * clear * look.stars * _over_ridge(moon_at), Climate.moon_age())
	var gleam: Color = GLEAM * burning * clear * (1.0 - dusk(sun_at.y))
	gleam += Aurora.light * Aurora.GLEAM
	_mirror(&"evening_light", Vector4(gleam.r, gleam.g, gleam.b, 0.0))
	_mirror(&"aurora_glow", Vector4(Aurora.light.r, Aurora.light.g, Aurora.light.b, 0.0))


func _share_light(way: StringName, shine: StringName, at: Vector2, half: float, color: Color, extra: float) -> void:
	var toward: Vector3 = _direction(at)
	_mirror(way, Vector4(toward.x, toward.y, toward.z, half))
	_mirror(shine, Vector4(color.r, color.g, color.b, extra))


func _mirror(what: StringName, value: Vector4) -> void:
	mirrored[what] = value
	RenderingServer.global_shader_parameter_set(what, value)


## Water lies in the shade of the mountains until a light has come over them.
func _over_ridge(at: Vector2) -> float:
	var ridge: float = rad_to_deg(_skyline.at(deg_to_rad(at.x)))
	return smoothstep(ridge + CLEARS_RIDGE.y, ridge + CLEARS_RIDGE.x, at.y)


## A thin moon gives less light, but nobody has to stumble about.
func _moonlight() -> float:
	return lerpf(LEAST_MOONLIGHT, 1.0, smoothstep(0.0, 0.8, Moon.fullness()))


func _aim(light: DirectionalLight3D, at: Vector2) -> void:
	light.visible = light.light_energy > 0.01 and not _below
	light.global_basis = Basis.looking_at(-_direction(at))


func _update_sky() -> void:
	var look: TimePhase = Climate.seen_look
	var air: WeatherData = Climate.seen_air
	var gray: float = air.overcast * 0.75
	var cloud: Color = _gloomy(look.cloud_color)
	_tint("top_color", look.top_color, cloud, gray)
	_tint("horizon_color", look.horizon_color, cloud, gray)
	_tint("ground_color", look.ground_color, cloud, gray * 0.4)
	_tint("ground_horizon_color", look.ground_horizon_color, cloud, gray)
	sky.set_shader_parameter("cloud_color", cloud)
	# The same whether much or little of the sky is under it, which is what dims `cloud`.
	var heavy: Color = look.cloud_color * STORM_CLOUD
	sky.set_shader_parameter("storm_color", Color(heavy.r, heavy.g, heavy.b))
	sky.set_shader_parameter("sun_color", look.sun_color)
	var sun_at: Vector2 = _along(SUN_PATH)
	sky.set_shader_parameter("sun_energy", look.sun_energy * smoothstep(-5.0, 3.0, sun_at.y))
	sky.set_shader_parameter("sun_direction", _direction(sun_at))
	sky.set_shader_parameter("sun_moon", Vector3(sun.moon_at.x, sun.moon_at.y, sun.total))
	sky.set_shader_parameter("sun_hidden", sun.covered)
	sky.set_shader_parameter("sun_green", sun.green)
	sky.set_shader_parameter("sun_dogs", sun.dogs)
	sky.set_shader_parameter("sun_turned", Sun.turned())
	sky.set_shader_parameter("fire", fire(sun_at.y))
	sky.set_shader_parameter("dusk", dusk(sun_at.y))
	sky.set_shader_parameter("afterglow", afterglow(sun_at.y))
	sky.set_shader_parameter("moon_direction", _direction(_along(MOON_PATH)))
	sky.set_shader_parameter("moon", look.stars)
	sky.set_shader_parameter("moon_age", Climate.moon_age())
	sky.set_shader_parameter("moon_size", moon.size)
	sky.set_shader_parameter("moon_tint", moon.tint)
	sky.set_shader_parameter("moon_light", moon.light)
	sky.set_shader_parameter("moon_shadow", moon.shadow)
	sky.set_shader_parameter("moon_shadow_size", Moon.SHADOW_SIZE)
	sky.set_shader_parameter("moon_ring", moon.ring)
	sky.set_shader_parameter("stars", look.stars)
	sky.set_shader_parameter("overcast", air.overcast)
	sky.set_shader_parameter("clouds", air.clouds)
	sky.set_shader_parameter("meteors", air.meteors)
	sky.set_shader_parameter("cloud_drift", _cloud_drift)
	sky.set_shader_parameter("seconds", _seconds)
	sky.set_shader_parameter("star_frame", StarDome.turned().inverse())


func _update_air() -> void:
	var look: TimePhase = Climate.seen_look
	var air: WeatherData = Climate.seen_air
	_environment.ambient_light_color = look.ambient_color
	_environment.ambient_light_energy = look.ambient_energy * air.ambient
	_environment.fog_light_color = _gloomy(look.fog_color)
	_environment.fog_density = air.fog_density
	_environment.fog_sun_scatter = lerpf(HAZE_LIGHT.x, HAZE_LIGHT.y, fire(_along(SUN_PATH).y) * air.sunlight)
	# In fair weather the haze only sets the mountains back; in fog it begins before the balcony.
	var thick: float = smoothstep(0.2, 0.6, air.fog_density)
	_environment.fog_depth_end = lerpf(CLEAR_FOG.x, THICK_FOG.x, thick)
	_environment.fog_depth_curve = lerpf(CLEAR_FOG.y, THICK_FOG.y, thick)
	_environment.fog_sky_affect = air.fog_on_sky
	# A blizzard closes the view with every gust, up to the edge of the balcony, and opens it in between.
	var white: float = air.whiteout * smoothstep(0.30, 0.95, Climate.gust)
	_environment.fog_depth_end = lerpf(lerpf(_environment.fog_depth_end, LULL.x, air.whiteout), WHITEOUT.x, white)
	_environment.fog_depth_curve = lerpf(lerpf(_environment.fog_depth_curve, LULL.y, air.whiteout), WHITEOUT.y, white)
	_environment.fog_light_color = _environment.fog_light_color.lerp(look.cloud_color, 0.40 * air.whiteout)
	_environment.fog_sky_affect = lerpf(_environment.fog_sky_affect, 1.0, white)
	_haze.density = look.haze
	# Snow by day is one large lamp already.
	var eyes: Camera3D = get_viewport().get_camera_3d()
	var out: float = smoothstep(OUTSIDE.x, OUTSIDE.y, Vector2(eyes.global_position.x, eyes.global_position.z).length()) if eyes else 0.0
	_halo.update(1.0 - lerpf(DAY_HOLDS_BACK.x, DAY_HOLDS_BACK.y, out) * smoothstep(0.7, 2.0, look.daylight))


## Everything is dimmed behind the dark glass but the sun, which the sky draws so much brighter.
func _look_through_glass() -> void:
	if dark_glass <= 0.0 and _glass_was <= 0.0:
		return
	_glass_was = dark_glass
	var dims: float = lerpf(1.0, GLASS_DIMS, dark_glass)
	_environment.tonemap_exposure = _exposure * dims
	_environment.glow_intensity = _glow * (1.0 - dark_glass)
	sky.set_shader_parameter("dark_glass", dark_glass)
	sky.set_shader_parameter("glass_dims", dims)


func _tint(parameter: String, color: Color, cloud: Color, gray: float) -> void:
	sky.set_shader_parameter(parameter, color.lerp(cloud, gray))


func _gloomy(color: Color) -> Color:
	var dim: float = 1.0 - GLOOM * Climate.seen_air.overcast
	return Color(color.r * dim, color.g * dim, color.b * dim)


## Toward whichever of the two gives the light: the sun, or by night the moon.
static func light_direction() -> Vector3:
	return _direction(_along(MOON_PATH) if Climate.seen_look.stars > 0.5 else _along(SUN_PATH))


static func toward_sun() -> Vector3:
	return _direction(_along(SUN_PATH))


static func sun_compass() -> float:
	return _along(SUN_PATH).x


## Turns a compass angle and a height into a direction.
static func _direction(at: Vector2) -> Vector3:
	var compass: float = deg_to_rad(at.x)
	var height: float = deg_to_rad(at.y)
	return Vector3(sin(compass) * cos(height), sin(height), -cos(compass) * cos(height))


static func _along(path: Array[Vector3]) -> Vector2:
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
	Graphics.apply(_environment, get_viewport())


func _apply_brightness() -> void:
	_environment.adjustment_enabled = not is_equal_approx(Settings.brightness, 1.0)
	_environment.adjustment_brightness = Settings.brightness

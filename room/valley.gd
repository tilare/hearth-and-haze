class_name Valley
extends Node3D
## Slow life far below: a windmill, wind in the woods, morning mist, a boat on the lake and somebody's balloon.

const MILL_SPEED: float = 0.35
const BALLOON_SECONDS: float = 900.0
## Half the width of the balloon's path, and its height above the valley floor.
const BALLOON_REACH: float = 260.0
const BALLOON_HEIGHT: float = 92.0
const BALLOON_DISTANCE: float = -270.0
## The boat goes around the lake: its middle, how far to each side, and how long that takes at a fair wind.
const LAKE: Vector3 = Vector3(156.0, 0.22, -262.0)
const SAIL_REACH: Vector2 = Vector2(50.0, 21.0)
const SAIL_SECONDS: float = 520.0
## Which way the wind blows over the woods, how fast its gusts travel at a fair wind, in m/s, and the
## strongest that trees bend to: in a blizzard they would otherwise lie flat.
const WIND_WAY: Vector2 = Vector2(0.96, -0.27)
const GUST_SPEED: float = 9.0
const MOST_WIND: float = 3.0
## A rainbow stands in the spray of the falls between these times of the clock, in the morning and in the afternoon.
const RAINBOWS: Array[Vector2] = [Vector2(0.11, 0.27), Vector2(0.38, 0.50)]

@export var mill: Node3D
@export var balloon: Node3D
@export var boat: Node3D
@export var balloon_glow: ShaderMaterial
@export var mist: ShaderMaterial
@export var water: ShaderMaterial
@export var falls: ShaderMaterial
@export var peak_clouds: ShaderMaterial

var _time: float = 0.0
## Where the balloon is on its way, from 0 to 1.
var _journey: float = 0.35
var _aloft: float = 1.0
## Where the boat is on its round, from 0 to 1.
var _round: float = 0.12
## How far the wind has traveled.
var _blown: Vector2 = Vector2.ZERO


func _ready() -> void:
	_settle()
	Events.slow_changes_skipped.connect(_settle)


func _process(delta: float) -> void:
	_time += delta
	var look: TimePhase = Climate.seen_look
	var air: WeatherData = Climate.seen_air
	mill.rotate_object_local(Vector3.BACK, delta * MILL_SPEED * clampf(air.wind, 0.2, 4.0))
	_fly(delta, look, air)
	_sail(delta, look, air)
	_blow(delta, air)
	mist.set_shader_parameter("amount", maxf(look.valley_mist * (1.0 - air.overcast * 0.6), air.fog_on_sky * 0.5))
	mist.set_shader_parameter("color", look.fog_color.lerp(look.horizon_color, 0.45))
	mist.set_shader_parameter("drift", _time * 0.004)
	water.set_shader_parameter("sky_color", look.horizon_color.lerp(look.top_color, 0.4) * (1.0 - 0.35 * air.overcast))
	water.set_shader_parameter("sun_color", look.sun_color if look.stars < 0.5 else Color(0.75, 0.82, 1.0))
	water.set_shader_parameter("glitter", air.sunlight * lerpf(1.0, 0.45, look.stars))
	water.set_shader_parameter("seconds", _time)
	falls.set_shader_parameter("sky_color", water.get_shader_parameter("sky_color"))
	falls.set_shader_parameter("seconds", _time)
	falls.set_shader_parameter("rainbow", _rainbow() * air.sunlight)
	peak_clouds.set_shader_parameter("amount", clampf(0.55 + 0.40 * look.valley_mist + 0.45 * air.overcast + 0.25 * air.clouds, 0.0, 1.0) * (1.0 - air.whiteout))
	peak_clouds.set_shader_parameter("lit_color", RoomEnvironment.evening(look.cloud_color.lerp(look.sun_color, 0.25 * air.sunlight * (1.0 - look.stars))) * (1.0 - 0.35 * air.overcast))
	peak_clouds.set_shader_parameter("shade_color", RoomEnvironment.evening(look.cloud_color.lerp(look.horizon_color, 0.55)) * (0.78 - 0.25 * air.overcast))
	peak_clouds.set_shader_parameter("seconds", _time * clampf(air.wind, 0.5, 3.0))


## The sun would have to stand behind whoever looks for a real one; in this valley the right hour is enough.
func _rainbow() -> float:
	var clear: float = 0.0
	for hours: Vector2 in RAINBOWS:
		clear = maxf(clear, smoothstep(hours.x, hours.x + 0.04, Climate.clock) * smoothstep(hours.y, hours.y - 0.04, Climate.clock))
	return clear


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


## The boat sails with the wind, and only drifts at night.
func _sail(delta: float, look: TimePhase, air: WeatherData) -> void:
	var speed: float = clampf(air.wind, 0.4, 2.0) * lerpf(1.0, 0.15, look.stars)
	_round = fposmod(_round + delta * speed / SAIL_SECONDS, 1.0)
	var angle: float = _round * TAU
	boat.position = LAKE + Vector3(cos(angle) * SAIL_REACH.x, sin(_time * 0.7) * 0.05, sin(angle) * SAIL_REACH.y)
	var heading: Vector2 = Vector2(-sin(angle) * SAIL_REACH.x, cos(angle) * SAIL_REACH.y)
	boat.rotation = Vector3(sin(_time * 0.6) * 0.02, atan2(heading.x, heading.y), 0.05 * air.wind + sin(_time * 0.45) * 0.03)


## Gusts run over the woods, and trees and shrubs bend to them.
func _blow(delta: float, air: WeatherData) -> void:
	_blown += WIND_WAY * GUST_SPEED * lerpf(0.6, 1.0, minf(air.wind, 2.0) * 0.5) * delta
	RenderingServer.global_shader_parameter_set(&"land_wind", Vector4(_blown.x, _blown.y, minf(air.wind, MOST_WIND), air.leaves))


## How high the balloon would like to be, from 0 to 1.
func _wanted() -> float:
	var air: WeatherData = Climate.seen_air
	return 1.0 if air.wind < 1.6 and air.overcast < 0.5 and Climate.seen_look.stars < 0.6 else 0.0


func _settle() -> void:
	_aloft = _wanted()

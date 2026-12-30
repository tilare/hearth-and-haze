class_name LittleLand
extends Node3D
## A little land under glass, with a day of four minutes, weather of its own and seven inhabitants.
## They have noticed that somebody very large looks in from time to time, and are building something.

enum Weather { CLEAR, CLOUDY, RAIN, SNOW }

const DAY_SECONDS: float = 240.0
const WHEEL_STEP: float = 0.035
const SKY_GAP: Vector2 = Vector2(45.0, 110.0)
const VISITS_KEY: String = "land_visits"
const FOUND: StringName = &"found:codex/little_land"
## How many visits it takes for each part of the statue.
const PARTS_AT: Array[int] = [0, 2, 4, 7]
## Looking away for a moment does not count as another visit.
const SECONDS_BETWEEN_VISITS: float = 20.0
const WAVE_AFTER: float = 1.3
const WAVE_SECONDS: float = 4.5
const WALK_SPEED: float = 0.016
## Which part of the path is the bridge over the pond.
const BRIDGE: Vector2 = Vector2(0.158, 0.362)
const SQUARE: Vector3 = Vector3(0.0, 0.0, 0.030)
const PASTURE: Vector3 = Vector3(-0.040, 0.0, 0.008)
const COATS: Array[Color] = [
	Color("8d4f9a"), Color("b85a38"), Color("3f7f86"), Color("c89a3c"), Color("5f7f3f"), Color("a84a5a"), Color("4a5a9a"),
]
## Where along the path each of them turns off for home, and the house there.
const HOMES: Array[float] = [0.83, 0.955, 0.07, 0.30, 0.45, 0.955, 0.07]
const HOUSES: Array[Vector2] = [
	Vector2(-0.089, 0.066), Vector2(-0.040, 0.113), Vector2(0.036, 0.119), Vector2(0.104, -0.004),
	Vector2(0.026, -0.064), Vector2(-0.040, 0.113), Vector2(0.036, 0.119),
]
## The fastest any of them ever walks, in meters a second.
const HURRY: float = 0.020
const SKY_LINES: Dictionary[Weather, String] = {
	Weather.CLEAR: "The clouds are told to go. They go.",
	Weather.CLOUDY: "A cloud. Somebody down there takes in the washing.",
	Weather.RAIN: "Rain. Everybody walks a little faster, for all the good it does.",
	Weather.SNOW: "Snow. Seven very small people look up at you, and not all of them are grateful.",
}
const STATUE_LINES: Array[String] = [
	"A small country under glass. They have put up a pedestal in the square, and seem to have somebody in mind.",
	"There are shoulders on the pedestal now. Broad ones.",
	"The statue has a face. The nose is very well observed.",
	"The statue is finished. It wears a pointed hat, looks down at everybody, and has crumbs in its beard.",
]
const NIGHT_LINE: String = "Everybody is asleep. One window is still lit, in the tower. It would be."

## 0 is midnight, 0.5 noon.
var hour: float = 0.36
var sky: Weather = Weather.CLEAR
var visits: int = 0

var _next_sky_in: float = 60.0
var _gray: float = 0.0
var _rain: float = 0.0
var _snowing: float = 0.0
var _snow: float = 0.0
var _wet: float = 0.0
var _watched_for: float = -1.0
var _since_visit: float = 1000.0
## How far along the path each of them has come, and where they really stand.
var _places: PackedFloat32Array = []
var _spots: PackedVector3Array = []
var _seconds: float = 0.0
var _sailed: float = 0.0
var _has_waved: bool = false
var _materials: Array[ShaderMaterial] = [
	preload("res://props/curiosities/little_land.tres"), preload("res://props/curiosities/little_sky.tres"),
	preload("res://props/curiosities/little_pond.tres"), preload("res://props/curiosities/little_window.tres"),
	preload("res://props/curiosities/little_cloud.tres"),
]

@onready var _lean: LeanIn = $LeanIn
@onready var _sun: Node3D = %Sun
@onready var _moon: Node3D = %Moon
@onready var _light: OmniLight3D = %LandLight
@onready var _clouds: Array[Node] = %Clouds.get_children()
@onready var _statue: Array[Node] = %Statue.get_children()
@onready var _folk: Array[Node] = %Folk.get_children()
@onready var _sheep: Array[Node] = %Sheep.get_children()
@onready var _sails: Node3D = %Sails
@onready var _sails_at: Basis = _sails.basis
@onready var _drops: GPUParticles3D = %Drops
@onready var _flakes: GPUParticles3D = %Flakes
@onready var _hello: AudioStreamPlayer3D = %Hello
@onready var _tap: AudioStreamPlayer3D = %Tap


func _ready() -> void:
	visits = maxi(int(Progress.recall(VISITS_KEY, 0)), 0)
	Progress.saving.connect(func() -> void: Progress.remember(VISITS_KEY, visits))
	for index: int in _folk.size():
		_places.append(fposmod(HOMES[index] + 0.13 * index, 1.0))
		_spots.append(path(_places[index]))
		(_folk[index] as MeshInstance3D).set_instance_shader_parameter(&"coat", COATS[index])
	_lean.entered.connect(_on_entered)
	_lean.left.connect(func() -> void: _watched_for = -1.0)
	_lean.wheel_turned.connect(func(step: int) -> void: Party.room.ask(self, &"hurry", [step]))
	_lean.side_pressed.connect(func(step: int) -> void: Party.room.ask(self, &"hurry", [step]))
	_lean.confirmed.connect(func() -> void: Party.room.ask(self, &"weather", [(sky + 1) % Weather.size()]))
	Party.room.share(self, {&"hurry": [TYPE_INT], &"weather": [TYPE_INT], &"look": [], &"pass": [TYPE_INT]}, [&"pass"])
	Events.slow_changes_skipped.connect(_settle)
	_show_statue()
	_settle()


func _process(delta: float) -> void:
	_seconds += delta
	_since_visit += delta
	hour = fposmod(hour + delta / DAY_SECONDS, 1.0)
	if not Party.is_visiting():
		_next_sky_in -= delta
		if _next_sky_in <= 0.0:
			_next_sky_in = randf_range(SKY_GAP.x, SKY_GAP.y)
			# Rather clear than anything else, and never what it was.
			Party.room.ask(self, &"pass", [Weather.CLEAR if sky != Weather.CLEAR and randf() < 0.6 else (sky + randi_range(1, 3)) % Weather.size()])
	_change_weather(delta)
	_show_light()
	if _watched_for >= 0.0:
		_watched_for += delta
	_move_folk(delta)
	_move_sheep()


func perform(action: StringName, args: Array, mine: bool) -> void:
	match action:
		&"hurry":
			hour = fposmod(hour + WHEEL_STEP * signi(args[0] as int), 1.0)
		&"look":
			visits += 1
			_show_statue()
			# In company somebody else may have finished it, so it counts for everybody who sees it.
			if mine and visits >= PARTS_AT[-1] and not Codex.holds(FOUND):
				Events.happened.emit(&"land_statue")
		_:
			sky = clampi(args[0] as int, 0, Weather.size() - 1) as Weather
			_next_sky_in = randf_range(SKY_GAP.x, SKY_GAP.y)
			if action == &"weather":
				_tap.play()
				if mine:
					Events.lean_described.emit(SKY_LINES[sky])
					Events.happened.emit(&"land_weather")


func shared_state() -> Dictionary:
	return {"sky": sky}


func take_state(state: Dictionary) -> void:
	sky = clampi(int(state.get("sky", sky)), 0, Weather.size() - 1) as Weather
	_settle()


func drift() -> Dictionary:
	return {"hour": hour}


func follow(state: Dictionary) -> void:
	var other: float = float(state.get("hour", hour))
	if absf(wrapf(other - hour, -0.5, 0.5)) > 0.01:
		hour = fposmod(other, 1.0)


## How much of the day it is, from 0 at night to 1.
func daylight() -> float:
	return smoothstep(-0.10, 0.22, -cos(hour * TAU))


## How much of the statue stands, from 1 to 4.
func statue_parts() -> int:
	var parts: int = 0
	for needed: int in PARTS_AT:
		if visits >= needed:
			parts += 1
	return parts


func _on_entered() -> void:
	_watched_for = 0.0
	if _since_visit > SECONDS_BETWEEN_VISITS:
		Party.room.ask(self, &"look")
	_since_visit = 0.0
	Events.lean_described.emit(STATUE_LINES[statue_parts() - 1] if daylight() > 0.3 else NIGHT_LINE)


func _show_statue() -> void:
	for index: int in _statue.size():
		(_statue[index] as Node3D).visible = index < statue_parts()


func _change_weather(delta: float) -> void:
	_gray = move_toward(_gray, 0.0 if sky == Weather.CLEAR else 1.0, delta / 4.0)
	_rain = move_toward(_rain, 1.0 if sky == Weather.RAIN and _gray > 0.6 else 0.0, delta / 2.0)
	_snowing = move_toward(_snowing, 1.0 if sky == Weather.SNOW and _gray > 0.6 else 0.0, delta / 2.0)
	_snow = move_toward(_snow, 1.0 if _snowing > 0.5 else 0.0, delta / (14.0 if _snowing > 0.5 else 22.0))
	_wet = move_toward(_wet, 1.0 if _rain > 0.5 else 0.0, delta / (4.0 if _rain > 0.5 else 18.0))


func _settle() -> void:
	_gray = 0.0 if sky == Weather.CLEAR else 1.0
	_rain = 1.0 if sky == Weather.RAIN else 0.0
	_snowing = 1.0 if sky == Weather.SNOW else 0.0
	_snow = _snowing
	_wet = _rain


func _show_light() -> void:
	var angle: float = (hour - 0.25) * TAU
	var arc: Vector3 = Vector3(cos(angle) * 0.112, 0.055 + sin(angle) * 0.265, -0.050)
	var other: Vector3 = Vector3(-arc.x, 0.110 - arc.y, arc.z)
	var day: float = daylight()
	var dusk: float = smoothstep(0.42, 0.02, absf(sin(angle) - 0.06)) * smoothstep(-0.30, 0.0, sin(angle))
	_sun.position = arc
	_sun.visible = arc.y > 0.062 and _gray < 0.95
	_moon.position = other
	_moon.visible = other.y > 0.062 and _gray < 0.95
	var toward: Vector3 = arc if sin(angle) > -0.02 else other
	for material: ShaderMaterial in _materials:
		material.set_shader_parameter("day", day)
		material.set_shader_parameter("dusk", dusk)
		material.set_shader_parameter("sun", (toward + Vector3(0.0, 0.03, 0.12)).normalized())
		material.set_shader_parameter("snow", _snow)
		material.set_shader_parameter("wet", _wet)
		material.set_shader_parameter("gray", _gray)
	_light.light_energy = 0.05 + 0.16 * day * (1.0 - 0.5 * _gray)
	_light.light_color = Color(0.45, 0.55, 1.0).lerp(Color(1.0, 0.92, 0.78), day).lerp(Color(1.0, 0.55, 0.3), dusk * 0.7)
	for index: int in _clouds.size():
		var cloud: MeshInstance3D = _clouds[index] as MeshInstance3D
		# One small cloud is always about; the others only come for the weather.
		cloud.set_instance_shader_parameter(&"there", 0.75 if index == 0 else _gray)
		cloud.visible = index == 0 or _gray > 0.01
		cloud.position.x = 0.050 * sin(_seconds * 0.05 + index * 1.7)
		cloud.position.z = -0.012 + 0.040 * cos(_seconds * 0.037 + index * 2.3)
	# The mill turns faster in bad weather, and never quite stops.
	_sailed = fposmod(_sailed + get_process_delta_time() * (0.35 + 0.5 * _gray + 0.5 * _rain), TAU)
	_sails.basis = _sails_at * Basis(Vector3.BACK, _sailed)
	_drops.emitting = _rain > 0.3
	_flakes.emitting = _snowing > 0.3


## The path of the inhabitants, once around for `place` from 0 to 1. The same as walk() in dev/props36/make_land.py.
static func path(place: float) -> Vector3:
	var angle: float = place * TAU
	var reach: float = 0.078 + 0.012 * sin(angle * 2.0 + 0.6)
	var x: float = sin(angle) * reach - 0.006
	var z: float = cos(angle) * reach * 0.80 + 0.030
	var over: float = inverse_lerp(BRIDGE.x, BRIDGE.y, fposmod(place, 1.0))
	if over > 0.0 and over < 1.0:
		return Vector3(x, 0.0608 + 0.0075 * sin(over * PI), z)
	return Vector3(x, ground(x, z), z)


## The height of the land. The same as ground() in dev/props36/make_land.py, without what lies beyond the paths.
static func ground(x: float, z: float) -> float:
	return 0.060 + 0.052 * exp(-(pow(x + 0.055, 2.0) + pow(z + 0.052, 2.0)) / 0.0022) \
			+ 0.024 * exp(-(pow(x - 0.070, 2.0) + pow(z + 0.062, 2.0)) / 0.0016) \
			+ 0.0025 * sin(x * 55.0 + 1.0) * cos(z * 48.0)


func _move_folk(delta: float) -> void:
	var night: bool = daylight() < 0.22
	var waving: bool = _watched_for > WAVE_AFTER and _watched_for < WAVE_AFTER + WAVE_SECONDS and not night
	if waving and not _has_waved:
		_has_waved = true
		_hello.play()
		Events.happened.emit(&"land_waved")
	elif _watched_for < 0.0:
		_has_waved = false
	var eyes: Vector3 = to_local(Party.nearest_eyes(global_position))
	for index: int in _folk.size():
		var one: Node3D = _folk[index] as Node3D
		var speed: float = WALK_SPEED * (0.8 + 0.07 * index) * (1.7 if _rain + _snowing > 0.5 else 1.0) * (1.0 if index % 2 == 0 else -1.0)
		# The first two work at the statue as long as there is something left to do.
		var at_work: bool = index < 2 and statue_parts() < PARTS_AT.size() and not night
		var home_is_near: bool = absf(wrapf(_places[index] - HOMES[index], -0.5, 0.5)) < 0.012
		var goal: Vector3 = path(_places[index])
		var ahead: Vector3 = path(_places[index] + 0.01 * signf(speed)) - goal
		var hop: float = absf(sin(_seconds * 9.0 + index)) * 0.0009
		if night and home_is_near:
			goal = Vector3(HOUSES[index].x, ground(HOUSES[index].x, HOUSES[index].y), HOUSES[index].y)
		elif at_work:
			_places[index] = HOMES[index]
			goal = SQUARE + Vector3(0.0185 * (1.0 if index == 0 else -1.0), 0.0, 0.004)
			goal.y = ground(goal.x, goal.z)
		else:
			if not waving:
				_places[index] = fposmod(_places[index] + speed * delta, 1.0)
			# They keep to their side of the way.
			goal += Vector3(ahead.z, 0.0, -ahead.x).normalized() * 0.0028
		if not waving:
			_spots[index] = _spots[index].move_toward(goal, HURRY * delta)
		var away: Vector3 = goal - _spots[index]
		if away.length() > 0.004:
			ahead = away
		elif at_work:
			ahead = SQUARE - _spots[index]
			hop = maxf(sin(_seconds * 5.0 + index * 2.0), 0.0) * 0.0014
		if waving:
			ahead = eyes - _spots[index]
			hop = maxf(sin(_seconds * 11.0 + index * 1.3), 0.0) * 0.0040
		# Behind the walls of the house nobody sees them, nor do they need to be drawn.
		one.visible = Vector2(_spots[index].x, _spots[index].z).distance_to(HOUSES[index]) > 0.007
		one.position = _spots[index] + Vector3.UP * hop
		one.rotation = Vector3(0.0, lerp_angle(one.rotation.y, atan2(ahead.x, ahead.z), 1.0 - exp(-6.0 * delta)), 0.10 * sin(_seconds * 9.0 + index))


func _move_sheep() -> void:
	for index: int in _sheep.size():
		var one: Node3D = _sheep[index] as Node3D
		var slow: float = _seconds * 0.05 + index * 2.1
		# They stand for a while, then decide on other grass.
		var turn: float = slow + 0.9 * sin(slow * 2.0)
		var here: Vector3 = PASTURE + Vector3(sin(turn) * (0.010 + 0.004 * index), 0.0, cos(turn * 0.8 + index) * 0.013)
		here.y = ground(here.x, here.z)
		one.rotation.y = turn + index * 1.4
		one.position = here

class_name BottleShip
extends Node3D
## A ship in a bottle, under way. Its sea follows the wind outside, a breath on the glass fills
## its sails, and now and then it passes a lighthouse, or somebody large comes up for air.

const MILES_KEY: String = "ship_miles"
## The same as in bottle_sea.gdshader.
const LEVEL: float = 0.105
const CALM_WIND: float = 0.4
const STORM_WIND: float = 4.0
## Sea miles a second, in a calm and in a storm.
const SPEED: Vector2 = Vector2(0.05, 0.16)
const PUFF_SECONDS: float = 7.0
## A lighthouse stands every so many miles, and is in the bottle for the first of them.
const MILES_BETWEEN_LIGHTS: float = 26.0
const MILES_IN_SIGHT: float = 5.0
const LIGHT_FROM: float = 0.095
const LIGHT_TO: float = -0.165
const WHALE_GAP: Vector2 = Vector2(50.0, 130.0)
const WHALE_FOR_WATCHERS: Vector2 = Vector2(12.0, 35.0)
const WHALE_SECONDS: float = 6.0
const TEXT: String = "The S.S. Unlikely, outward bound.\n%d miles in the log. The cork has not come any closer."
const LIGHT_TEXT: String = "Lighthouse to starboard. Nobody has ever found out who built it, or where it goes afterwards."
const BLOW_LINES: Array[String] = [
	"A fair wind, smelling faintly of beer. The crew does not ask.",
	"All sails full. Somebody very small salutes.",
	"The log notes: \"Sudden breeze. Warm. Suspicious.\"",
]
const WHALE_LINE: String = "A whale. It must have been in there before the bottle was."

var miles: float = 0.0
## How high the sea goes, from 0 to 1.
var rough: float = 0.2

var _phase: float = 0.0
var _puff: float = 0.0
var _whale_in: float = 40.0
var _whale_for: float = -1.0
var _blown: int = 0

@onready var _lean: LeanIn = $LeanIn
@onready var _sea: ShaderMaterial = preload("res://props/curiosities/bottle_sea.tres")
@onready var _lamp: ShaderMaterial = preload("res://props/curiosities/bottle_lamp.tres")
@onready var _ship: Node3D = %Ship
@onready var _island: Node3D = %Island
@onready var _whale: Node3D = %Whale
@onready var _light: OmniLight3D = %SternLight
@onready var _waves: AudioStreamPlayer3D = %Waves
@onready var _breath: AudioStreamPlayer3D = %Breath
@onready var _whale_sound: AudioStreamPlayer3D = %WhaleSound


func _ready() -> void:
	miles = maxf(float(Progress.recall(MILES_KEY, 7.0)), 0.0)
	Progress.saving.connect(func() -> void: Progress.remember(MILES_KEY, miles))
	_lean.entered.connect(func() -> void:
		_describe()
		Party.room.ask(self, &"watch"))
	_lean.confirmed.connect(func() -> void: Party.room.ask(self, &"blow"))
	Party.room.share(self, {&"blow": [], &"whale": [], &"watch": []}, [&"whale"])
	_whale.hide()


func _process(delta: float) -> void:
	_puff = move_toward(_puff, 0.0, delta / PUFF_SECONDS)
	var weather: float = smoothstep(CALM_WIND, STORM_WIND, Climate.air.wind)
	rough = lerpf(rough, 0.22 + 0.78 * weather + 0.25 * _puff, 1.0 - exp(-0.8 * delta))
	var speed: float = lerpf(SPEED.x, SPEED.y, weather) * (1.0 + 1.6 * _puff)
	miles += speed * delta
	_phase += delta * (1.6 + 22.0 * speed)
	var day: float = smoothstep(0.35, 1.4, Climate.look.daylight)
	_sea.set_shader_parameter("phase", _phase)
	_sea.set_shader_parameter("rough", rough)
	_sea.set_shader_parameter("rain", Climate.air.rain)
	_sea.set_shader_parameter("day", day)
	_waves.volume_db = lerpf(-24.0, -13.0, clampf(rough, 0.0, 1.0))
	_ride()
	_pass_light(day)
	_send_whale(delta)


## The height of the sea above its level. The same as in the shader.
func height(x: float, z: float) -> float:
	return rough * (0.0046 * sin(x * 46.0 + _phase) + 0.0022 * sin(x * 83.0 - z * 37.0 + _phase * 1.6 + 1.0)
			+ 0.0014 * sin(z * 110.0 + x * 29.0 + _phase * 2.1))


func perform(action: StringName, _args: Array, mine: bool) -> void:
	if action == &"watch":
		# Whoever takes the time to look gets to see something.
		_whale_in = minf(_whale_in, randf_range(WHALE_FOR_WATCHERS.x, WHALE_FOR_WATCHERS.y))
		return
	if action == &"whale":
		_whale_for = 0.0
		_whale_sound.play()
		if _lean.active:
			Events.lean_described.emit(WHALE_LINE)
			Events.happened.emit(&"bottle_whale")
		return
	_puff = 1.0
	_breath.play()
	if mine:
		Events.lean_described.emit(BLOW_LINES[_blown % BLOW_LINES.size()])
		_blown += 1
		Events.happened.emit(&"ship_blown")


func drift() -> Dictionary:
	return {"miles": miles}


func follow(state: Dictionary) -> void:
	miles = float(state.get("miles", miles))


## How far the next lighthouse has come through the bottle, from 0 to 1; outside of that there is none.
func light_passed() -> float:
	return fposmod(miles, MILES_BETWEEN_LIGHTS) / MILES_IN_SIGHT


func _ride() -> void:
	var bow: float = height(0.055, 0.022)
	var stern: float = height(-0.060, -0.024)
	_ship.position.y = LEVEL + (bow + stern + height(0.0, 0.0)) / 3.0
	_ship.rotation.z = atan2(bow - stern, 0.115) * 1.25
	# The wind comes over one side, so she leans, and rolls with whatever runs under her.
	_ship.rotation.x = (height(0.0, 0.03) - height(0.0, -0.03)) * 14.0 + 0.05 * sin(_phase * 0.41) * (0.4 + rough) + 0.07 * _puff


func _pass_light(day: float) -> void:
	var passed: float = light_passed()
	_island.visible = passed < 1.0
	if _island.visible:
		# It comes up over the horizon and goes down again behind it.
		var up: float = smoothstep(0.0, 0.16, passed) * smoothstep(1.0, 0.84, passed)
		_island.position.x = lerpf(LIGHT_FROM, LIGHT_TO, passed)
		_island.position.y = LEVEL - 0.075 * (1.0 - up)
	var turning: float = pow(0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.0016), 3.0)
	_lamp.set_shader_parameter("emission_energy", lerpf(4.5, 1.2, day) * (0.15 + turning))
	_light.light_energy = 0.16 * (1.0 - day) + 0.02


func _send_whale(delta: float) -> void:
	if not Party.is_visiting():
		_whale_in -= delta
		if _whale_in <= 0.0:
			_whale_in = randf_range(WHALE_GAP.x, WHALE_GAP.y)
			Party.room.ask(self, &"whale")
	_whale.visible = _whale_for >= 0.0
	if _whale_for < 0.0:
		return
	_whale_for += delta
	var part: float = _whale_for / WHALE_SECONDS
	if part >= 1.0:
		_whale_for = -1.0
		return
	_whale.position = Vector3(lerpf(-0.10, 0.075, part), LEVEL - 0.034 + 0.036 * sin(PI * part), 0.052)
	_whale.rotation.z = 0.55 * cos(PI * part)


func _describe() -> void:
	if _lean.active:
		Events.lean_described.emit(LIGHT_TEXT if light_passed() < 1.0 else TEXT % int(miles))

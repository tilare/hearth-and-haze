class_name Hourglass
extends Node3D
## Sets the time of day and the weather. Lean in, dial with A/D and the wheel, then
## click to flip the glass. The sand is the color of the weather and runs with the day.
## A sun stands on one end and a moon on the other, so every flip leaves the other one up.

const FLIP_SECONDS: float = 1.3
const DIAL_COLOR: String = "#ffd08a"
const FAINT_COLOR: String = "#a893b0"
## Heights of the sand in meters, in either half when it is full, and how steep it lies.
const HALF: float = 0.262
const FULL_TOP: float = 0.185
const FULL_BOTTOM: float = 0.120
const HOLLOW: float = 0.050
const PILE: float = 0.046

var _time: TimePhase
var _weather: WeatherData
var _flipping: bool = false
## How far the sand has run, from 0 (all on top) to 1.
var _run: float = 0.0
var _sand: ShaderMaterial

@onready var _lean: LeanIn = $LeanIn
@onready var _glass: Node3D = %Glass
@onready var _all_sand: Node3D = %Sand
@onready var _ring: Node3D = %StarRing
@onready var _top_sand: MeshInstance3D = %SandTop.get_child(0)
@onready var _bottom_sand: MeshInstance3D = %SandBottom.get_child(0)
@onready var _top: Node3D = %SandTop
@onready var _bottom: Node3D = %SandBottom
@onready var _stream: Node3D = %SandStream
@onready var _glow: OmniLight3D = %SandGlow
@onready var _sparkle: GPUParticles3D = %Sparkle
@onready var _dial_sound: AudioStreamPlayer3D = %DialSound
@onready var _flip_sound: AudioStreamPlayer3D = %FlipSound


func _ready() -> void:
	_sand = _top_sand.material_override as ShaderMaterial
	_top_sand.set_instance_shader_parameter(&"kind", 0.0)
	_bottom_sand.set_instance_shader_parameter(&"kind", 1.0)
	(_stream.get_child(0) as MeshInstance3D).set_instance_shader_parameter(&"kind", 2.0)
	_show_sand(Climate.weather.sand_color)
	_glow.light_energy = 0.0
	Party.room.share(self, {&"turn": [TYPE_STRING, TYPE_STRING]})
	_lean.entered.connect(_on_entered)
	_lean.left.connect(_on_left)
	# Scrolling down moves right through the list.
	_lean.wheel_turned.connect(func(step: int) -> void: _turn_weather(-step))
	_lean.side_pressed.connect(_turn_time)
	_lean.confirmed.connect(_flip)
	Events.weather_changed.connect(func(weather: WeatherData) -> void: _tint_to(weather.sand_color))


func _process(delta: float) -> void:
	if not _flipping:
		_run = move_toward(_run, Climate.phase_progress(), delta * 0.5)
	_ring.rotation.y = -Climate.clock * TAU
	_pour_sand()


## The glass is widest near its ends, so the sand falls slowly there and quickly at the waist.
func _pour_sand() -> void:
	var above: float = FULL_TOP * sqrt(1.0 - _run)
	var below: float = FULL_BOTTOM * pow(_run, 0.85)
	var pile: float = PILE * smoothstep(0.0, 0.3, _run)
	_top.visible = above > 0.004
	_bottom.visible = _run > 0.004
	_top_sand.set_instance_shader_parameter(&"level", above)
	_top_sand.set_instance_shader_parameter(&"peak", minf(HOLLOW, above * 0.7))
	_bottom_sand.set_instance_shader_parameter(&"level", below)
	_bottom_sand.set_instance_shader_parameter(&"peak", pile)
	var fall: float = HALF - below - pile * 0.82
	_stream.visible = not _flipping and _run < 0.99
	_stream.position.y = -fall * 0.5
	_stream.scale.y = fall


func _on_entered() -> void:
	_time = Climate.phase
	_weather = Climate.weather
	_describe()


func _on_left() -> void:
	if _flipping:
		_lean.interactable.enabled = false
	else:
		_tint_to(Climate.weather.sand_color)


func _turn_weather(step: int) -> void:
	_weather = _step(Climate.weathers, _weather, step)
	if _weather.night_only:
		_time = Climate.find_time(Climate.NIGHT)
	_dialed()


func _turn_time(step: int) -> void:
	_time = _step(Climate.times, _time, step)
	if _weather.night_only and _time.id != Climate.NIGHT:
		_weather = Climate.weathers[0]
	_dialed()


func _step(list: Array, item: Resource, step: int) -> Resource:
	return list[posmod(list.find(item) + step, list.size())]


func _dialed() -> void:
	_dial_sound.pitch_scale = randf_range(0.95, 1.1)
	_dial_sound.play()
	_tint_to(_weather.sand_color)
	_describe()


func _flip() -> void:
	if _flipping:
		return
	_lean.leave()
	Party.room.ask(self, &"turn", [String(_time.id), String(_weather.id)])


func may(_action: StringName, args: Array, _who: int) -> bool:
	return Climate.times.any(func(time: TimePhase) -> bool: return time.id == args[0]) \
			and Climate.weathers.any(func(weather: WeatherData) -> bool: return weather.id == args[1])


func perform(_action: StringName, args: Array, mine: bool) -> void:
	_time = Climate.find_time(StringName(str(args[0])))
	_weather = Climate.find_weather(StringName(str(args[1])))
	var changed: bool = _weather != Climate.weather or _time != Climate.phase
	if not changed and mine:
		Events.happened.emit(&"hourglass_agreed")
	Climate.sweep_to(_time)
	Climate.set_weather(_weather)
	if mine:
		Events.remarked.emit(_weather.remark if changed else "It is already exactly like that. The hourglass is being polite about it.")
	_tint_to(_weather.sand_color)
	if not _flipping:
		_turn_over()


func _turn_over() -> void:
	_flipping = true
	_lean.interactable.enabled = false
	_flip_sound.play()
	_sparkle.restart()
	var glow: Tween = create_tween()
	glow.tween_property(_glow, "light_energy", 0.45, FLIP_SECONDS * 0.5)
	glow.tween_property(_glow, "light_energy", 0.0, 3.0)
	var turn: Tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
	turn.tween_property(_glass, "rotation:x", _glass.rotation.x + PI, FLIP_SECONDS)
	await turn.finished
	# The glass stays as it is now. The sand turns back, which nobody sees once top and
	# bottom trade places.
	_glass.rotation.x = PI if is_zero_approx(_all_sand.rotation.x) else 0.0
	_all_sand.rotation.x = -_glass.rotation.x
	_run = 1.0 - _run
	_flipping = false
	_lean.interactable.enabled = true


func _tint_to(color: Color) -> void:
	var from: Color = _sand.get_shader_parameter("albedo")
	create_tween().tween_method(_show_sand, from, color, 0.35)


func _show_sand(color: Color) -> void:
	_sand.set_shader_parameter("albedo", color)
	_sand.set_shader_parameter("emission", color)
	_glow.light_color = color


func _describe() -> void:
	var times: PackedStringArray = []
	for time: TimePhase in Climate.times:
		times.append(_word(time.title, time == _time))
	var weathers: PackedStringArray = []
	for weather: WeatherData in Climate.weathers:
		weathers.append(_word(weather.title, weather == _weather))
	Events.lean_described.emit("[color=%s]A[/color]   %s   [color=%s]D[/color]\n%s" % [
		FAINT_COLOR, "    ".join(times), FAINT_COLOR, "    ".join(weathers)])


func _word(text: String, chosen: bool) -> String:
	return "[color=%s][b]%s[/b][/color]" % [DIAL_COLOR, text] if chosen else "[color=%s]%s[/color]" % [FAINT_COLOR, text]

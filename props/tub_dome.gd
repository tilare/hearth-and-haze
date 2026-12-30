class_name TubDome
extends SoapFilm
## A soap bubble over the hot tub, blown through the brass ring on the rim. The weather stays
## outside, and every breath of smoke stays inside: a haze that glows in the color of whatever
## was smoked, and thickens. Popped, all of it rolls over the railing and down into the valley.

const DOME_GROUP: StringName = &"tub_dome"
const STATE: StringName = &"tub_dome"
const KEY: String = "tub_dome"
const HAZE_KEY: String = "tub_haze"
const COLOR_KEY: String = "tub_haze_color"
## Middle and radius of the bubble, and where the rim of the tub cuts it. Repeated in the shaders.
const MIDDLE: Vector3 = Vector3(0.0, 1.55, 0.0)
const RADIUS: float = 1.32
const RIM: float = 0.95

const RIPPLES: int = 12
const RIPPLE_SPEED: float = 0.85
const SPREAD_SECONDS: float = 1.5
const BURST_SECONDS: float = 0.30
## Meters around the film within which the sound changes over.
const THRESHOLD: float = 0.25
const RAIN_RATE: float = 9.0
const SNOW_RATE: float = 5.0

## Smoke that has just come apart hangs together for so long.
const ARRIVALS: int = 6
const ARRIVAL_SECONDS: float = 9.0
const MIXING_SECONDS: float = 14.0
## How quickly the haze that can be seen follows what there is.
const THICKENING: float = 0.045
const FULL: float = 0.97
## Less than this is not worth calling a cloud.
const CLOUD_FROM: float = 0.12
const DRIFT_AGREES: float = 0.5
const LAMP: float = 1.5

const IDLE_GLOW: float = 0.3
const FOCUSED_GLOW: float = 1.0

const RAISED_LINES: Array[String] = [
	"One long breath, and you live in a bubble. Some would say nothing has changed.",
	"It wobbles, thinks about it, and decides to stay.",
	"A dome. The weather may watch.",
]
const POPPED_LINES: Array[String] = [
	"Pop. The evening gets in and pretends it was not waiting.",
	"Gone. The duck did not flinch.",
]
const CLOUD_LINES: Array[String] = [
	"Down it goes. In the village, somebody will suddenly feel very understanding.",
	"There goes the evening's work, over the railing and off to see the world.",
	"The valley has asked for this by lying there all day.",
]
const FULL_LINES: Array[String] = [
	"The dome is full. You can no longer see the duck. The duck can see you.",
]

var up: bool = false
## How much haze there is, from 0 to 1.
var haze: float = 0.0
var haze_color: Color = Color.WHITE

var _spread: float = 0.0
var _burst: float = 0.0
var _hush: float = 0.0
var _shown: float = 0.0
## What came in last, and how much of the haze is still of that color.
var _fresh_color: Color = Color.WHITE
var _fresh: float = 0.0
var _touches: PackedVector4Array = PackedVector4Array()
var _strengths: PackedFloat32Array = PackedFloat32Array()
var _next_touch: int = 0
var _arrivals: PackedVector4Array = PackedVector4Array()
var _next_arrival: int = 0
var _haze_off: float = 0.0
var _busy: bool = false
var _casting: bool = false
var _is_full: bool = false
var _was_inside: bool = false
var _focused: Interactable
var _glow: float = IDLE_GLOW
var _tween: Tween

@onready var _use: Interactable = $Interactable
@onready var _aim: Node3D = %Aim
@onready var _film: MeshInstance3D = %Film
@onready var _film_look: ShaderMaterial = _film.material_override
@onready var _haze: MeshInstance3D = %Haze
@onready var _haze_look: ShaderMaterial = _haze.material_override
@onready var _skin: GeometryInstance3D = %RingSkin
@onready var _lamp: OmniLight3D = %HazeLight
@onready var _cloud: RollingCloud = %Cloud
@onready var _spread_sound: AudioStreamPlayer3D = %SpreadSound
@onready var _pop_sound: AudioStreamPlayer3D = %PopSound
@onready var _cross_sound: AudioStreamPlayer3D = %CrossSound


func _ready() -> void:
	add_to_group(DOME_GROUP)
	_touches.resize(RIPPLES)
	_strengths.resize(RIPPLES)
	_arrivals.resize(ARRIVALS)
	_arrivals.fill(Vector4(0.0, 0.0, 0.0, ARRIVAL_SECONDS))
	up = bool(Progress.recall(KEY, false))
	haze = clampf(float(Progress.recall(HAZE_KEY, 0.0)), 0.0, 1.0) if up else 0.0
	haze_color = Progress.recall(COLOR_KEY, Color.WHITE) as Color
	Progress.saving.connect(_remember)
	Party.room.share(self, {&"set": [TYPE_BOOL]})
	_settle()
	_use.interacted.connect(_on_interacted)
	Events.focus_changed.connect(func(found: Interactable) -> void: _focused = found)
	Events.casting_changed.connect(func(casting: bool) -> void: _casting = casting)
	Events.slow_changes_skipped.connect(func() -> void:
		if not _busy:
			_settle())


func _exit_tree() -> void:
	Wind.calm = Vector4.ZERO
	RenderingServer.global_shader_parameter_set(&"tub_dome", Vector4.ZERO)
	super()


func _process(delta: float) -> void:
	for index: int in RIPPLES:
		_touches[index].w += delta
	for index: int in ARRIVALS:
		_arrivals[index].w += delta
	if is_standing():
		_weather_touches(delta)
	_thicken(delta)
	var camera: Camera3D = get_viewport().get_camera_3d()
	var eye: Vector3 = to_local(camera.global_position) if camera else Vector3.ZERO
	var standing: float = _spread * (1.0 - _burst)
	var depth: float = RADIUS - eye.distance_to(MIDDLE)
	_hush = move_toward(_hush, standing * smoothstep(-THRESHOLD, THRESHOLD, depth), delta * 4.0)
	_hear(_hush)
	_watch_crossing(eye, depth > 0.0)
	_shut_out(standing)
	_glow = move_toward(_glow, FOCUSED_GLOW if _focused == _use else IDLE_GLOW, delta * 3.0)
	_show()


func is_standing() -> bool:
	return up and _spread >= 0.5 and _burst <= 0.0


## Whether the player's eyes are in there. The sound of the water is not hushed then.
func has_eyes_inside() -> bool:
	return _hush > 0.5


## How much smoke there is over the water, in the dome or just out of it. Steam does not show in it.
func smoke_here() -> float:
	return maxf(_shown, _cloud.hangs_here())


func keeps(place: Vector3) -> bool:
	return is_standing() and _is_inside(to_local(place))


func holds_back(from: Vector3, to: Vector3, depth: float) -> bool:
	if not is_standing():
		return false
	var start: Vector3 = to_local(from)
	var end: Vector3 = to_local(to)
	if end.y < RIM:
		return false
	var before: float = start.distance_to(MIDDLE)
	var after: float = end.distance_to(MIDDLE)
	if before < RADIUS:
		return after > RADIUS - depth and after >= before
	return after < RADIUS + depth and after <= before


func touching_point(place: Vector3) -> Vector3:
	return to_global(MIDDLE + (to_local(place) - MIDDLE).normalized() * RADIUS)


func catch_smoke(point: Vector3, radius: float, _is_own: bool = true) -> void:
	touch(point, 0.95, radius)
	touch(point, 0.45)


func take_in(place: Vector3, amount: float, tint: Color) -> void:
	# What came before has had its time to mix.
	haze_color = _mean_color()
	_fresh_color = tint
	haze = minf(haze + amount, 1.0)
	_fresh = clampf(amount / maxf(haze, 0.001) * 1.6, 0.0, 1.0)
	var at: Vector3 = to_local(place)
	_arrivals[_next_arrival] = Vector4(at.x, at.y, at.z, 0.0)
	_next_arrival = (_next_arrival + 1) % ARRIVALS
	if haze >= FULL and not _is_full:
		_is_full = true
		if _was_inside:
			Events.happened.emit(&"dome_full")
			Events.remarked.emit(FULL_LINES.pick_random())


## Sends out a ring of light, which can start as wide as whatever touched the film.
func touch(point: Vector3, strength: float, radius: float = 0.0) -> void:
	var at: Vector3 = to_local(point)
	_touches[_next_touch] = Vector4(at.x, at.y, at.z, radius / RIPPLE_SPEED)
	_strengths[_next_touch] = strength
	_next_touch = (_next_touch + 1) % RIPPLES


## For the debug menu.
func fill() -> void:
	if not up:
		Party.room.ask(self, &"set", [true])
	take_in(to_global(MIDDLE), 1.0, _fresh_color if haze > 0.0 else Color(0.56, 0.9, 0.86))
	_shown = haze


func perform(_action: StringName, args: Array, mine: bool) -> void:
	_busy = false
	if up == args[0]:
		return
	up = args[0]
	Codex.set_state(STATE, up)
	_use.prompt = _prompt()
	if up:
		_raise()
	else:
		_pop(mine)
	if mine and up:
		Events.happened.emit(&"dome_raised")
		Events.remarked.emit(RAISED_LINES.pick_random())


func drift() -> Dictionary:
	return {"haze": haze, "color": _mean_color()}


func follow(state: Dictionary) -> void:
	if not up:
		return
	_haze_off = clampf(state["haze"], 0.0, 1.0) - haze
	if _fresh <= 0.0:
		haze_color = haze_color.lerp((state["color"] as Color).clamp(), 0.5)


func _on_interacted() -> void:
	if _busy or _casting:
		return
	_busy = true
	Events.spell_requested.emit(Wand.POKE, _aim, Party.room.ask.bind(self, &"set", [not up]))


func _raise() -> void:
	haze = 0.0
	_shown = 0.0
	_fresh = 0.0
	_haze_off = 0.0
	_is_full = false
	_burst = 0.0
	_spread = 0.0
	_set_origin()
	_spread_sound.play()
	_restart_tween()
	_tween.tween_property(self, "_spread", 1.0, SPREAD_SECONDS).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)


func _pop(mine: bool) -> void:
	_set_origin()
	_pop_sound.play()
	_restart_tween()
	_tween.tween_property(self, "_burst", 1.0, BURST_SECONDS).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_SINE)
	var is_cloud: bool = haze >= CLOUD_FROM
	if is_cloud:
		_cloud.release(haze, _mean_color())
	haze = 0.0
	if not mine:
		return
	Events.happened.emit(&"dome_popped")
	if is_cloud:
		Events.happened.emit(&"cloud_released")
	Events.remarked.emit((CLOUD_LINES if is_cloud else POPPED_LINES).pick_random())


## Everything where it ends up, at once.
func _settle() -> void:
	if _tween:
		_tween.kill()
	_spread = 1.0 if up else 0.0
	_burst = 0.0
	_shown = haze
	_is_full = haze >= FULL
	haze_color = _mean_color()
	_fresh = 0.0
	_use.prompt = _prompt()
	Codex.set_state(STATE, up)


func _prompt() -> String:
	return "Pop the dome" if up else "Blow a dome over the tub"


func _restart_tween() -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween()


func _set_origin() -> void:
	_film_look.set_shader_parameter("origin", _aim.position)


func _is_inside(place: Vector3) -> bool:
	return place.distance_to(MIDDLE) < RADIUS


func _mean_color() -> Color:
	return haze_color.lerp(_fresh_color, _fresh * 0.6)


func _thicken(delta: float) -> void:
	var agreed: float = _haze_off * (1.0 - exp(-DRIFT_AGREES * delta))
	_haze_off -= agreed
	haze = clampf(haze + agreed, 0.0, 1.0)
	if up:
		_shown = move_toward(_shown, haze, delta * THICKENING)
	else:
		# The cloud has taken over.
		_shown = move_toward(_shown, 0.0, delta * 2.2)
	var before: float = _fresh
	_fresh = move_toward(_fresh, 0.0, delta / MIXING_SECONDS)
	if before > 0.0:
		# The color of the rest comes toward it by as much as the fresh part shrinks.
		haze_color = haze_color.lerp(_fresh_color, (before - _fresh) * 0.6 / maxf(1.0 - _fresh * 0.6, 0.1))


## Stepping through rings the film like a slow drum.
func _watch_crossing(eye: Vector3, inside: bool) -> void:
	if inside == _was_inside:
		return
	_was_inside = inside
	if not is_standing():
		return
	touch(touching_point(to_global(eye)), 1.0, 0.18)
	_cross_sound.pitch_scale = randf_range(0.98, 1.1)
	_cross_sound.play()


func _weather_touches(delta: float) -> void:
	var air: WeatherData = Climate.seen_air
	if randf() < (air.rain * RAIN_RATE + air.snow * SNOW_RATE) * delta:
		var turn: float = randf() * TAU
		var slope: float = sqrt(randf()) * 0.95
		var up_there: Vector3 = Vector3(sin(turn) * slope, sqrt(1.0 - slope * slope), cos(turn) * slope)
		touch(to_global(MIDDLE + up_there * RADIUS), randf_range(0.12, 0.3))


## Wind, rain and snow go around it, as far as it has grown.
func _shut_out(standing: float) -> void:
	var middle: Vector3 = to_global(MIDDLE)
	var sphere: Vector4 = Vector4(middle.x, middle.y, middle.z, RADIUS if standing > 0.6 else 0.0)
	if sphere != Wind.calm:
		Wind.calm = sphere
		RenderingServer.global_shader_parameter_set(&"tub_dome", sphere)


func _show() -> void:
	_film.visible = _spread > 0.0 and _burst < 1.0
	var light: float = Climate.seen_look.daylight
	var sky: Color = Climate.seen_look.horizon_color.lerp(Climate.seen_look.top_color, 0.4)
	if _film.visible:
		_film_look.set_shader_parameter("spread", _spread)
		_film_look.set_shader_parameter("burst", _burst)
		_film_look.set_shader_parameter("touches", _touches)
		_film_look.set_shader_parameter("strengths", _strengths)
		_film_look.set_shader_parameter("rain", Climate.seen_air.rain)
		_film_look.set_shader_parameter("sky", sky)
	_haze.visible = _shown > 0.002
	if _haze.visible:
		_haze_look.set_shader_parameter("amount", _shown)
		_haze_look.set_shader_parameter("tint", haze_color)
		_haze_look.set_shader_parameter("fresh_tint", _fresh_color)
		_haze_look.set_shader_parameter("fresh", _fresh)
		_haze_look.set_shader_parameter("arrivals", _arrivals)
		_haze_look.set_shader_parameter("sky", sky)
		_haze_look.set_shader_parameter("daylight", light)
	var color: Color = _mean_color()
	_lamp.light_color = color
	_lamp.light_energy = LAMP * sqrt(_shown) * (0.9 + 0.1 * sin(Time.get_ticks_msec() * 0.0011)) / (1.0 + light)
	_lamp.visible = _lamp.light_energy > 0.02
	_skin.set_instance_shader_parameter("power", _glow)


func _remember() -> void:
	Progress.remember(KEY, up)
	Progress.remember(HAZE_KEY, haze)
	Progress.remember(COLOR_KEY, _mean_color())

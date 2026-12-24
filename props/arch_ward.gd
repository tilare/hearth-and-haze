class_name ArchWard
extends Node3D
## A film of magic across the balcony arch. While it stands, the weather stays outside:
## its sounds are hushed, the draft stops and leaves slide off. People walk through it,
## smoke does not. It stays until it is taken down.
## Raised and popped at a touchstone beside the arch, so that nobody is asked about it on the way to the balcony.

const GROUP: StringName = &"ward"
const STATE: StringName = &"ward"
const KEY: String = "ward"
const RIPPLES: int = 12
const RIPPLE_SECONDS: float = 2.6
const RIPPLE_SPEED: float = 0.85
## Half the width of the opening, and the height where the round part begins.
const HALF_WIDTH: float = 1.2
const SPRING: float = 2.2

const SPREAD_SECONDS: float = 1.15
const BURST_SECONDS: float = 0.34
const FADE_SECONDS: float = 0.9
## The runes and the seam once the ward stands.
const RESTING_RIM: float = 0.6
const RESTING_RUNES: float = 0.62

## The touchstone always glows a little, more so when looked at.
const IDLE_GLOW: float = 0.26
const FOCUSED_GLOW: float = 0.85

## How the outdoors sounds behind the film: about a quarter as loud, without its edges.
## Thunder keeps its weight and loses its crack.
const OUTSIDE_BUS: StringName = &"Outside"
const THUNDER_BUS: StringName = &"Thunder"
const HUSHED_DB: float = -10.0
const HUSHED_HZ: float = 2600.0
const RUMBLE_DB: float = -4.0
const RUMBLE_HZ: float = 380.0
const OPEN_HZ: float = 20000.0
## Meters around the film within which the sound changes over.
const THRESHOLD: float = 0.35

## Ripples per second at full strength.
const RAIN_RATE: float = 7.0
const SNOW_RATE: float = 4.0
const LEAF_RATE: float = 0.55
const LEAF_FLIGHT: float = 0.9
const LEAF_FALL: float = 0.75

const RAISED_LINES: Array[String] = [
	"A film, thinner than a thought. The weather is now somebody else's.",
	"The arch holds its breath, and keeps holding it.",
	"There. The outdoors has been asked to knock.",
]
const POPPED_LINES: Array[String] = [
	"Pop. The outdoors comes back in, slightly offended.",
	"Gone. It lasted exactly as long as it lasted.",
	"The evening walks in as if it had never been away.",
]

var up: bool = false

var _spread: float = 0.0
var _burst: float = 0.0
var _traced: float = 0.0
var _rim: float = 0.0
var _hush: float = 0.0
var _casting: bool = false
## Waiting for the wand to finish.
var _busy: bool = false
var _touches: Array[Vector4] = []
var _next: int = 0
var _eye_before: Vector3
var _smoke_noted: bool = false
## One flight per leaf: where it started, where it meets the film, seconds.
var _leaf_from: Array[Vector3] = []
var _leaf_to: Array[Vector3] = []
var _leaf_time: Array[float] = []
var _tween: Tween
var _focused: Interactable
var _stone_glow: float = IDLE_GLOW

@onready var _interactable: Interactable = $Interactable
@onready var _stone: GeometryInstance3D = %Touchstone
@onready var _film: MeshInstance3D = %Film
@onready var _material: ShaderMaterial = _film.material_override
@onready var _runes: Node3D = %Runes
@onready var _aim: Node3D = %Aim
@onready var _leaves: Node3D = %Leaves
@onready var _spread_sound: AudioStreamPlayer3D = %SpreadSound
@onready var _pop_sound: AudioStreamPlayer3D = %PopSound
@onready var _cross_sound: AudioStreamPlayer3D = %CrossSound


func _ready() -> void:
	add_to_group(GROUP)
	_touches.resize(RIPPLES)
	for index: int in _leaves.get_child_count():
		_leaf_from.append(Vector3.ZERO)
		_leaf_to.append(Vector3.ZERO)
		_leaf_time.append(-1.0)
		(_leaves.get_child(index) as Node3D).hide()
	up = bool(Progress.recall(KEY, false))
	Progress.saving.connect(func() -> void: Progress.remember(KEY, up))
	Codex.set_state(STATE, up)
	Party.room.share(self, {&"set": [TYPE_BOOL]})
	_settle()
	_interactable.interacted.connect(_on_interacted)
	Events.focus_changed.connect(func(found: Interactable) -> void: _focused = found)
	Events.casting_changed.connect(func(casting: bool) -> void: _casting = casting)
	Events.slow_changes_skipped.connect(func() -> void:
		if not _busy:
			_settle())


func _exit_tree() -> void:
	Wind.sealed = 0.0
	_hear(0.0)


func _process(delta: float) -> void:
	var standing: float = _spread * (1.0 - _burst)
	Wind.sealed = standing
	for index: int in RIPPLES:
		_touches[index].z += delta
	if up and _spread >= 1.0:
		_weather_touches(delta)
	_move_leaves(delta)
	var eye: Vector3 = _eye()
	_watch_crossing(eye)
	_hush = move_toward(_hush, standing * smoothstep(-THRESHOLD, THRESHOLD, eye.z), delta * 4.0)
	_hear(_hush)
	var glow: float = FOCUSED_GLOW if _focused == _interactable else IDLE_GLOW
	_stone_glow = move_toward(_stone_glow, glow, delta * 3.0)
	_show(eye)


## Whether the film stops smoke that is about to move from one place to another.
## `depth` is how far the smoke reaches ahead of its middle.
func holds_back(from: Vector3, to: Vector3, depth: float) -> bool:
	if not up or _burst > 0.0 or _spread < 0.5:
		return false
	var start: Vector3 = to_local(from)
	var end: Vector3 = to_local(to)
	return absf(end.x) < HALF_WIDTH and end.y < SPRING + HALF_WIDTH \
			and absf(end.z) < maxf(depth, 0.02) and absf(end.z) <= absf(start.z) \
			or start.z * end.z < 0.0 and absf(end.x) < HALF_WIDTH


## Smoke spreads out on the film. Rings leave a ring of light of their own size.
func catch_smoke(point: Vector3, radius: float, is_own: bool = true) -> void:
	touch(point, 0.95, radius)
	touch(point, 0.5)
	if not _smoke_noted and is_own:
		_smoke_noted = true
		Events.happened.emit(&"ward_smoke")


## Sends out a ripple of light. It can start as wide as whatever touched the film.
func touch(point: Vector3, strength: float, radius: float = 0.0) -> void:
	var at: Vector3 = to_local(point)
	_touches[_next] = Vector4(at.x, at.y, radius / RIPPLE_SPEED, strength)
	_next = (_next + 1) % RIPPLES


func _on_interacted() -> void:
	if _busy or _casting:
		return
	_busy = true
	_smoke_noted = false
	if up:
		Events.spell_requested.emit(Wand.POKE, _aim, Party.room.ask.bind(self, &"set", [false]))
		return
	Events.spell_requested.emit(Wand.WARD, _aim, Party.room.ask.bind(self, &"set", [true]))
	_burst = 0.0
	_spread = 0.0
	_traced = 0.0
	_restart_tween()
	# The seam of light keeps up with the wand.
	_tween.tween_property(self, "_rim", 1.0, 0.1).set_delay(Wand.TRACE_FROM)
	_tween.parallel().tween_property(self, "_traced", 1.0, Wand.TRACE_TO - Wand.TRACE_FROM) \
			.set_delay(Wand.TRACE_FROM).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)


func perform(_action: StringName, args: Array, mine: bool) -> void:
	if up == args[0]:
		# Somebody else was faster.
		_busy = false
		_settle()
	elif up:
		_pop(mine)
	else:
		_raise(mine)


func _raise(mine: bool) -> void:
	up = true
	_traced = 1.0
	_set_origin()
	_spread_sound.play()
	touch(_aim.global_position, 0.8)
	_burst = 0.0
	_spread = 0.0
	_restart_tween()
	_tween.tween_property(self, "_spread", 1.0, SPREAD_SECONDS).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	_tween.tween_property(self, "_rim", RESTING_RIM, FADE_SECONDS)
	_finish(true, mine)


func _pop(mine: bool) -> void:
	up = false
	_set_origin()
	_pop_sound.play()
	_restart_tween()
	_tween.tween_property(self, "_burst", 1.0, BURST_SECONDS).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_SINE)
	_tween.tween_property(self, "_rim", 0.0, FADE_SECONDS)
	_finish(false, mine)


func _finish(raised: bool, mine: bool) -> void:
	_busy = false
	_update_prompt()
	Codex.set_state(STATE, raised)
	if not mine:
		return
	if raised:
		Events.happened.emit(&"ward_raised")
	else:
		Events.happened.emit(&"ward_popped")
	Events.remarked.emit((RAISED_LINES if raised else POPPED_LINES).pick_random())


## Everything where it ends up, at once.
func _settle() -> void:
	if _tween:
		_tween.kill()
	_spread = 1.0 if up else 0.0
	_burst = 0.0
	_traced = _spread
	_rim = RESTING_RIM * _spread
	_update_prompt()


func _update_prompt() -> void:
	_interactable.prompt = "Pop the ward" if up else "Cast a ward across the arch"


func _restart_tween() -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween()


func _set_origin() -> void:
	_material.set_shader_parameter("origin", Vector2(_aim.position.x, _aim.position.y))


func _eye() -> Vector3:
	var camera: Camera3D = get_viewport().get_camera_3d()
	return to_local(camera.global_position) if camera else Vector3(0.0, 1.6, 5.0)


## Stepping through rings the film like a slow drum.
func _watch_crossing(eye: Vector3) -> void:
	var before: Vector3 = _eye_before
	_eye_before = eye
	if not up or _spread < 0.5 or before.z * eye.z > 0.0 or before.distance_to(eye) > 1.0:
		return
	if absf(eye.x) > HALF_WIDTH or eye.y > SPRING + HALF_WIDTH:
		return
	touch(to_global(Vector3(eye.x, eye.y * 0.72, 0.0)), 1.0, 0.18)
	touch(to_global(Vector3(eye.x, eye.y * 0.3, 0.0)), 0.7, 0.1)
	_cross_sound.pitch_scale = randf_range(0.94, 1.05)
	_cross_sound.play()
	Events.happened.emit(&"ward_crossed")


func _weather_touches(delta: float) -> void:
	var air: WeatherData = Climate.air
	if randf() < (air.rain * RAIN_RATE + air.snow * SNOW_RATE) * delta:
		touch(to_global(_anywhere()), randf_range(0.12, 0.3))
	if randf() < air.leaves * LEAF_RATE * delta:
		_send_leaf()


func _anywhere() -> Vector3:
	return Vector3(randf_range(-1.05, 1.05), randf_range(0.3, 2.9), 0.0)


func _send_leaf() -> void:
	var index: int = _leaf_time.find(-1.0)
	if index < 0:
		return
	var meets: Vector3 = Vector3(randf_range(-0.8, 0.8), randf_range(1.2, 2.6), -0.03)
	_leaf_to[index] = meets
	_leaf_from[index] = meets + Vector3(randf_range(-1.0, 0.2), randf_range(0.1, 0.5), -1.9)
	_leaf_time[index] = 0.0


## Leaves fly in, meet the film, and slide down it to the sill.
func _move_leaves(delta: float) -> void:
	for index: int in _leaf_time.size():
		if _leaf_time[index] < 0.0:
			continue
		var leaf: Node3D = _leaves.get_child(index) as Node3D
		var before: float = _leaf_time[index]
		var time: float = before + delta
		_leaf_time[index] = time
		var meets: Vector3 = _leaf_to[index]
		if time < LEAF_FLIGHT:
			leaf.position = _leaf_from[index].lerp(meets, time / LEAF_FLIGHT)
			leaf.rotation = Vector3(time * 5.0, time * 3.0, index)
			leaf.scale = Vector3.ONE * smoothstep(0.0, 0.25, time)
		else:
			if before < LEAF_FLIGHT:
				touch(to_global(meets), 0.45)
			var slid: float = time - LEAF_FLIGHT
			var height: float = meets.y - LEAF_FALL * slid * smoothstep(0.0, 0.8, slid)
			leaf.position = Vector3(meets.x + sin(slid * 3.1 + index) * 0.05, height, meets.z)
			# Flat against the film.
			leaf.rotation = Vector3(PI / 2.0, 0.0, 0.0) + Vector3(0.0, sin(slid * 2.3 + index) * 0.7, 0.0)
			leaf.scale = Vector3.ONE * clampf(height / 0.12, 0.0, 1.0)
			if height < 0.01 or not up:
				_leaf_time[index] = -1.0
		leaf.visible = _leaf_time[index] >= 0.0


func _hear(hush: float) -> void:
	_muffle(OUTSIDE_BUS, HUSHED_DB * hush, OPEN_HZ * pow(HUSHED_HZ / OPEN_HZ, hush), hush > 0.001)
	_muffle(THUNDER_BUS, RUMBLE_DB * hush, OPEN_HZ * pow(RUMBLE_HZ / OPEN_HZ, hush), hush > 0.001)


## The low-pass filter is the first effect of both buses, in default_bus_layout.tres.
func _muffle(bus: StringName, db: float, cutoff: float, filtered: bool) -> void:
	var index: int = AudioServer.get_bus_index(bus)
	AudioServer.set_bus_volume_db(index, db)
	(AudioServer.get_bus_effect(index, 0) as AudioEffectFilter).cutoff_hz = cutoff
	if AudioServer.is_bus_effect_enabled(index, 0) != filtered:
		AudioServer.set_bus_effect_enabled(index, 0, filtered)


func _show(eye: Vector3) -> void:
	_film.visible = _rim > 0.001 or _spread > 0.0 and _burst < 1.0
	if _film.visible:
		_material.set_shader_parameter("spread", _spread)
		_material.set_shader_parameter("burst", _burst)
		_material.set_shader_parameter("traced", _traced)
		_material.set_shader_parameter("rim", _rim)
		_material.set_shader_parameter("touches", _touches)
		_material.set_shader_parameter("rain", Climate.air.rain)
		var nearness: float = smoothstep(1.3, 0.15, absf(eye.z)) * smoothstep(1.7, 1.0, absf(eye.x))
		_material.set_shader_parameter("visitor", Vector3(eye.x, eye.y * 0.65, nearness))
	var count: int = _runes.get_child_count()
	for index: int in count:
		var lit: float = smoothstep(0.0, 0.06, _traced - float(index) / count) * _rim / RESTING_RIM * RESTING_RUNES
		(_runes.get_child(index) as GeometryInstance3D).set_instance_shader_parameter("power", lit)
	_stone.set_instance_shader_parameter("power", maxf(_stone_glow, _rim))

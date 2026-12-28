extends Node
## Runs one trip at a time: it builds up, peaks and fades into an afterglow.
## Everything that shows a trip reads Trips.amount() with the name of an effect.
##
## Effects: shrink, fungi, cosmos, stardust, breathing, faces, humming, geometry, trails, flow,
##   ripples, color_shift, warp, softness, sway, echo, warble, breakthrough.

enum Stage { NONE, BUILD, PEAK, AFTERGLOW, SOBERING }

const DATA_DIR: String = "res://trips/data"
const SOBER_SECONDS: float = 2.0
## The peak comes in slow waves, so it never feels like a fixed filter.
const WAVE_SECONDS: float = 45.0
const WAVE_DEPTH: float = 0.18
const MOST_BEHIND: float = 0.15
const KEPT_LINE: String = "The Moon Caps are done. Your size is being kept for you at the door."
## Effects that shaders read as global uniforms called trip_<name>.
const SHADER_EFFECTS: Array[StringName] = [&"cosmos", &"breathing", &"geometry", &"flow", &"ripples"]

var all: Array[TripData] = []
var current: TripData
var stage: Stage = Stage.NONE
## How strong the trip is right now, and how much afterglow there is, from 0 to 1.
var strength: float = 0.0
var afterglow: float = 0.0
## Where a trip taken together leads, as Breakthrough.make_plan() has it. Empty when alone.
var shared_plan: Dictionary = {}
## Somebody small is where they have to stay small, whatever happens to the trip: in the small
## house and the club. Set by props/mouse_club.gd.
var keep_small: bool = false:
	set(value):
		if keep_small == value:
			return
		keep_small = value
		if not value and _held_line:
			Events.remarked.emit(_held_line)
			_held_line = ""

## Seconds into the current stage.
var _elapsed: float = 0.0
var _fade_from: float = 0.0
var _glow_from: float = 0.0
var _lines_said: int = 0
var _peak_reached: float = 0.0
## When a trip that several share began, in milliseconds, or 0. A computer that hangs for a
## moment catches up with the others.
var _together_since: int = 0
## What there is to say about growing back, until one does.
var _held_line: String = ""


func _ready() -> void:
	for file: String in ResourceLoader.list_directory(DATA_DIR):
		all.append(load(DATA_DIR.path_join(file)) as TripData)
	Events.sober_requested.connect(_on_sober_requested)
	Events.slow_changes_skipped.connect(skip_stage)


func _notification(what: int) -> void:
	if what == NOTIFICATION_UNPAUSED:
		# Nobody else is here any more, or nothing could have paused.
		_together_since = 0


func _process(delta: float) -> void:
	if stage == Stage.NONE:
		return
	_elapsed += delta
	_keep_together()
	match stage:
		Stage.BUILD:
			strength = smoothstep(0.0, 1.0, _elapsed / current.build_seconds)
			if _elapsed >= current.build_seconds:
				_enter(Stage.PEAK)
				Events.trip_peaked.emit(current)
		Stage.PEAK:
			strength = 1.0 - WAVE_DEPTH * (0.5 - 0.5 * cos(_elapsed / WAVE_SECONDS * TAU))
			if _elapsed >= current.peak_seconds:
				_enter(Stage.AFTERGLOW)
		Stage.AFTERGLOW:
			var along: float = _elapsed / current.afterglow_seconds
			strength = _fade_from * (1.0 - smoothstep(0.0, 0.7, along))
			afterglow = smoothstep(0.0, 0.4, along) * (1.0 - smoothstep(0.75, 1.0, along))
			if along >= 1.0:
				_finish()
		Stage.SOBERING:
			var left: float = 1.0 - smoothstep(0.0, 1.0, _elapsed / SOBER_SECONDS)
			strength = _fade_from * left
			afterglow = _glow_from * left
			if _elapsed >= SOBER_SECONDS:
				_finish()
	_update_shaders()
	if stage == Stage.PEAK or stage == Stage.AFTERGLOW:
		_speak()


func is_active() -> bool:
	return stage != Stage.NONE


## Strength of one effect right now, from 0 to 1, including the player's setting.
func amount(effect: StringName) -> float:
	if keep_small and effect == &"shrink":
		return 1.0
	if not current:
		return 0.0
	var peak: float = current.effects.get(effect, 0.0)
	return peak * strength * Settings.trip_intensity


## Whether the trip going on now takes no notice of the bell.
func outlasts_bell() -> bool:
	return current != null and current.outlasts_bell


## How far the peak has come, from 0 before it to 1 after it.
func peak_progress() -> float:
	match stage:
		Stage.PEAK:
			_peak_reached = clampf(_elapsed / current.peak_seconds, 0.0, 1.0)
		Stage.AFTERGLOW:
			_peak_reached = 1.0
	return _peak_reached


## Whether there is room for this trip. If not, says why.
func offer(trip: TripData) -> bool:
	if not is_active():
		return true
	Events.remarked.emit(trip.refusals.pick_random())
	Events.happened.emit(&"trip_refused")
	return false


func begin(trip: TripData, plan: Dictionary = {}, together: bool = false) -> void:
	current = trip
	shared_plan = plan
	_together_since = Time.get_ticks_msec() if together else 0
	strength = 0.0
	afterglow = 0.0
	_lines_said = 0
	_peak_reached = 0.0
	_enter(Stage.BUILD)
	Events.trip_started.emit(trip)


## Seconds since it was swallowed.
func seconds_in() -> float:
	match stage:
		Stage.PEAK:
			return current.build_seconds + _elapsed
		Stage.AFTERGLOW:
			return current.build_seconds + current.peak_seconds + _elapsed
	return _elapsed


func _keep_together() -> void:
	if _together_since == 0 or stage == Stage.SOBERING:
		return
	var behind: float = (Time.get_ticks_msec() - _together_since) / 1000.0 - seconds_in()
	if behind > MOST_BEHIND:
		_elapsed += behind


## Over at once, without a word: another room begins.
func start_over() -> void:
	stage = Stage.NONE
	strength = 0.0
	afterglow = 0.0
	current = null
	_held_line = ""
	keep_small = false
	_update_shaders()


## Debug: jumps to the end of the current stage.
func skip_stage() -> void:
	_together_since = 0
	match stage:
		Stage.BUILD:
			_elapsed = current.build_seconds
		Stage.PEAK:
			_elapsed = current.peak_seconds
		Stage.AFTERGLOW:
			_elapsed = current.afterglow_seconds


func _enter(next: Stage) -> void:
	stage = next
	_elapsed = 0.0
	_fade_from = strength


func _on_sober_requested() -> void:
	if stage == Stage.NONE or stage == Stage.SOBERING or outlasts_bell():
		return
	_glow_from = afterglow
	_enter(Stage.SOBERING)


func _finish() -> void:
	var ended: TripData = current
	var sobered: bool = stage == Stage.SOBERING
	stage = Stage.NONE
	strength = 0.0
	afterglow = 0.0
	current = null
	_update_shaders()
	Events.trip_ended.emit(ended)
	if keep_small and ended.effects.has(&"shrink"):
		_held_line = ended.end_line
		Events.remarked.emit(KEPT_LINE)
		Events.happened.emit(&"size_kept")
	elif not sobered:
		Events.remarked.emit(ended.end_line)


func _speak() -> void:
	if _lines_said >= current.lines.size():
		return
	var since_build: float = _elapsed + (current.peak_seconds if stage == Stage.AFTERGLOW else 0.0)
	var span: float = current.peak_seconds + current.afterglow_seconds * 0.5
	if since_build >= span * (_lines_said + 0.12) / current.lines.size():
		Events.remarked.emit(current.lines[_lines_said])
		_lines_said += 1


func _update_shaders() -> void:
	for effect: StringName in SHADER_EFFECTS:
		RenderingServer.global_shader_parameter_set(StringName("trip_%s" % effect), amount(effect))

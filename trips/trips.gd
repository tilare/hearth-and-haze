extends Node
## Runs one trip at a time: it builds up, peaks and fades into an afterglow.
## Everything that shows a trip reads Trips.amount() with the name of an effect.
##
## Effects: alive (surfaces drift and grow patterns), vivid, depth, grove (the room goes back to forest), cosmos, stardust, breathing, faces, humming, geometry, trails, flow,
##   ripples, color_shift, warp, softness, sway, echo, warble, breakthrough, halo, swell, warmth.
## `shrink` belongs to no trip: it follows `small`, whatever the trip and however weak it is set.

enum Stage { NONE, BUILD, PEAK, AFTERGLOW, SOBERING }

const DATA_DIR: String = "res://trips/data"
const SOBER_SECONDS: float = 2.0
## The peak comes in slow waves, so it never feels like a fixed filter.
const WAVE_SECONDS: float = 45.0
const WAVE_DEPTH: float = 0.18
## Strength of `cosmos` at which there is no roof any more. Also in trips/reality.gdshaderinc.
const WIDE_OPEN: float = 0.8
## Between which shares of the peak the land breaks apart, and comes together again.
const ISLANDS_COME: Vector2 = Vector2(0.10, 0.24)
const ISLANDS_GO: Vector2 = Vector2(0.80, 0.92)
const MOST_BEHIND: float = 0.15
## The parts of a wave (TripData.wave_rest) in which it rises and falls.
const WAVE_RISE: float = 0.32
const WAVE_FALL: float = 0.45
## How long the bite of the odd mushroom takes, and when in the afterglow it stops working.
const SHRINK_SECONDS: float = 3.0
const GROWS_AT: float = 0.4
## The trip on which one can become small.
const SHRINKING: StringName = &"wisecaps"
const KEPT_LINE: String = "The Wisecaps are done. Your size is being kept for you at the door."
## Effects that shaders read as global uniforms called trip_<name>.
const SHADER_EFFECTS: Array[StringName] = [&"cosmos", &"breathing", &"geometry", &"flow", &"ripples"]

var all: Array[TripData] = []
var current: TripData
var stage: Stage = Stage.NONE
## How strong the trip is right now, and how much afterglow there is, from 0 to 1.
var strength: float = 0.0
var afterglow: float = 0.0
## How high the present wave stands, from 0 to 1, for trips that rest between them.
var wave: float = 0.0
## Where a trip taken together leads, as Breakthrough.make_plan() has it. Empty when alone.
var shared_plan: Dictionary = {}
## The player ate the odd mushroom (trips/odd_cap.gd) and is small until eating of it again, or
## until the trip wears off.
var small: bool = false:
	set(value):
		if small != value:
			small = value
			Codex.set_state(&"small", value)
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
var _build_seconds: float = 0.0
## When the last wave began and will end, and when the next is due, in seconds of the peak.
var _wave_from: float = 0.0
var _wave_to: float = 0.0
var _wave_due: float = INF
var _fade_from: float = 0.0
var _glow_from: float = 0.0
var _shrunk: float = 0.0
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
	_shrunk = move_toward(_shrunk, 1.0 if small else 0.0, delta / SHRINK_SECONDS)
	_keep_together()
	match stage:
		Stage.BUILD:
			var risen: float = smoothstep(0.0, 1.0, _elapsed / _build_seconds)
			strength = lerpf(_fade_from, 1.0, risen)
			afterglow = _glow_from * (1.0 - risen)
			wave = strength if current.wave_rest > 0.0 else 0.0
			if _elapsed >= _build_seconds:
				_enter(Stage.PEAK)
				_begin_waves()
				Events.trip_peaked.emit(current)
		Stage.PEAK:
			if current.wave_rest > 0.0:
				_roll_waves()
				strength = lerpf(current.wave_rest, 1.0, wave)
			else:
				strength = 1.0 - WAVE_DEPTH * (0.5 - 0.5 * cos(_elapsed / WAVE_SECONDS * TAU))
			if _elapsed >= current.peak_seconds:
				_enter(Stage.AFTERGLOW)
		Stage.AFTERGLOW:
			var along: float = _elapsed / current.afterglow_seconds
			strength = _fade_from * (1.0 - smoothstep(0.0, 0.7, along))
			wave = minf(wave, strength)
			if is_growing_back():
				small = false
			afterglow = smoothstep(0.0, 0.4, along) * (1.0 - smoothstep(0.75, 1.0, along))
			if along >= 1.0:
				_finish()
		Stage.SOBERING:
			var left: float = 1.0 - smoothstep(0.0, 1.0, _elapsed / SOBER_SECONDS)
			strength = _fade_from * left
			wave = minf(wave, strength)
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
	if effect == &"shrink":
		return 1.0 if keep_small else _shrunk
	if not current:
		return 0.0
	var peak: float = current.effects.get(effect, 0.0)
	return peak * strength * Settings.trip_intensity


## How far Star Tincture has opened roof and sky: all the way from a little below its full strength
## on, so that nothing comes back while it only takes a breath.
func opened() -> float:
	return minf(amount(&"cosmos") / WIDE_OPEN, 1.0)


## How far the land has broken into islands: only at the peak of Star Tincture, and whole again
## before it ends. By the clock of the trip, so it is the same for everybody on it together.
func islands() -> float:
	if amount(&"cosmos") <= 0.0:
		return 0.0
	var along: float = peak_progress()
	return smoothstep(ISLANDS_COME.x, ISLANDS_COME.y, along) * (1.0 - smoothstep(ISLANDS_GO.x, ISLANDS_GO.y, along)) * opened()


## How far the room has gone back to forest. It grows once and stays, however the waves go.
func grown() -> float:
	if not current or not current.effects.has(&"grove"):
		return 0.0
	var full: float = current.wave_rest if current.wave_rest > 0.0 else 1.0
	return minf(strength / full, 1.0) * minf(Settings.trip_intensity, 1.0)


## So late in the trip that nobody can be small any more.
func is_growing_back() -> bool:
	return stage == Stage.AFTERGLOW and _elapsed >= current.afterglow_seconds * GROWS_AT


## Debug and F1: small at once, on a trip that allows it.
func make_small() -> void:
	small = true
	_shrunk = 1.0


## Whether this trip was begun together with others.
func is_together() -> bool:
	return _together_since != 0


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
	if not is_active() or takes_over(trip) or is_again(trip):
		return true
	Events.remarked.emit(trip.refusals.pick_random())
	Events.happened.emit(&"trip_refused")
	return false


## Whether this one takes the place of the trip that is going on.
func takes_over(trip: TripData) -> bool:
	return is_active() and stage != Stage.SOBERING and current.id in trip.takes_over


## Whether it wears off and may be taken again, to climb back up from where one is.
func is_again(trip: TripData) -> bool:
	return stage == Stage.AFTERGLOW and current == trip and trip.again_seconds > 0.0


func begin(trip: TripData, plan: Dictionary = {}, together: bool = false) -> void:
	if is_again(trip):
		_build_seconds = trip.again_seconds
		_glow_from = afterglow
		_together_since = 0
		_enter(Stage.BUILD)
		Events.trip_started.emit(trip)
		return
	if is_active() and current != trip:
		_replace()
	current = trip
	_build_seconds = trip.build_seconds
	_glow_from = 0.0
	wave = 0.0
	shared_plan = plan
	_together_since = Time.get_ticks_msec() if together else 0
	strength = 0.0
	afterglow = 0.0
	_lines_said = 0
	_peak_reached = 0.0
	_enter(Stage.BUILD)
	Events.trip_started.emit(trip)


## The trip that is going on ends, because another takes its place.
func _replace() -> void:
	var ended: TripData = current
	stage = Stage.NONE
	strength = 0.0
	current = null
	Events.trip_ended.emit(ended)
	if keep_small and ended.id == SHRINKING:
		_held_line = ended.end_line
	_grow_back()


## Something nice happened: the next wave comes now, or as soon as the last one is long enough ago.
func hurry_wave() -> void:
	if stage == Stage.PEAK and current.wave_rest > 0.0 and _elapsed > _wave_to:
		_wave_due = minf(_wave_due, maxf(_elapsed, _wave_to + current.wave_gap))


## The trip opens at its strongest, so the first wave is already falling.
func _begin_waves() -> void:
	if current.wave_rest <= 0.0:
		return
	var lasts: float = randf_range(current.wave_seconds.x, current.wave_seconds.y)
	_wave_from = -lasts * WAVE_RISE
	_wave_to = _wave_from + lasts
	_wave_due = current.wave_every


func _roll_waves() -> void:
	if _elapsed >= _wave_due:
		_wave_from = _elapsed
		_wave_to = _elapsed + randf_range(current.wave_seconds.x, current.wave_seconds.y)
		_wave_due = _elapsed + current.wave_every
	var along: float = clampf(inverse_lerp(_wave_from, _wave_to, _elapsed), 0.0, 1.0)
	wave = smoothstep(0.0, WAVE_RISE, along) * (1.0 - smoothstep(1.0 - WAVE_FALL, 1.0, along))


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
	wave = 0.0
	current = null
	_held_line = ""
	keep_small = false
	_grow_back()
	_update_shaders()


## The size follows by itself, at the pace of player/player.gd.
func _grow_back() -> void:
	small = false
	_shrunk = 0.0


## Debug: jumps to the end of the current stage.
func skip_stage() -> void:
	_together_since = 0
	match stage:
		Stage.BUILD:
			_elapsed = _build_seconds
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
	small = false
	_enter(Stage.SOBERING)


func _finish() -> void:
	var ended: TripData = current
	var sobered: bool = stage == Stage.SOBERING
	stage = Stage.NONE
	strength = 0.0
	afterglow = 0.0
	wave = 0.0
	current = null
	_update_shaders()
	Events.trip_ended.emit(ended)
	_grow_back()
	if keep_small and ended.id == SHRINKING:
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
	RenderingServer.global_shader_parameter_set(&"trip_islands", islands())

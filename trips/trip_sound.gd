class_name TripSound
extends Node
## The trip's own hum, and what it does to every other sound: echo and warble, or a deeper, fuller
## bass and, while it wears off, softer edges.

const FADE_DB: float = 24.0
const SILENT_DB: float = -60.0
## Leaves room for a record.
const DUCK_DB: float = -9.0
const ONSET_DB: float = -13.0
## By how much the bass is lifted between and in the waves, and up to which pitch.
const DEEPER: Vector2 = Vector2(3.0, 5.0)
const BASS_BELOW: float = 130.0
## The highest tones that are left in the middle of the afterglow.
const SOFTEST: float = 3800.0
const CLEAR: float = 20000.0
const SOFTENED: Array[StringName] = [&"Music", &"Effects"]
const BUSES: Array[StringName] = [&"Music", &"Effects", &"Voices"]

var _echoes: Array[AudioEffectReverb] = []
var _warbles: Array[AudioEffectPhaser] = []
var _music: bool = false
var _applied: bool = true
var _bass: AudioEffectLowShelfFilter = AudioEffectLowShelfFilter.new()
var _softeners: Array[AudioEffectLowPassFilter] = []
var _deep: bool = true
var _soft: bool = true
var _onset: AudioStreamPlayer = AudioStreamPlayer.new()

@onready var _drone: AudioStreamPlayer = $Drone


func _ready() -> void:
	_drone.volume_db = SILENT_DB
	_onset.bus = _drone.bus
	add_child(_onset)
	for bus: StringName in BUSES:
		var echo: AudioEffectReverb = AudioEffectReverb.new()
		echo.room_size = 0.88
		echo.damping = 0.35
		echo.hipass = 0.12
		var warble: AudioEffectPhaser = AudioEffectPhaser.new()
		warble.rate_hz = 0.13
		warble.feedback = 0.35
		var index: int = AudioServer.get_bus_index(bus)
		AudioServer.add_bus_effect(index, warble)
		AudioServer.add_bus_effect(index, echo)
		_warbles.append(warble)
		_echoes.append(echo)
	_bass.cutoff_hz = BASS_BELOW
	_bass.resonance = 0.4
	AudioServer.add_bus_effect(AudioServer.get_bus_index(&"Music"), _bass)
	for bus: StringName in SOFTENED:
		_softeners.append(AudioEffectLowPassFilter.new())
		_softeners[-1].resonance = 0.3
		AudioServer.add_bus_effect(AudioServer.get_bus_index(bus), _softeners[-1])
	Events.trip_started.connect(_on_trip_started)
	Events.record_started.connect(func(_record: RecordData) -> void: _music = true)
	Events.record_stopped.connect(func() -> void: _music = false)


func _process(delta: float) -> void:
	_update_buses()
	var goal: float = SILENT_DB
	if Trips.current and Trips.strength > 0.0:
		goal = Trips.current.sound_db + linear_to_db(maxf(Trips.strength * Settings.trip_intensity, 0.001))
		if Trips.current.yields_to_music:
			goal += linear_to_db(maxf(1.0 - MusicPulse.loud, 0.001))
		elif Codex.holds(MouseClub.STATE):
			# The mice bring their own music.
			goal = SILENT_DB
		elif _music:
			goal += DUCK_DB
	# Sobering up must not take longer than the bell.
	var rate: float = FADE_DB * (2.0 if Trips.stage == Trips.Stage.SOBERING else 1.0)
	_drone.volume_db = move_toward(_drone.volume_db, maxf(goal, SILENT_DB), rate * delta)
	if _onset.playing and Trips.stage in [Trips.Stage.SOBERING, Trips.Stage.NONE]:
		_onset.volume_db -= FADE_DB * 1.5 * delta
		if _onset.volume_db <= SILENT_DB:
			_onset.stop()
	if _drone.playing and _drone.volume_db <= SILENT_DB:
		_drone.stop()


func _exit_tree() -> void:
	LanternPicture.deeper = 0.0


func _on_trip_started(trip: TripData) -> void:
	if _drone.playing and _drone.stream == trip.sound:
		return
	_drone.stream = trip.sound
	_drone.volume_db = SILENT_DB
	_drone.play()
	_onset.stream = trip.onset
	_onset.volume_db = ONSET_DB
	if trip.onset:
		_onset.play()


func _update_buses() -> void:
	_update_bass()
	var echo: float = Trips.amount(&"echo")
	var warble: float = Trips.amount(&"warble")
	var active: bool = echo + warble > 0.001
	if active != _applied:
		_applied = active
		for index: int in BUSES.size():
			_set_enabled(BUSES[index], _echoes[index], active)
			_set_enabled(BUSES[index], _warbles[index], active)
	if not active:
		return
	for index: int in BUSES.size():
		_echoes[index].wet = echo * 0.42
		_warbles[index].depth = 0.1 + warble * 0.9


func _update_bass() -> void:
	var full: float = Trips.amount(&"warmth")
	var lift: float = lerpf(DEEPER.x, DEEPER.y, Trips.wave) * smoothstep(0.0, 0.4, full)
	if lift > 0.01 != _deep:
		_deep = not _deep
		_set_enabled(&"Music", _bass, _deep)
	# The filter of the engine lifts by twice as many decibels as it is told to.
	_bass.gain = db_to_linear(lift * 0.5)
	LanternPicture.deeper = lift
	var fades: float = Trips.afterglow * Settings.trip_intensity if Trips.current and Trips.current.effects.has(&"warmth") else 0.0
	if fades > 0.01 != _soft:
		_soft = not _soft
		for index: int in SOFTENED.size():
			_set_enabled(SOFTENED[index], _softeners[index], _soft)
	for softener: AudioEffectLowPassFilter in _softeners:
		softener.cutoff_hz = CLEAR * pow(SOFTEST / CLEAR, fades)


func _set_enabled(bus_name: StringName, effect: AudioEffect, enabled: bool) -> void:
	var bus: int = AudioServer.get_bus_index(bus_name)
	for slot: int in AudioServer.get_bus_effect_count(bus):
		if AudioServer.get_bus_effect(bus, slot) == effect:
			AudioServer.set_bus_effect_enabled(bus, slot, enabled)

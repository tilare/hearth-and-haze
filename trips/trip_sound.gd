class_name TripSound
extends Node
## The trip's own hum, and what it does to every other sound: echo and warble.

const FADE_DB: float = 24.0
const SILENT_DB: float = -60.0
## Leaves room for a record.
const DUCK_DB: float = -9.0
const ONSET_DB: float = -13.0
const BUSES: Array[StringName] = [&"Music", &"Effects", &"Voices"]

var _echoes: Array[AudioEffectReverb] = []
var _warbles: Array[AudioEffectPhaser] = []
var _music: bool = false
var _applied: bool = true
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
	Events.trip_started.connect(_on_trip_started)
	Events.record_started.connect(func(_record: RecordData) -> void: _music = true)
	Events.record_stopped.connect(func() -> void: _music = false)


func _process(delta: float) -> void:
	_update_buses()
	var goal: float = SILENT_DB
	if Trips.current and Trips.strength > 0.0:
		goal = Trips.current.sound_db + linear_to_db(maxf(Trips.strength * Settings.trip_intensity, 0.001))
		if _music:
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


func _on_trip_started(trip: TripData) -> void:
	_drone.stream = trip.sound
	_drone.volume_db = SILENT_DB
	_drone.play()
	_onset.stream = trip.onset
	_onset.volume_db = ONSET_DB
	if trip.onset:
		_onset.play()


func _update_buses() -> void:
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


func _set_enabled(bus_name: StringName, effect: AudioEffect, enabled: bool) -> void:
	var bus: int = AudioServer.get_bus_index(bus_name)
	for slot: int in AudioServer.get_bus_effect_count(bus):
		if AudioServer.get_bus_effect(bus, slot) == effect:
			AudioServer.set_bus_effect_enabled(bus, slot, enabled)

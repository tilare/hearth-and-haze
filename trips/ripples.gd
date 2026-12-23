class_name TripRipples
extends Node
## Makes music visible: every beat sends a ring of light out from the record player,
## and so does every footstep and every note of the lute. Shaders read the rings as ripple_0 to ripple_3.

## Seconds between beats, at least. Keeps the rings calm, whatever the music.
const MIN_GAP: float = 0.7
const BEAT_LIFE: float = 3.4
const STEP_LIFE: float = 1.3
const SPEED: float = 2.3
## Slots 0 to 2 are for music; the last is for footsteps.
const SLOTS: int = 4
const LOW: Vector2 = Vector2(40.0, 260.0)
const HIGH: Vector2 = Vector2(260.0, 4000.0)

## Where the music comes from.
var source: Node3D

var _average: float = 0.0
var _since_beat: float = 0.0
var _next: int = 0
var _centers: Array[Vector2] = []
var _ages: Array[float] = []
var _lives: Array[float] = []


func _ready() -> void:
	for slot: int in SLOTS:
		_centers.append(Vector2.ZERO)
		_ages.append(INF)
		_lives.append(1.0)
	AudioServer.add_bus_effect(AudioServer.get_bus_index(&"Music"), AudioEffectSpectrumAnalyzer.new(), 0)
	Events.stepped.connect(_on_stepped)
	Events.note_played.connect(func(_string: int, from: Vector3) -> void: _on_stepped(from))


func _process(delta: float) -> void:
	if Trips.amount(&"ripples") <= 0.0:
		return
	_listen(delta)
	for slot: int in SLOTS:
		_ages[slot] += delta
		var left: float = clampf(1.0 - _ages[slot] / _lives[slot], 0.0, 1.0)
		var ring: Vector4 = Vector4(_centers[slot].x, _centers[slot].y, minf(_ages[slot], 9.0) * SPEED, left)
		RenderingServer.global_shader_parameter_set(StringName("ripple_%d" % slot), ring)


func _listen(delta: float) -> void:
	_since_beat += delta
	# Looked up every time, because adding any effect to the bus replaces it.
	var spectrum: AudioEffectSpectrumAnalyzerInstance = AudioServer.get_bus_effect_instance(
			AudioServer.get_bus_index(&"Music"), 0) as AudioEffectSpectrumAnalyzerInstance
	var level: float = (spectrum.get_magnitude_for_frequency_range(LOW.x, LOW.y).length()
			+ spectrum.get_magnitude_for_frequency_range(HIGH.x, HIGH.y).length())
	if level > 0.0005 and level > _average * 1.25 and _since_beat > MIN_GAP:
		_since_beat = 0.0
		_send(_next, source.global_position, BEAT_LIFE)
		_next = (_next + 1) % (SLOTS - 1)
	_average = lerpf(_average, level, 1.0 - exp(-3.0 * delta))


func _send(slot: int, from: Vector3, life: float) -> void:
	_centers[slot] = Vector2(from.x, from.z)
	_ages[slot] = 0.0
	_lives[slot] = life


func _on_stepped(place: Vector3) -> void:
	_send(SLOTS - 1, place, STEP_LIFE)

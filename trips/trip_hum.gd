class_name TripHum
extends AudioStreamPlayer3D
## A piece of furniture hums its part in a slow chord during Toad Venom.
## Put one under a prop's Visual.

const CHORD_SECONDS: float = 7.0
## Semitones above the recorded hum: bass, baritone, tenor, alto, soprano.
const CHORDS: Array[Array] = [
	[0, 7, 16, 19, 24], [-3, 4, 12, 19, 24], [-7, 5, 12, 17, 21], [-5, 2, 11, 17, 23],
]
const GLIDE: float = 1.6
const LOUD_DB: float = -15.0
const DUCK_DB: float = -8.0

## Which voice of the chord, from 0 (bass) to 4 (soprano).
@export_range(0, 4) var part: int = 0
## How strong the trip must be before this one joins in.
@export_range(0.0, 0.9) var wakes_at: float = 0.2

var _semitone: float = 0.0
var _music: bool = false


func _ready() -> void:
	Events.record_started.connect(func(_record: RecordData) -> void: _music = true)
	Events.record_stopped.connect(func() -> void: _music = false)


func _process(delta: float) -> void:
	var awake: float = smoothstep(wakes_at, wakes_at + 0.2, Trips.amount(&"humming"))
	if awake <= 0.01:
		if playing:
			stop()
		return
	if not playing:
		_semitone = CHORDS[0][part]
		play(randf() * stream.get_length())
	_sing(delta, awake)


func _sing(delta: float, awake: float) -> void:
	# Clocked by the engine, so that everyone changes chord together.
	var bar: float = Time.get_ticks_msec() * 0.001 / CHORD_SECONDS
	var goal: float = CHORDS[int(bar) % CHORDS.size()][part]
	_semitone = lerpf(_semitone, goal, 1.0 - exp(-GLIDE * 3.0 * delta))
	var voice: float = pow(sin(fposmod(bar + part * 0.13, 1.0) * PI), 0.6)
	pitch_scale = pow(2.0, _semitone / 12.0)
	volume_db = linear_to_db(maxf(voice * awake, 0.001)) + LOUD_DB + (DUCK_DB if _music else 0.0)

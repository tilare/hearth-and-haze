class_name TripFace
extends Node3D
## A face that appears on furniture, watches the player and hums its part in a
## slow chord. Put one under a prop's Visual, looking along +Z.

const CHORD_SECONDS: float = 7.0
## Semitones above the recorded hum: bass, baritone, tenor, alto, soprano.
const CHORDS: Array[Array] = [
	[0, 7, 16, 19, 24], [-3, 4, 12, 19, 24], [-7, 5, 12, 17, 21], [-5, 2, 11, 17, 23],
]
const GLIDE: float = 1.6
const LOUD_DB: float = -15.0
const DUCK_DB: float = -8.0
const PUPIL_REACH: float = 0.45

## Which voice of the chord, from 0 (bass) to 4 (soprano).
@export_range(0, 4) var part: int = 0
## How strong the trip must be before this one wakes up.
@export_range(0.0, 0.9) var wakes_at: float = 0.2

var _time: float = 0.0
var _blink_in: float = 2.0
var _semitone: float = 0.0
var _music: bool = false
var _size: Vector3

@onready var _eyes: Array[Node3D] = [$LeftEye, $RightEye]
@onready var _mouth: Node3D = $Mouth
@onready var _hum: AudioStreamPlayer3D = $Hum


func _ready() -> void:
	_size = scale
	hide()
	Events.record_started.connect(func(_record: RecordData) -> void: _music = true)
	Events.record_stopped.connect(func() -> void: _music = false)


func _process(delta: float) -> void:
	var awake: float = smoothstep(wakes_at, wakes_at + 0.2, Trips.amount(&"faces"))
	if awake <= 0.01:
		if visible:
			hide()
			_hum.stop()
		return
	if not visible:
		show()
		_semitone = CHORDS[0][part]
		_hum.play(randf() * _hum.stream.get_length())
	_time += delta
	scale = _size * awake
	_look(delta)
	_sing(delta, awake)


func _look(delta: float) -> void:
	var toward: Vector3 = to_local(get_viewport().get_camera_3d().global_position).normalized()
	_blink_in -= delta
	if _blink_in < -0.22:
		_blink_in = randf_range(1.8, 6.0)
	var lid: float = absf(_blink_in + 0.11) / 0.11 if _blink_in < 0.0 else 1.0
	for eye: Node3D in _eyes:
		eye.scale.y = maxf(minf(lid, 1.0), 0.08)
		var pupil: Node3D = eye.get_node("Pupil") as Node3D
		var aim: Vector3 = Vector3(toward.x * PUPIL_REACH, toward.y * PUPIL_REACH, 0.0) * 0.05
		pupil.position = pupil.position.lerp(Vector3(aim.x, aim.y, pupil.position.z), 1.0 - exp(-5.0 * delta))


func _sing(delta: float, awake: float) -> void:
	# Clocked by the engine, so that everyone changes chord together.
	var bar: float = Time.get_ticks_msec() * 0.001 / CHORD_SECONDS
	var goal: float = CHORDS[int(bar) % CHORDS.size()][part]
	_semitone = lerpf(_semitone, goal, 1.0 - exp(-GLIDE * 3.0 * delta))
	var voice: float = pow(sin(fposmod(bar + part * 0.13, 1.0) * PI), 0.6)
	_mouth.scale.y = 0.25 + 0.75 * voice + 0.04 * sin(_time * 5.2)
	_mouth.scale.x = 1.0 - 0.3 * voice
	_hum.pitch_scale = pow(2.0, _semitone / 12.0)
	_hum.volume_db = linear_to_db(maxf(voice * awake, 0.001)) + LOUD_DB + (DUCK_DB if _music else 0.0)

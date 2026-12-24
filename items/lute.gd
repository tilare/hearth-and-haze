class_name Lute
extends HeldItem
## Keys 1 to 8 pluck its strings, and clicking strums a chord. Certain phrases,
## followed by a moment of silence, are melodies the room remembers.

const MELODIES_DIR: String = "res://lute/melodies"
const STRINGS: int = 8
## Strings of each chord, played in turn. All of them fit all of the others.
const CHORDS: Array[Array] = [[0, 1, 3, 5], [1, 3, 4, 6], [0, 2, 5, 7], [1, 2, 4, 6]]
const STRUM_GAP: float = 0.045
const STRUM_SOFTNESS_DB: float = -5.0
## Silence that ends a phrase, and silence after which it is forgotten.
const PHRASE_END: float = 0.8
const FORGET_AFTER: float = 4.0
const MEMORY: int = 16
## The lute sinks out of the way this long after the last note.
const LOWER_AFTER: float = 3.5
const JAM_NOTES: int = 12
const RING_SECONDS: float = 1.1
const GLOW: float = 2.6
const SWING: float = 0.0022
## How far the left hand travels along the neck, and how far the right one reaches.
const NECK_TRAVEL: float = 0.15
const PLUCK_DEPTH: float = 0.013
const NOTE_COLORS: Array[Color] = [
	Color("7d6cff"), Color("5f9bff"), Color("4fd8d2"), Color("6fe08a"),
	Color("e6e06a"), Color("ffb85a"), Color("ff8468"), Color("ff82c4"),
]

## The sound of each string, lowest first.
@export var notes: Array[AudioStream] = []

var melodies: Array[MelodyData] = []

var _heard: PackedInt32Array = PackedInt32Array()
var _silence: float = INF
## Whether the notes so far were already compared with the melodies.
var _judged: bool = true
## Melodies played since the lute was picked up.
var _played: Dictionary[StringName, bool] = {}
var _jammed: int = 0
var _chord: int = 0
## How strongly each string rings, from 0 to 1.
var _ringing: PackedFloat32Array = PackedFloat32Array()
var _strings: Array[MeshInstance3D] = []
var _rests: Array[Vector3] = []
var _time: float = 0.0
var _pluck: float = 0.0
var _last_string: int = 3

@onready var _sound: AudioStreamPlayer3D = %Sound
@onready var _motes: NoteMotes = %Motes
@onready var _right: Node3D = %RightHand
@onready var _left: Node3D = %LeftHand
@onready var _right_rest: Vector3 = _right.position
@onready var _left_rest: Vector3 = _left.position


func _ready() -> void:
	for file: String in ResourceLoader.list_directory(MELODIES_DIR):
		melodies.append(load(MELODIES_DIR.path_join(file)) as MelodyData)
	_ringing.resize(STRINGS)
	for child: Node in %Strings.get_children():
		var string: MeshInstance3D = child as MeshInstance3D
		# Each string glows by itself.
		var material: ShaderMaterial = string.material_override.duplicate() as ShaderMaterial
		material.set_shader_parameter("emission", NOTE_COLORS[_strings.size()])
		string.material_override = material
		_strings.append(string)
		_rests.append(string.position)


func _process(delta: float) -> void:
	super(delta)
	_time += delta
	for index: int in STRINGS:
		_shake(index, delta)


func set_held(value: bool) -> void:
	super(value)
	_heard.clear()
	_judged = true
	_silence = INF
	_played.clear()
	_jammed = 0


func handle_key(event: InputEventKey) -> void:
	if not event.pressed or event.echo:
		return
	var string: int = event.physical_keycode - KEY_1
	if string < 0 or string >= STRINGS:
		string = event.physical_keycode - KEY_KP_1
	if string >= 0 and string < STRINGS:
		play(string)


## Strums the next chord. Pretty, but nobody ever called it a melody.
func use() -> void:
	super()
	_heard.clear()
	_judged = true
	var chord: Array = CHORDS[_chord]
	_chord = (_chord + 1) % CHORDS.size()
	for index: int in chord.size():
		var string: int = chord[index]
		if index == 0:
			_sound_string(string, STRUM_SOFTNESS_DB)
		else:
			get_tree().create_timer(STRUM_GAP * index, false).timeout.connect(
					_sound_string.bind(string, STRUM_SOFTNESS_DB))


## Plucks a string, counted from 0.
func play(string: int) -> void:
	if not held:
		return
	if _silence > FORGET_AFTER:
		_heard.clear()
	_sound_string(string)
	_heard.append(string + 1)
	if _heard.size() > MEMORY:
		_heard.remove_at(0)
	_judged = false
	_count_along()


func _puppet_process(delta: float) -> void:
	_move_hands(delta)


func _held_process(delta: float) -> void:
	_silence += delta
	raised = _silence < LOWER_AFTER
	if not _judged and _silence > PHRASE_END:
		_judged = true
		_judge()
	_move_hands(delta)


func _sound_string(string: int, volume_db: float = 0.0) -> void:
	if not held:
		return
	ring(string, volume_db)
	Party.shown.note(string, volume_db)


## Also in the hands of another wizard.
func ring(string: int, volume_db: float) -> void:
	if not _sound.playing:
		_sound.play()
	var strings: AudioStreamPlaybackPolyphonic = _sound.get_stream_playback() as AudioStreamPlaybackPolyphonic
	strings.play_stream(notes[string], 0.0, volume_db + randf_range(-1.5, 0.0), randf_range(0.998, 1.002))
	_silence = 0.0
	_ringing[string] = 1.0
	_last_string = string
	_pluck = 1.0
	# From where the finger was, near the rose.
	var from: Vector3 = _strings[string].to_global(Vector3(0.0, -0.19, 0.01))
	var drift: Vector3 = global_basis.z.normalized() * 0.22 + Vector3(randf_range(-0.08, 0.08), 0.12, 0.0)
	_motes.release(from, drift, NOTE_COLORS[string])
	Events.note_played.emit(string, from)


## Playing along with a record.
func _count_along() -> void:
	if not Codex.holds(&"music"):
		_jammed = 0
		return
	_jammed += 1
	if _jammed == JAM_NOTES:
		Events.happened.emit(&"jam")


func _judge() -> void:
	for melody: MelodyData in melodies:
		if melody.ends(_heard):
			_heard.clear()
			_perform(melody)
			return


func _perform(melody: MelodyData) -> void:
	if not melody.needs.all(Codex.holds):
		Events.remarked.emit(melody.refusal)
		return
	Events.remarked.emit(melody.remark)
	Events.melody_played.emit(melody)
	Events.happened.emit(melody.moment())
	_played[melody.id] = true
	if _played.size() == melodies.size():
		_played.clear()
		Events.happened.emit(&"recital")


func _shake(index: int, delta: float) -> void:
	if _ringing[index] <= 0.0:
		return
	_ringing[index] = maxf(_ringing[index] - delta / RING_SECONDS, 0.0)
	var strength: float = _ringing[index] * _ringing[index]
	_strings[index].position = _rests[index] + Vector3(sin(_time * 130.0 + index) * SWING * strength, 0.0, 0.0)
	(_strings[index].material_override as ShaderMaterial).set_shader_parameter("emission_energy", GLOW * strength)


func _move_hands(delta: float) -> void:
	_pluck = move_toward(_pluck, 0.0, delta * 5.5)
	var weight: float = 1.0 - exp(-16.0 * delta)
	var across: float = _rests[_last_string].x - _rests[3].x
	# Lifts off the strings and drops back as a finger pulls through.
	var reach: Vector3 = Vector3(across, 0.0, sin(_pluck * PI) * PLUCK_DEPTH)
	_right.position = _right.position.lerp(_right_rest + reach, weight)
	var along: float = -NECK_TRAVEL * float(_last_string) / (STRINGS - 1)
	_left.position = _left.position.lerp(_left_rest + Vector3(0.0, along, 0.0), 1.0 - exp(-9.0 * delta))

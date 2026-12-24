class_name Crystals
extends Node3D
## Eight crystals in a bed of pebbles, tuned like the strings of the lute. A touch makes one ring,
## the lute makes them all ring along, and they grow a little for the attention.

const GROWN_KEY: String = "crystals_grown"
const GROWTH_PER_RING: float = 0.004
const SMALL: float = 1.2
const LARGE: float = 1.5
const FADE_SECONDS: float = 2.6
## Halftones above the first, as on the lute.
const TUNING: Array[int] = [0, 3, 5, 7, 10, 12, 15, 17]
const PIXELS_PER_STEP: float = 90.0
const TEXTS: Array[String] = [
	"Dusk quartz. Hums when nobody owes it anything.",
	"Bog emerald. Technically the bog still owns it.",
	"Slow amber. The fly inside is only taking its time.",
	"Tidewater. Its tone rises and falls with the moon, or so it claims.",
	"Rosewake. Found under a pillow. Not The Wizard's pillow.",
	"Moss agate. Grew two rings last year and wants that known.",
	"Honest citrine. Will not flatter you.",
	"Star splinter. The smallest one, and the loudest opinion.",
]

var chosen: int = 0
var grown: float = 0.0

var _ringing: PackedFloat32Array = []
var _pointed: float = 0.0
## Its own notes come back through Events.
var _is_ringing_itself: bool = false

@onready var _lean: LeanIn = $LeanIn
@onready var _sound: AudioStreamPlayer3D = %Ring
@onready var _crystals: Array[Node] = %Row.get_children()


func _ready() -> void:
	_ringing.resize(_crystals.size())
	grown = clampf(float(Progress.recall(GROWN_KEY, 0.0)), 0.0, 1.0)
	Progress.saving.connect(func() -> void: Progress.remember(GROWN_KEY, grown))
	_lean.entered.connect(_describe)
	_lean.left.connect(_mark)
	_lean.wheel_turned.connect(choose)
	_lean.side_pressed.connect(choose)
	_lean.looked.connect(_point)
	_lean.confirmed.connect(func() -> void: Party.room.ask(self, &"ring", [chosen]))
	Party.room.share(self, {&"ring": [TYPE_INT]})
	Events.note_played.connect(_on_note_played)
	_mark()
	_grow()


func _process(delta: float) -> void:
	for index: int in _crystals.size():
		if _ringing[index] > 0.0:
			_ringing[index] = move_toward(_ringing[index], 0.0, delta / FADE_SECONDS)
			(_crystals[index] as MeshInstance3D).set_instance_shader_parameter(&"ringing", _ringing[index] * _ringing[index])


func perform(_action: StringName, args: Array, mine: bool) -> void:
	var index: int = clampi(args[0] as int, 0, _crystals.size() - 1)
	_ring(index, 1.0)
	grown = minf(grown + GROWTH_PER_RING, 1.0)
	_grow()
	_is_ringing_itself = true
	Events.note_played.emit(index, (_crystals[index] as Node3D).global_position)
	_is_ringing_itself = false
	if mine:
		Events.happened.emit(&"crystal_rung")


## Goes along the row, and stops at its ends.
func choose(step: int) -> void:
	var next: int = clampi(chosen + step, 0, _crystals.size() - 1)
	if next != chosen:
		chosen = next
		_describe()


func _point(motion: Vector2) -> void:
	_pointed += motion.x * Settings.mouse_sensitivity
	while absf(_pointed) >= PIXELS_PER_STEP:
		choose(int(signf(_pointed)))
		_pointed -= PIXELS_PER_STEP * signf(_pointed)


func _on_note_played(string: int, _from: Vector3) -> void:
	if not _is_ringing_itself and string >= 0 and string < _crystals.size():
		# What the lute plays, the crystal of the same tone cannot help repeating.
		_ring(string, 0.55)


func _ring(index: int, strength: float) -> void:
	_ringing[index] = maxf(_ringing[index], strength)
	if not _sound.playing:
		_sound.play()
	var voices: AudioStreamPlaybackPolyphonic = _sound.get_stream_playback() as AudioStreamPlaybackPolyphonic
	voices.play_stream(preload("res://assets/audio/effects/crystal_ring.wav"), 0.0, linear_to_db(strength * strength), pow(2.0, TUNING[index] / 12.0))


func _grow() -> void:
	for crystal: Node in _crystals:
		(crystal as Node3D).scale = Vector3.ONE * lerpf(SMALL, LARGE, grown)


func _describe() -> void:
	_mark()
	if _lean.active:
		Events.lean_described.emit(TEXTS[chosen])


func _mark() -> void:
	for index: int in _crystals.size():
		(_crystals[index] as MeshInstance3D).set_instance_shader_parameter(&"chosen", 1.0 if _lean.active and index == chosen else 0.0)

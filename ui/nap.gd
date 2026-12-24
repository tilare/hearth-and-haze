class_name Nap
extends CanvasLayer
## The Song of the Unfinished Nap: the eyes close, the afternoon moves on without
## the player, and something falls over to end it.

const CLOSE_SECONDS: float = 1.7
const ASLEEP_SECONDS: float = 1.7
const OPEN_SECONDS: float = 0.9
## Part of a day that goes missing.
const MISSED: float = 0.06

const LINES: Array[String] = [
	"A small thud. You were only resting your eyes. So was the afternoon.",
	"Thud. You wake with the lute in your arms and an hour missing.",
	"Something fell over. It was, on closer inspection, the last hour.",
]

var _asleep: bool = false

@onready var _lids: ColorRect = %Lids
@onready var _material: ShaderMaterial = _lids.material
@onready var _thud: AudioStreamPlayer = %Thud


func _ready() -> void:
	hide()
	Events.melody_played.connect(_on_melody_played)


func _on_melody_played(melody: MelodyData) -> void:
	if melody.id != &"unfinished_nap" or _asleep or Party.shown.is_echo:
		return
	_asleep = true
	_show_lids(0.0)
	show()
	var nap: Tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	# Heavy, not quite, and then heavier.
	nap.tween_method(_show_lids, 0.0, 0.62, CLOSE_SECONDS * 0.4)
	nap.tween_method(_show_lids, 0.62, 0.35, CLOSE_SECONDS * 0.2)
	nap.tween_method(_show_lids, 0.35, 1.0, CLOSE_SECONDS * 0.4)
	nap.tween_callback(Climate.skip_ahead.bind(MISSED))
	nap.tween_interval(ASLEEP_SECONDS)
	nap.tween_callback(_thud.play)
	nap.tween_interval(0.15)
	nap.tween_method(_show_lids, 1.0, 0.0, OPEN_SECONDS).set_ease(Tween.EASE_OUT)
	nap.tween_callback(_wake_up)


func _wake_up() -> void:
	_asleep = false
	hide()
	Events.remarked.emit(LINES.pick_random())


func _show_lids(closed: float) -> void:
	_material.set_shader_parameter("closed", closed)

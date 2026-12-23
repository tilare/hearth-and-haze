class_name Armchair
extends Node3D
## A chair with a memory: the cushion stays dented for a while after you leave.

const DENT: float = 0.62
const RECOVER_SECONDS: float = 25.0

const LINES: Array[String] = [
	"The armchair sighs. It has been waiting for you, specifically.",
	"You sit. A full day's work, by any wizard's measure.",
	"There is a dent here exactly your shape. It is not flattering.",
	"Somewhere, someone is being productive. Awful.",
]

var _tween: Tween

@onready var _seat: Seat = $Seat
@onready var _cushion: Node3D = %Cushion
@onready var _sound: AudioStreamPlayer3D = %SitSound


func _ready() -> void:
	_seat.occupied_changed.connect(_on_occupied_changed)


func _on_occupied_changed(occupied: bool) -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween()
	if occupied:
		_sound.play()
		Events.remarked.emit(LINES.pick_random())
		_tween.tween_interval(0.45)
		_tween.tween_property(_cushion, "scale:y", DENT, 0.5) \
				.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	else:
		_tween.tween_property(_cushion, "scale:y", 1.0, RECOVER_SECONDS)

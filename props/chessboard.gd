class_name Chessboard
extends Node3D
## A game somebody left standing: Anderssen against Kieseritzky, London 1851, after the last
## move. Only to look at for now. Every piece is its own node and knows its square
## (metadata "square", empty when taken), so it could be played one day.
## There is a cushion on either side to sit on.

const LINES: Array[String] = [
	"White has given away nearly everything and won. You feel this is a lesson, and decline it.",
	"Black is a queen, two rooks and a bishop ahead, and has lost. It happens.",
	"The bishops wear better hats than you do.",
	"You study the board for a long time. The board does not study you back, which seems rude.",
]
const WHITE_LINES: Array[String] = [
	"You sit down with White. You have already won, which takes the pressure off.",
	"White, again. You try to look like somebody who meant to lose the queen.",
]
const BLACK_LINES: Array[String] = [
	"You sit down with Black. It is over, but the cushion is good.",
	"Black, again. You are ahead by a queen, two rooks and a bishop. It does not help.",
]
## A cushion under somebody: lower and a little wider.
const PRESSED: Vector3 = Vector3(1.05, 0.66, 1.05)

var _next: int = 0
var _squash: Dictionary[Node3D, Tween] = {}

@onready var _white: Seat = %WhiteSeat
@onready var _black: Seat = %BlackSeat


func _ready() -> void:
	($Interactable as Interactable).interacted.connect(func() -> void:
		Events.remarked.emit(LINES[_next])
		_next = (_next + 1) % LINES.size())
	_white.occupied_changed.connect(_on_occupied_changed.bind(_white, $Visual/CushionA, WHITE_LINES))
	_black.occupied_changed.connect(_on_occupied_changed.bind(_black, $Visual/CushionB, BLACK_LINES))


## From one cushion the other is out of reach without getting up first.
func _on_occupied_changed(occupied: bool, seat: Seat, cushion: Node3D, lines: Array[String]) -> void:
	var other: Seat = _black if seat == _white else _white
	if not Party.shown.is_echo:
		other.interactable.enabled = not occupied
	if _squash.has(cushion):
		_squash[cushion].kill()
	var tween: Tween = create_tween()
	_squash[cushion] = tween
	if occupied:
		tween.tween_interval(0.7)
		tween.tween_property(cushion, "scale", PRESSED, 0.35).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		Events.remarked.emit(lines.pick_random())
	else:
		# It takes its time to forget who sat on it.
		tween.tween_property(cushion, "scale", Vector3.ONE, 1.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC)

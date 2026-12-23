class_name Chessboard
extends Node3D
## A game somebody left standing: Anderssen against Kieseritzky, London 1851, after the last
## move. Only to look at for now. Every piece is its own node and knows its square
## (metadata "square", empty when taken), so it could be played one day.

const LINES: Array[String] = [
	"White has given away nearly everything and won. You feel this is a lesson, and decline it.",
	"Black is a queen, two rooks and a bishop ahead, and has lost. It happens.",
	"The bishops wear better hats than you do.",
	"You study the board for a long time. The board does not study you back, which seems rude.",
]

var _next: int = 0


func _ready() -> void:
	($Interactable as Interactable).interacted.connect(func() -> void:
		Events.remarked.emit(LINES[_next])
		_next = (_next + 1) % LINES.size())

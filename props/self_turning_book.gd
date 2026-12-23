class_name SelfTurningBook
extends Node3D
## Turns its own pages. Until everything is discovered, it reads out riddles.

const IDLE_SECONDS: Vector2 = Vector2(7.0, 16.0)
const DONE_LINES: Array[String] = [
	"It turns the page just before the good part. Every time.",
	"Chapter nine is about you. It is short.",
]

@export var library: SmokeLibrary

var _next_riddle: int = 0

@onready var _interactable: Interactable = $Interactable
@onready var _page: Node3D = %Page
@onready var _timer: Timer = %Timer
@onready var _flip_sound: AudioStreamPlayer3D = %FlipSound


func _ready() -> void:
	_page.rotation.z = 0.0
	_interactable.interacted.connect(_read)
	_timer.timeout.connect(_on_timeout)
	($Bump as Bump).bumped.connect(func(_push: Vector3, _strength: float) -> void: _turn())
	_timer.start(IDLE_SECONDS.x)


func _read() -> void:
	_turn()
	var riddles: Array[SmokeShapeData] = library.shapes.filter(
			func(shape: SmokeShapeData) -> bool:
				return not shape.unlocked_at_start and not Progress.has(shape.progress_id()))
	if riddles.is_empty():
		Events.remarked.emit(DONE_LINES.pick_random())
		return
	_next_riddle = (_next_riddle + 1) % riddles.size()
	Events.remarked.emit(riddles[_next_riddle].riddle)


func _on_timeout() -> void:
	_turn()
	_timer.start(randf_range(IDLE_SECONDS.x, IDLE_SECONDS.y))


func _turn() -> void:
	_flip_sound.play()
	var tween: Tween = create_tween().set_trans(Tween.TRANS_SINE)
	tween.tween_property(_page, "rotation:z", PI - 0.12, 0.9).from(0.12)

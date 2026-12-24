class_name Hammock
extends Node3D
## Swings like a slow pendulum. Getting in and out nudges it, and leaning with
## the left and right movement keys rocks it.

const PULL: float = 4.6
const DAMPING: float = 0.32
const LEAN: float = 0.5
const MAX_SWING: float = 0.42
const IDLE_DRIFT: float = 0.05
const CREAK_SWING: float = 0.16

const LINES: Array[String] = [
	"Horizontal at last. Your true alignment.",
	"The hammock accepts your weight and your excuses.",
	"You are now technically a hovering wizard.",
	"Plans for the evening: gently, to the left. Then the right.",
]

var _angle: float = 0.0
var _speed: float = 0.0
var _time: float = 0.0

@onready var _seat: Seat = $Seat
@onready var _sling: Node3D = %Sling
@onready var _creak: AudioStreamPlayer3D = %Creak


func _ready() -> void:
	_seat.occupied_changed.connect(_on_occupied_changed)
	($Bump as Bump).bumped.connect(_on_bumped)


func _process(delta: float) -> void:
	_time += delta
	# Fixed limit keeps the swing stable after a long frame.
	var step: float = minf(delta, 0.05)
	var push: float = IDLE_DRIFT * sin(_time * 1.9)
	if _seat.occupied and not Party.in_menu:
		push += Input.get_axis("move_left", "move_right") * LEAN
	var before: float = _speed
	_speed += (push - PULL * _angle - DAMPING * _speed) * step
	_angle = clampf(_angle + _speed * step, -MAX_SWING, MAX_SWING)
	_sling.rotation.x = _angle
	# Ropes creak at the end of a wide swing.
	if before * _speed < 0.0 and absf(_angle) > CREAK_SWING and not _creak.playing:
		_creak.pitch_scale = randf_range(0.85, 1.1)
		_creak.play()


## How far it is swinging, for others to see.
func swing() -> float:
	return _angle


func follow_swing(angle: float) -> void:
	_speed = 0.0
	_angle = clampf(angle, -MAX_SWING, MAX_SWING)


## An empty hammock swings away from whoever walks into it.
func _on_bumped(push: Vector3, _strength: float) -> void:
	var across: float = (global_basis.orthonormalized().inverse() * push).z
	_speed += clampf(-across, -1.0, 1.0) * 0.45


func _on_occupied_changed(occupied: bool) -> void:
	_speed += 0.35 if occupied else -0.45
	_creak.play()
	if occupied:
		Events.remarked.emit(LINES.pick_random())

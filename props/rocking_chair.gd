class_name RockingChair
extends Node3D
## Rolls on its runners. Forward and back lean into it, sitting down sets it going,
## and a strong wind rocks it without anybody.

const PULL: float = 7.5
const DAMPING: float = 0.75
const LEAN: float = 0.9
const MAX_TILT: float = 0.24
## Further back, the backrest would touch the stone frame behind it.
const MAX_BACK: float = 0.18
const WIND_PUSH: float = 0.12
## Radius of the circle the runners are cut from.
const RUNNER_RADIUS: float = 1.15
const CREAK_TILT: float = 0.1
const LINES: Array[String] = [
	"The chair rocks once, to show you how it is done.",
	"From here the valley looks finished. No notes.",
	"Outside, but not in a way that asks anything of you.",
	"A roof, a chair, and weather happening to other people.",
]

var _tilt: float = 0.0
var _speed: float = 0.0
var _time: float = 0.0

@onready var _seat: Seat = $Seat
@onready var _rocker: Node3D = %Rocker
@onready var _creak: AudioStreamPlayer3D = %Creak


func _ready() -> void:
	_seat.occupied_changed.connect(_on_occupied_changed)
	($Bump as Bump).bumped.connect(_on_bumped)


func _process(delta: float) -> void:
	_time += delta
	var step: float = minf(delta, 0.05)
	var push: float = WIND_PUSH * maxf(Climate.air.wind - 1.2, 0.0) * sin(_time * 2.3)
	if _seat.occupied and not Party.in_menu:
		push = Input.get_axis("move_back", "move_forward") * LEAN
	var before: float = _speed
	_speed += (push - PULL * _tilt - DAMPING * _speed) * step
	_tilt = clampf(_tilt + _speed * step, -MAX_BACK, MAX_TILT)
	_roll()
	if before * _speed < 0.0 and absf(_tilt) > CREAK_TILT and not _creak.playing:
		_creak.pitch_scale = randf_range(1.15, 1.35)
		_creak.play()


## The runners roll over the floor instead of turning in place.
func _roll() -> void:
	var center: Vector3 = Vector3(0.0, RUNNER_RADIUS, 0.0)
	var turned: Basis = Basis(Vector3.RIGHT, _tilt)
	_rocker.transform = Transform3D(turned, center + Vector3(0.0, 0.0, RUNNER_RADIUS * _tilt) - turned * center)


## How far it is swinging, for others to see.
func swing() -> float:
	return _tilt


func follow_swing(angle: float) -> void:
	_speed = 0.0
	_tilt = clampf(angle, -MAX_BACK, MAX_TILT)


func _on_bumped(push: Vector3, _strength: float) -> void:
	var along: float = (global_basis.orthonormalized().inverse() * push).z
	_speed += clampf(along, -1.0, 1.0) * 0.4


func _on_occupied_changed(occupied: bool) -> void:
	_speed += -0.42 if occupied else 0.5
	_creak.pitch_scale = 1.1
	_creak.play()
	if occupied:
		Events.remarked.emit(LINES.pick_random())

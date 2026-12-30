class_name ClosedEyes
extends ColorRect
## Whoever sits still long enough on Wisecaps finds their eyes closed. Behind them the forest goes on:
## leaves, the rings of trees and spores, slowly, with the music. Anything one does opens them at once.
## Never while there is something to look at.

const MOMENT: StringName = &"eyes_closed"
const STILL_FOR: float = 12.0
const CLOSING: float = 3.6
const OPENING: float = 0.55
## A mouse that lies on a table is never quite still.
const NUDGE: float = 2.5
## From this strength of the trip on.
const FROM: float = 0.35
## Where one sits in order to do something.
const BUSY_SEATS: Array[StringName] = [&"chess_white", &"chess_black", &"train_seat_1", &"train_seat_2", &"train_seat_3", &"train_seat_4"]

@export var player: Player

## 0 open, 1 closed.
var closed: float = 0.0

var _still: float = 0.0
var _told: bool = false

@onready var _look: ShaderMaterial = material as ShaderMaterial


func _ready() -> void:
	hide()


func _input(event: InputEvent) -> void:
	var motion: InputEventMouseMotion = event as InputEventMouseMotion
	if motion and motion.screen_relative.length() < NUDGE:
		return
	_still = 0.0


func _process(delta: float) -> void:
	_still = _still + delta if may_close() else 0.0
	var closing: bool = _still > STILL_FOR
	closed = move_toward(closed, 1.0 if closing else 0.0, delta / (CLOSING if closing else OPENING))
	visible = closed > 0.0
	if not visible:
		_told = false
		return
	_look.set_shader_parameter("closed", closed)
	_look.set_shader_parameter("strength", Trips.strength * minf(Settings.trip_intensity, 1.0))
	_look.set_shader_parameter("pulse", MusicPulse.swell)
	if closed >= 1.0 and not _told:
		_told = true
		Events.happened.emit(MOMENT)


func may_close() -> bool:
	if Trips.amount(&"alive") < FROM * minf(Settings.trip_intensity, 1.0) or Trips.grown() <= 0.0 or Trips.stage == Trips.Stage.SOBERING:
		return false
	if player.state != Player.State.SEATED or player.is_reading() or player.adrift or player.is_embraced() or Party.in_menu:
		return false
	if get_tree().paused or not player.seat or player.seat.interactable.id in BUSY_SEATS:
		return false
	return not Codex.holds(MouseClub.STATE) and not _watches_film()


func _watches_film() -> bool:
	for node: Node in get_tree().get_nodes_in_group(LanternPicture.GROUP):
		if (node as LanternPicture).playing:
			return true
	return false

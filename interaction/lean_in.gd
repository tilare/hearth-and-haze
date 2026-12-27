class_name LeanIn
extends Node3D
## A close-up on something. The player's eyes move to this node and look along its
## -Z, and the mouse, the wheel, A/D and click go to the prop instead of the player.
## The node may move while in use.

signal entered
signal left
signal wheel_turned(step: int)
signal side_pressed(step: int)
## From row to row, down is 1. Only with `has_rows`.
signal row_pressed(step: int)
signal confirmed
## The mouse moved, in pixels.
signal looked(motion: Vector2)
signal cleared

@export var interactable: Interactable
## Controls shown while leaning in.
@export var hint: String
@export_range(5.0, 90.0) var fov: float = 52.0

## Whether someone in a chair may lean in without getting up.
@export var from_seat: bool = false
## Whether using it moves something, so only one wizard can do it at a time.
@export var only_one: bool = false
## For more than one thing to choose: W and S go from row to row, and the wheel does the same as
## A and D. The rows are shown with Events.lean_listed.
@export var has_rows: bool = false
## For something that takes a while: what characters say reaches whoever leans in, in place of
## the text of the close-up.
@export var hears: bool = false
## Which key of the hint is held down for something, counted from 0. A ring closes around it.
@export var ringed: int = -1

## Returns why there is nothing to lean into right now, or nothing. Set by the prop.
var refusal: Callable

var active: bool = false:
	set(value):
		if active == value:
			return
		active = value
		interactable.enabled = not active
		if active:
			entered.emit()
		else:
			left.emit()


func _ready() -> void:
	interactable.interacted.connect(_ask)
	if only_one:
		Party.room.share_use(self)


func _ask() -> void:
	var why: String = refusal.call() if refusal.is_valid() else ""
	if why:
		Events.remarked.emit(why)
		return
	if only_one:
		Party.room.claim(self, Events.lean_requested.emit.bind(self))
	else:
		Events.lean_requested.emit(self)


## Whether the player is using it. See SharedRoom.
func is_used() -> bool:
	return active


## Another wizard began or stopped using it.
func set_taken(taken: bool) -> void:
	interactable.taken = taken


## Sends the player back to where they stood.
func leave() -> void:
	Events.lean_ended.emit()


## Called by the player.
func handle_input(event: InputEvent) -> void:
	var motion: InputEventMouseMotion = event as InputEventMouseMotion
	if motion:
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			looked.emit(motion.relative)
	elif has_rows and (event.is_action_pressed("move_back") or event.is_action_pressed("move_forward")):
		row_pressed.emit(1 if event.is_action_pressed("move_back") else -1)
	elif has_rows and (event.is_action_pressed("shape_previous") or event.is_action_pressed("shape_next")):
		# Scrolling down moves right.
		side_pressed.emit(1 if event.is_action_pressed("shape_previous") else -1)
	elif event.is_action_pressed("shape_next"):
		wheel_turned.emit(1)
	elif event.is_action_pressed("shape_previous"):
		wheel_turned.emit(-1)
	elif event.is_action_pressed("move_right"):
		side_pressed.emit(1)
	elif event.is_action_pressed("move_left"):
		side_pressed.emit(-1)
	elif event.is_action_pressed("use_item"):
		confirmed.emit()
	elif event.is_action_pressed("jump"):
		cleared.emit()

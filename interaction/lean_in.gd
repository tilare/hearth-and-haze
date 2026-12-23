class_name LeanIn
extends Node3D
## A close-up on something. The player's eyes move to this node and look along its
## -Z, and the mouse, the wheel, A/D and click go to the prop instead of the player.
## The node may move while in use.

signal entered
signal left
signal wheel_turned(step: int)
signal side_pressed(step: int)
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

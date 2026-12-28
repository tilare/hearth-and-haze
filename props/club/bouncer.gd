class_name ClubBouncer
extends Node3D
## Stands before the door of the Squeakeasy, and is as wide as it. Has never turned anybody
## away, and would like that not to get around.

const ROPE_OPEN: float = -1.75
const ROPE_SECONDS: float = 0.9
const OPENS_AFTER: float = 1.1
## The rope is put back once nobody has been up here for a while.
const CLOSES_AFTER: float = 6.0
const GREETS_WITHIN: float = 0.24
const GREETS_AGAIN: float = 90.0

@export var house: SmallDoor

var is_open: bool = false

var _empty_for: float = 0.0
var _greeted: float = 0.0
var _swing: Tween

@onready var _mouse: ClubMouse = $Mouse
@onready var _talker: Talker = $Talker
@onready var _interactable: Interactable = $Interactable
@onready var _rope: Node3D = %Rope
@onready var _rope_shape: CollisionShape3D = %RopeShape
@onready var _rope_sound: AudioStreamPlayer3D = %RopeSound


func _ready() -> void:
	Party.room.share(self, {&"open": []})
	_interactable.interacted.connect(_on_spoken_to)


## Only while somebody is upstairs.
func live(delta: float) -> void:
	var eyes: Vector3 = Party.nearest_eyes(global_position)
	_mouse.live(eyes, delta, _talker.mouth)
	_greeted = maxf(_greeted - delta, 0.0)
	var near: bool = house.is_mine_inside() and get_viewport().get_camera_3d().global_position.distance_to(_talker.global_position) < GREETS_WITHIN
	if near and not is_open and _greeted == 0.0 and not _talker.talking:
		_greeted = GREETS_AGAIN
		_talker.say_about(&"greeting")


func _process(delta: float) -> void:
	if not is_open:
		return
	_empty_for = 0.0 if house.anybody_upstairs() else _empty_for + delta
	if _empty_for > CLOSES_AFTER:
		_set_open(false)


func _on_spoken_to() -> void:
	if is_open:
		_talker.say_about(&"chat")
		return
	_talker.say_about(&"enter")
	Events.happened.emit(&"bouncer_passed")
	await get_tree().create_timer(OPENS_AFTER, false).timeout
	Party.room.ask(self, &"open")


func perform(_action: StringName, _args: Array, _mine: bool) -> void:
	_set_open(true)


func shared_state() -> Dictionary:
	return {"open": is_open}


func take_state(state: Dictionary) -> void:
	if bool(state.get("open", false)):
		_set_open(true)


func _set_open(open: bool) -> void:
	if is_open == open:
		return
	is_open = open
	_empty_for = 0.0
	_rope_shape.set_deferred(&"disabled", open)
	_rope_sound.play()
	if _swing:
		_swing.kill()
	_swing = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_swing.tween_property(_rope, "rotation:y", ROPE_OPEN if open else 0.0, ROPE_SECONDS)

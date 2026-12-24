class_name HeldItem
extends Node3D
## Something the player can hold. Subclasses decide what using it does and set
## `raised` to bring it to the mouth.

@export var hint: String
@export_group("Resting in hand")
@export var rest_position: Vector3 = Vector3(0.25, -0.25, -0.45)
@export var rest_degrees: Vector3
@export_group("At the mouth")
@export var mouth_position: Vector3 = Vector3(0.0, -0.08, -0.2)
@export var mouth_degrees: Vector3
@export var raise_seconds: float = 0.35

var held: bool = false
var in_use: bool = false
## Whether the item should be at the mouth, and how far it has come (0 to 1).
var raised: bool = false
var lift: float = 0.0
## In the hands of another wizard: it only shows what its owner's does. See GuestHands.
var is_puppet: bool = false
## Set by the player's hands.
var tricks: SmokeTricks

@onready var _hand: Node3D = $Hand


func _process(delta: float) -> void:
	lift = move_toward(lift, 1.0 if raised and held else 0.0, delta / raise_seconds)
	if held and is_puppet:
		_puppet_process(delta)
	elif held:
		_held_process(delta)


func set_held(value: bool) -> void:
	held = value
	_hand.visible = value
	if not value:
		raised = false
		in_use = false
		lift = 0.0


## Position in front of the camera.
func pose() -> Transform3D:
	var weight: float = smoothstep(0.0, 1.0, lift)
	var rest: Quaternion = Quaternion.from_euler(rest_degrees * (PI / 180.0))
	var mouth: Quaternion = Quaternion.from_euler(mouth_degrees * (PI / 180.0))
	return Transform3D(Basis(rest.slerp(mouth, weight)), rest_position.lerp(mouth_position, weight))


func use() -> void:
	in_use = true


func stop_using() -> void:
	in_use = false


func scroll(_step: int) -> void:
	pass


## A key was pressed while this is in the hand.
func handle_key(_event: InputEventKey) -> void:
	pass


## What others need to know to see the same thing: how much there is of it, and which kind.
func amount() -> float:
	return 1.0


func variety() -> String:
	return ""


## The other side of the two above.
func imitate(_amount: float, _variety: String) -> void:
	pass


## The eyes of whoever holds it.
func eyes() -> Transform3D:
	return (get_parent() as Node3D).global_transform if is_puppet else get_viewport().get_camera_3d().global_transform


func _held_process(_delta: float) -> void:
	pass


func _puppet_process(_delta: float) -> void:
	pass

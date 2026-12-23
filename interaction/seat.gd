class_name Seat
extends Node3D
## Somewhere to sit or lie. The player moves to the eye point and may look around;
## the parent prop decides what occupying it does.

signal occupied_changed(occupied: bool)

## Where the player's eyes go. Its -Z is the resting view direction; it may move.
@export var eye: Node3D
## Where the player's feet go on getting up.
@export var exit: Node3D
@export var interactable: Interactable
@export_range(0.0, 180.0, 1.0, "radians_as_degrees") var yaw_limit: float = deg_to_rad(110.0)
@export_range(-60.0, 60.0, 1.0, "radians_as_degrees") var rest_pitch: float = 0.0
## For the reflection in the mirror: stretched out rather than sitting up.
@export var lying: bool = false

var occupied: bool = false:
	set(value):
		if occupied == value:
			return
		occupied = value
		interactable.enabled = not occupied
		occupied_changed.emit(occupied)


func _ready() -> void:
	interactable.interacted.connect(func() -> void: Party.room.claim(self, Events.seat_requested.emit.bind(self)))
	Party.room.share_use(self)


## Whether the player is using it. See SharedRoom.
func is_used() -> bool:
	return occupied


## Another wizard began or stopped using it.
func set_taken(taken: bool) -> void:
	interactable.taken = taken


## Yaw that faces along the eye point's -Z.
func facing_yaw() -> float:
	var back: Vector3 = eye.global_basis.z
	return atan2(back.x, back.z)

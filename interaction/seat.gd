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

## Sitting on something flat, with the legs folded, instead of on a chair.
@export var cross_legged: bool = false

## Sitting along a bench, the back against one end and the legs on it.
@export var legs_up: bool = false
## Where one looks at first, to the left of where the body points.
@export_range(-180.0, 180.0, 1.0, "radians_as_degrees") var view_turn: float = 0.0

## For something that drives: the view turns along with it.
@export var turns_along: bool = false
## Only for whoever is tiny, and they stay tiny while they sit here, in the mirror too.
@export var for_the_tiny: bool = false

## Returns why nobody can sit here right now, or nothing. Set by the prop.
var refusal: Callable
## Returns why one cannot get up right now, or nothing. Set by the prop.
var stay: Callable

var occupied: bool = false:
	set(value):
		if occupied == value:
			return
		occupied = value
		interactable.enabled = not occupied
		occupied_changed.emit(occupied)


func _ready() -> void:
	interactable.interacted.connect(_on_interacted)
	interactable.add_to_group(Interactable.SEATS)
	Party.room.share_use(self)


func _on_interacted() -> void:
	var why: String = refusal.call() if refusal.is_valid() else ""
	if why:
		Events.remarked.emit(why)
		return
	Party.room.claim(self, Events.seat_requested.emit.bind(self))


## Whether the player or another wizard sits here.
func is_busy() -> bool:
	return occupied or interactable.taken


## Whether the player is using it. See SharedRoom.
func is_used() -> bool:
	return occupied


## Another wizard began or stopped using it.
func set_taken(taken: bool) -> void:
	if interactable.taken == taken:
		return
	interactable.taken = taken
	# The cushion gives way under anybody.
	Party.shown.echo(occupied_changed.emit.bind(taken))


## Where the player looks after sitting down.
func resting_yaw() -> float:
	return facing_yaw() + view_turn


## Yaw that faces along the eye point's -Z.
func facing_yaw() -> float:
	var back: Vector3 = eye.global_basis.z
	return atan2(back.x, back.z)

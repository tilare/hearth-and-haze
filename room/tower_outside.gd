class_name TowerOutside
extends Node3D
## The tower as seen from balcony and terrace: masonry, roof, eaves and ivy over the plain
## walls of the room. From inside nobody can see it, so it is not drawn then. The frames of
## arch and windows stay, because they can be seen through the openings.

## Within this distance from the middle of the room one is inside the wall.
const INDOORS: float = 5.7
## Above this one is over the ceiling, not under it.
const CEILING: float = 4.3

@export var far: Node3D


func _process(_delta: float) -> void:
	var eyes: Camera3D = get_viewport().get_camera_3d()
	if eyes == null:
		return
	var at: Vector3 = eyes.global_position
	far.visible = at.y > CEILING or Vector2(at.x, at.z).length() > INDOORS

class_name ClubPassage
extends Node3D
## The dark way between the landing and the club. There are two of them, alike in everything:
## one in the wall upstairs, one beside the hall. Whoever passes the middle is moved from one to
## the other and does not notice, see props/mouse_club.gd.

## Nobody is near: far below the floor.
const NOBODY: Vector3 = Vector3(0.0, -9.0, 0.0)
const NEAR: float = 0.4

## The space inside, a little larger than the walls.
const INSIDE: AABB = AABB(Vector3(-0.07, -0.03, -0.22), Vector3(0.14, 0.26, 0.44))

@onready var _curtain: MeshInstance3D = $Curtain


func is_in(place: Vector3) -> bool:
	return INSIDE.has_point(to_local(place))


func _process(_delta: float) -> void:
	var eyes: Vector3 = to_local(Party.nearest_eyes(global_position))
	_curtain.set_instance_shader_parameter(&"visitor", eyes if eyes.length() < NEAR else NOBODY)

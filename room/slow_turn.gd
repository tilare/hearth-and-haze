class_name SlowTurn
extends Node3D
## Turns its children around Y, each at its own speed. Used by the planets under the roof.

## Seconds per turn for each child, in order. Negative turns the other way.
@export var periods: PackedFloat32Array


func _process(delta: float) -> void:
	for index: int in mini(periods.size(), get_child_count()):
		(get_child(index) as Node3D).rotate_y(TAU * delta / periods[index])

class_name Forest
extends Node3D
## Plants all trees and shrubs of the valley. Made here and not in the scene, because a MultiMesh
## cannot be saved without a window, and thousands of places have no business in a scene.

## Numbers for every tree: twelve for its transform, four for what makes it different.
const NUMBERS: int = 16
## Room for the wind around a group, in meters.
const SWAY: float = 2.0

@export var plan: ForestPlan


func _ready() -> void:
	for group: int in plan.kinds.size():
		add_child(_plant(plan.trees[plan.kinds[group]], plan.places[group],
				"%s_%d_%d" % [plan.trees[plan.kinds[group]].resource_name, plan.slices[group], plan.rings[group]]))


## How many trees there are.
func count() -> int:
	var total: int = 0
	for places: PackedFloat32Array in plan.places:
		total += places.size() / NUMBERS
	return total


func _plant(tree: ArrayMesh, places: PackedFloat32Array, title: String) -> MultiMeshInstance3D:
	var many: MultiMesh = MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.use_custom_data = true
	many.mesh = tree
	many.instance_count = places.size() / NUMBERS
	many.buffer = places
	var group: MultiMeshInstance3D = MultiMeshInstance3D.new()
	group.name = title
	group.multimesh = many
	# Their shadows come from room/land_shadow.gd.
	group.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	group.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	group.extra_cull_margin = SWAY
	return group

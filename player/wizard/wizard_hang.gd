class_name WizardHang
extends SkeletonModifier3D
## Clothes with nobody in them: the sleeves hang down beside the robe instead of
## holding the arms out.

## Radians each upper arm comes down, and how far forward it goes to clear the hem.
const DOWN: float = 0.24
const FORWARD: float = 0.10
const SIDES: Dictionary[String, float] = {"upperarm.l": 1.0, "upperarm.r": -1.0}


func _process_modification_with_delta(_delta: float) -> void:
	var skeleton: Skeleton3D = get_skeleton()
	for arm: String in SIDES:
		var bone: int = skeleton.find_bone(arm)
		var pose: Transform3D = skeleton.get_bone_global_pose(bone)
		# The skeleton faces +Z, its left is +X.
		var turn: Basis = Basis(Vector3.BACK, -DOWN * SIDES[arm]) * Basis(Vector3.RIGHT, -FORWARD)
		pose.basis = turn * pose.basis
		skeleton.set_bone_global_pose(bone, pose)

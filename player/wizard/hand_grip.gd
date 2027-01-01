class_name HandGrip
extends Resource
## How a hand holds one thing, worked out by dev/hands/fit.py for WizardOwnArm. Always for the very hand
## that holds it: a left one is not mirrored again.

## Where the hand is, seen from the node of the arm, before it swivels.
@export var place: Transform3D
## What the hand may turn around through the origin of that node, and how far to either side.
@export var axis: Vector3 = Vector3.UP
@export_range(0.0, 3.0) var play: float = 0.0
## Four numbers for each bone in WizardOwnArm.DIGITS: how it turns from a hand at rest.
@export var closed: PackedFloat32Array
## The same for a hand that is about to take it.
@export var open: PackedFloat32Array


func turn(bone: int, amount: float) -> Quaternion:
	return _at(open, bone).slerp(_at(closed, bone), amount)


static func _at(from: PackedFloat32Array, bone: int) -> Quaternion:
	return Quaternion(from[bone * 4], from[bone * 4 + 1], from[bone * 4 + 2], from[bone * 4 + 3]).normalized()

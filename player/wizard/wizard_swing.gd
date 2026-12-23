class_name WizardSwing
extends SkeletonModifier3D
## Lets cloth, beard and hat tip hang and follow. Each chain is a row of bones whose ends
## are simulated in the world, pulled back toward their resting shape and down by gravity,
## and pushed out of the legs and the body.

const SKIRTS: int = 12
const FASTEST: float = 6.0
const TICK: Vector2 = Vector2(0.001, 0.034)
const LEG: Vector2 = Vector2(0.110, 0.105)
const SPINE: Vector2 = Vector2(0.185, 0.17)
## The robe keeps this much of its bell.
const BELL: float = 0.86
## Sleeves never leave the arm by more than this angle.
const SLEEVE_ROOM: float = 0.20
## Nor beard and hat tip by more than this from one joint to the next, or they turn inside out.
const BEARD_ROOM: float = 0.24
const HAT_ROOM: float = 0.065
## An arm before the chest pushes the beard aside by this much at every joint.
const ASIDE: float = 0.13
## Beard and hat tip make no jumps, however wild the head is.
const FRESH_AFTER: float = 0.8


class Chain:
	var bones: PackedInt32Array = []
	var lengths: PackedFloat32Array = []
	var tips: PackedVector3Array = []
	var before: PackedVector3Array = []
	## How far out from the middle of the body the cloth hangs at rest.
	var bell: PackedFloat32Array = []
	var stiff: float
	var drag: float
	var weight: float
	var clearance: float
	## The most a joint may bend, in radians.
	var room: float = INF
	var skirt: bool = false
	var beard: bool = false
	## The direction a strip of the robe hangs in.
	var angle: float = 0.0


var floor_y: float = 0.0
## Cloth lies on a seat of this height.
var seat_y: float = -INF
## Lying down, nothing hangs below that height, not even in front.
var lying: bool = false
## How far the beard is pushed to the wizard's left, from 0 to 1.
var aside: float = 0.0
## How much gravity there is: none for somebody lying down.
var gravity: float = 1.0
## How large the wizard is: all measures here are those of a grown one.
var size: float = 1.0
## Starts over from the resting shape.
var fresh: bool = true

var _chains: Array[Chain] = []
var _s: Skeleton3D
var _was_at: Vector3


func _ready() -> void:
	_s = get_skeleton()
	for i: int in SKIRTS:
		var strip: Chain = _chain(["skirt_%d_0" % i, "skirt_%d_1" % i, "skirt_%d_2" % i], 0.15, 150.0, 13.0, 4.0, 0.012)
		strip.skirt = true
		strip.angle = TAU * i / SKIRTS
		var middle: Vector3 = _s.get_bone_global_rest(_s.find_bone("hips")).origin
		for j: int in strip.bones.size():
			var end: Vector3 = _s.get_bone_global_rest(strip.bones[j]) * Vector3(0.0, strip.lengths[j], 0.0) - middle
			strip.bell.append(Vector2(end.x, end.z).length())
	for side: String in ["l", "r"]:
		_chain(["sleeve_%s_0" % side, "sleeve_%s_1" % side], 0.116, 55.0, 7.0, 6.0, 0.0).room = SLEEVE_ROOM
	var beard: Chain = _chain(["beard_0", "beard_1", "beard_2", "beard_3"], 0.11, 260.0, 15.0, 2.0, 0.055)
	beard.beard = true
	beard.room = BEARD_ROOM
	_chain(["hat_1", "hat_2", "hat_3", "hat_4"], 0.08, 900.0, 34.0, 0.6, 0.0).room = HAT_ROOM


func _chain(names: PackedStringArray, last: float, stiff: float, drag: float, weight: float, clearance: float) -> Chain:
	var chain: Chain = Chain.new()
	for bone: String in names:
		chain.bones.append(_s.find_bone(bone))
	for i: int in names.size():
		chain.lengths.append(_s.get_bone_rest(chain.bones[i + 1]).origin.length() if i + 1 < names.size() else last)
	chain.tips.resize(names.size())
	chain.before.resize(names.size())
	chain.stiff = stiff
	chain.drag = drag
	chain.weight = weight
	chain.clearance = clearance
	_chains.append(chain)
	return chain


func _at(bone: String) -> Vector3:
	return _s.global_transform * _s.get_bone_global_pose(_s.find_bone(bone)).origin


## How a bone is turned compared to its rest, in the world.
func _turned(bone: String) -> Basis:
	var index: int = _s.find_bone(bone)
	return (_s.global_basis * _s.get_bone_global_pose(index).basis * _s.get_bone_global_rest(index).basis.inverse()).orthonormalized()


func _process_modification_with_delta(delta: float) -> void:
	delta = clampf(delta, TICK.x, TICK.y)
	var hips: Vector3 = _at("hips")
	if hips.distance_to(_was_at) > FRESH_AFTER:
		fresh = true
	_was_at = hips
	var legs: PackedVector3Array = []
	for side: String in ["l", "r"]:
		legs.append_array([_at("upperleg." + side), _at("lowerleg." + side), _at("foot." + side)])
	var trunk: PackedVector3Array = [_at("spine"), _at("chest"), _at("head")]
	var ahead: Vector3 = _turned("chest") * Vector3.BACK
	var turn: Basis = _turned("hips")
	var back: Transform3D = _s.global_transform.affine_inverse()
	for chain: Chain in _chains:
		var out: Vector3 = turn * Vector3(sin(chain.angle), 0.0, cos(chain.angle)) if chain.skirt else Vector3.ZERO
		for j: int in chain.bones.size():
			var bone: int = chain.bones[j]
			var pose: Transform3D = _s.global_transform * _s.get_bone_global_pose(_s.get_bone_parent(bone)) * _s.get_bone_rest(bone)
			if chain.skirt and j == 0 and lying:
				# Laid along the legs, or the robe would stand up like a bell.
				var along: Vector3 = (legs[2] + legs[5] - legs[0] - legs[3]).normalized()
				pose.basis = Basis(Quaternion(pose.basis.y.normalized(), (along + out * 0.22).normalized())) * pose.basis
			elif chain.skirt and j == 0:
				var lift: float = _lifted(chain.angle, out, turn.y, legs)
				if lift > 0.0:
					pose.basis = Basis((-turn.y).cross(out).normalized(), lift * 0.86) * pose.basis
			elif chain.beard and aside > 0.0:
				pose.basis = Basis(ahead, ASIDE * aside) * pose.basis
			var tip: Vector3 = _swing(chain, j, pose, delta, hips, out, turn, legs, trunk, ahead)
			var aim: Vector3 = pose.basis.y.normalized()
			var to: Vector3 = (tip - pose.origin).normalized()
			if aim.dot(to) > -0.99:
				pose.basis = Basis(Quaternion(aim, to)) * pose.basis
			_s.set_bone_global_pose(bone, back * pose)
	fresh = false


## The cloth goes along with whichever leg swings toward it.
func _lifted(angle: float, out: Vector3, up: Vector3, legs: PackedVector3Array) -> float:
	var lift: float = 0.0
	for leg: int in 2:
		var thigh: Vector3 = (legs[leg * 3 + 1] - legs[leg * 3]).normalized()
		var whole: Vector3 = (legs[leg * 3 + 2] - legs[leg * 3]).normalized()
		var side: float = 1.0 if leg == 0 else -1.0
		var swung: float = maxf(atan2(thigh.dot(out), -thigh.dot(up)), atan2(whole.dot(out), -whole.dot(up)))
		lift = maxf(lift, swung * clampf(0.62 + 0.55 * side * sin(angle), 0.0, 1.0))
	return lift


func _swing(chain: Chain, j: int, pose: Transform3D, delta: float, hips: Vector3, out: Vector3, turn: Basis,
		legs: PackedVector3Array, trunk: PackedVector3Array, ahead: Vector3) -> Vector3:
	var root: Vector3 = pose.origin
	var length: float = chain.lengths[j] * size
	var aim: Vector3 = pose.basis.y.normalized()
	var goal: Vector3 = root + aim * length
	if fresh:
		chain.tips[j] = goal
		chain.before[j] = goal
	var at: Vector3 = chain.tips[j]
	var speed: Vector3 = ((at - chain.before[j]) / delta).limit_length(FASTEST)
	speed = speed * exp(-chain.drag * delta) + ((goal - at) * chain.stiff + Vector3.DOWN * chain.weight * gravity) * delta
	var next: Vector3 = root + (at + speed * delta - root).normalized() * length
	var free: Vector3 = next
	if chain.skirt:
		var fallen_in: float = chain.bell[j] * BELL * size - (next - hips).dot(out)
		if fallen_in > 0.0 and not lying:
			next += out * fallen_in
		for leg: int in 2:
			next = _held_off(next, legs[leg * 3], legs[leg * 3 + 1], (LEG.x + chain.clearance) * size, out)
			next = _held_off(next, legs[leg * 3 + 1], legs[leg * 3 + 2], (LEG.y + chain.clearance) * size, out)
		if next.y < seat_y and (lying or out.dot(turn.z) < 0.75):
			next.y = seat_y
	elif chain.beard:
		next = _held_off(next, trunk[0], trunk[1], (SPINE.x + chain.clearance) * size, ahead)
		next = _held_off(next, trunk[1], trunk[2], (SPINE.y + chain.clearance) * size, ahead)
		# It may lift off the chest, but not sink into it.
		var sunk: float = (goal - next).dot(ahead)
		if sunk > 0.0:
			next += ahead * sunk
	next.y = maxf(next.y, floor_y + 0.02 * size)
	next = root + (next - root).normalized() * length
	if is_finite(chain.room):
		var way: Vector3 = (next - root).normalized()
		var off: float = aim.angle_to(way)
		if off > chain.room:
			next = root + aim.slerp(way, chain.room / off) * length
	# What the legs push does not fly on by itself.
	chain.before[j] = at + (next - free) * 0.75
	chain.tips[j] = next
	return next


## Keeps a point outside a capsule, on the side the cloth hangs on.
func _held_off(point: Vector3, from: Vector3, to: Vector3, radius: float, out: Vector3) -> Vector3:
	var off: Vector3 = point - Geometry3D.get_closest_point_to_segment(point, from, to)
	var gap: float = off.dot(out)
	var across: float = (off - out * gap).length()
	if across >= radius:
		return point
	var need: float = sqrt(radius * radius - across * across)
	return point + out * (need - gap) if gap < need else point

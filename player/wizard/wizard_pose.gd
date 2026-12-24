class_name WizardPose
extends SkeletonModifier3D
## What the wizard does on top of the clip: crouching with the feet on the floor, turning
## the head, making faces, and reaching for things.
##
## Goals are places in the world. The skeleton itself faces +Z, its left is +X.

const LEFT: int = 0
const RIGHT: int = 1
const SIDES: PackedStringArray = ["l", "r"]
## Where the lips are at rest, a little before the beard.
const LIPS: Vector3 = Vector3(0.0, 1.350, 0.335)
## How far the shoulder gives when something is out of reach.
const STRETCH: float = 1.15
## The hand itself may be this much further out than that, and never more.
const MOST_REACH: float = 1.05
## Radians an empty fist bends, see WizardArm.
## How far the elbow may swing out of its usual place, and what bending costs compared to it.
const ELBOW_PLAY: float = 1.1
const ELBOW_COST: float = 0.10
const TURN_COST: float = 0.03
## How much of a turned hand the forearm takes along. The rest is up to the wrist.
const FOREARM_ROLL: float = 0.5
const FIST: Vector2 = Vector2(1.2, 0.9)
const FIST_THUMB: Vector3 = Vector3(0.4, 0.1, 0.8)
const LID_OPEN: float = -0.95
const LID_SHUT: float = 0.38
const LOW_LID_OPEN: float = 1.02

## How far the hips come down, and how far the back leans forward.
var drop: float = 0.0
var lean: float = 0.0
## Turn of the chest that brings the right shoulder forward.
var twist: float = 0.0
## The head compared to the body: up, left and tilted.
var head: Vector3 = Vector3.ZERO
var gaze: Vector2 = Vector2.ZERO
## 0 wide awake, 1 shut.
var lids: float = 0.2
var blink: float = 0.0
var anger: float = 0.0
var talk: float = 0.0
## Lips pursed around something.
var purse: float = 0.0
var third_eye: float = 0.0
var grin: float = 0.0
var floor_y: float = 0.0
## Lying: how much the feet are wherever `feet_at` says, turned as if they stood there.
var stretched: float = 0.0
var feet_at: Array[Transform3D] = [Transform3D.IDENTITY, Transform3D.IDENTITY]

## For each hand: how much it reaches, where to, and where the thumb points.
var reach: PackedFloat32Array = [0.0, 0.0]
var reach_at: PackedVector3Array = [Vector3.ZERO, Vector3.ZERO]
var reach_axis: PackedVector3Array = [Vector3.UP, Vector3.UP]
## Or the arm whose grip it copies, where that arm would be, and how large. How far the
## hand turns around the thing, and where the elbow goes, is found here: whatever bends
## the wrist least.
var grip: Array[WizardArm] = [null, null]
var grip_at: Array[Transform3D] = [Transform3D.IDENTITY, Transform3D.IDENTITY]
var grip_scale: float = 1.0
## Called with the place of the lips once the head is where it belongs, before the arms.
var before_arms: Callable

var _s: Skeleton3D
## For each hand, the turn around the thing and the swing of the elbow.
var _found: PackedVector2Array = [Vector2.ZERO, Vector2.ZERO]
var _shown: PackedVector2Array = [Vector2.ZERO, Vector2.ZERO]
var _had: Array[WizardArm] = [null, null]
var _delta: float = 0.0


func _process_modification_with_delta(delta: float) -> void:
	_s = get_skeleton()
	_delta = delta
	_stand()
	_turn("chest", Vector3(0.0, twist, 0.0))
	_turn("head", Vector3(-head.x, head.y - twist, -head.z))
	_make_face()
	if before_arms.is_valid():
		var skull: Transform3D = _pose_of("head") * _rest_of("head").affine_inverse()
		before_arms.call(_s.global_transform * skull * Transform3D(Basis(Vector3.UP, PI), LIPS))
	for side: int in 2:
		if reach[side] > 0.0:
			_reach(side)
		else:
			_had[side] = null


func _pose_of(bone: String) -> Transform3D:
	return _s.get_bone_global_pose(_s.find_bone(bone))


func _rest_of(bone: String) -> Transform3D:
	return _s.get_bone_global_rest(_s.find_bone(bone))


## Turns a bone about the axes of the skeleton.
func _turn(bone: String, by: Vector3) -> void:
	var index: int = _s.find_bone(bone)
	var pose: Transform3D = _s.get_bone_global_pose(index)
	var rest: Basis = _s.get_bone_global_rest(index).basis
	_s.set_bone_global_pose(index, Transform3D(pose.basis * rest.inverse() * Basis.from_euler(by) * rest, pose.origin))


func _shift(bone: String, by: Vector3) -> void:
	var index: int = _s.find_bone(bone)
	var pose: Transform3D = _s.get_bone_global_pose(index)
	var rest: Basis = _s.get_bone_global_rest(index).basis
	_s.set_bone_global_pose(index, Transform3D(pose.basis, pose.origin + pose.basis * rest.inverse() * by))


func _resize(bone: String, factor: Vector3) -> void:
	var index: int = _s.find_bone(bone)
	var pose: Transform3D = _s.get_bone_global_pose(index)
	var rest: Basis = _s.get_bone_global_rest(index).basis
	var here: Basis = pose.basis * rest.inverse()
	_s.set_bone_global_pose(index, Transform3D(here * Basis.from_scale(factor.maxf(0.001)) * rest, pose.origin))


## Lowers the hips and leans, while the feet stay where the clip has them, or on the floor.
func _stand() -> void:
	var ground: float = (_s.global_transform.affine_inverse() * Vector3(_s.global_position.x, floor_y, _s.global_position.z)).y
	var feet: Array[Transform3D] = []
	var buried: bool = false
	for side: String in SIDES:
		var foot: Transform3D = _pose_of("foot." + side)
		if stretched > 0.0:
			var there: Transform3D = _s.global_transform.affine_inverse() * feet_at[feet.size()]
			var turned: Basis = there.basis.orthonormalized() * Basis(Vector3.UP, PI) * _rest_of("foot." + side).basis
			feet.append(Transform3D(foot.basis.orthonormalized().slerp(turned.orthonormalized(), stretched), foot.origin.lerp(there.origin, stretched)))
			continue
		var lowest: float = ground + _rest_of("foot." + side).origin.y
		if foot.origin.y < lowest - 0.004:
			foot.origin.y = lowest
			buried = true
		feet.append(foot)
	if drop <= 0.0 and lean == 0.0 and not buried and stretched <= 0.0:
		return
	var hips: int = _s.find_bone("hips")
	var pose: Transform3D = _s.get_bone_global_pose(hips)
	pose.origin += Vector3(0.0, -drop, -drop * 0.25)
	_s.set_bone_global_pose(hips, pose)
	_turn("spine", Vector3(lean, 0.0, 0.0))
	for side: int in 2:
		var name_: String = SIDES[side]
		var out: float = (1.0 if side == LEFT else -1.0) * drop
		_bend("upperleg." + name_, "lowerleg." + name_, feet[side].origin, feet[side].origin, Vector3(out, 0.0, 1.0), 1.0)
		_s.set_bone_global_pose(_s.find_bone("foot." + name_), feet[side])


## Two bones reach for a goal, bending toward the pole.
func _bend(upper: String, lower: String, end: Vector3, goal: Vector3, pole: Vector3, give: float) -> void:
	var u: int = _s.find_bone(upper)
	var l: int = _s.find_bone(lower)
	var up: Transform3D = _s.get_bone_global_pose(u)
	var low: Transform3D = _s.get_bone_global_pose(l)
	var a: float = _s.get_bone_rest(l).origin.length()
	var b: float = _length_below(lower)
	var way: Vector3 = goal - up.origin
	var far: float = way.length()
	if far > (a + b) * 0.995 and give > 1.0:
		# The shoulder comes along a little.
		up.origin += way.normalized() * minf(far - (a + b) * 0.995, (a + b) * (give - 1.0))
		way = goal - up.origin
	far = clampf(way.length(), 0.05, (a + b) * 0.995)
	way = way.normalized()
	var along: float = (a * a - b * b + far * far) / (2.0 * far)
	pole = (pole - way * pole.dot(way)).normalized()
	var elbow: Vector3 = up.origin + way * along + pole * sqrt(maxf(a * a - along * along, 0.0))
	up.basis = Basis(Quaternion(up.basis.y.normalized(), (elbow - up.origin).normalized())) * up.basis
	_s.set_bone_global_pose(u, up)
	low = _s.get_bone_global_pose(l)
	low.basis = Basis(Quaternion(low.basis.y.normalized(), (up.origin + way * far - low.origin).normalized())) * low.basis
	_s.set_bone_global_pose(l, low)


func _length_below(lower: String) -> float:
	if lower.begins_with("lowerarm"):
		return _s.get_bone_global_rest(_s.find_bone(lower)).origin.distance_to(_wrist_rest(LEFT if lower.ends_with("l") else RIGHT))
	return _s.get_bone_rest(_s.find_bone(lower.replace("lowerleg", "foot"))).origin.length()


func _wrist_rest(side: int) -> Vector3:
	return Vector3(WizardArm.WRIST if side == LEFT else -WizardArm.WRIST, _rest_of("wrist." + SIDES[side]).origin.y, 0.0)


## The fist closes around a place, with the thumb along the axis, elbow down and out.
func _reach(side: int) -> void:
	var name_: String = SIDES[side]
	var out: float = 1.0 if side == LEFT else -1.0
	var into: Transform3D = _s.global_transform.affine_inverse()
	var hand: int = _s.find_bone("hand." + name_)
	var wrist: int = _s.find_bone("wrist." + name_)
	var hand_rest: Transform3D = _s.get_bone_global_rest(hand)
	var wrist_rest: Vector3 = _wrist_rest(side)
	# At rest the arms are stretched to the sides, palms down, thumbs forward.
	var open: Basis = Basis(Vector3(out, 0.0, 0.0), Vector3.DOWN, Vector3.BACK)
	var fist: Vector3 = Vector3(out * 0.845, wrist_rest.y - 0.036, 0.004)
	var now: Transform3D = _s.get_bone_global_pose(hand) * hand_rest.affine_inverse()
	var amount: float = smoothstep(0.0, 1.0, reach[side])
	var at: Vector3 = (now * fist).lerp(into * reach_at[side], amount)
	var thumb: Vector3 = (now.basis * Vector3.BACK).lerp((into.basis * reach_axis[side]).normalized(), amount)
	var shoulder: Vector3 = _pose_of("upperarm." + name_).origin
	# With the hand at the mouth the elbow goes out, or the sleeve would hang into the beard.
	var pole: Vector3 = Vector3(out * 0.75, -0.7, -0.25).lerp(Vector3(out, -0.05, -0.1), smoothstep(-0.2, 0.1, at.y - shoulder.y))
	var arm: Vector3 = (at - shoulder).normalized()
	var turn: Basis
	for i: int in 4:
		var along: Vector3 = arm
		# Straight along the arm a thumb cannot point, so it always wants up a little.
		var up: Vector3 = thumb + Vector3.UP * 0.2
		up = (up - along * up.dot(along)).normalized()
		var palm: Vector3 = along.cross(up) if side == LEFT else up.cross(along)
		turn = Basis(along, palm, up) * open.inverse()
		var to: Vector3 = at - turn * (fist - wrist_rest)
		var a: float = _s.get_bone_rest(_s.find_bone("lowerarm." + name_)).origin.length()
		var b: float = _length_below("lowerarm." + name_)
		var far: float = clampf((to - shoulder).length(), 0.05, (a + b) * 0.995)
		var way: Vector3 = (to - shoulder).normalized()
		var half: float = (a * a - b * b + far * far) / (2.0 * far)
		var bent: Vector3 = (pole - way * pole.dot(way)).normalized()
		arm = (way * far - way * half - bent * sqrt(maxf(a * a - half * half, 0.0))).normalized()
	var goal: Vector3 = at - turn * (fist - wrist_rest)
	if grip[side]:
		# Exactly as the player's own hand holds it.
		_straighten(side, into, shoulder)
		var held: Transform3D = into * grip[side].rest_of_hand(grip_at[side], grip_scale, _shown[side].x)
		turn = Basis(Quaternion(now.basis.orthonormalized()).slerp(Quaternion(held.basis.orthonormalized()), amount))
		goal = (now * wrist_rest).lerp(held * wrist_rest, amount)
		pole = _elbow_way(out, goal, shoulder, _shown[side].y)
	# Whatever floats toward the hand may still be across the room. The arm stays an arm.
	var longest: float = (_s.get_bone_rest(_s.find_bone("lowerarm." + name_)).origin.length() + _length_below("lowerarm." + name_)) * STRETCH * MOST_REACH
	var beyond: float = maxf(goal.distance_to(shoulder) - longest, 0.0)
	goal = shoulder + (goal - shoulder).limit_length(longest)
	_bend("upperarm." + name_, "lowerarm." + name_, goal, goal, pole, STRETCH)
	# A turned hand turns the forearm as well, and the wrist lies halfway between the two.
	var lower: int = _s.find_bone("lowerarm." + name_)
	var low_rest: Transform3D = _s.get_bone_global_rest(lower)
	var low: Transform3D = _s.get_bone_global_pose(lower) * low_rest.affine_inverse()
	var along_arm: Vector3 = (low.basis * Vector3(out, 0.0, 0.0)).normalized()
	var level: Basis = Basis(Quaternion((turn * Vector3(out, 0.0, 0.0)).normalized(), along_arm)) * turn
	var rolled: float = (low.basis * Vector3.UP).signed_angle_to(level * Vector3.UP, along_arm)
	# Nobody can turn a hand all the way around: past that it went the other way.
	rolled = -out * wrapf(-out * rolled, deg_to_rad(-90.0), deg_to_rad(270.0))
	var elbow: Vector3 = _s.get_bone_global_pose(lower).origin
	var turned: Basis = Basis(along_arm, rolled * FOREARM_ROLL) * low.basis.orthonormalized()
	_s.set_bone_global_pose(lower, Transform3D(turned * low_rest.basis, elbow))
	var between: Basis = Basis(along_arm, rolled * lerpf(FOREARM_ROLL, 1.0, 0.5)) * low.basis.orthonormalized()
	var whole: Quaternion = Quaternion(along_arm, (turn * Vector3(out, 0.0, 0.0)).normalized())
	between = Basis(Quaternion.IDENTITY.slerp(whole, 0.5)) * between
	_s.set_bone_global_pose(wrist, Transform3D(between, goal - between * wrist_rest) * _s.get_bone_global_rest(wrist))
	_s.set_bone_global_pose(hand, Transform3D(turn, goal - turn * wrist_rest) * hand_rest)
	if grip[side]:
		WizardArm.close(_s, grip[side], amount * lerpf(1.0, WizardArm.OPEN_FIST, smoothstep(0.0, WizardArm.OPEN_FROM, beyond)))
	else:
		WizardArm.bend(_s, side == LEFT, FIST * amount, FIST * amount, FIST_THUMB * amount)


## Where the elbow wants to go. With the hand at the mouth it goes out, or the sleeve would
## hang into the beard.
func _elbow_way(out: float, goal: Vector3, shoulder: Vector3, swing: float) -> Vector3:
	var way: Vector3 = (goal - shoulder).normalized()
	var usual: Vector3 = Vector3(out * 0.75, -0.7, -0.25).lerp(Vector3(out, -0.05, -0.1), smoothstep(-0.2, 0.1, goal.y - shoulder.y))
	return Basis(way, swing) * (usual - way * usual.dot(way)).normalized()


## Looks around the last answer for a better one.
func _straighten(side: int, into: Transform3D, shoulder: Vector3) -> void:
	var is_new: bool = _had[side] != grip[side]
	_had[side] = grip[side]
	if is_new:
		_found[side] = Vector2.ZERO
	var step: float = 0.5 if is_new else 0.12
	var best: float = _strain(side, into, shoulder, _found[side])
	for i: int in 24 if is_new else 5:
		var better: Vector2 = _found[side]
		for way: Vector2 in [Vector2.RIGHT, Vector2.LEFT, Vector2.UP, Vector2.DOWN]:
			var tried: Vector2 = _found[side] + way * step
			tried = Vector2(clampf(tried.x, -grip[side].play, grip[side].play), clampf(tried.y, -ELBOW_PLAY, ELBOW_PLAY))
			var strain: float = _strain(side, into, shoulder, tried)
			if strain < best - 0.00001:
				best = strain
				better = tried
		if better == _found[side]:
			step *= 0.5
		_found[side] = better
	_shown[side] = _found[side] if is_new else _shown[side].lerp(_found[side], 1.0 - exp(-10.0 * _delta))


## How uncomfortable the arm would be.
func _strain(side: int, into: Transform3D, shoulder: Vector3, how: Vector2) -> float:
	var out: float = 1.0 if side == LEFT else -1.0
	var held: Transform3D = into * grip[side].rest_of_hand(grip_at[side], grip_scale, how.x)
	var goal: Vector3 = held * _wrist_rest(side)
	var a: float = _s.get_bone_rest(_s.find_bone("lowerarm." + SIDES[side])).origin.length()
	var b: float = _length_below("lowerarm." + SIDES[side])
	var way: Vector3 = goal - shoulder
	var far: float = clampf(way.length(), 0.05, (a + b) * 0.995)
	var along: float = (a * a - b * b + far * far) / (2.0 * far)
	var elbow: Vector3 = shoulder + way.normalized() * along + _elbow_way(out, goal, shoulder, how.y) * sqrt(maxf(a * a - along * along, 0.0))
	var bent: float = (goal - elbow).angle_to(held.basis * Vector3(out, 0.0, 0.0))
	# Too far away is worse than anything.
	var missing: float = maxf(way.length() - (a + b) * STRETCH, 0.0) * 20.0
	return bent * bent + ELBOW_COST * how.y * how.y + TURN_COST * how.x * how.x + missing


func _make_face() -> void:
	var shut: float = sin(blink * PI)
	var low: float = clampf(lids + shut * 1.2, -0.4, 1.0)
	for side: int in 2:
		var name_: String = SIDES[side]
		var out: float = 1.0 if side == LEFT else -1.0
		_turn("eye." + name_, Vector3(-gaze.y, gaze.x, 0.0))
		_turn("lid_up." + name_, Vector3(lerpf(LID_OPEN, LID_SHUT, low) - gaze.y * 0.3 * (1.0 - shut), 0.0, out * anger * 0.42))
		_turn("lid_low." + name_, Vector3(lerpf(LOW_LID_OPEN, LID_SHUT, clampf(shut + maxf(lids - 0.2, 0.0) * 0.7, 0.0, 1.0)), 0.0, 0.0))
		# One brow has always been higher than the other.
		_turn("brow." + name_, Vector3(0.0, 0.0, -out * (anger * 0.62 - 0.06)))
		_shift("brow." + name_, Vector3(-out * 0.012 * anger, 0.016 * talk + (0.012 if side == LEFT else 0.0) - 0.034 * anger - 0.02 * maxf(lids, 0.0), 0.0))
		_turn("stache." + name_, Vector3(0.0, 0.0, out * (0.42 * grin + 0.05 * talk)))
	_turn("jaw", Vector3(talk * 0.42 + grin * 0.10, 0.0, 0.0))
	_resize("mouth", Vector3(0.85 + 0.9 * grin - 0.45 * purse, 0.75 + 0.3 * talk + 0.75 * grin - 0.4 * purse, 1.0 + 0.1 * grin))
	_resize("hat_eye", Vector3(1.0, 1.0, 1.0) * third_eye)

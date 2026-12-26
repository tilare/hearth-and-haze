class_name WizardOwnArm
extends Node3D
## One of the slim wizard's arms as the player sees it. The origin is the middle of whatever is
## held; the fingers start out along -Z, the thumb is +Y, and the palm of a right hand faces -X.
## The models are made by dev/wizard56/arms.py, the grips worked out by dev/fit59.py and written
## into the scenes by dev/arms59.py, always for a right hand: a left one is its mirror image.
##
## Held before a camera, the forearm always comes from an elbow beside the body, and the hand turns
## around what it holds as far as the grip allows, so that the wrist stays as straight as it can.

enum Which { LEFT, RIGHT }

const MODELS: Array[PackedScene] = [
	preload("res://player/wizard/own_l.glb"), preload("res://player/wizard/own_r.glb"),
]
const FINGERS: PackedStringArray = ["index", "middle", "ring", "thumb"]
## Only the player sees it.
const LAYERS: int = 64
## On a trip they glow less than the reflection, which stands in the dark.
const NIGHT_LIGHT: float = 0.45
## The last joint of a finger bends along with the one before it.
const LAST_JOINT: float = 0.75
## A thumb bends about this.
const THUMB_AXIS: Vector3 = Vector3(0.0, 0.933, 0.359)
## Behind the palm, in the measures of the model.
const WRIST: Vector3 = Vector3(0.0, 0.0, 0.0557)
## From the wrist to the end of the sleeve.
const ARM_LENGTH: float = 0.476
## A wrist bends no further than this, in radians.
const MOST_BEND: float = 0.75
const TURN_RATE: float = 14.0
## The longest it is ever stretched. Whatever is further away than that has not arrived yet:
## the open hand reaches out for it, not quite as far, and closes when it gets there.
const MOST_STRETCH: float = 0.45
const REACHING_STRETCH: float = 0.18
## How far away a thing is, beyond that, when the hand is wide open.
const OPEN_FROM: float = 0.35
const OPEN_FIST: float = 0.25

@export var side: Which = Which.RIGHT
## Radians each finger bends at the knuckle, and at the joints after it.
@export var index: Vector2 = Vector2(0.2, 0.1)
@export var middle: Vector2 = Vector2(0.2, 0.1)
@export var ring: Vector2 = Vector2(0.2, 0.1)
## Radians the thumb turns toward the palm, toward the fingers, and bends.
@export var thumb: Vector3 = Vector3.ZERO
## Radians index and ring finger close up to the middle one. At rest they are spread.
@export var close: float = 0.0
## The place in the hand that lies on the origin, in the measures of the model.
@export var hold: Vector3 = Vector3(-0.03, 0.0, -0.075)
@export var size: float = 0.78

@export_group("Wrist")
## Whether the arm moves by itself. Whoever places it otherwise switches this off.
@export var follows: bool = true
## What the hand may turn around, through the origin, and how far to either side.
@export var axis: Vector3 = Vector3.UP
@export_range(0.0, 3.0) var play: float = 0.0
## The elbow, as seen from the eyes.
@export var elbow: Vector3 = Vector3(0.33, -0.50, 0.0)

## Where the forearm goes from the wrist.
var forearm: Vector3 = Vector3(0.3, -0.5, 0.8)
## Meters by which the arm is longer than usual.
var stretch: float = 0.0

@onready var _model: Node3D = MODELS[side].instantiate()
var _skeleton: Skeleton3D
## From whatever is held to the hand, in this node's own directions. Zero once it is held.
var _apart: Vector3
## How far the hand has turned around what it holds.
var _swivel: float = 0.0
var _is_fresh: bool = true
## How small everything before the eyes is right now.
var _shrunk: float = 1.0


func _ready() -> void:
	add_to_group(WizardFigure.OWN_ARMS)
	add_child(_model)
	_skeleton = _model.find_children("*", "Skeleton3D", true, false)[0]
	for node: Node in _model.find_children("*", "MeshInstance3D", true, false):
		var part: MeshInstance3D = node as MeshInstance3D
		part.layers = LAYERS
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		part.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		part.material_override = WizardFigure.own_cloth()
		part.set_instance_shader_parameter(&"night_light", NIGHT_LIGHT)
	dress()
	arrange()


## Shows the sleeve of the robe the player wears.
func dress() -> void:
	for node: Node in _model.find_children("Sleeve_*", "MeshInstance3D", true, false):
		(node as MeshInstance3D).visible = node.name == "Sleeve_" + String(WizardFigure.worn)


func _process(delta: float) -> void:
	if not follows:
		return
	var eyes: Camera3D = _eyes() if is_visible_in_tree() else null
	if eyes:
		# In the measures of the arm, also if everything before the eyes is tiny.
		_come_from(global_transform.orthonormalized().affine_inverse() * (eyes.global_transform * (elbow * _shrunk)) / _shrunk, delta)
	_is_fresh = eyes == null


func _eyes() -> Camera3D:
	var above: Node = get_parent()
	while above and not above is Camera3D:
		if above is Node3D and above.get_parent() is Camera3D:
			_shrunk = (above as Node3D).scale.x
		above = above.get_parent()
	return above as Camera3D


## Finds the best turn for an arm that comes from there.
func _come_from(from: Vector3, delta: float) -> void:
	var about: Vector3 = axis.normalized()
	var best: float = _swivel
	for i: int in 3:
		var straight: Vector3 = Basis(about, best) * Vector3.BACK
		var wanted: Vector3 = from - _wrist_at(best)
		best = clampf(best + straight.slide(about).signed_angle_to(wanted.slide(about), about), -play, play)
	_swivel = best if _is_fresh else lerpf(_swivel, best, 1.0 - exp(-TURN_RATE * delta))
	var back: Vector3 = Basis(about, _swivel) * Vector3.BACK
	var way: Vector3 = from - _wrist_at(_swivel)
	forearm = back.slerp(way.normalized(), minf(MOST_BEND / maxf(back.angle_to(way), 0.001), 1.0))
	var length: float = ARM_LENGTH * size
	var beyond: float = maxf(way.length() - length - MOST_STRETCH, 0.0)
	var most: float = lerpf(MOST_STRETCH, REACHING_STRETCH, smoothstep(0.0, OPEN_FROM * 2.0, beyond))
	stretch = clampf(way.length() - length, 0.0, most)
	_apart = way.normalized() * maxf(way.length() - length - most, 0.0)
	arrange()


## Applies the pose. Called again whenever something about it has changed.
func arrange() -> void:
	var turn: Basis = Basis(axis.normalized(), _swivel)
	_model.transform = Transform3D(turn.scaled(Vector3.ONE * size), _apart - turn * held_at() * size)
	# The arm hangs on the hand, not the other way round.
	var back: Vector3 = turn.inverse() * forearm.normalized()
	var bend: Quaternion = Quaternion(Vector3.BACK, back)
	_put("forearm", _about(WRIST, Basis(bend)))
	_put("elbow", Transform3D(Basis.IDENTITY, back * stretch / size) * _about(WRIST, Basis(bend)))
	# The wrist itself takes half of the bend.
	_put("wrist", _about(WRIST, Basis(Quaternion.IDENTITY.slerp(bend, 0.5))))
	_put("hand", Transform3D.IDENTITY)
	var turns: Array[Quaternion] = finger_turns(closed())
	for i: int in turns.size():
		_bend_bone("%s_%d" % [FINGERS[i / 3], i % 3], Basis(turns[i]))


## How far the hand has closed around the thing, from 0 to 1.
func closed() -> float:
	return lerpf(1.0, OPEN_FIST, smoothstep(0.0, OPEN_FROM, _apart.length()))


## What lies on the origin, for this very hand.
func held_at() -> Vector3:
	return hold * Vector3(_out(), 1.0, 1.0)


## How the three joints of index, middle, ring finger and thumb turn compared to a hand at rest, in
## the directions of this node. The whole wizard bends his fingers with the same numbers.
func finger_turns(amount: float) -> Array[Quaternion]:
	var out: float = _out()
	var turns: Array[Quaternion] = []
	var beside: float = -close
	for finger: Vector2 in [index, middle, ring]:
		turns.append(Quaternion(Vector3.UP, out * finger.x * amount) * Quaternion(Vector3.RIGHT, beside * amount))
		beside += close
		turns.append(Quaternion(Vector3.UP, out * finger.y * amount))
		turns.append(Quaternion(Vector3.UP, out * finger.y * amount * LAST_JOINT))
	turns.append(Quaternion(Vector3.BACK, out * thumb.x * amount) * Quaternion(Vector3.RIGHT, -thumb.y * amount))
	turns.append(Quaternion(THUMB_AXIS, out * thumb.z * amount))
	turns.append(Quaternion(THUMB_AXIS, out * thumb.z * amount * LAST_JOINT))
	return turns


## Whether whatever it holds is still on its way to it.
func is_reaching() -> bool:
	return not _apart.is_zero_approx()


## Where the wrist is in the world.
func wrist() -> Vector3:
	return _model.global_transform * WRIST


## Radians the wrist is bent.
func strain() -> float:
	return (Basis(axis.normalized(), _swivel) * Vector3.BACK).angle_to(forearm)


func _out() -> float:
	return -1.0 if side == Which.LEFT else 1.0


func _wrist_at(swivel: float) -> Vector3:
	return Basis(axis.normalized(), swivel) * (WRIST - held_at()) * size


func _bend_bone(bone: String, by: Basis) -> void:
	var number: int = _skeleton.find_bone(bone)
	var rest: Transform3D = _skeleton.get_bone_global_rest(number)
	var parent: int = _skeleton.get_bone_parent(number)
	var moved: Transform3D = _skeleton.get_bone_global_pose(parent) * _skeleton.get_bone_global_rest(parent).affine_inverse()
	_skeleton.set_bone_global_pose(number, moved * _about(rest.origin, by) * rest)


func _put(bone: String, moved: Transform3D) -> void:
	var number: int = _skeleton.find_bone(bone)
	_skeleton.set_bone_global_pose(number, moved * _skeleton.get_bone_global_rest(number))


static func _about(point: Vector3, turn: Basis) -> Transform3D:
	return Transform3D(turn, point - turn * point)

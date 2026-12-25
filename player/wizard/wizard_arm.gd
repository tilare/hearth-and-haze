class_name WizardArm
extends Node3D
## One of the wizard's arms as the player sees it, cut from the same model as the
## reflection. The origin is the middle of whatever is held. The fingers start out
## along -Z, the thumb is up, and the palm of a right hand faces -X.
##
## Held before a camera, the forearm always comes from an elbow beside the body, and the
## hand turns around what it holds as far as the grip allows, so that the wrist stays as
## straight as it can.

enum Which { LEFT, RIGHT }

const MODELS: Array[PackedScene] = [
	preload("res://player/wizard/arm_l.glb"), preload("res://player/wizard/arm_r.glb"),
]
## Only the player sees it.
const LAYERS: int = 64
## How bright the night on the sleeves is, compared to the reflection.
const NIGHT_LIGHT: float = 0.45
## Bent fingers lie closer together than stretched ones.
const FINGERS_TOGETHER: float = 0.86
## The last joint of a left thumb bends about this.
const THUMB_AXIS: Vector3 = Vector3(0.56, 0.0, -0.83)
## Where the wrist bends, along the arm of the model.
const WRIST: float = 0.745
## A wrist bends no further than this, in radians.
const MOST_BEND: float = 0.62
const TURN_RATE: float = 14.0
## From the wrist to where the sleeve ends, at this size.
const ARM_LENGTH: float = 0.36
## The longest it is ever stretched. Whatever is further away than that has not arrived yet:
## the open hand reaches out for it, not quite as far, and closes when it gets there.
const MOST_STRETCH: float = 0.55
const REACHING_STRETCH: float = 0.22
## How far away a thing is, beyond that, when the hand is wide open.
const OPEN_FROM: float = 0.35
const OPEN_FIST: float = 0.3

@export var side: Which = Which.RIGHT
## Where the forearm goes from the wrist.
@export var forearm: Vector3 = Vector3(0.42, -0.5, 0.8)
## Radians the index finger bends at the knuckle and halfway, and the two others.
@export var index: Vector2 = Vector2(1.2, 0.6)
@export var fingers: Vector2 = Vector2(1.3, 0.6)
## Radians the thumb turns toward the palm, toward the fingers, and bends halfway.
@export var thumb: Vector3 = Vector3(0.3, 0.0, 0.8)
## The place in the hand that lies on the origin: along the arm, out of the back of the
## hand, toward the thumb. Measured on the model, whose arms are stretched to the sides.
@export var hold: Vector3 = Vector3(0.848, -0.045, 0.0)
@export var size: float = 0.85
## The wide sleeves of the robe would fill the view.
@export var sleeve_width: float = 0.62
## And how far they are pushed up the arm.
@export var sleeve_back: float = 0.05

@export_group("Wrist")
## Whether the arm moves by itself. Whoever places it otherwise switches this off.
@export var follows: bool = true
## What the hand may turn around, through the origin, and how far to either side.
@export var axis: Vector3 = Vector3.UP
@export_range(0.0, 3.0) var play: float = 0.6
## The elbow, as seen from the eyes.
@export var elbow: Vector3 = Vector3(0.33, -0.50, 0.0)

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
	add_child(_model)
	_skeleton = _model.find_children("*", "Skeleton3D", true, false)[0]
	var mesh: MeshInstance3D = _model.find_children("*", "MeshInstance3D", true, false)[0]
	mesh.layers = LAYERS
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mesh.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	WizardClothes.dress(mesh)
	mesh.set_instance_shader_parameter(&"night_light", NIGHT_LIGHT)
	arrange()


func _process(delta: float) -> void:
	if not follows:
		return
	var eyes: Camera3D = _eyes() if is_visible_in_tree() else null
	if eyes:
		# In the measures of the arm, also if everything before the eyes is tiny.
		_come_from(global_transform.orthonormalized().affine_inverse() * (eyes.global_transform * (elbow * _shrunk)) / _shrunk, delta)
		_is_fresh = false
	else:
		_is_fresh = true


func _eyes() -> Camera3D:
	var above: Node = get_parent()
	while above and not above is Camera3D:
		if above is Node3D and above.get_parent() is Camera3D:
			_shrunk = (above as Node3D).scale.x
		above = above.get_parent()
	return above as Camera3D


## Finds the best turn for an arm that comes from there.
func _come_from(from: Vector3, delta: float) -> void:
	var out: float = 1.0 if side == Which.LEFT else -1.0
	var about: Vector3 = axis.normalized()
	var best: float = _swivel
	for i: int in 3:
		var straight: Vector3 = _hand_turn(out, best) * Vector3(-out, 0.0, 0.0)
		var wanted: Vector3 = from - _wrist_at(out, best)
		best = clampf(best + straight.slide(about).signed_angle_to(wanted.slide(about), about), -play, play)
	_swivel = best if _is_fresh else lerpf(_swivel, best, 1.0 - exp(-TURN_RATE * delta))
	var back: Vector3 = _hand_turn(out, _swivel) * Vector3(-out, 0.0, 0.0)
	var way: Vector3 = from - _wrist_at(out, _swivel)
	var bent: float = back.angle_to(way)
	forearm = back.slerp(way.normalized(), minf(MOST_BEND / maxf(bent, 0.001), 1.0))
	var beyond: float = maxf(way.length() - ARM_LENGTH - MOST_STRETCH, 0.0)
	var most: float = lerpf(MOST_STRETCH, REACHING_STRETCH, smoothstep(0.0, OPEN_FROM * 2.0, beyond))
	stretch = clampf(way.length() - ARM_LENGTH, 0.0, most)
	_apart = way.normalized() * maxf(way.length() - ARM_LENGTH - most, 0.0)
	arrange()


func _hand_turn(out: float, swivel: float) -> Basis:
	return Basis(axis.normalized(), swivel) * _turn_of(out)


func _wrist_at(out: float, swivel: float) -> Vector3:
	return _hand_turn(out, swivel) * (Vector3(out * (WRIST - hold.x), -hold.y, -hold.z)) * size


## Applies the pose. Called again whenever something about it has changed.
func arrange() -> void:
	var suffix: String = "l" if side == Which.LEFT else "r"
	var out: float = 1.0 if side == Which.LEFT else -1.0
	var wrist: Vector3 = _bend_point()
	var turn: Basis = _hand_turn(out, _swivel)
	_model.transform = Transform3D(turn.scaled(Vector3.ONE * size), _apart - (turn * _held_at(out, wrist.y)) * size)
	# The arm hangs on the hand, not the other way round.
	var back: Vector3 = turn.inverse() * forearm.normalized()
	var bend: Basis = Basis(Quaternion(Vector3(-out, 0.0, 0.0), back))
	var arm: Transform3D = _about(wrist, bend)
	var narrow: Transform3D = Transform3D(Basis.IDENTITY, back * sleeve_back / size) * arm * _about(wrist, Basis.from_scale(Vector3(1.0, sleeve_width, sleeve_width)))
	var longer: Transform3D = Transform3D(Basis.IDENTITY, back * stretch / size)
	_put("upperarm." + suffix, longer * narrow)
	_put("lowerarm." + suffix, Transform3D(Basis.IDENTITY, back * stretch / size * 0.4) * arm)
	_put("sleeve_%s_0" % suffix, narrow)
	_put("sleeve_%s_1" % suffix, narrow)
	# The wrist itself takes half of the bend.
	_put("wrist." + suffix, _about(wrist, Basis(Quaternion.IDENTITY.slerp(Quaternion(bend), 0.5))))
	_put("hand." + suffix, Transform3D.IDENTITY)
	close(_skeleton, self, lerpf(1.0, OPEN_FIST, smoothstep(0.0, OPEN_FROM, _apart.length())))


## Where the hand of a whole wizard belongs, holding the same thing the same way: the
## place of the skeleton's origin, were the hand at rest. `at` is where this node would be,
## `swivel` how far that hand has turned around the thing.
func rest_of_hand(at: Transform3D, scale_: float, swivel: float) -> Transform3D:
	var out: float = 1.0 if side == Which.LEFT else -1.0
	var turn: Basis = at.basis.orthonormalized() * _hand_turn(out, swivel)
	return Transform3D(turn.scaled(Vector3.ONE * scale_), at.origin - turn * _held_at(out, _rest("wrist." + ("l" if side == Which.LEFT else "r")).origin.y) * scale_)


## Bends the fingers of any skeleton of the wizard the way this arm does.
static func close(skeleton: Skeleton3D, how: WizardArm, amount: float) -> void:
	bend(skeleton, how.side == Which.LEFT, how.index * amount, how.fingers * amount, how.thumb * amount, lerpf(1.0, FINGERS_TOGETHER, amount))


static func bend(skeleton: Skeleton3D, left: bool, first: Vector2, others: Vector2, by_thumb: Vector3, together: float = 1.0) -> void:
	var suffix: String = "l" if left else "r"
	var out: float = 1.0 if left else -1.0
	var narrow: Basis = Basis.from_scale(Vector3(1.0, 1.0, together))
	_bend_bone(skeleton, "index." + suffix, Basis(Vector3.BACK, -out * first.x))
	_bend_bone(skeleton, "index_tip." + suffix, Basis(Vector3.BACK, -out * first.y))
	_bend_bone(skeleton, "fingers." + suffix, Basis(Vector3.BACK, -out * others.x) * narrow)
	_bend_bone(skeleton, "tips." + suffix, Basis(Vector3.BACK, -out * others.y))
	_bend_bone(skeleton, "thumb." + suffix, Basis(Vector3.UP, out * by_thumb.y) * Basis(Vector3.BACK, -out * by_thumb.x))
	_bend_bone(skeleton, "thumb_tip." + suffix, Basis((THUMB_AXIS * Vector3(out, 1.0, 1.0)).normalized(), out * by_thumb.z))


static func _bend_bone(skeleton: Skeleton3D, bone: String, by: Basis) -> void:
	var number: int = skeleton.find_bone(bone)
	var rest: Transform3D = skeleton.get_bone_global_rest(number)
	var parent: int = skeleton.get_bone_parent(number)
	var moved: Transform3D = skeleton.get_bone_global_pose(parent) * skeleton.get_bone_global_rest(parent).affine_inverse()
	skeleton.set_bone_global_pose(number, moved * Transform3D(by, rest.origin) * Transform3D(rest.basis, Vector3.ZERO))


## At rest the arms are stretched to the sides, palms down, thumbs forward.
static func _turn_of(out: float) -> Basis:
	var open: Basis = Basis(Vector3(out, 0.0, 0.0), Vector3.DOWN, Vector3.BACK)
	return Basis(Vector3.FORWARD, Vector3(out, 0.0, 0.0), Vector3.UP) * open.inverse()


func _held_at(out: float, height: float) -> Vector3:
	return Vector3(out * hold.x, height + hold.y, hold.z)


## Whether whatever it holds is still on its way to it.
func is_reaching() -> bool:
	return not _apart.is_zero_approx()


## Where the wrist is in the world.
func wrist() -> Vector3:
	return _model.global_transform * _bend_point()


func _bend_point() -> Vector3:
	return Vector3(WRIST if side == Which.LEFT else -WRIST, _rest("wrist." + ("l" if side == Which.LEFT else "r")).origin.y, 0.0)


func _rest(bone: String) -> Transform3D:
	return _skeleton.get_bone_global_rest(_skeleton.find_bone(bone))


func _put(bone: String, moved: Transform3D) -> void:
	_skeleton.set_bone_global_pose(_skeleton.find_bone(bone), moved * _rest(bone))


static func _about(point: Vector3, turn: Basis) -> Transform3D:
	return Transform3D(turn, point - turn * point)

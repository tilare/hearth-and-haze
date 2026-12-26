class_name WizardBones
extends RefCounted
## The skeleton of the slim wizard while a pose is being made. Turns are compared to how a bone
## rests, about the axes of the skeleton (X to its left, Y up, Z ahead), so nobody has to know how
## the bones themselves lie. A bone is placed after its parent; `commit` hands all to the engine.

var skeleton: Skeleton3D
## Where every bone begins at rest and now, and how it is turned now, all in the skeleton's space.
var rest: PackedVector3Array = []
var at: PackedVector3Array = []
var turned: Array[Quaternion] = []

var _parents: PackedInt32Array = []
var _rest_turns: Array[Quaternion] = []
var _rest_places: PackedVector3Array = []
var _placed: PackedByteArray = []
var _moved: Dictionary[int, Vector3] = {}


func _init(of: Skeleton3D) -> void:
	skeleton = of
	for i: int in of.get_bone_count():
		var whole: Transform3D = of.get_bone_global_rest(i)
		_parents.append(of.get_bone_parent(i))
		rest.append(whole.origin)
		at.append(whole.origin)
		turned.append(Quaternion.IDENTITY)
		_rest_turns.append(whole.basis.get_rotation_quaternion())
		_rest_places.append(of.get_bone_rest(i).origin)
		_placed.append(0)


func id(bone: String) -> int:
	var found: int = skeleton.find_bone(bone)
	assert(found >= 0, "No bone " + bone)
	return found


## Two bones, left and right.
func pair(bone: String) -> PackedInt32Array:
	return [id(bone + ".l"), id(bone + ".r")]


func parent(bone: int) -> int:
	return _parents[bone]


func begin() -> void:
	_placed.fill(0)


## Turned and moved compared to its parent.
func bend(bone: int, turn: Quaternion, move: Vector3 = Vector3.ZERO) -> void:
	var up: int = _parents[bone]
	if up < 0:
		turned[bone] = turn
	else:
		turned[bone] = turned[up] * turn
	_settle(bone, up, move)


## Turned like this, whatever its parent does.
func turn_to(bone: int, turn: Quaternion, move: Vector3 = Vector3.ZERO) -> void:
	turned[bone] = turn
	_settle(bone, _parents[bone], move)


func _settle(bone: int, up: int, move: Vector3) -> void:
	at[bone] = rest[bone] + move if up < 0 else at[up] + turned[up] * (rest[bone] - rest[up] + move)
	if move != Vector3.ZERO or _moved.has(bone):
		_moved[bone] = move
	_placed[bone] = 1


## Where a place on the resting body went along with this bone.
func carried(bone: int, place: Vector3) -> Vector3:
	return at[bone] + turned[bone] * (place - rest[bone])


func commit() -> void:
	for i: int in _parents.size():
		if _placed[i] == 0:
			bend(i, Quaternion.IDENTITY)
	for i: int in _parents.size():
		var up: int = _parents[i]
		var whole: Quaternion = turned[i] * _rest_turns[i]
		if up >= 0:
			whole = (turned[up] * _rest_turns[up]).inverse() * whole
		skeleton.set_bone_pose_rotation(i, whole.normalized())
	for bone: int in _moved:
		var up: int = _parents[bone]
		var move: Vector3 = _moved[bone]
		skeleton.set_bone_pose_position(bone, _rest_places[bone] + (move if up < 0 else _rest_turns[up].inverse() * move))


## The turn that brings a direction and whatever points sideways from it to another pair of them.
static func between(from: Vector3, from_side: Vector3, to: Vector3, to_side: Vector3) -> Quaternion:
	return (_frame(to, to_side) * _frame(from, from_side).inverse()).get_rotation_quaternion()


static func _frame(along: Vector3, side: Vector3) -> Basis:
	var z: Vector3 = along.normalized()
	var x: Vector3 = side - z * side.dot(z)
	if x.length_squared() < 1e-8:
		x = z.cross(Vector3.UP if absf(z.y) < 0.9 else Vector3.RIGHT)
	x = x.normalized()
	return Basis(x, z.cross(x), z)

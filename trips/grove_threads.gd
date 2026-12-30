class_name GroveThreads
extends MeshInstance3D
## The threads in the floor that join everything in the room to the middle of the rug, as one flat mesh.
## Made when the room is, from where things stand, so nothing has to be done after moving one.

## Where they meet, on the rug.
const HEART: Vector3 = Vector3(0.293, 0.0, 0.1)
const RUG_RADIUS: float = 2.0
const RUG_HEIGHT: float = 0.031
const FLOOR_HEIGHT: float = 0.012
## Things within the tower only.
const REACH: float = 5.3
const PIECE: float = 0.06
const WIDTH: float = 0.017
const BRANCH_EVERY: float = 0.55
## Always the same ones.
const SEED: int = 7

var _dice: RandomNumberGenerator = RandomNumberGenerator.new()
var _points: PackedVector3Array = []
var _along: PackedVector2Array = []
var _numbers: PackedColorArray = []
var _corners: PackedInt32Array = []


## Joins these places on the floor.
func join(places: Array[Vector3]) -> void:
	_dice.seed = SEED
	for place: Vector3 in places:
		var flat: Vector3 = Vector3(place.x, 0.0, place.z)
		if flat.length() < REACH and absf(place.y) < 0.2 and flat.distance_to(HEART) > 0.8:
			_run(HEART, flat, WIDTH, 0.0, 2)
			_run(HEART, flat.rotated(Vector3.UP, _dice.randf_range(-0.16, 0.16)), WIDTH * 0.7, 0.0, 1)
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = _points
	arrays[Mesh.ARRAY_TEX_UV] = _along
	arrays[Mesh.ARRAY_COLOR] = _numbers
	arrays[Mesh.ARRAY_INDEX] = _corners
	var made: ArrayMesh = ArrayMesh.new()
	made.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh = made


## One thread, wandering, and those that part from it.
func _run(from: Vector3, to: Vector3, width: float, began: float, parts: int) -> void:
	var way: Vector3 = to - from
	var side: Vector3 = way.normalized().cross(Vector3.UP)
	var steps: int = maxi(3, ceili(way.length() / PIECE))
	var phases: Vector3 = Vector3(_dice.randf(), _dice.randf(), _dice.randf()) * TAU
	var wander: float = minf(way.length() * 0.055, 0.17)
	var own: float = _dice.randf()
	var branches: float = _dice.randf_range(0.3, 1.0) * BRANCH_EVERY
	var before: Vector3 = from
	for step: int in steps + 1:
		var share: float = float(step) / steps
		var far: float = share * way.length()
		# It comes back to its line at both ends.
		var off: float = sin(share * PI) * wander * (sin(far * 1.9 + phases.x) + 0.6 * sin(far * 4.3 + phases.y) + 0.25 * sin(far * 10.0 + phases.z))
		var place: Vector3 = from + way * share + side * off
		var ahead: Vector3 = (place - before).normalized() if step > 0 else way.normalized()
		var across: Vector3 = ahead.cross(Vector3.UP) * width * (1.0 - 0.55 * share)
		place.y = RUG_HEIGHT if Vector2(place.x - HEART.x, place.z - HEART.z).length() < RUG_RADIUS else FLOOR_HEIGHT
		for sign_: float in [-1.0, 1.0]:
			_points.append(place + across * sign_)
			_along.append(Vector2(sign_, began + far))
			_numbers.append(Color(own, share, 0.0))
		if step > 0:
			var last: int = _points.size()
			_corners.append_array([last - 4, last - 3, last - 2, last - 3, last - 1, last - 2])
		if parts > 0 and far > branches and share < 0.9:
			branches += _dice.randf_range(0.6, 1.4) * BRANCH_EVERY
			var turn: float = _dice.randf_range(0.45, 1.0) * (1.0 if _dice.randf() > 0.5 else -1.0)
			var end: Vector3 = place + ahead.rotated(Vector3.UP, turn) * _dice.randf_range(0.35, 0.95)
			end.y = 0.0
			if end.length() < REACH:
				_run(Vector3(place.x, 0.0, place.z), end, width * 0.62, began + far, parts - 1)
		before = Vector3(place.x, 0.0, place.z)

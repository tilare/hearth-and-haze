class_name Fish
extends Node3D
## One inhabitant of the aquarium. It swims from one idea to the next without touching
## the glass or the sunken tower. What its kind does differently is in its FishHabit.
## Everything is in the coordinates of the water.

## The part of the globe that fish use, from its middle, and the sunken tower in it.
const ROOM: float = 0.40
const CEILING: float = 0.23
const FLOOR: float = -0.26
const TOWER: Vector3 = Vector3(-0.13, 0.0, -0.10)
const TOWER_RADIUS: float = 0.13
const TOWER_TOP: float = 0.06
const TURN_RATE: float = 2.4
const FRIGHT_SECONDS: float = 1.6
## Looks around for others only every so many frames.
const LOOKS_EVERY: int = 4

var data: CatchData
## Where it is wanted, e.g. in front of whoever looks at it. Vector3.INF lets it be.
var called_to: Vector3 = Vector3.INF
## Everybody in the aquarium, itself included.
var tank: Array[Fish] = []
var habit: FishHabit
## Set by the habit: a factor on its pace, how it shines, how far it has swollen, how it leans
## around the way it swims, and around the axis from side to side.
var haste: float = 1.0
var glow: float = 0.6
var puffed: float = 0.0
var roll: float = 0.0
var roll_around: float = 0.0
## Somebody is after it, for this many seconds.
var chased: float = 0.0
## How fast it turns, in radians per second, to the left.
var turning: float = 0.0

var _velocity: Vector3 = Vector3(0.0, 0.0, 0.05)
var _goal: Vector3
var _goal_left: float = 0.0
var _fright: float = 0.0
var _beat: float = randf() * TAU
var _bend: float = 0.0
var _leaning: float = 0.0
var _aside: Vector3 = Vector3.ZERO
var _size: float = 0.06
var _body: Node3D
var _meshes: Array[MeshInstance3D] = []


## Moves in, with the model from the hook.
func settle(new_data: CatchData, at: Vector3, others: Array[Fish]) -> void:
	data = new_data
	tank = others
	var model: Node3D = data.scene.instantiate() as Node3D
	_body = model.get_node("Model") as Node3D
	model.remove_child(_body)
	model.free()
	for part: Node in _body.find_children("*", "", true, false):
		part.owner = null
	_body.owner = null
	add_child(_body)
	_body.transform = Transform3D.IDENTITY.scaled(Vector3.ONE * data.swimming_size)
	_meshes.assign(_body.find_children("*", "MeshInstance3D", true, false))
	if _body is MeshInstance3D:
		_meshes.push_front(_body as MeshInstance3D)
	for mesh: MeshInstance3D in _meshes:
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mesh.extra_cull_margin = 0.05
	_size = _meshes[0].mesh.get_aabb().size.z * 0.5 * data.swimming_size
	position = at
	_velocity = Vector3.DOWN * 0.3
	habit = (data.habit.new() if data.habit else FishHabit.new()) as FishHabit
	habit.fish = self
	habit.begin()


## From nose to tail, in the aquarium.
func length() -> float:
	return _size * 2.0


## Drops what it was up to.
func think_again() -> void:
	_goal_left = 0.0


func startle(from: Vector3) -> void:
	if not habit.startled():
		return
	_fright = FRIGHT_SECONDS
	_velocity += (position - from).normalized() * 0.35
	_goal_left = 0.0


func _process(delta: float) -> void:
	var step: float = minf(delta, 0.05)
	_fright = maxf(_fright - delta, 0.0)
	_goal_left -= delta
	chased = maxf(chased - delta, 0.0)
	habit.think(step)
	var goal: Vector3 = called_to if called_to.is_finite() else _goal
	if not called_to.is_finite() and (_goal_left <= 0.0 or position.distance_to(_goal) < 0.05):
		var idea: Vector3 = habit.idea()
		_goal = _inside(idea) if idea.is_finite() else _somewhere()
		_goal_left = randf_range(3.0, 9.0)
	var speed: float = data.pace * (haste + 2.5 * _fright / FRIGHT_SECONDS + 1.6 * clampf(chased * 4.0, 0.0, 1.0))
	var away: Vector3 = goal - position
	# Arrives slowly, and keeps turning a little on the spot.
	var wanted: Vector3 = away.normalized() * speed * clampf(away.length() / 0.12, 0.12, 1.0)
	_velocity = _velocity.lerp(wanted + _push() + _make_way() + habit.push(), 1.0 - exp(-TURN_RATE * step))
	position = _inside(position + _velocity * step)
	_face(step)
	_beat += delta * (3.0 + _velocity.length() * 75.0)
	for mesh: MeshInstance3D in _meshes:
		mesh.set_instance_shader_parameter("beat", _beat)
		mesh.set_instance_shader_parameter("bend", _bend)
		mesh.set_instance_shader_parameter("glow", glow)
		mesh.set_instance_shader_parameter("puffed", puffed)


## Past the others rather than through them; the smaller one does most of it.
func _make_way() -> Vector3:
	if (Engine.get_process_frames() + get_instance_id()) % LOOKS_EVERY != 0:
		return _aside
	_aside = Vector3.ZERO
	for one: Fish in tank:
		if one == self or one.data == data:
			continue
		var between: Vector3 = position - one.position
		var room: float = 0.03 + (_size + one._size) * 0.6
		var far: float = between.length()
		if far < room and far > 0.001:
			_aside += between / far * (1.0 - far / room) * 0.28 * one._size / (one._size + _size)
	return _aside


## Around the tower rather than through it.
func _push() -> Vector3:
	if position.y > TOWER_TOP + _size:
		return Vector3.ZERO
	var out: Vector3 = Vector3(position.x - TOWER.x, 0.0, position.z - TOWER.z)
	var close: float = 1.0 - smoothstep(TOWER_RADIUS, TOWER_RADIUS + 0.07 + _size, out.length())
	return (out.normalized() + Vector3.UP * 0.4) * close * 0.35


func _inside(point: Vector3) -> Vector3:
	point.y = clampf(point.y, FLOOR, CEILING)
	var room: float = sqrt(maxf(pow(ROOM + 0.05 - _size * 0.7, 2.0) - point.y * point.y, 0.01))
	var flat: Vector2 = Vector2(point.x, point.z).limit_length(room)
	return Vector3(flat.x, point.y, flat.y)


func _somewhere() -> Vector3:
	var angle: float = randf() * TAU
	var far: float = sqrt(randf()) * ROOM * 0.9
	return _inside(Vector3(cos(angle) * far, randf_range(FLOOR, CEILING), sin(angle) * far))


func _face(delta: float) -> void:
	var ahead: Vector3 = Vector3(_velocity.x, _velocity.y * 0.5, _velocity.z)
	if called_to.is_finite() and position.distance_to(called_to) < 0.07:
		# Shows its side.
		ahead = Vector3(1.0, 0.05 * sin(_beat * 0.1), 0.15)
	# Straight up or down has no direction to face.
	if Vector2(ahead.x, ahead.z).length() < 0.004:
		return
	var goal: Basis = Basis.looking_at(ahead.normalized())
	var before: Vector3 = basis.z
	var straight: Basis = basis * Basis(Vector3.BACK, -_leaning)
	straight = Basis(straight.get_rotation_quaternion().slerp(goal.get_rotation_quaternion(), 1.0 - exp(-4.0 * delta)))
	_leaning = roll
	basis = straight * Basis(Vector3.BACK, _leaning)
	_body.basis = Basis(Vector3.RIGHT, roll_around).scaled(Vector3.ONE * data.swimming_size)
	# The body follows the curve it swims, whatever its length.
	turning = lerpf(turning, before.signed_angle_to(basis.z, Vector3.UP) / maxf(delta, 0.001), 1.0 - exp(-6.0 * delta))
	_bend = -clampf(turning, -1.7, 1.7) * 0.2 * data.swimming_size / maxf(length(), 0.01)

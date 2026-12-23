class_name Fish
extends Node3D
## One inhabitant of the aquarium. It swims from one idea to the next without touching
## the glass or the sunken tower. Everything is in the coordinates of the water.

## The part of the globe that fish use, from its middle, and the sunken tower in it.
const ROOM: float = 0.40
const CEILING: float = 0.23
const FLOOR: float = -0.26
const TOWER: Vector3 = Vector3(-0.13, 0.0, -0.10)
const TOWER_RADIUS: float = 0.13
const TOWER_TOP: float = 0.06
const TURN_RATE: float = 2.4
const FRIGHT_SECONDS: float = 1.6

var data: CatchData
## Where it is wanted, e.g. in front of whoever looks at it. Vector3.INF lets it be.
var called_to: Vector3 = Vector3.INF

var _velocity: Vector3 = Vector3(0.0, 0.0, 0.05)
var _goal: Vector3
var _goal_left: float = 0.0
var _fright: float = 0.0
var _beat: float = 0.0
var _size: float = 0.06
var _meshes: Array[MeshInstance3D] = []


## Moves in, with the model from the hook.
func settle(new_data: CatchData, at: Vector3) -> void:
	data = new_data
	var model: Node3D = data.scene.instantiate() as Node3D
	var body: Node3D = model.get_node("Model") as Node3D
	model.remove_child(body)
	model.free()
	body.owner = null
	add_child(body)
	body.transform = Transform3D.IDENTITY.scaled(Vector3.ONE * data.swimming_size)
	_meshes.assign(body.find_children("*", "MeshInstance3D", true, false))
	if body is MeshInstance3D:
		_meshes.append(body as MeshInstance3D)
	var box: AABB = _meshes[0].mesh.get_aabb()
	_size = box.size.z * 0.5 * data.swimming_size
	position = at
	_velocity = Vector3.DOWN * 0.3


func startle(from: Vector3) -> void:
	_fright = FRIGHT_SECONDS
	_velocity += (position - from).normalized() * 0.35
	_goal_left = 0.0


func _process(delta: float) -> void:
	var step: float = minf(delta, 0.05)
	_fright = maxf(_fright - delta, 0.0)
	_goal_left -= delta
	var goal: Vector3 = called_to if called_to.is_finite() else _goal
	if not called_to.is_finite() and (_goal_left <= 0.0 or position.distance_to(_goal) < 0.05):
		_goal = _somewhere()
		_goal_left = randf_range(3.0, 9.0)
	var speed: float = data.pace * (1.0 + 2.5 * _fright / FRIGHT_SECONDS)
	var away: Vector3 = goal - position
	# Arrives slowly, and keeps turning a little on the spot.
	var wanted: Vector3 = away.normalized() * speed * clampf(away.length() / 0.12, 0.12, 1.0)
	_velocity = _velocity.lerp(wanted + _push(), 1.0 - exp(-TURN_RATE * step))
	position = _inside(position + _velocity * step)
	_face(step)
	_beat += delta * (3.0 + _velocity.length() * 75.0)
	for mesh: MeshInstance3D in _meshes:
		mesh.set_instance_shader_parameter("beat", _beat)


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
	basis = Basis(basis.get_rotation_quaternion().slerp(goal.get_rotation_quaternion(), 1.0 - exp(-4.0 * delta)))

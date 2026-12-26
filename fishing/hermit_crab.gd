class_name HermitCrab
extends Fish
## Lives in somebody's lost teacup at the bottom of the aquarium. It walks, considers, and is not at
## home as soon as anybody taps the glass.

## Stones and the like, as x, z and radius (dev/props36/make_aquarium.py).
const IN_THE_WAY: Array[Vector3] = [
	Vector3(0.20, 0.13, 0.05), Vector3(-0.02, 0.24, 0.04), Vector3(0.10, -0.23, 0.045),
	Vector3(-0.27, -0.02, 0.04), Vector3(0.30, -0.06, 0.035), Vector3(0.20, -0.02, 0.02),
	Vector3(0.06, 0.17, 0.03), Vector3(-0.05, 0.30, 0.03), Vector3(-0.13, -0.10, 0.10),
]
const ROOM_ON_SAND: float = 0.31
const HIDE_SECONDS: float = 5.0
## How far the cup sinks onto its back when nobody carries it.
const SET_DOWN: float = 0.40
const STRIDE: float = 0.0055
## From its middle to the tips of its claws.
const GIRTH: float = 0.042

var _hidden: float = 0.0
var _hide_left: float = 0.0
var _pause: float = 2.0
var _heading: float = 0.0
var _landed: bool = false
var _stuck: float = 0.0


## The sand, as in dev/props36/make_aquarium.py without its finest ripples: change both.
static func height(x: float, z: float) -> float:
	var y: float = -0.306 + 0.012 * sin(x * 9.0 + 1.2 + z * 3.0) + 0.009 * sin(z * 11.0 - x * 4.0 + 0.6)
	var way: float = x * 0.80 + z * 0.60 + 0.018 * sin(x * 14.0 - z * 17.0) + 0.010 * sin(z * 31.0 + x * 9.0)
	y += 0.0026 * pow(absf(sin(way * 74.0)), 0.8) * (0.55 + 0.45 * sin(x * 8.0 - z * 6.0))
	var out: float = Vector2(x - TOWER.x, z - TOWER.z).length()
	y -= 0.010 * exp(-pow((out - 0.078) / 0.022, 2.0))
	y += 0.012 * exp(-(pow(x - TOWER.x - 0.09, 2.0) + pow(z - TOWER.z - 0.07, 2.0)) / 0.0040)
	return clampf(y, -0.332, -0.280)


func settle(new_data: CatchData, at: Vector3, others: Array[Fish]) -> void:
	super(new_data, at, others)
	_velocity = Vector3.ZERO
	_hidden = 1.0
	_hide_left = 2.0


func startle(_from: Vector3) -> void:
	_hide_left = randf_range(0.8, 1.3) * HIDE_SECONDS


func is_hiding() -> bool:
	return _hidden > 0.5


func _process(delta: float) -> void:
	var step: float = minf(delta, 0.05)
	_hide_left -= step
	# In at once, out with many second thoughts.
	var goal: float = 1.0 if _hide_left > 0.0 else 0.0
	if _hide_left < 0.0 and _hide_left > -2.0:
		goal = 0.62
	_hidden = move_toward(_hidden, goal, step * (6.0 if goal > _hidden else 0.55))
	if not _landed:
		_sink(step)
	elif _hidden < 0.05:
		_walk(step)
	_show()


func _sink(step: float) -> void:
	position.y -= 0.16 * step
	var flat: Vector2 = _free(Vector2(position.x, position.z), step)
	position = Vector3(flat.x, position.y, flat.y)
	if position.y <= height(position.x, position.z):
		_landed = true


func _walk(step: float) -> void:
	_pause -= step
	var goal: Vector3 = called_to if called_to.is_finite() else _goal
	var away: Vector2 = Vector2(goal.x - position.x, goal.z - position.z)
	if away.length() < 0.025:
		if _pause < -1.0 or not called_to.is_finite():
			_pause = randf_range(1.5, 7.0)
		_choose()
	if _pause > 0.0 and not called_to.is_finite():
		return
	if away.length() < 0.025:
		return
	var wanted: float = atan2(-away.x, -away.y)
	_heading = rotate_toward(_heading, wanted, step * 1.3)
	var turned: float = absf(angle_difference(_heading, wanted))
	var speed: float = data.pace * (1.6 if called_to.is_finite() else 1.0) * clampf(1.2 - turned, 0.1, 1.0)
	var before: Vector2 = Vector2(position.x, position.z)
	var after: Vector2 = _free(before + Vector2(-sin(_heading), -cos(_heading)) * speed * step, step)
	position = Vector3(after.x, height(after.x, after.y), after.y)
	# Something is in the way and stays there. Somewhere else is nice, too.
	_stuck = _stuck + step if before.distance_to(after) < speed * step * 0.4 else 0.0
	if _stuck > 1.5:
		_stuck = 0.0
		_choose()
	_beat += (before.distance_to(after) + turned * step * 0.01) / STRIDE


## Pushed out of stones, and in from the glass.
func _free(at: Vector2, step: float) -> Vector2:
	for thing: Vector3 in IN_THE_WAY:
		var out: Vector2 = at - Vector2(thing.x, thing.y)
		var near: float = thing.z + GIRTH - out.length()
		if near > 0.0:
			# Slides along, whichever side is nearer to where it wants to go.
			var along: Vector2 = out.orthogonal().normalized()
			along *= signf(along.dot(Vector2(-sin(_heading), -cos(_heading))) + 0.001)
			at += (out.normalized() + along * 0.6) * minf(near, step * 0.05)
	return at.limit_length(ROOM_ON_SAND)


func _choose() -> void:
	for attempt: int in 12:
		var angle: float = randf() * TAU
		var far: float = sqrt(randf()) * ROOM_ON_SAND
		_goal = Vector3(cos(angle) * far, 0.0, sin(angle) * far)
		if IN_THE_WAY.all(func(thing: Vector3) -> bool:
				return Vector2(_goal.x - thing.x, _goal.z - thing.y).length() > thing.z + GIRTH):
			return


func _show() -> void:
	var e: float = 0.02
	var slope: Vector3 = Vector3.UP
	if _landed:
		slope = Vector3(height(position.x - e, position.z) - height(position.x + e, position.z), 2.0 * e,
				height(position.x, position.z - e) - height(position.x, position.z + e)).normalized()
	var ahead: Vector3 = Vector3(-sin(_heading), 0.0, -cos(_heading)).slide(slope).normalized()
	basis = Basis.looking_at(ahead, slope)
	# The cup rocks with every step, and sits down when it is alone.
	_body.rotation = Vector3(SET_DOWN * smoothstep(0.3, 1.0, _hidden) + 0.03 * sin(_beat) * (1.0 - _hidden), 0.0, 0.04 * sin(_beat * 0.5) * (1.0 - _hidden))
	for mesh: MeshInstance3D in _meshes:
		mesh.set_instance_shader_parameter("beat", _beat)
		mesh.set_instance_shader_parameter("hidden", smoothstep(0.0, 1.0, _hidden))

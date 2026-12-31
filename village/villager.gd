class_name Villager
extends MeshInstance3D
## One of the people in the valley. The shader moves arms and legs, this walks them about and says what they do.
## Where they go, and when, is up to Villagers.

## The shader has the same list, and so has dev/props36/folk.py.
enum Pose {
	STAND, WALK, CARRY, LANTERN, SHOULDER, CHAT, SIT, DOZE, LIE, HOE, SCYTHE, HAMMER, SWEEP, FISH,
	WAVE, POINT, DIG, THROW, TEND, CHOP, HANG, DRINK, CHEER, PAINT, KNIT, WIND, FORK, PICK,
}

const CHANGE_SECONDS: float = 0.6
const TURN_RATE: float = 5.0
## How much of a step a meter is, in radians, for somebody 1 m tall.
const STEPS: float = 11.0
## Everybody keeps a little to one side of the path, in meters.
const ASIDE: float = 0.42
const TOOLS: String = "res://assets/models/wizard_props/folk_%s.res"
## What is carried over the shoulder, and what in front.
const LONG: Array[StringName] = [&"hoe", &"scythe", &"fork", &"shovel", &"broom", &"axe", &"rod"]
const BULKY: Array[StringName] = [&"basket", &"washing", &"bucket", &"sack", &"crate"]
const LANTERN_TOOL: StringName = &"lantern"

var data: VillagerData
## Where they are, or are going.
var place: VillagePlace
## Different for everybody, 0 to 1.
var lot: float

var _path: PackedVector3Array = []
var _next: int = 0
## Which part of the path lies on the net, and its points there.
var _on_net: Vector2i
var _nodes: PackedInt64Array = []
var _came_from: VillagePlace
var _spot: int = 0
var _wait: float = 0.0
var _at: Vector3
var _yaw: float = 0.0
var _facing: float = 0.0
var _off: float = 0.0
var _walked: float = 0.0
var _stride: float = 0.0
var _pose: Pose = Pose.STAND
var _new_pose: Pose = Pose.STAND
var _changing: float = 0.0
var _tool_name: StringName
var _look: Vector2
var _wants_look: Vector2
var _reacting: float = 0.0
var _reaction: Pose
var _is_dark: bool = false
var _tilt: float = 0.0

var _tool: MeshInstance3D = MeshInstance3D.new()


func set_up(who: VillagerData, number: float) -> void:
	data = who
	lot = number
	name = String(who.id).to_pascal_case()
	mesh = load(who.mesh) as Mesh
	# Children have large heads already; this only makes them small.
	scale = Vector3.ONE * who.size
	add_child(_tool)
	for one: MeshInstance3D in [self, _tool]:
		one.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		one.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		one.extra_cull_margin = 0.6
	_tell(&"late", lot)


## There at once.
func put(where: VillagePlace) -> void:
	place = where
	_came_from = where
	_path = []
	_reacting = 0.0
	_spot = int(lot * 97.0) % where.spots.size()
	_wait = where.dwell * lot
	_at = where.spots[_spot]
	_yaw = deg_to_rad(where.yaws[_spot])
	_facing = _yaw
	_stride = 0.0
	_off = 0.0
	_wants_look = Vector2.ZERO
	_tilt = where.tilt
	visible = not where.is_inside
	_take(where.tool)
	_turn_to(where.pose)
	_pose = _new_pose
	_changing = 0.0
	_show_pose()
	_stand()


## Walks there, over the net of paths.
func go(where: VillagePlace, net: AStar3D) -> void:
	if where == place:
		return
	var way: PackedVector3Array = []
	var start: int
	if _path.is_empty():
		start = place.node
		way.append_array(place.way)
	elif _next <= _on_net.y:
		# On the paths, or on the way to them: go on to the next crossing.
		var join: int = maxi(_next, _on_net.x)
		way = _path.slice(_next, join + 1)
		start = int(_nodes[join - _on_net.x])
	else:
		# Nearly there: back the way they came.
		for index: int in range(_next - 1, _on_net.y - 1, -1):
			way.append(_path[index])
		start = int(_nodes[-1])
	var before: int = maxi(way.size() - 1, 0)
	if way.is_empty():
		way.append(net.get_point_position(start))
	_nodes = net.get_id_path(start, where.node)
	for index: int in range(1, _nodes.size()):
		way.append(net.get_point_position(int(_nodes[index])))
	_on_net = Vector2i(before, before + _nodes.size() - 1)
	for index: int in range(where.way.size() - 1, -1, -1):
		way.append(where.way[index])
	way.append(where.spots[0])
	_came_from = place
	place = where
	_path = way
	_next = 0
	_spot = 0
	_reacting = 0.0
	_wants_look = Vector2.ZERO
	_tilt = 0.0
	visible = true
	_dress_for_the_road()


func is_walking() -> bool:
	return not _path.is_empty()


func is_inside() -> bool:
	return place.is_inside and _path.is_empty()


func is_asleep() -> bool:
	return place.pose == Pose.DOZE or place.pose == Pose.LIE


func pose() -> Pose:
	return _new_pose


## Around the middle of them, in the frame of the valley.
func middle() -> Vector3:
	return _at + Vector3.UP * data.size * (0.55 if _tilt == 0.0 else 0.25)


func feet() -> Vector3:
	return _at


## How many meters are left to walk.
func way_left() -> float:
	var left: float = 0.0
	var from: Vector3 = _at
	for index: int in range(_next, _path.size()):
		left += from.distance_to(_path[index])
		from = _path[index]
	return left


## Something catches their eye: `toward` in the frame of the valley. Whoever walks or sleeps misses it.
func react(with: Pose, toward: Vector3, seconds: float) -> bool:
	if is_walking() or is_inside() or is_asleep():
		return false
	_reacting = seconds
	_reaction = with
	var way: Vector3 = toward - _at
	var turned: float = atan2(way.x, way.z)
	var high: float = atan2(way.y, Vector2(way.x, way.z).length())
	if place.is_seated:
		_wants_look = Vector2(clampf(angle_difference(_yaw, turned), -1.1, 1.1), clampf(high, -0.3, 0.6))
	else:
		_yaw = turned
		_wants_look = Vector2(0.0, clampf(high, -0.3, 0.6))
	if with != Pose.STAND and not (place.is_seated and with == Pose.CHEER):
		_take(&"")
		_turn_to(with)
	return true


func calm_down() -> void:
	if _reacting > 0.0:
		_reacting = 0.0
		_go_back_to_work()


func see_dark(is_dark: bool) -> void:
	if is_dark == _is_dark:
		return
	_is_dark = is_dark
	_tell(&"lit", 1.0 if is_dark else 0.0)
	if is_walking():
		_dress_for_the_road()


## `passed` is how much time has gone by for them, `delta` for whoever watches: the hourglass makes them hurry.
func live(passed: float, delta: float) -> void:
	if is_inside():
		return
	var moves: bool = true
	if is_walking():
		_walk(passed * data.pace, delta)
	elif _reacting > 0.0:
		_reacting -= passed
		if _reacting <= 0.0:
			_go_back_to_work()
	elif place.spots.size() > 1:
		moves = _go_about(passed, delta)
	else:
		moves = false
	if _changing > 0.0:
		_changing += delta / CHANGE_SECONDS
		if _changing >= 1.0:
			_changing = 0.0
			_pose = _new_pose
			_show_pose()
		_tell(&"changing", _changing)
	var strides: float = 1.0 if is_walking() or (moves and _reacting <= 0.0 and _wait <= 0.0) else 0.0
	if _stride != strides:
		_stride = move_toward(_stride, strides, delta * 4.0)
		_tell(&"stride", _stride)
	if not _look.is_equal_approx(_wants_look):
		_look = _look.move_toward(_wants_look, delta * 1.6)
		_tell(&"look", _look)
	if moves or absf(angle_difference(_facing, _yaw)) > 0.01:
		_facing = lerp_angle(_facing, _yaw, 1.0 - exp(-TURN_RATE * delta))
		_stand()


func _walk(meters: float, delta: float) -> void:
	while meters > 0.0 and _next < _path.size():
		var step: Vector3 = _path[_next] - _at
		var far: float = step.length()
		if far > 0.001:
			_yaw = atan2(step.x, step.z)
		if far > meters:
			_at += step * (meters / far)
			_step(meters)
			meters = 0.0
		else:
			_at = _path[_next]
			_step(far)
			meters -= far
			_next += 1
	var is_on_net: bool = _next > _on_net.x and _next <= _on_net.y
	_off = move_toward(_off, (lot * 2.0 - 1.0) * ASIDE if is_on_net else 0.0, delta * 0.4)
	if _next >= _path.size():
		_arrive()


func _arrive() -> void:
	_path = []
	_came_from = place
	_off = 0.0
	_wait = maxf(place.dwell, 0.0)
	_yaw = deg_to_rad(place.yaws[0])
	_tilt = place.tilt
	if place.is_inside:
		visible = false
	_go_back_to_work()


## Between the spots of a place. Tells whether they moved.
func _go_about(passed: float, _delta: float) -> bool:
	if _wait > 0.0:
		_wait -= passed
		if _wait <= 0.0 and place.pose != Pose.CARRY and place.dwell > 0.0:
			_turn_to(Pose.SHOULDER if place.tool in LONG else Pose.WALK)
		return false
	var next: int = (_spot + 1) % place.spots.size()
	var step: Vector3 = place.spots[next] - _at
	var far: float = step.length()
	var meters: float = minf(passed * data.pace * (1.0 if place.dwell <= 0.0 else 0.75), far)
	if far > 0.05:
		_at += step * (meters / far)
		_step(meters)
		_yaw = atan2(step.x, step.z)
	if far - meters <= 0.05:
		_spot = next
		if place.dwell > 0.0:
			_wait = place.dwell * (0.7 + 0.6 * fposmod(lot * 7.0 + _spot * 0.37, 1.0))
			_yaw = deg_to_rad(place.yaws[_spot])
			_turn_to(place.pose)
	return true


func _go_back_to_work() -> void:
	_wants_look = Vector2.ZERO
	if is_walking():
		return
	_yaw = deg_to_rad(place.yaws[_spot])
	_take(place.tool)
	_turn_to(place.pose)


## What they hold on the way: what they need there, or had where they come from, or a lantern.
func _dress_for_the_road() -> void:
	var takes: StringName = &""
	for one: VillagePlace in [place, _came_from]:
		if not takes and (one.tool in LONG or one.tool in BULKY):
			takes = one.tool
	if _is_dark and not takes in BULKY:
		takes = LANTERN_TOOL
	_take(takes)
	_turn_to(Pose.WALK if not takes else Pose.LANTERN if takes == LANTERN_TOOL else Pose.SHOULDER if takes in LONG else Pose.CARRY)


func _step(meters: float) -> void:
	_walked = fposmod(_walked + meters * STEPS / data.size, TAU * 64.0)
	_tell(&"walked", _walked)


func _take(what: StringName) -> void:
	if what == _tool_name:
		return
	_tool_name = what
	_tool.mesh = load(TOOLS % what) as Mesh if what else null


func _turn_to(what: Pose) -> void:
	if what == _new_pose:
		return
	if _changing > 0.0:
		_pose = _new_pose
	_new_pose = what
	_changing = 0.001
	_show_pose()


func _show_pose() -> void:
	_tell(&"pose", float(_pose))
	_tell(&"next_pose", float(_new_pose))
	_tell(&"changing", _changing)


func _stand() -> void:
	var turned: Basis = Basis(Vector3.UP, _facing)
	position = _at + turned.x * _off
	basis = (turned * Basis(Vector3.RIGHT, -deg_to_rad(_tilt))).scaled_local(Vector3.ONE * data.size)


func _tell(what: StringName, value: Variant) -> void:
	set_instance_shader_parameter(what, value)
	_tool.set_instance_shader_parameter(what, value)

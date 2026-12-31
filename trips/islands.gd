class_name Islands
extends Node3D
## On Star Tincture the valley breaks into islands that float in space (`Trips.islands()`). The land
## itself does that in its shaders (trips/islands.gdshaderinc); here is the rock below. And the engine
## learns where everything goes: it hides what it believes to be out of view, and draws far things
## plainer, both by the box around them. So the boxes have to fit: 95 m of room on all sides of
## everything once had thousands of trees drawn as if they stood before the window.

## Roots of everything that may drift off.
const LAND_GROUP: StringName = &"land"
const SEEDS_FILE: String = "res://trips/islands.gdshaderinc"
## So far the rock below may be from where the engine believes it is.
const DRIFT: float = 95.0
## Up to this width something belongs to one island and may walk or turn. It gets the same room on all sides.
const SMALL: float = 25.0
const SMALL_SLACK: float = 6.0
## Looks at so many of the small ones every frame, since they may have walked to the next island.
const LOOKS_AT: int = 4
## Meters between the places at which larger things ask for their island.
const STEP: float = 24.0
## So near a crack, in the measure of _find(), either island may be meant.
const NEAR_CRACK: float = 70.0
## The first two never move: the tower's and that of the village.
const RESTING: int = 2

var _seeds: PackedVector4Array = []
var _small: Array[GeometryInstance3D] = []
var _small_margins: PackedFloat32Array = []
var _large: Array[GeometryInstance3D] = []
## Their boxes in the world, first at rest and then with room for the way they go.
var _boxes: Array[AABB] = []
## What they had before.
var _own_boxes: Array[AABB] = []
var _task: int = -1
var _next: int = 0

@onready var _keels: MeshInstance3D = %Keels


func _ready() -> void:
	hide()
	_keels.extra_cull_margin = DRIFT
	_read_seeds()
	# Once the forest is planted.
	_gather.call_deferred()


func _exit_tree() -> void:
	_finish_measuring()


func _process(_delta: float) -> void:
	var amount: float = Trips.islands()
	if (amount > 0.0) != visible:
		_break(amount > 0.0)
	# They grow out of the ground from below.
	_keels.scale.y = maxf(minf(amount * 3.0, 1.0), 0.01)
	if visible and not _small.is_empty():
		for look: int in LOOKS_AT:
			_next = (_next + 1) % _small.size()
			_give_room(_next)


## Everywhere something at `place` may be while the land drifts, counted from where it rests:
## the smallest box around all of it.
func reach(place: Vector2) -> AABB:
	var found: Vector3 = _find(place)
	var room: AABB = _reach_with(int(found.x), place)
	if found.z < NEAR_CRACK:
		room = room.merge(_reach_with(int(found.y), place))
	return room


func _read_seeds() -> void:
	var text: String = (load(SEEDS_FILE) as ShaderInclude).code
	var numbers: String = r"(-?[\d.]+)"
	var pattern: RegEx = RegEx.create_from_string(r"vec4\(%s, %s, %s, %s\)" % [numbers, numbers, numbers, numbers])
	for found: RegExMatch in pattern.search_all(text):
		_seeds.append(Vector4(found.get_string(1).to_float(), found.get_string(2).to_float(), found.get_string(3).to_float(), found.get_string(4).to_float()))


func _gather() -> void:
	for root: Node in get_tree().get_nodes_in_group(LAND_GROUP):
		for node: Node in root.find_children("*", "GeometryInstance3D", true, false):
			var thing: GeometryInstance3D = node as GeometryInstance3D
			if thing == _keels:
				continue
			var own: AABB = thing.custom_aabb
			var box: AABB = thing.global_transform * (own if own.has_volume() else thing.get_aabb())
			if maxf(box.size.x, box.size.z) < SMALL:
				_small.append(thing)
				_small_margins.append(thing.extra_cull_margin)
			else:
				_large.append(thing)
				_boxes.append(box)
				_own_boxes.append(own)
	# A second of sums nobody should wait for.
	_task = WorkerThreadPool.add_task(_measure)


func _measure() -> void:
	for index: int in _boxes.size():
		var box: AABB = _boxes[index]
		var room: AABB = box
		var columns: int = ceili(box.size.x / STEP)
		var rows: int = ceili(box.size.z / STEP)
		var tile: Vector3 = Vector3(box.size.x / columns, box.size.y, box.size.z / rows)
		for column: int in columns:
			for row: int in rows:
				var corner: Vector3 = box.position + Vector3(tile.x * column, 0.0, tile.z * row)
				var gone: AABB = reach(Vector2(corner.x + tile.x * 0.5, corner.z + tile.z * 0.5))
				room = room.merge(AABB(corner + gone.position, tile + gone.size))
		_boxes[index] = room


func _finish_measuring() -> void:
	if _task >= 0:
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1


func _break(broken: bool) -> void:
	visible = broken
	_finish_measuring()
	for index: int in _large.size():
		var thing: GeometryInstance3D = _large[index]
		if is_instance_valid(thing):
			thing.custom_aabb = thing.global_transform.affine_inverse() * _boxes[index] if broken else _own_boxes[index]
	for index: int in _small.size():
		if broken:
			_give_room(index)
		elif is_instance_valid(_small[index]):
			_small[index].extra_cull_margin = _small_margins[index]


func _give_room(index: int) -> void:
	var thing: GeometryInstance3D = _small[index]
	if not is_instance_valid(thing) or not thing.is_inside_tree():
		return
	# Merged meshes have their origin elsewhere.
	var place: Vector3 = thing.global_transform * thing.get_aabb().get_center()
	var gone: AABB = reach(Vector2(place.x, place.z))
	var far: float = maxf(gone.position.abs().length(), gone.end.abs().length())
	thing.extra_cull_margin = _small_margins[index] + (far + SMALL_SLACK if far > 0.0 else 0.0)


## isle_find() of the shader: its island, the next one, and how far the crack between them is.
func _find(p: Vector2) -> Vector3:
	var q: Vector2 = p + Vector2(sin(p.y * 0.045 + 1.0), sin(p.x * 0.041 + 2.3)) * 9.0 \
			+ Vector2(sin(p.y * 0.118 + p.x * 0.05), sin(p.x * 0.131 - p.y * 0.04)) * 4.5
	var nearest: int = 0
	var other: int = 0
	var first: float = INF
	var second: float = INF
	for index: int in _seeds.size():
		var isle: Vector4 = _seeds[index]
		var off: float = q.distance_to(Vector2(isle.x, isle.y)) - isle.z
		if off < first:
			second = first
			other = nearest
			first = off
			nearest = index
		elif off < second:
			second = off
			other = index
	return Vector3(nearest, other, second - first)


## isle_shift() of the shader, with everything its slow swaying can add, and the place at rest.
func _reach_with(isle: int, p: Vector2) -> AABB:
	if isle < RESTING:
		return AABB()
	var from: Vector2 = Vector2(_seeds[isle].x, _seeds[isle].y)
	var far: float = from.length()
	var away: Vector2 = from / far * (10.0 + far * 0.045)
	var up: float = _seeds[isle].w + (p - from).dot(Vector2(sin(isle * 5.1), cos(isle * 3.7)) * 0.035)
	var sways: float = 2.6 + p.distance_to(from) * 0.016 * sqrt(2.0)
	return AABB(Vector3(away.x, up - sways, away.y), Vector3(0.0, sways * 2.0, 0.0)).merge(AABB())

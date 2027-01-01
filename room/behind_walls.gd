class_name BehindWalls
extends Node
## Leaves out the woods and crops of the valley that lie behind the walls of the room. The engine only
## knows what is beside or behind the eyes; what a wall hides it draws all the same, which cost a tenth of
## every picture indoors. Which of them can be seen follows from where the eyes are and where the
## openings are, so nothing that could be seen is ever missing. The mirror has eyes of its own.
## Trees and crops throw no shadow into the room and no light, so nothing else notices.

## Corners of what one can see out through, at the outer face of the wall, as wide as the cuts in the Shell.
## Through the dormers one only sees what is high up, and no tree is.
const ARCH: Array[Vector3] = [
	Vector3(-1.22, -0.05, -5.8), Vector3(1.22, -0.05, -5.8), Vector3(1.22, 3.42, -5.8), Vector3(-1.22, 3.42, -5.8),
]
## Middle and half the size of a window; the western one is its mirror image.
const WINDOW: Vector3 = Vector3(4.101, 1.95, -4.101)
const WINDOW_HALF: Vector2 = Vector2(0.75, 0.85)
## Openings count as this much larger, for eyes that move on until the next picture.
const ROOM_TO_SPARE: float = 0.12
## Eyes that moved less than this see the same.
const STILL: float = 0.02
## Within this distance from the middle, and between these heights, the walls are all around one.
const INDOORS: float = 5.0
const HEIGHTS: Vector2 = Vector2(0.02, 4.2)

@export var valley: Node3D
@export var mirror: Mirror
@export var orb: OrbAlcove

## Everything that is left out or drawn together, and the box around it.
var _groups: Array[Array] = []
var _boxes: Array[AABB] = []
var _openings: Array[PackedVector3Array] = []
## The eyes all of it was last looked at with: none means that everything is shown.
var _eyes: PackedVector3Array = []


func _ready() -> void:
	# Once everybody's eyes are where they will be.
	process_priority = 100
	_openings.append(_widened(PackedVector3Array(ARCH)))
	for side: float in [-1.0, 1.0]:
		var middle: Vector3 = Vector3(WINDOW.x * side, WINDOW.y, WINDOW.z)
		var along: Vector3 = Vector3(WINDOW.z, 0.0, -WINDOW.x * side).normalized() * WINDOW_HALF.x
		var up: Vector3 = Vector3.UP * WINDOW_HALF.y
		_openings.append(_widened(PackedVector3Array([middle - along - up, middle + along - up, middle + along + up, middle - along + up])))
	# Once the forest is planted.
	_gather.call_deferred()


func _process(_delta: float) -> void:
	var eyes: PackedVector3Array = _all_eyes()
	if _is_the_same(eyes):
		return
	_eyes = eyes
	var ways: Array[Array] = []
	for eye: Vector3 in eyes:
		for opening: PackedVector3Array in _openings:
			ways.append(_edges(eye, opening))
	for index: int in _groups.size():
		var shown: bool = eyes.is_empty() or _is_seen(_boxes[index], ways)
		for thing: Node3D in _groups[index]:
			thing.visible = shown


## How many of the groups are drawn, for tests and measurements.
func shown_groups() -> Vector2i:
	return Vector2i(_groups.filter(func(group: Array) -> bool: return (group[0] as Node3D).visible).size(), _groups.size())


## Trees of one slice and ring are together, whatever kind they are.
func _gather() -> void:
	var places: Dictionary[String, int] = {}
	for root: String in ["Forest", "Crops"]:
		for thing: GeometryInstance3D in valley.get_node(root).find_children("*", "GeometryInstance3D", true, false):
			var place: String = root + str(thing.name)
			if root == "Forest":
				var parts: PackedStringArray = str(thing.name).split("_")
				place = root + parts[-2] + "_" + parts[-1]
			var box: AABB = (thing.global_transform * thing.get_aabb()).grow(thing.extra_cull_margin)
			if places.has(place):
				_groups[places[place]].append(thing)
				_boxes[places[place]] = _boxes[places[place]].merge(box)
			else:
				places[place] = _groups.size()
				_groups.append([thing])
				_boxes.append(box)


## Nobody, when everything has to be there: outdoors, under the open roof of Star Tincture, and while the
## orb shows a place in this very world.
func _all_eyes() -> PackedVector3Array:
	var camera: Camera3D = get_viewport().get_camera_3d()
	if not camera or Trips.opened() > 0.0 or orb.current and orb.current.live:
		return []
	var at: Vector3 = camera.global_position
	if Vector2(at.x, at.z).length() > INDOORS or at.y < HEIGHTS.x or at.y > HEIGHTS.y:
		return []
	return [at, mirror.eye_position()] if mirror.watched else [at]


func _is_the_same(eyes: PackedVector3Array) -> bool:
	if eyes.size() != _eyes.size():
		return false
	for index: int in eyes.size():
		if eyes[index].distance_squared_to(_eyes[index]) > STILL * STILL:
			return false
	return true


static func _widened(corners: PackedVector3Array) -> PackedVector3Array:
	var middle: Vector3 = (corners[0] + corners[2]) * 0.5
	for index: int in corners.size():
		corners[index] += (corners[index] - middle).normalized() * ROOM_TO_SPARE * sqrt(2.0)
	return corners


## Planes from the eye along the edges of an opening. Over one of them nothing can be seen through it.
static func _edges(eye: Vector3, opening: PackedVector3Array) -> Array[Plane]:
	var middle: Vector3 = (opening[0] + opening[2]) * 0.5
	var planes: Array[Plane] = []
	for index: int in opening.size():
		var plane: Plane = Plane(eye, opening[index], opening[(index + 1) % opening.size()])
		planes.append(-plane if plane.is_point_over(middle) else plane)
	return planes


static func _is_seen(box: AABB, ways: Array[Array]) -> bool:
	for way: Array[Plane] in ways:
		var hidden: bool = false
		for plane: Plane in way:
			if plane.is_point_over(box.get_support(-plane.normal)):
				hidden = true
				break
		if not hidden:
			return true
	return false

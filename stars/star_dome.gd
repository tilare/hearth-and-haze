class_name StarDome
extends Node3D
## The stars that can be joined, and the lines between them, on a dome that follows the
## camera and turns with the night. What was drawn at the telescope stays in the sky.

const GROUP: StringName = &"star_dome"
const LINKS_KEY: String = "sky_links"
## Beyond the mountains, but short of the far plane of the camera (1500 m), or the star
## straight ahead would be cut away.
const RADIUS: float = 1450.0
## Height of the point the sky turns around, in degrees. It lies due north.
const POLE_HEIGHT: float = 46.0
## The sky makes half a turn a day, so the figures never end up on their heads.
const TURNS_PER_DAY: float = 0.5
const DARKEST: float = 0.8
## Half the width of a line, in radians.
const LINE_WIDTH: float = 0.0013
## Lines stop short of the stars by this much, in radians.
const LINE_GAP: float = 0.013
const STROKE_STEPS: int = 3
const SETTLE_SECONDS: float = 7.0
const SKY_PARAMETERS: Array[StringName] = [
	&"stars", &"clouds", &"overcast", &"cloud_drift", &"moon_direction", &"moon_size", &"seconds", &"sun_direction", &"sun_moon",
]
const FOUND_COLOR: Color = Color(0.62, 0.74, 1.0, 0.3)
const STROKE_COLOR: Color = Color(0.5, 0.55, 1.0, 0.075)
const OWN_COLOR: Color = Color(1.0, 0.80, 0.52, 0.34)
const PENDING_COLOR: Color = Color(1.0, 0.86, 0.62, 0.5)
const NEW_COLOR: Color = Color(1.0, 0.84, 0.5, 1.0)

@export var room_environment: RoomEnvironment

## Somebody looks through the telescope: then these stars show even before the galaxy of Star Tincture.
var in_use: bool = false
var chart: StarChart = StarChart.new()

## Star under the crosshair, and the star the next line starts from. -1 for none.
var hovered: int = -1
var chosen: int = -1
## Where the unfinished line points, in world space.
var aim: Vector3 = Vector3.FORWARD
## Figure whose missing stars shimmer, or -1.
var hinted: int = -1

## Figure that was just found, and how long its lines still glow.
var _new_figure: int = -1
var _new_glow: float = 0.0
var _time: float = 0.0
var _lines_changed: bool = true
var _materials: Array[ShaderMaterial] = []

@onready var _stars: MultiMeshInstance3D = $Stars
@onready var _lines: MeshInstance3D = $Lines
@onready var _mesh: ImmediateMesh = _lines.mesh
@onready var _field: MultiMesh = _stars.multimesh


func _ready() -> void:
	add_to_group(GROUP)
	chart.load_links(Progress.recall(LINKS_KEY, PackedStringArray()))
	Progress.saving.connect(func() -> void: Progress.remember(LINKS_KEY, chart.save_links()))
	_materials.assign([_stars.material_override, _lines.material_override])
	for material: ShaderMaterial in _materials:
		material.render_priority = -2
	_field.instance_count = chart.stars.size()
	for index: int in chart.stars.size():
		_field.set_instance_transform(index, Transform3D(Basis.IDENTITY, _local(chart.stars[index].place) * RADIUS))


## Runs after the player, so that the dome never lags behind the eyes.
func _process(delta: float) -> void:
	_time += delta
	var sky: ShaderMaterial = room_environment.sky
	var shown: float = Climate.seen_look.stars * (1.0 - Climate.seen_air.overcast)
	if not in_use:
		shown *= 1.0 - Trips.opened()
	visible = shown > 0.01
	if not visible:
		return
	global_transform = Transform3D(turned(), get_viewport().get_camera_3d().global_position)
	for material: ShaderMaterial in _materials:
		for parameter: StringName in SKY_PARAMETERS:
			material.set_shader_parameter(parameter, sky.get_shader_parameter(parameter))
	_show_stars()
	_new_glow = maxf(_new_glow - delta / SETTLE_SECONDS, 0.0)
	if _lines_changed or _new_glow > 0.0 or chosen >= 0:
		# Drawn once more after the glow or the unfinished line is gone.
		_lines_changed = _new_glow > 0.0 or chosen >= 0
		_draw_lines()


## The frame of the stars at this hour: the pole is at -Z.
static func turned() -> Basis:
	var pole: Basis = Basis(Vector3.RIGHT, deg_to_rad(POLE_HEIGHT))
	var since: float = fposmod(Climate.clock - DARKEST + 0.5, 1.0) - 0.5
	return pole * Basis(Vector3.BACK, since * TAU * TURNS_PER_DAY)


func direction_of(star: int) -> Vector3:
	return turned() * _local(chart.stars[star].place)


func moon() -> Moon:
	return room_environment.moon


func sun() -> Sun:
	return room_environment.sun


func sun_direction() -> Vector3:
	return room_environment.sky.get_shader_parameter("sun_direction")


## Whether there is a sun to be seen, at least a last piece of it.
func sun_is_out() -> bool:
	return sun_direction().y > 0.0 and Climate.seen_look.stars < 0.5 and Climate.seen_air.overcast < 0.5


func moon_direction() -> Vector3:
	return room_environment.sky.get_shader_parameter("moon_direction")


## The star closest to this direction, at most `reach` radians away, or -1.
func star_near(direction: Vector3, reach: float) -> int:
	var best: int = -1
	var best_angle: float = reach
	for index: int in chart.stars.size():
		var angle: float = direction_of(index).angle_to(direction)
		if angle < best_angle:
			best = index
			best_angle = angle
	return best


func refresh() -> void:
	_lines_changed = true


## Lets the lines of a figure blaze up and then settle.
func celebrate(figure: int) -> void:
	_new_figure = figure
	_new_glow = 1.0


## Debug.
func reveal_all() -> void:
	for figure: ConstellationData in chart.figures:
		Progress.discover(figure.progress_id())
	refresh()


## Debug.
func forget_all() -> void:
	for figure: ConstellationData in chart.figures:
		Progress.forget(figure.progress_id())
	chart.links.clear()
	refresh()


## A place in degrees around the pole, as a direction in the frame of the stars.
func _local(place: Vector2) -> Vector3:
	var angle: float = deg_to_rad(place.length())
	var side: Vector2 = place.normalized() * sin(angle)
	return Vector3(side.x, side.y, -cos(angle))


## Size, twinkle, warmth and highlight of every star.
func _show_stars() -> void:
	for index: int in chart.stars.size():
		var star: StarChart.Star = chart.stars[index]
		var highlight: float = 0.0
		if index == hovered or index == chosen:
			highlight = 1.0
		elif hinted >= 0 and star.figure == hinted:
			highlight = 0.35 + 0.35 * sin(_time * 3.0 + index)
		_field.set_instance_custom_data(index,
				Color(star.size, fposmod(index * 0.377, 1.0), 1.0 if star.warm else 0.0, highlight))


func _draw_lines() -> void:
	_mesh.clear_surfaces()
	var segments: Array[Array] = []
	for index: int in chart.figures.size():
		if chart.is_found(index):
			_add_figure(segments, index)
	for link: Vector2i in chart.links:
		segments.append([_local(chart.stars[link.x].place), _local(chart.stars[link.y].place), OWN_COLOR, LINE_GAP])
	if chosen >= 0:
		segments.append([_local(chart.stars[chosen].place), turned().inverse() * aim, PENDING_COLOR, LINE_GAP])
	# Some are too short to be seen, or are drawn between opposite ends of the sky.
	segments = segments.filter(func(segment: Array) -> bool:
		var angle: float = (segment[0] as Vector3).angle_to(segment[1])
		return angle > float(segment[3]) * 2.2 and angle < PI * 0.9)
	if segments.is_empty():
		return
	_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for segment: Array in segments:
		_add_segment(segment[0], segment[1], segment[2], segment[3])
	_mesh.surface_end()


func _add_figure(segments: Array[Array], index: int) -> void:
	var figure: ConstellationData = chart.figures[index]
	var glow: float = _new_glow if index == _new_figure else 0.0
	var line: Color = FOUND_COLOR.lerp(NEW_COLOR, glow)
	for number: int in range(0, figure.links.size(), 2):
		segments.append([_local(figure.stars[figure.links[number]]),
				_local(figure.stars[figure.links[number + 1]]), line, LINE_GAP])
	# The strokes arrive a little later than the lines, and leave a trace.
	var stroke: Color = STROKE_COLOR
	stroke.a += 0.45 * smoothstep(1.0, 0.8, glow) * smoothstep(0.0, 0.5, glow)
	for points: PackedVector2Array in figure.strokes:
		var curve: PackedVector2Array = _smooth(points)
		for number: int in curve.size() - 1:
			segments.append([_local(curve[number]), _local(curve[number + 1]), stroke, 0.0])


## Rounds the corners of a stroke.
func _smooth(points: PackedVector2Array) -> PackedVector2Array:
	var curve: PackedVector2Array = PackedVector2Array()
	for index: int in points.size() - 1:
		var before: Vector2 = points[maxi(index - 1, 0)]
		var after: Vector2 = points[mini(index + 2, points.size() - 1)]
		for step: int in STROKE_STEPS:
			curve.append(points[index].cubic_interpolate(points[index + 1], before, after, float(step) / STROKE_STEPS))
	curve.append(points[points.size() - 1])
	return curve


## A thin strip between two directions. UV.x runs across it.
func _add_segment(from: Vector3, to: Vector3, color: Color, gap: float) -> void:
	var angle: float = from.angle_to(to)
	var a: Vector3 = from.slerp(to, gap / angle)
	var b: Vector3 = from.slerp(to, 1.0 - gap / angle)
	var side: Vector3 = from.cross(to).normalized() * LINE_WIDTH
	_mesh.surface_set_color(color)
	for corner: Array in [[a, -1.0], [b, -1.0], [b, 1.0], [a, -1.0], [b, 1.0], [a, 1.0]]:
		_mesh.surface_set_uv(Vector2(corner[1], 0.0))
		_mesh.surface_add_vertex(((corner[0] as Vector3) + side * float(corner[1])) * RADIUS)

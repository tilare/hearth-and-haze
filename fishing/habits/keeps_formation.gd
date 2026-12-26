extends FishHabit
## Star sprats: together they swim as a constellation, with the faintest lines between them.
## There are several to choose from, and nobody has told them which.

## Places seen from the first one, across and up, and how far apart they are.
const FIGURES: Array = [
	[Vector2(0, 0), Vector2(1, 0.35), Vector2(2, 0.2), Vector2(2.6, 1.1), Vector2(3.7, 0.9)],
	[Vector2(0, 0), Vector2(0.9, 0.9), Vector2(1.8, 0.1), Vector2(2.7, 1.0), Vector2(3.6, 0.2)],
	[Vector2(0, 0), Vector2(1.1, -0.3), Vector2(2.0, 0.4), Vector2(2.1, 1.5), Vector2(1.0, 1.4)],
]
const APART: float = 0.075
## How fast the figure turns, however sharply the first one does. Radians per second.
const TURN: float = 0.35
const LINE: Material = preload("res://fishing/star_thread.tres")

var _figure: int = 0
var _way: float = 0.0
var _until: float = 30.0
var _thread: MeshInstance3D


func begin() -> void:
	var stick: CylinderMesh = CylinderMesh.new()
	stick.top_radius = 0.0007
	stick.bottom_radius = 0.0007
	stick.height = 1.0
	stick.radial_segments = 5
	stick.rings = 0
	stick.material = LINE
	_thread = MeshInstance3D.new()
	_thread.mesh = stick
	_thread.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fish.get_parent().add_child(_thread)
	_thread.hide()


func think(delta: float) -> void:
	var all: Array[Fish] = siblings()
	var place: int = all.find(fish)
	fish.glow = 0.55 + 0.35 * clampf(Climate.look.stars, 0.0, 1.0) + 0.1 * sin(Time.get_ticks_msec() * 0.002 + place * 1.7)
	if place == 0:
		_way = rotate_toward(_way, atan2(fish.basis.z.x, fish.basis.z.z), delta * TURN)
		_until -= delta
		if _until < 0.0:
			_until = randf_range(25.0, 50.0)
			_figure = (_figure + 1) % FIGURES.size()
		_thread.hide()
		return
	_figure = all[0].habit.get(&"_figure")
	fish.think_again()
	# Hurries as long as it is out of place.
	fish.haste = clampf(fish.position.distance_to(idea()) * 14.0, 0.75, 3.0)
	_draw_thread(all[place - 1])


func idea() -> Vector3:
	var all: Array[Fish] = siblings()
	var place: int = all.find(fish)
	if place <= 0:
		return Vector3.INF
	var at: Vector2 = FIGURES[_figure][mini(place, 4)]
	var way: float = all[0].habit.get(&"_way")
	# Trails behind the first.
	return all[0].position + (Vector3(sin(way), 0.0, cos(way)) * at.x + Vector3.UP * (at.y - 0.4)) * APART


func _draw_thread(to: Fish) -> void:
	var way: Vector3 = to.position - fish.position
	var far: float = way.length()
	var seen: float = 1.0 - smoothstep(0.13, 0.20, far)
	_thread.visible = seen > 0.01 and far > 0.01
	if not _thread.visible:
		return
	var up: Vector3 = way / far
	var side: Vector3 = up.cross(Vector3.RIGHT if absf(up.x) < 0.9 else Vector3.UP).normalized()
	_thread.transform = Transform3D(Basis(side, up * far, side.cross(up)), fish.position + way * 0.5)
	_thread.set_instance_shader_parameter("shown", seen * fish.glow)

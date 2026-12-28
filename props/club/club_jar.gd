class_name ClubJar
extends SoapFilm
## A jar on its side in the earth beside the hall, where the music is only a heartbeat. A thin film across
## its mouth lets everybody through but keeps the smoke, as the dome over the hot tub does. Nobody
## pops this one: the haze seeps away by itself, over some minutes.

## Everything along X, compared to the middle of the jar. Measures: dev/props36/club_plan.py.
const MOUTH: float = 0.495
const NECK_ENDS: float = 0.31
const NECK: float = 0.165
const END: float = -0.31
const RADIUS: float = 0.30
## Lungs in here are as small as whoever they belong to.
const SMALL_LUNGS: float = 3.3
const SEEPS_AWAY: float = 260.0
const THICKENING: float = 0.12
const RIPPLE_SPEED: float = 0.16
const RIPPLES: int = 6

## How much haze there is, from 0 to 1, and its color.
var haze: float = 0.0
var haze_color: Color = Color.WHITE

var _shown: float = 0.0
var _touches: PackedVector4Array = PackedVector4Array()
var _next_touch: int = 0
var _was_inside: bool = false

@onready var _haze: MeshInstance3D = $Haze
@onready var _haze_look: ShaderMaterial = _haze.material_override
@onready var _film_look: ShaderMaterial = ($Film as MeshInstance3D).material_override


func _ready() -> void:
	_touches.resize(RIPPLES)
	_touches.fill(Vector4(0.0, 0.0, 99.0, 0.0))


## Once a frame while the club is there.
func live(delta: float) -> void:
	for index: int in RIPPLES:
		_touches[index].z += delta
	haze = move_toward(haze, 0.0, delta / SEEPS_AWAY)
	_shown = move_toward(_shown, haze, delta * THICKENING)
	_haze.visible = _shown > 0.003
	if _haze.visible:
		_haze_look.set_shader_parameter(&"amount", _shown)
		_haze_look.set_shader_parameter(&"tint", haze_color)
	_film_look.set_shader_parameter(&"touches", _touches)
	var eye: Vector3 = to_local(get_viewport().get_camera_3d().global_position)
	var inside: bool = _is_inside(eye)
	if inside != _was_inside:
		_was_inside = inside
		if absf(eye.x - MOUTH) < 0.1:
			_touch(eye, 1.0)


## How far somebody at this place is from the hall: 0 at the mouth, 1 where one sits.
func depth_of(place: Vector3) -> float:
	var at: Vector3 = to_local(place)
	if Vector2(at.y, at.z).length() > RADIUS + 0.02 or at.x > MOUTH + 0.03 or at.x < END - 0.05:
		return 0.0
	return clampf(inverse_lerp(MOUTH + 0.03, 0.16, at.x), 0.0, 1.0)


func _is_inside(at: Vector3) -> bool:
	return at.x < MOUTH and at.x > END and Vector2(at.y, at.z).length() < (NECK if at.x > NECK_ENDS else RADIUS)


func keeps(place: Vector3) -> bool:
	return _is_inside(to_local(place))


func holds_back(from: Vector3, to: Vector3, depth: float) -> bool:
	var start: Vector3 = to_local(from)
	var end: Vector3 = to_local(to)
	if Vector2(end.y, end.z).length() > NECK or absf(end.x - MOUTH) > 0.2:
		return false
	if start.x < MOUTH:
		return end.x > MOUTH - depth and end.x >= start.x
	return end.x < MOUTH + depth and end.x <= start.x


func touching_point(place: Vector3) -> Vector3:
	var at: Vector3 = to_local(place)
	return to_global(Vector3(MOUTH, at.y, at.z))


func catch_smoke(point: Vector3, _radius: float, _is_own: bool = true) -> void:
	_touch(to_local(point), 0.8)


func take_in(_place: Vector3, amount: float, tint: Color) -> void:
	var added: float = amount * SMALL_LUNGS
	haze_color = haze_color.lerp(tint, clampf(added / maxf(haze + added, 0.001), 0.0, 1.0))
	haze = minf(haze + added, 1.0)


func _touch(at: Vector3, strength: float) -> void:
	_touches[_next_touch] = Vector4(-at.z, at.y, 0.0, strength)
	_next_touch = (_next_touch + 1) % RIPPLES

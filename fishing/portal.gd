class_name FishingPortal
extends Node3D
## A round hole in the air off the balcony. Behind it is a world that is all water. A cast opens it,
## the line goes in, and it stays for as long as there is a line in it.

const GROUP: StringName = &"fishing_portal"
const OPEN_SECONDS: float = 0.75
const CLOSE_SECONDS: float = 0.9
## It hangs at this height and leans back a little, so that one looks into it from above.
const HEIGHT: float = 1.12
const LEAN: float = -0.36
## Keeps clear of both railings and of the tower: middle and radius of what is in the way.
const NEAREST: float = 4.4
const FARTHEST: float = 10.0
## Radius of the tower's wall.
const TOWER: float = 6.3
const IN_THE_WAY: Array[Vector3] = [Vector3(0.0, -5.9, 5.0), Vector3(-4.73, -7.123, 4.0), Vector3(0.0, 0.0, 8.0)]
const TOUCHES: int = 6
const LIGHT: float = 1.5
const HUM_DB: float = -17.0
const SILENT_DB: float = -55.0

var is_open: bool = false
## From 0 to 1.
var amount: float = 0.0
## Something is on the line.
var bite: bool = false

var _touches: Array[Vector4] = []
var _next: int = 0
var _bite: float = 0.0

@onready var _surface: MeshInstance3D = %Surface
@onready var _material: ShaderMaterial = _surface.material_override
@onready var _light: OmniLight3D = %PortalLight
@onready var _spill: GPUParticles3D = %Spill
@onready var _splash: GPUParticles3D = %Splash
@onready var _hum: AudioStreamPlayer3D = %Hum
@onready var _open_sound: AudioStreamPlayer3D = %OpenSound
@onready var _close_sound: AudioStreamPlayer3D = %CloseSound
@onready var _splash_sound: AudioStreamPlayer3D = %SplashSound


func _ready() -> void:
	top_level = true
	add_to_group(GROUP)
	Party.room.share(self, {&"open": [TYPE_TRANSFORM3D], &"close": []})
	for index: int in TOUCHES:
		_touches.append(Vector4(0.0, 0.0, 99.0, 0.0))
	_show()


func _process(delta: float) -> void:
	if not is_open and amount <= 0.0:
		return
	amount = move_toward(amount, 1.0 if is_open else 0.0, delta / (OPEN_SECONDS if is_open else CLOSE_SECONDS))
	_bite = move_toward(_bite, 1.0 if bite else 0.0, delta * 1.4)
	for index: int in TOUCHES:
		_touches[index].z += delta
	_show()


## Opens it before somebody who looks from here in this direction.
func open(from: Vector3, ahead: Vector3) -> void:
	var way: Vector3 = Vector3(ahead.x, 0.0, ahead.z).normalized()
	var place: Vector3 = _free_place(from, way)
	# Its front, +Z, looks back at the caster and a little up.
	_open_at(Transform3D(Basis(Vector3.UP, atan2(-way.x, -way.z)) * Basis(Vector3.RIGHT, LEAN), place))
	Party.room.tell(self, &"open", [global_transform])
	Events.happened.emit(&"portal_opened")


func _open_at(at: Transform3D) -> void:
	global_transform = at
	is_open = true
	bite = false
	amount = 0.0
	reset_physics_interpolation()
	_open_sound.play()
	_hum.play()


func close() -> void:
	if is_open:
		_shut()
		Party.room.tell(self, &"close")


func perform(action: StringName, args: Array, _mine: bool) -> void:
	if action == &"open":
		var at: Transform3D = args[0]
		if Shown.is_place(at.origin) and not is_zero_approx(at.basis.determinant()):
			_open_at(at.orthonormalized())
	elif is_open:
		_shut()


func shared_state() -> Dictionary:
	return {"open": is_open, "at": global_transform}


func take_state(now: Dictionary) -> void:
	if now["open"]:
		_open_at(now["at"])


func _shut() -> void:
	is_open = false
	bite = false
	_close_sound.play()


## Something goes in or comes out here. `heavy` makes it a splash.
func touch(where: Vector3, strength: float, heavy: bool = false) -> void:
	var local: Vector3 = to_local(where)
	_touches[_next] = Vector4(local.x, local.y, 0.0, strength)
	_next = (_next + 1) % TOUCHES
	if heavy:
		_splash.global_position = to_global(Vector3(local.x, local.y, 0.05))
		_splash.restart()
		_splash_sound.pitch_scale = randf_range(0.92, 1.08)
		_splash_sound.play()


## Whether the way there is open sky, and not the tower.
static func has_room(from: Vector3, ahead: Vector3) -> bool:
	var way: Vector3 = Vector3(ahead.x, 0.0, ahead.z).normalized()
	var place: Vector3 = _free_place(from, way)
	if Vector2(place.x - from.x, place.z - from.z).length() >= FARTHEST:
		return false
	var closest: Vector3 = Geometry3D.get_closest_point_to_segment(Vector3(0.0, HEIGHT, 0.0), Vector3(from.x, HEIGHT, from.z), place)
	return Vector2(closest.x, closest.z).length() > TOWER


## The nearest place in that direction that touches neither stone nor roof.
static func _free_place(from: Vector3, way: Vector3) -> Vector3:
	var far: float = NEAREST
	while far < FARTHEST:
		var place: Vector3 = from + way * far
		var free: bool = true
		for thing: Vector3 in IN_THE_WAY:
			free = free and Vector2(place.x - thing.x, place.z - thing.y).length() > thing.z
		if free:
			break
		far += 0.2
	return Vector3(from.x + way.x * far, HEIGHT, from.z + way.z * far)


func _show() -> void:
	visible = amount > 0.0
	_spill.emitting = is_open and amount > 0.6
	_light.light_energy = LIGHT * amount * (0.85 + 0.15 * sin(Time.get_ticks_msec() * 0.0021))
	_hum.volume_db = lerpf(SILENT_DB, HUM_DB, sqrt(amount))
	if not visible:
		_hum.stop()
		return
	_material.set_shader_parameter("open", amount)
	_material.set_shader_parameter("bite", _bite)
	_material.set_shader_parameter("touches", _touches)
	# By day it has to stand up to the sun, at night it would blind.
	_material.set_shader_parameter("brightness", lerpf(0.62, 1.15, clampf((Climate.look.daylight - 0.3) / 1.7, 0.0, 1.0)))

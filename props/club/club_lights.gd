class_name ClubLights
extends Node3D
## The light show of the Squeakeasy: six thimbles that nod to the music, each with a beam in the
## haze, a ball of mirrors, two fans of lasers, and the lamps that let one see anything at all. Nothing flashes
## harder than the player allows.

const HEAD: Mesh = preload("res://assets/models/wizard_props/club_head.res")
const YOKE: Mesh = preload("res://assets/models/wizard_props/club_yoke.res")
const BEAM: Mesh = preload("res://assets/models/wizard_props/club_beam.res")
## Where they hang from the needles.
const PLACES: Array[Vector3] = [
	Vector3(-0.66, 0.920, -0.55), Vector3(0.0, 0.920, -0.55), Vector3(0.66, 0.920, -0.55),
	Vector3(-0.66, 0.920, 0.45), Vector3(0.0, 0.920, 0.45), Vector3(0.66, 0.920, 0.45),
]
const PIN: Vector3 = Vector3(0.0, -0.040, 0.0)
## Lamps on the floor that wash the walls: where, and which of the two colors.
const WASHES: Array[Vector3] = [
	Vector3(-1.46, 0.60, -0.92), Vector3(-1.44, 0.66, 0.44), Vector3(-0.72, 0.68, 1.20),
	Vector3(0.46, 0.68, 1.20), Vector3(1.44, 0.74, -0.86), Vector3(1.42, 0.62, 0.92), Vector3(0.0, 0.72, -0.96),
]
const WASH_ENERGY: float = 0.55
## Two fans of thin light over the wall of sequins, only for when it gets wild.
const LASER: Shader = preload("res://props/club/club_laser.gdshader")
const LASER_FROM: Array[Vector3] = [Vector3(-0.62, 0.800, -1.20), Vector3(0.62, 0.800, -1.20)]
const LASERS: int = 6
const LASER_LENGTH: float = 3.1
const LASER_STRENGTH: float = 0.85
const SPOT_ENERGY: float = 1.5
## How much more of the beams one sees in fog, and that the lasers then come out earlier.
const FOG_IN_BEAMS: float = 1.1
const FOG_LASERS: float = 0.75
const BALL_SPEED: float = 0.35

@export var beat: ClubBeat

var _yokes: Array[Node3D] = []
var _heads: Array[Node3D] = []
var _lenses: Array[MeshInstance3D] = []
var _beams: Array[MeshInstance3D] = []
var _spots: Array[SpotLight3D] = []
var _washes: Array[OmniLight3D] = []
var _lasers: Array[MeshInstance3D] = []
var _laser_share: float = 0.0
## How much fog there is to be seen in, from 0 to 1.
var fog: float = 0.0

@onready var _ball: Node3D = %Ball
@onready var _specks: ShaderMaterial = (%Specks as MeshInstance3D).material_override as ShaderMaterial
@onready var _floor_glow: OmniLight3D = %FloorGlow
@onready var _wall_glow: OmniLight3D = %WallGlow


func _ready() -> void:
	for place: Vector3 in PLACES:
		_hang(place)
	for place: Vector3 in WASHES:
		_add_wash(place)
	for place: Vector3 in LASER_FROM:
		_add_fan(place)


func _hang(place: Vector3) -> void:
	var yoke: MeshInstance3D = _part(YOKE)
	yoke.position = place
	add_child(yoke)
	var head: MeshInstance3D = _part(HEAD)
	head.position = PIN
	yoke.add_child(head)
	var beam: MeshInstance3D = _part(BEAM)
	beam.position = Vector3(0.0, -0.019, 0.0)
	head.add_child(beam)
	var spot: SpotLight3D = SpotLight3D.new()
	spot.rotation.x = -PI * 0.5
	spot.position.y = -0.02
	spot.spot_range = 1.45
	spot.spot_angle = 13.0
	spot.spot_attenuation = 0.6
	spot.light_specular = 0.6
	spot.light_volumetric_fog_energy = 0.0
	head.add_child(spot)
	_yokes.append(yoke)
	_heads.append(head)
	_lenses.append(head)
	_beams.append(beam)
	_spots.append(spot)


func _add_wash(place: Vector3) -> void:
	var lamp: OmniLight3D = OmniLight3D.new()
	lamp.position = place
	lamp.omni_range = 0.95
	lamp.omni_attenuation = 1.1
	lamp.light_specular = 0.2
	lamp.light_volumetric_fog_energy = 0.0
	add_child(lamp)
	_washes.append(lamp)


func _add_fan(place: Vector3) -> void:
	var thread: CylinderMesh = CylinderMesh.new()
	thread.top_radius = 0.0014
	thread.bottom_radius = 0.0014
	thread.height = LASER_LENGTH
	thread.radial_segments = 8
	thread.rings = 12
	var light: ShaderMaterial = ShaderMaterial.new()
	light.shader = LASER
	thread.material = light
	for number: int in LASERS:
		var line: MeshInstance3D = _part(thread)
		line.position = place
		add_child(line)
		_lasers.append(line)


func _part(mesh: Mesh) -> MeshInstance3D:
	var part: MeshInstance3D = MeshInstance3D.new()
	part.mesh = mesh
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	part.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	return part


func live(delta: float) -> void:
	_ball.rotate_y(BALL_SPEED * delta)
	_specks.set_shader_parameter(&"turned", _ball.rotation.y)
	var b: float = beat.beats
	var wild: float = beat.energy
	for index: int in _yokes.size():
		var side: float = -1.0 if index % 3 == 0 else 1.0 if index % 3 == 2 else 0.0
		var row: float = -1.0 if index < 3 else 1.0
		# Slow sweeps while it is calm, quicker ones that cross when it is not.
		var pan: float = sin(b * PI / 16.0 + index * 1.1) * 0.8 + sin(b * PI / 4.0 + index) * 0.35 * wild
		var tilt: float = 0.38 + 0.34 * sin(b * PI / 8.0 + index * 2.1) + 0.12 * sin(b * PI) * wild
		_yokes[index].rotation.y = pan + (0.0 if row < 0.0 else PI)
		_heads[index].rotation = Vector3(-tilt, 0.0, -side * 0.42 * cos(b * PI / 16.0))
		# They take turns, all of them only when it is wild.
		var turn: float = 0.5 + 0.5 * cos((b * 0.25 - index / 6.0) * TAU)
		var share: float = lerpf(turn * turn, 1.0, smoothstep(0.55, 0.95, wild)) * (0.25 + 0.75 * wild)
		share *= lerpf(1.0, 0.45 + 0.9 * beat.pulse(2.4), wild)
		var tint: Color = beat.warm() if index % 2 == 0 else beat.cool()
		_spots[index].light_color = tint
		_spots[index].light_energy = SPOT_ENERGY * share
		_beams[index].set_instance_shader_parameter(&"tint", tint)
		_beams[index].set_instance_shader_parameter(&"strength", share * (1.0 + FOG_IN_BEAMS * fog))
		_lenses[index].set_instance_shader_parameter(&"instead", tint * (0.35 + 0.9 * share))
	for index: int in _washes.size():
		_washes[index].light_color = beat.warm() if index % 2 else beat.cool()
		_washes[index].light_energy = WASH_ENERGY * (0.55 + 0.45 * sin(b * PI / 8.0 + index * 1.9)) * (0.5 + 0.5 * wild)
	_turn_lasers(b, delta)
	_floor_glow.light_color = beat.warm().lerp(beat.cool(), 0.5 + 0.5 * sin(b * PI / 8.0))
	_floor_glow.light_energy = 0.10 + 0.22 * wild * (0.5 + 0.5 * beat.pulse(2.0))
	_wall_glow.light_color = beat.cool()
	_wall_glow.light_energy = 0.12 + 0.30 * wild * (0.4 + 0.6 * beat.bass)


## Every fan opens and closes over eight beats while it swings over the heads.
func _turn_lasers(b: float, delta: float) -> void:
	_laser_share = move_toward(_laser_share, maxf(smoothstep(0.78, 0.92, beat.energy), fog * FOG_LASERS * smoothstep(0.25, 0.6, beat.energy)), delta * 0.6)
	for index: int in _lasers.size():
		var line: MeshInstance3D = _lasers[index]
		line.visible = _laser_share > 0.01
		if not line.visible:
			continue
		var fan: int = index / LASERS
		var side: float = -1.0 if fan == 0 else 1.0
		var spread: float = (float(index % LASERS) / (LASERS - 1) - 0.5) * (0.55 + 0.45 * sin(b * PI / 4.0 + fan * PI))
		var across: float = spread - side * (0.22 + 0.30 * sin(b * PI / 8.0))
		var down: float = 0.17 + 0.13 * sin(b * PI / 4.0 + fan * 1.3)
		var way: Vector3 = Vector3(sin(across), -sin(down), cos(across)).normalized()
		line.basis = Basis(Quaternion(Vector3.DOWN, way))
		line.position = LASER_FROM[fan] + way * LASER_LENGTH * 0.5
		line.set_instance_shader_parameter(&"tint", Color(0.25, 1.0, 0.45) if fan == 0 else beat.warm())
		line.set_instance_shader_parameter(&"strength", LASER_STRENGTH * _laser_share * (0.55 + 0.45 * beat.pulse(1.5)))

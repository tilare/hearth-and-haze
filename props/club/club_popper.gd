class_name ClubPopper
extends Node3D
## The confetti cannon: a party popper on two coat buttons. A pull at the string, and paper flies over
## everybody's heads, sails down for a while and stays where it fell until somebody has sat on it.
## Every scrap finds its way by itself in the shaders, out of the number of the shot, so all
## players see the same.

const BANG_AFTER: float = 0.12
const LOADS_AFTER: float = 6.5
const READY_AFTER: float = 8.0
const PULLED: float = 0.016
const RECOIL: float = 0.020
const SCRAPS: int = 620
const STREAMERS: int = 16
## This many shots lie around at most, and each for this long.
const SHOTS: int = 4
const LASTS: float = 64.0
const FLASH: float = 2.2
const FLASH_SECONDS: float = 0.35
const SCRAP_LOOK: Shader = preload("res://props/club/club_scraps.gdshader")
const STREAMER_LOOK: Shader = preload("res://props/club/club_streamer.gdshader")
## No piece flies further than this from the middle.
const HALL: AABB = AABB(Vector3(-1.6, -0.02, -1.35), Vector3(3.2, 1.07, 2.7))

@export var hall: Node3D

var _fired_at: float = -INF
var _loaded: bool = true
var _next: int = 0
var _clouds: Array[MultiMeshInstance3D] = []
var _ribbons: Array[MultiMeshInstance3D] = []
var _born: Array[float] = []

@onready var _use: Interactable = $Use
@onready var _tube: Node3D = $Tube
@onready var _tube_rest: Vector3 = _tube.position
@onready var _string: Node3D = $Tube/String
@onready var _string_rest: Vector3 = _string.position
@onready var _paper: Node3D = $Tube/Paper
@onready var _muzzle: Node3D = $Tube/Muzzle
@onready var _light: OmniLight3D = $Tube/Muzzle/Light
@onready var _puff: GPUParticles3D = $Tube/Muzzle/Puff
@onready var _bang: AudioStreamPlayer3D = $Bang
@onready var _load: AudioStreamPlayer3D = $Load

signal fired(mine: bool)


func _ready() -> void:
	Party.room.share(self, {&"fire": [TYPE_INT]})
	_use.interacted.connect(func() -> void: Party.room.ask(self, &"fire", [randi_range(1, 9999)]))
	for index: int in SHOTS:
		_clouds.append(_make(SCRAPS, _scrap(), SCRAP_LOOK))
		_ribbons.append(_make(STREAMERS, _ribbon(), STREAMER_LOOK))
		_born.append(-INF)


func _make(count: int, mesh: Mesh, look: Shader) -> MultiMeshInstance3D:
	var many: MultiMesh = MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.mesh = mesh
	many.instance_count = count
	for index: int in count:
		many.set_instance_transform(index, Transform3D.IDENTITY)
	many.custom_aabb = HALL
	var shown: MultiMeshInstance3D = MultiMeshInstance3D.new()
	shown.multimesh = many
	shown.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shown.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = look
	shown.material_override = material
	shown.hide()
	hall.add_child.call_deferred(shown)
	return shown


func _scrap() -> Mesh:
	var scrap: PlaneMesh = PlaneMesh.new()
	scrap.size = Vector2(0.0125, 0.0085)
	return scrap


## Runs along -Z to +Z; the shader lays it out.
func _ribbon() -> Mesh:
	var ribbon: PlaneMesh = PlaneMesh.new()
	ribbon.size = Vector2(1.0, 1.0)
	ribbon.subdivide_depth = 72
	return ribbon


func perform(_action: StringName, args: Array, mine: bool) -> void:
	if _seconds() - _fired_at < READY_AFTER - 1.0:
		return
	_fired_at = _seconds()
	_loaded = false
	_bang.play()
	_launch(args[0], _fired_at + BANG_AFTER)
	fired.emit(mine)


func _seconds() -> float:
	return Party.shared_seconds()


func _launch(number: int, at: float) -> void:
	var from: Vector3 = hall.to_local(_muzzle.global_position)
	var way: Vector3 = (hall.global_basis.inverse() * _muzzle.global_basis.z).normalized()
	for shown: MultiMeshInstance3D in [_clouds[_next], _ribbons[_next]]:
		var look: ShaderMaterial = shown.material_override as ShaderMaterial
		look.set_shader_parameter(&"from", from)
		look.set_shader_parameter(&"way", way)
		look.set_shader_parameter(&"number", float(absi(number) % 10000))
		look.set_shader_parameter(&"lasts", LASTS)
	_born[_next] = at
	_next = (_next + 1) % SHOTS


## Once a frame while the club is there.
func live(delta: float) -> void:
	var now: float = _seconds()
	var since: float = minf(now - _fired_at, 9999.0)
	_use.enabled = since > READY_AFTER
	for index: int in SHOTS:
		var age: float = now - _born[index]
		var flies: bool = age >= 0.0 and age < LASTS
		for shown: MultiMeshInstance3D in [_clouds[index], _ribbons[index]]:
			shown.visible = flies
			if flies:
				(shown.material_override as ShaderMaterial).set_shader_parameter(&"seconds", age)
	# The string is pulled, the tube jumps back, and swings a little.
	var pulled: float = smoothstep(0.0, BANG_AFTER, since) * (1.0 - smoothstep(BANG_AFTER, 0.55, since))
	_string.position = _string_rest + Vector3(0.0, -0.3, -1.0) * PULLED * pulled
	var after: float = since - BANG_AFTER
	var kick: float = exp(-after * 7.0) * cos(after * 19.0) if after >= 0.0 and after < 2.0 else 0.0
	_tube.position = _tube_rest - _tube.basis.z * RECOIL * maxf(kick, 0.0)
	_light.light_energy = FLASH * Settings.flashing * clampf(1.0 - after / FLASH_SECONDS, 0.0, 1.0) if after >= 0.0 else 0.0
	if after >= 0.0 and after < 0.5 and after - delta < 0.0:
		_puff.restart()
	# New paper comes up from somewhere below.
	var fresh: float = smoothstep(LOADS_AFTER, READY_AFTER - 0.4, since) if after >= 0.0 else 1.0
	_paper.visible = fresh > 0.01
	_paper.scale = Vector3.ONE * maxf(fresh, 0.01)
	if not _loaded and since > LOADS_AFTER:
		_loaded = true
		if since < READY_AFTER:
			_load.play()

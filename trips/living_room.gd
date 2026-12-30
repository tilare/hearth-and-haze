class_name LivingRoom
extends Node
## What Wisecaps do to the room. Every surface swells, drifts and grows patterns
## (trips/living.gdshaderinc), more so where the eyes rest for a while; moss creeps over it; and time
## stretches: dust, steam and sparks hang in the air. For that, the materials all things share wear a
## shader that can do it for as long as the trip lasts, as with Star Tincture (OpenSky).

const ALIVE: Dictionary[Shader, Shader] = {
	preload("res://materials/tinted.gdshader"): preload("res://materials/alive_tinted.gdshader"),
	preload("res://materials/smooth.gdshader"): preload("res://materials/alive_smooth.gdshader"),
	preload("res://materials/wilting.gdshader"): preload("res://materials/alive_wilting.gdshader"),
}
## Between which shares of the peak the edges between things melt, and are there again.
const UNION_COMES: Vector2 = Vector2(0.36, 0.48)
const UNION_GOES: Vector2 = Vector2(0.62, 0.74)
## A gaze rests while it stays within this angle and the feet within this distance.
const RESTS_WITHIN: float = 0.13
const STANDS_WITHIN: float = 0.35
## Seconds until a spot comes alive, and until it does fully.
const STARES_FROM: float = 1.6
const STARES_FULLY: float = 9.0
const SETTLES: float = 1.1
const FAR: float = 11.0
## How slowly everything in the air moves at the peak.
const SLOW: float = 0.38
const GLOBALS: Array[StringName] = [&"trip_alive", &"trip_grove", &"trip_union", &"trip_pulse"]

## 0 to 1, for the tests and whoever wants to know.
var stare: float = 0.0

var _worn: Dictionary[ShaderMaterial, Shader] = {}
var _on: bool = false
var _gaze: Vector3 = Vector3.FORWARD
var _stood: Vector3 = Vector3.ZERO
var _rested: float = 0.0
var _spot: Vector3 = Vector3.ZERO
## Whatever hangs in the air, by its instance id, and how fast it moves as a rule. Ids, because
## some of it is gone before the trip is, and a freed key would break the loops.
var _floating: Dictionary[int, float] = {}


## How far the edges between things have melted.
static func union() -> float:
	var along: float = Trips.peak_progress() if Trips.current else 0.0
	return smoothstep(UNION_COMES.x, UNION_COMES.y, along) * (1.0 - smoothstep(UNION_GOES.x, UNION_GOES.y, along)) * Trips.amount(&"alive")


func _process(delta: float) -> void:
	var alive: float = Trips.amount(&"alive")
	var grove: float = Trips.grown()
	if alive + grove <= 0.0:
		if _on:
			_end()
		return
	if not _on:
		_begin()
	_look(delta)
	_set_all([alive, grove, union(), MusicPulse.swell])
	RenderingServer.global_shader_parameter_set(&"trip_stare", Vector4(_spot.x, _spot.y, _spot.z, smoothstep(0.0, 1.0, stare)))
	var player: Player = _player()
	if player:
		var feet: Vector3 = player.global_position
		RenderingServer.global_shader_parameter_set(&"trip_walker", Vector4(feet.x, feet.y, feet.z, player.size))
	_pace(lerpf(1.0, SLOW, alive))


## Materials outlive the room.
func _exit_tree() -> void:
	if _on:
		_end()


func _begin() -> void:
	_on = true
	var room: Node = owner.get_parent()
	_worn = RoomMaterials.wear(room, ALIVE)
	for floating: Node in room.find_children("*", "GPUParticles3D", true, false):
		# What the trip itself brings has the right pace already.
		if not owner.is_ancestor_of(floating):
			_floating[floating.get_instance_id()] = (floating as GPUParticles3D).speed_scale


func _end() -> void:
	_on = false
	stare = 0.0
	_rested = 0.0
	RoomMaterials.take_off(_worn)
	_worn.clear()
	_pace(1.0)
	_floating.clear()
	_set_all([0.0, 0.0, 0.0, 0.0])
	RenderingServer.global_shader_parameter_set(&"trip_stare", Vector4.ZERO)


func _pace(share: float) -> void:
	for id: int in _floating:
		var floating: GPUParticles3D = instance_from_id(id) as GPUParticles3D
		if floating:
			floating.speed_scale = _floating[id] * share


func _set_all(values: Array[float]) -> void:
	for index: int in GLOBALS.size():
		RenderingServer.global_shader_parameter_set(GLOBALS[index], values[index])


func _player() -> Player:
	return get_tree().get_first_node_in_group(&"player") as Player


## The longer the eyes rest on a spot, the more it moves. Looking away settles it.
func _look(delta: float) -> void:
	var camera: Camera3D = get_viewport().get_camera_3d()
	if not camera:
		return
	var ahead: Vector3 = -camera.global_basis.z
	var eyes: Vector3 = camera.global_position
	var player: Player = _player()
	var size: float = player.size if player else 1.0
	if ahead.angle_to(_gaze) > RESTS_WITHIN or eyes.distance_to(_stood) > STANDS_WITHIN * size:
		_gaze = ahead
		_stood = eyes
		_rested = 0.0
	_rested += delta
	var goal: float = smoothstep(STARES_FROM, STARES_FULLY, _rested)
	stare = maxf(goal, stare - delta / SETTLES) if goal < stare else goal
	if stare < 0.02:
		_spot = _seen(eyes, ahead, FAR * size)


func _seen(eyes: Vector3, ahead: Vector3, far: float) -> Vector3:
	var ray: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(eyes, eyes + ahead * far, 1)
	var hit: Dictionary = get_viewport().world_3d.direct_space_state.intersect_ray(ray)
	return hit.position if hit else eyes + ahead * far * 0.5

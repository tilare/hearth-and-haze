class_name Bump
extends Node3D
## Put under anything solid that should notice being walked into. It rocks, things on it
## rattle, and it makes a small noise. A heavy landing nearby only rattles it.

signal bumped(push: Vector3, strength: float)

const ROCKING: float = 15.0
const SETTLING: float = 6.0
const SHAKE_SECONDS: float = 0.8
const SHAKE_ANGLE: float = 0.07
## A stroll into something, in m/s, counts as strength 1.
const USUAL_SPEED: float = 2.1
const LANDING_REACH: float = 2.6
const LANDING_SPEED: float = 4.0
const SOUND_GAP: float = 0.3

## What the player runs into. The prop's own Body by default.
@export var body: Node3D
## What rocks around its own origin. The prop's Visual by default. Only its rotation is
## touched, since trips own the scale.
@export var target: Node3D
## Rock the meshes under the body instead, for furniture without a Visual.
@export var rocks_body_meshes: bool = false
## Degrees it leans at strength 1.
@export var tilt: float = 1.2
## Small things on it that rattle, each around its own origin. Children may be added
## by naming their parent in `rattling_groups`.
@export var rattles: Array[Node3D] = []
@export var rattling_groups: Array[Node3D] = []
@export var sound: AudioStream
@export var volume_db: float = -14.0
## Sent through Events.happened, so characters can have opinions.
@export var moment: StringName

var _lean: Vector2 = Vector2.ZERO
var _speed: Vector2 = Vector2.ZERO
var _shake: float = 0.0
var _time: float = 0.0
var _quiet: float = SOUND_GAP
var _rest: Vector3
var _rattle_rests: Array[Vector3] = []
var _parts: Array[Node3D] = []
var _part_rests: Array[Transform3D] = []
var _player: AudioStreamPlayer3D


func _ready() -> void:
	if not body:
		body = get_node_or_null("../Body") as Node3D
	if rocks_body_meshes:
		for node: Node in body.find_children("*", "MeshInstance3D", true, false):
			_parts.append(node as Node3D)
			_part_rests.append((node as Node3D).transform)
	elif not target:
		target = get_node_or_null("../Visual") as Node3D
	if target:
		_rest = target.rotation
	for group: Node3D in rattling_groups:
		for child: Node in group.get_children():
			if child is Node3D:
				rattles.append(child as Node3D)
	for thing: Node3D in rattles:
		_rattle_rests.append(thing.rotation)
	_player = AudioStreamPlayer3D.new()
	_player.stream = sound
	_player.bus = &"Effects"
	_player.volume_db = volume_db
	_player.max_db = -8.0
	_player.unit_size = 4.0
	add_child(_player)
	Events.bumped.connect(_on_bumped)
	Events.landed.connect(_on_landed)
	set_process(false)


## Something that rattles lies differently from now on.
func rest_at(thing: Node3D, turn: Vector3) -> void:
	var index: int = rattles.find(thing)
	if index >= 0:
		_rattle_rests[index] = turn
		thing.rotation = turn


func _process(delta: float) -> void:
	_time += delta
	_quiet += delta
	var step: float = minf(delta, 0.03)
	_speed += (-_lean * ROCKING * ROCKING - _speed * SETTLING) * step
	_lean += _speed * step
	_shake = move_toward(_shake, 0.0, delta / SHAKE_SECONDS)
	if _shake <= 0.0 and _lean.length() < 0.0004 and _speed.length() < 0.006:
		_lean = Vector2.ZERO
		_speed = Vector2.ZERO
		if _quiet > SOUND_GAP:
			set_process(false)
	_show()


func _show() -> void:
	if target:
		target.rotation = _rest + Vector3(_lean.x, 0.0, _lean.y)
	var rocked: Transform3D = Transform3D(Basis.from_euler(Vector3(_lean.x, 0.0, _lean.y)), Vector3.ZERO)
	for index: int in _parts.size():
		_parts[index].transform = rocked * _part_rests[index]
	for index: int in rattles.size():
		var wave: float = _time * 46.0 + index * 1.9
		var swing: Vector3 = Vector3(sin(wave * 0.83), 0.0, sin(wave)) * SHAKE_ANGLE * _shake * _shake
		rattles[index].rotation = _rattle_rests[index] + swing


func _on_bumped(what: Node3D, _place: Vector3, velocity: Vector3) -> void:
	if what != body:
		return
	var strength: float = clampf(velocity.length() / USUAL_SPEED, 0.4, 1.6)
	var push: Vector3 = (get_parent() as Node3D).global_basis.orthonormalized().inverse() * velocity.normalized()
	# A lean of `tilt` degrees at its furthest.
	_speed += Vector2(push.z, -push.x) * deg_to_rad(tilt) * ROCKING * 1.3 * strength
	_shake = minf(_shake + strength * 0.8, 1.0)
	_make_noise(strength)
	bumped.emit(velocity, strength)
	if moment:
		Events.happened.emit(moment)


func _on_landed(place: Vector3, speed: float) -> void:
	var near: float = 1.0 - place.distance_to(global_position) / LANDING_REACH
	if near <= 0.0 or rattles.is_empty():
		return
	var strength: float = near * clampf(speed / LANDING_SPEED, 0.0, 1.0)
	_shake = maxf(_shake, strength)
	_make_noise(strength * 0.5)


func _make_noise(strength: float) -> void:
	set_process(true)
	if not sound or _quiet < SOUND_GAP:
		return
	_quiet = 0.0
	_player.volume_db = volume_db + linear_to_db(clampf(strength, 0.15, 1.3))
	_player.pitch_scale = randf_range(0.92, 1.08)
	_player.play()

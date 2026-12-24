class_name Raven
extends Node3D
## The bird itself: flying in and out, pecking, and looking at things sharply.
## The perch decides why.

signal landed
signal departed

enum State { AWAY, FLYING, PERCHED }

const ARRIVE_SECONDS: float = 6.5
const LEAVE_SECONDS: float = 6.0
## Relative to the perch, in world directions. North is -Z.
const PATH_IN: Array[Vector3] = [
	Vector3(26.0, 17.0, -62.0), Vector3(-6.0, 9.0, -34.0), Vector3(-9.0, 4.5, -11.0),
	Vector3(-2.6, 1.9, -3.4), Vector3.ZERO,
]
const PATH_OUT: Array[Vector3] = [
	Vector3.ZERO, Vector3(0.5, 1.0, -2.6), Vector3(5.0, 3.0, -12.0), Vector3(17.0, 12.0, -34.0),
	Vector3(38.0, 26.0, -72.0),
]
const GLANCE_GAP: Vector2 = Vector2(0.5, 2.6)

var state: State = State.AWAY
var pecking: bool = false

var _path: Curve3D
var _along: float = 0.0
var _seconds: float = 1.0
var _arriving: bool = false
var _time: float = 0.0
## How far the wings are open, from 0 to 1.
var _spread: float = 0.0
var _flap: float = 0.0
## Whether the current downstroke or peck was already heard.
var _heard: bool = false
var _glance_in: float = 1.0
var _glance: Vector2
var _hop: float = 0.0

@onready var _model: Node3D = %Model
@onready var _head: Node3D = %Head
@onready var _beak: Node3D = %LowerBeak
@onready var _wings: Array[Node3D] = [%LeftWing, %RightWing]
@onready var _folded: Node3D = %FoldedWings
@onready var _flap_sound: AudioStreamPlayer3D = %Flap
@onready var _peck_sound: AudioStreamPlayer3D = %Peck
@onready var _talker: Talker = $Talker
@onready var _perch: Node3D = get_parent() as Node3D
@onready var _home: Transform3D = transform


func _ready() -> void:
	hide()
	_talker.present = false


func _process(delta: float) -> void:
	_time += delta
	match state:
		State.FLYING:
			_fly(delta)
		State.PERCHED:
			_sit(delta)
	_beak.rotation.x = _talker.mouth * 0.42


func arrive() -> void:
	_start(PATH_IN, ARRIVE_SECONDS, true)


func leave() -> void:
	pecking = false
	_talker.hush()
	_talker.present = false
	_start(PATH_OUT, LEAVE_SECONDS, false)


## It was here before anybody came.
func sit_down() -> void:
	state = State.PERCHED
	transform = _home
	_model.rotation = Vector3.ZERO
	_talker.present = true
	show()


## A shake of the feathers.
func ruffle() -> void:
	var shake: Tween = create_tween()
	shake.tween_method(func(left: float) -> void:
		_model.rotation.z = sin(left * 40.0) * 0.12 * left
		# Puffs up quickly and settles slowly.
		_model.scale = Vector3.ONE * (1.0 + 0.14 * minf(left, (1.0 - left) * 6.0)), 1.0, 0.0, 0.7)


func _start(points: Array[Vector3], seconds: float, arriving: bool) -> void:
	var origin: Vector3 = _perch.to_global(_home.origin)
	_path = Curve3D.new()
	for index: int in points.size():
		var before: Vector3 = points[maxi(index - 1, 0)]
		var after: Vector3 = points[mini(index + 1, points.size() - 1)]
		var bend: Vector3 = (after - before) / 6.0
		_path.add_point(origin + points[index], -bend, bend)
	_along = 0.0
	_seconds = seconds
	_arriving = arriving
	state = State.FLYING
	_head.rotation = Vector3.ZERO
	_move_along(0.0)
	show()


func _fly(delta: float) -> void:
	_along = minf(_along + delta / _seconds, 1.0)
	_move_along(delta)
	if _along < 1.0:
		return
	if _arriving:
		state = State.PERCHED
		transform = _home
		_model.rotation = Vector3.ZERO
		_talker.present = true
		landed.emit()
	else:
		state = State.AWAY
		hide()
		departed.emit()


## Slows down to land, and speeds up to leave.
func _move_along(delta: float) -> void:
	var eased: float = 1.0 - pow(1.0 - _along, 1.9) if _arriving else pow(_along, 1.7)
	var length: float = _path.get_baked_length()
	var place: Vector3 = _path.sample_baked(eased * length, true)
	var ahead: Vector3 = _path.sample_baked(minf(eased * length + 0.6, length), true) - place
	var perched: float = smoothstep(0.86, 1.0, _along) if _arriving else 1.0 - smoothstep(0.0, 0.12, _along)
	var sitting: Basis = _perch.global_basis.orthonormalized() * _home.basis
	var flying: Basis = sitting
	if ahead.length() > 0.05:
		# The model looks along +Z.
		flying = Basis.looking_at(-ahead.normalized(), Vector3.UP)
	global_transform = Transform3D(flying.slerp(sitting, perched), place)
	# Leans back on wide wings just before touching down.
	_model.rotation.x = -0.75 * sin(perched * PI)
	_spread = 1.0 - smoothstep(0.97, 1.0, _along) if _arriving else smoothstep(0.0, 0.03, _along)
	_beat_wings(delta, perched if _arriving else 1.0 - _along)


## Glides, with bursts of flapping. Effort from 0 to 1 keeps it flapping.
func _beat_wings(delta: float, effort: float) -> void:
	var burst: float = maxf(smoothstep(0.1, 0.5, sin(_time * 1.5)), smoothstep(0.0, 0.3, effort))
	_flap += delta * lerpf(5.0, 17.0, burst)
	var beat: float = sin(_flap) * lerpf(0.08, 0.85, burst) + 0.12
	_wings[0].rotation.z = -beat
	_wings[1].rotation.z = beat
	_show_wings()
	var down: bool = cos(_flap) < 0.0
	if down and not _heard and burst > 0.6:
		_flap_sound.pitch_scale = randf_range(0.9, 1.1)
		_flap_sound.play()
	_heard = down


func _show_wings() -> void:
	for wing: Node3D in _wings:
		wing.visible = _spread > 0.02
		wing.scale = Vector3(maxf(_spread, 0.02), 1.0, 1.0)
	_folded.visible = _spread < 0.5


func _sit(delta: float) -> void:
	_spread = move_toward(_spread, 0.0, delta * 4.0)
	_show_wings()
	_hop = move_toward(_hop, 0.0, delta * 3.0)
	_model.position.y = sin(_hop * PI) * 0.03
	if pecking:
		_peck(delta)
	else:
		_model.rotation.x = lerpf(_model.rotation.x, 0.0, 1.0 - exp(-6.0 * delta))
		_look_around(delta)


## Birds do not turn their heads; they replace the direction they are looking in.
func _look_around(delta: float) -> void:
	_glance_in -= delta
	if _glance_in <= 0.0:
		_glance_in = randf_range(GLANCE_GAP.x, GLANCE_GAP.y)
		_glance = Vector2(randf_range(-1.2, 1.2), randf_range(-0.3, 0.35))
		if randf() < 0.15:
			_hop = 1.0
	if _talker.talking or _glance.x > 0.35:
		Gaze.follow(_head, Party.nearest_eyes(_head.global_position), Vector2(1.6, 0.5), 22.0, delta)
	else:
		Gaze.turn(_head, _glance.x, _glance.y, 22.0, delta)
	_head.rotation.z = lerpf(_head.rotation.z, _glance.y * 0.9, 1.0 - exp(-18.0 * delta))


## Bends down to the bowl, two pecks a second.
func _peck(delta: float) -> void:
	var down: float = pow(sin(fposmod(_time * 1.9, 1.0) * PI), 3.0)
	_model.rotation.x = lerpf(_model.rotation.x, 0.35 + 0.75 * down, 1.0 - exp(-20.0 * delta))
	Gaze.turn(_head, 0.0, 0.3 + 0.2 * down, 20.0, delta)
	var touching: bool = down > 0.9
	if touching and not _heard:
		_peck_sound.pitch_scale = randf_range(0.9, 1.15)
		_peck_sound.play()
	_heard = touching

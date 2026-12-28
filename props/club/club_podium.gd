class_name ClubPodium
extends Node3D
## A cogwheel that turns on the case of a pocket watch, with a lamp of its own. Whoever dances
## up there wants to be looked at, and is. While no wizard is near, one of the mice has it.

## Half a minute and a little for one turn: slow enough to look around, by the clock everybody shares.
const TURNING: float = 0.17
## Measures: dev/props36/club_plan.py. The place on top, and how near somebody has to be for the mice to leave it to them.
const RADIUS: float = 0.122
const HEIGHT: float = 0.048
const REACH: float = 0.235
const FREE_AFTER: float = 7.0
## How bright the lamp is: with nobody there, with a mouse, with a wizard, and with one who dances.
const LAMP: Vector4 = Vector4(0.10, 0.55, 0.75, 1.0)
const LAMP_RATE: float = 2.6
const ENERGY: float = 3.4
const DANCED_AFTER: float = 3.0

@export var lights: ClubLights

## How bright the lamp is right now, from 0 to 1.
var bright: float = 0.0
## A wizard dances up there, seen by everybody.
var has_dancer: bool = false
## A mouse has it, set by the crowd.
var has_mouse: bool = false

var _lonely_for: float = FREE_AFTER
var _danced_for: float = 0.0

@onready var _wheel: Node3D = $Wheel
@onready var _body: StaticBody3D = $Body
@onready var _lamp: Node3D = $Lamp
@onready var _spot: SpotLight3D = $Lamp/Spot
@onready var _beam: MeshInstance3D = $Lamp/Beam

## The player has danced up here for a while.
signal conquered


func _ready() -> void:
	_body.constant_angular_velocity = Vector3.UP * TURNING


## How far the wheel has turned.
func angle() -> float:
	return fposmod(Party.shared_seconds() * TURNING, TAU)


## Whether somebody with their eyes here stands on it.
func carries(eyes: Vector3) -> bool:
	var at: Vector3 = to_local(eyes)
	return Vector2(at.x, at.z).length() < RADIUS and at.y > HEIGHT and at.y < 0.36


## Free for a mouse: no wizard has been near for a while.
func is_free() -> bool:
	return _lonely_for >= FREE_AFTER


func live(delta: float, beat: ClubBeat, fog: float) -> void:
	_wheel.rotation.y = angle()
	_look_who_is_here(delta)
	var goal: float = LAMP.x
	if has_dancer:
		goal = LAMP.w
	elif _is_taken():
		goal = LAMP.z
	elif has_mouse:
		goal = LAMP.y
	bright = lerpf(bright, goal, 1.0 - exp(-LAMP_RATE * delta))
	var strength: float = bright * lerpf(1.0, 0.85 + 0.3 * beat.pulse(2.0), beat.energy)
	_spot.light_energy = ENERGY * strength
	_beam.set_instance_shader_parameter(&"strength", strength * lerpf(1.0, 1.5, fog))
	(_lamp as MeshInstance3D).set_instance_shader_parameter(&"instead", Color(1.0, 0.90, 0.72) * (0.3 + strength))


func _is_taken() -> bool:
	return Party.heads().any(carries)


func _look_who_is_here(delta: float) -> void:
	var near: bool = Party.heads().any(func(head: Vector3) -> bool:
		var at: Vector3 = to_local(head)
		return Vector2(at.x, at.z).length() < REACH and at.y > 0.0 and at.y < 0.36)
	_lonely_for = 0.0 if near else _lonely_for + delta
	var own: Player = Party.own_player()
	var mine: bool = own and Codex.holds(&"dancing") and carries(own.head_position())
	has_dancer = mine or Party.guests().any(func(guest: Guest) -> bool:
		return is_instance_valid(guest) and ClubCrowd.is_dancing(guest.body.state) and carries(guest.body.state.eyes))
	var before: float = _danced_for
	_danced_for = _danced_for + delta if mine else 0.0
	if before < DANCED_AFTER and _danced_for >= DANCED_AFTER:
		conquered.emit()
	# The view turns along, unless one would rather have it steady.
	if own and own.state == Player.State.WALKING and own.is_on_floor() and Settings.head_bob and carries(own.head_position()):
		own.turn_along(TURNING * delta)

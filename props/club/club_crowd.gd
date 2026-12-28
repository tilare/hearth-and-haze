class_name ClubCrowd
extends Node3D
## Everybody on the dance floor of the Squeakeasy, and who sits at the bar. They change what they
## dance every few bars, make room, and are beside themselves when a wizard dances too.

const LOOKS: Array[String] = ["raver", "bucket", "cool", "sequins", "granny", "frog"]
const MESH: String = "res://assets/models/wizard_props/mouse_%s.res"
## Places, in meters of the hall: across, along, and the size of the mouse.
const FLOOR: Array[Vector3] = [
	Vector3(-0.63, -0.41, 0.135), Vector3(-0.34, -0.46, 0.124), Vector3(-0.08, -0.40, 0.140), Vector3(0.21, -0.45, 0.128), Vector3(0.52, -0.41, 0.133),
	Vector3(-0.71, -0.19, 0.126), Vector3(-0.45, -0.24, 0.141), Vector3(-0.19, -0.20, 0.121), Vector3(0.10, -0.23, 0.136), Vector3(0.38, -0.18, 0.125),
	Vector3(0.68, -0.21, 0.139), Vector3(-0.59, 0.03, 0.138), Vector3(-0.30, -0.00, 0.127), Vector3(0.26, 0.02, 0.132), Vector3(0.57, 0.05, 0.122),
	Vector3(-0.68, 0.27, 0.124), Vector3(-0.42, 0.23, 0.133), Vector3(-0.11, 0.28, 0.129), Vector3(0.16, 0.25, 0.142), Vector3(0.45, 0.28, 0.126),
	Vector3(0.69, 0.22, 0.135), Vector3(-0.50, 0.47, 0.137), Vector3(0.30, 0.48, 0.125),
]
## At the bar, along the walls and in the queue of the washroom: across, along, size; and which way they look, in degrees.
const ASIDE: Array[Vector4] = [
	Vector4(1.140, -0.415, 0.128, 78.0), Vector4(1.140, 0.585, 0.134, 104.0), Vector4(-0.70, 0.98, 0.126, 150.0),
	Vector4(-1.00, -0.46, 0.130, 70.0), Vector4(-0.96, 0.30, 0.122, 100.0), Vector4(1.00, 0.72, 0.131, 220.0), Vector4(0.96, -0.62, 0.124, 210.0),
	Vector4(-1.930, 0.300, 0.127, -92.0), Vector4(-1.800, 0.235, 0.133, -80.0),
]
## Up on the gallery, looking down on everybody.
const UPSTAIRS: Array[Vector4] = [
	Vector4(-1.175, 0.02, 0.129, 90.0), Vector4(-1.180, 0.56, 0.135, 100.0), Vector4(0.42, 0.935, 0.126, 185.0), Vector4(-0.86, 0.930, 0.132, 172.0),
]
const GALLERY: float = 0.44
const BEATS_PER_DANCE: float = 32.0
const CALM: Array[int] = [ClubMouse.Dance.BOUNCE, ClubMouse.Dance.STEP, ClubMouse.Dance.NOD, ClubMouse.Dance.STEP]
const WILD: Array[int] = [ClubMouse.Dance.HANDS_UP, ClubMouse.Dance.TWIST, ClubMouse.Dance.BOUNCE, ClubMouse.Dance.HANDS_UP, ClubMouse.Dance.STEP]
const WILD_FROM: float = 0.7
## Whoever dances this close to a wizard who dances is delighted.
const DELIGHTED_WITHIN: float = 0.42
## This much more energy all at once is worth a cheer.
const DROP: float = 0.3

## The music has just opened up.
signal dropped

@export var beat: ClubBeat

var _dancers: Array[ClubMouse] = []
var _others: Array[ClubMouse] = []
var _energy_before: float = 0.0
var _cheer_for: float = 0.0

@onready var _cheer_sound: AudioStreamPlayer3D = $Cheer


func _ready() -> void:
	for index: int in FLOOR.size():
		var spot: Vector3 = FLOOR[index]
		var turn: float = 180.0 + 60.0 * (_luck(index, 3) - 0.5)
		_dancers.append(_add(index, Vector3(spot.x, 0.0, spot.y), spot.z, turn))
	for index: int in ASIDE.size():
		var spot: Vector4 = ASIDE[index]
		var mouse: ClubMouse = _add(index + 40, Vector3(spot.x, 0.0, spot.y), spot.z, spot.w)
		mouse.turn_to(ClubMouse.Dance.NOD if index % 3 else ClubMouse.Dance.REST)
		_others.append(mouse)
	for index: int in UPSTAIRS.size():
		var spot: Vector4 = UPSTAIRS[index]
		var mouse: ClubMouse = _add(index + 60, Vector3(spot.x, GALLERY, spot.y), spot.z, spot.w)
		mouse.stands_firm = true
		mouse.turn_to(ClubMouse.Dance.NOD if index % 2 else ClubMouse.Dance.STEP)
		_others.append(mouse)


func live(delta: float) -> void:
	_notice_drop(delta)
	var fan: bool = Codex.holds(&"dancing")
	var own: Player = Party.own_player()
	for index: int in _dancers.size():
		var mouse: ClubMouse = _dancers[index]
		var eyes: Vector3 = Party.nearest_eyes(mouse.global_position)
		var delighted: bool = _cheer_for > 0.0 and index % 2 == 0
		if fan and own and index % 3 != 1 and own.global_position.distance_to(mouse.global_position) < DELIGHTED_WITHIN:
			delighted = true
		mouse.turn_to(ClubMouse.Dance.CHEER if delighted else _dance_of(index))
		mouse.live(eyes, delta)
	for mouse: ClubMouse in _others:
		mouse.live(Party.nearest_eyes(mouse.global_position), delta)


func _add(index: int, place: Vector3, size: float, turn: float) -> ClubMouse:
	var mouse: ClubMouse = ClubMouse.new()
	mouse.mesh = load(MESH % LOOKS[(index * 5 + index / 6) % LOOKS.size()]) as Mesh
	mouse.transform = Transform3D(Basis(Vector3.UP, deg_to_rad(turn)).scaled(Vector3.ONE * size), place)
	mouse.late = _luck(index, 1) * 1.6 - 0.5
	mouse.zeal = 0.75 + 0.5 * _luck(index, 2)
	add_child(mouse)
	return mouse


## Everybody changes at their own moment, and all computers agree on it well enough.
func _dance_of(index: int) -> ClubMouse.Dance:
	var phrase: int = int((beat.beats + _luck(index, 4) * BEATS_PER_DANCE) / BEATS_PER_DANCE)
	var list: Array[int] = WILD if beat.energy > WILD_FROM else CALM
	return list[int(_luck(index, phrase + 5) * 0.999 * list.size())] as ClubMouse.Dance


func _notice_drop(delta: float) -> void:
	_cheer_for = maxf(_cheer_for - delta, 0.0)
	var now: float = beat.energy
	if now - _energy_before > DROP:
		_energy_before = now
		_cheer_for = 3.5
		_cheer_sound.play()
		dropped.emit()
	_energy_before = lerpf(_energy_before, now, 1.0 - exp(-0.6 * delta))


## The same number between 0 and 1 for the same question.
func _luck(index: int, salt: int) -> float:
	return fposmod(sin(index * 127.1 + salt * 311.7) * 43758.5453, 1.0)

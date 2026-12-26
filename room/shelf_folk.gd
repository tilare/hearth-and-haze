extends Node3D
## Who lives on the high shelf: mice in books, in a hat box, in a teacup and in a drawer. They go
## about their business, look at the train and at whoever comes close, and hop when it passes.
## What each of them does is in the meta `mood`. Only for the eyes, so every computer does it alone.

const GROUP: StringName = &"shelf_folk"
## Nobody works while the eyes are further away than this.
const SEEN_WITHIN: float = 6.0
const TRAIN_WITHIN: float = 1.1
const WIZARD_WITHIN: float = 0.75
const HOPS_WITHIN: float = 0.42
const HOP_HEIGHT: float = 0.011
const HOPS_PER_SECOND: float = 2.6
const TURN_SPEED: float = 4.0
## How far each may turn away from how they were put, in radians.
const MOST_TURN: Dictionary[StringName, float] = {
	&"bathes": 1.2, &"stands": 1.5, &"sleeps": 0.0, &"sails": 0.7, &"reads": 0.8, &"stirs": 0.5,
}

var _folk: Array[MeshInstance3D] = []
var _rest: Array[Transform3D] = []
var _turned: PackedFloat32Array = []
var _joy: PackedFloat32Array = []
var _time: float = 0.0
var _railway: Node3D


func _ready() -> void:
	add_to_group(GROUP)
	for child: Node in get_children():
		var mouse: MeshInstance3D = child as MeshInstance3D
		_folk.append(mouse)
		_rest.append(mouse.transform)
	_turned.resize(_folk.size())
	_joy.resize(_folk.size())


func _process(delta: float) -> void:
	var camera: Camera3D = get_viewport().get_camera_3d()
	if not camera:
		return
	_time += delta
	var train: Vector3 = _where_is_the_train()
	for index: int in _folk.size():
		var home: Vector3 = to_global(_rest[index].origin)
		if camera.global_position.distance_to(home) < SEEN_WITHIN:
			_live(index, home, train, delta)


## How glad somebody is about the train, 0 to 1.
func joy_of(index: int) -> float:
	return _joy[index]


func _live(index: int, home: Vector3, train: Vector3, delta: float) -> void:
	var mood: StringName = _folk[index].get_meta(&"mood")
	var is_asleep: bool = mood == &"sleeps"
	var to_train: float = home.distance_to(train)
	var eyes: Vector3 = Party.nearest_eyes(home)
	var goal: float = 0.0
	if to_train < TRAIN_WITHIN:
		goal = _angle_to(index, train)
	elif home.distance_to(eyes) < WIZARD_WITHIN:
		goal = _angle_to(index, eyes)
	else:
		# Now and then somebody looks around.
		goal = sin(_time * 0.37 + index * 2.1) * smoothstep(0.3, 0.8, sin(_time * 0.23 + index * 1.7)) * 0.6
	var most: float = MOST_TURN[mood]
	_turned[index] = lerpf(_turned[index], clampf(goal, -most, most), 1.0 - exp(-TURN_SPEED * delta))
	var gladness: float = 1.0 if to_train < HOPS_WITHIN and not is_asleep else 0.0
	_joy[index] = move_toward(_joy[index], gladness, delta * 2.5)
	_show(index, mood)


func _show(index: int, mood: StringName) -> void:
	var beat: float = _time + index * 1.37
	var breath: float = sin(beat * (1.3 if mood == &"sleeps" else 2.4))
	var lean: Vector3 = Vector3(0.02 * breath, 0.0, 0.025 * sin(beat * 0.9))
	var offset: Vector3 = Vector3.ZERO
	var spin: float = _turned[index]
	match mood:
		&"sleeps":
			lean = Vector3(-0.28 + 0.04 * breath, 0.0, 0.14)
		&"stirs":
			lean += Vector3(0.10 + 0.05 * sin(beat * 2.2), 0.0, 0.07 * cos(beat * 2.2))
		&"sails":
			lean.z += 0.05 * sin(beat * 0.7)
		&"reads":
			lean.x += 0.08 * (1.0 - _joy[index])
		&"bathes":
			offset.y = 0.0012 * breath
	# Hops with a soft landing, and a wave of the whole mouse.
	var hop: float = absf(sin(beat * PI * HOPS_PER_SECOND)) * _joy[index]
	offset.y += hop * HOP_HEIGHT
	lean.z += 0.16 * sin(beat * PI * HOPS_PER_SECOND) * _joy[index]
	var pose: Basis = Basis(Vector3.UP, spin) * Basis.from_euler(lean)
	var squash: float = 1.0 + 0.02 * breath + 0.05 * (hop - 0.5 * _joy[index])
	_folk[index].transform = Transform3D(_rest[index].basis * pose * Basis.from_scale(Vector3(1.0, squash, 1.0)), _rest[index].origin + offset)


func _angle_to(index: int, place: Vector3) -> float:
	var there: Vector3 = _rest[index].affine_inverse() * to_local(place)
	return atan2(there.x, there.z)


## The middle of the train if it is up here, otherwise far away.
func _where_is_the_train() -> Vector3:
	if not is_instance_valid(_railway):
		_railway = get_tree().get_first_node_in_group(Railway.GROUP) as Node3D
	var railway: Railway = _railway as Railway
	if not railway or railway.stretch != 2 or railway.cars.is_empty():
		return Vector3.DOWN * 1000.0
	return railway.cars[0].global_position

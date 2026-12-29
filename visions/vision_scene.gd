class_name VisionScene
extends Node3D
## A small world for the orb. Moves its parts in simple ways, so none needs its own code.

## Children of these nodes move: turning, hopping in turn, or drifting past forever.
@export var turning: Node3D
@export var turn_speed: float = 0.3
@export var hopping: Node3D
@export var hop_height: float = 0.1
@export var hop_speed: float = 3.0
@export var drifting: Node3D
@export var drift: Vector3 = Vector3(0.2, 0.0, 0.0)
## Drifting children wrap around within this distance of the middle.
@export var drift_span: float = 3.0
## Sleeps: rises and sinks a little, slowly.
@export var breathing: Node3D
## Rides on waves.
@export var rolling: Node3D
@export var roll_degrees: Vector3 = Vector3(7.0, 3.0, 9.0)
@export var roll_height: float = 0.12
@export var camera_sway: Vector3 = Vector3(0.05, 0.03, 0.0)

var _time: float = 0.0
var _homes: Dictionary[Node3D, Vector3] = {}

@onready var _shape: Vector3 = breathing.scale if breathing else Vector3.ONE
@onready var _height: float = rolling.position.y if rolling else 0.0
@onready var _lie: Vector3 = rolling.rotation_degrees if rolling else Vector3.ZERO
@onready var _camera: Camera3D = $Camera
@onready var _camera_home: Vector3 = _camera.position


func _ready() -> void:
	for group: Node3D in [hopping, drifting]:
		if group:
			for child: Node in group.get_children():
				_homes[child as Node3D] = (child as Node3D).position


func _process(delta: float) -> void:
	_time += delta
	_camera.position = _camera_home + _camera.basis * camera_sway * Vector3(sin(_time * 0.4), sin(_time * 0.31), 0.0)
	if turning:
		turning.rotation.y += turn_speed * delta
	if breathing:
		var breath: float = sin(_time * 1.1)
		breathing.scale = _shape * Vector3(1.0 + 0.006 * breath, 1.0 + 0.022 * breath, 1.0 + 0.006 * breath)
	if rolling:
		rolling.position.y = _height + sin(_time * 0.9) * roll_height
		rolling.rotation_degrees = _lie + roll_degrees * Vector3(sin(_time * 0.9 + 1.2), sin(_time * 0.37), sin(_time * 0.71))
	if hopping:
		for index: int in hopping.get_child_count():
			var hopper: Node3D = hopping.get_child(index) as Node3D
			var hop: float = absf(sin(_time * hop_speed + index * 0.9))
			hopper.position = _homes[hopper] + Vector3.UP * hop * hop_height
			hopper.rotation.z = sin(_time * hop_speed + index * 0.9) * hop_height * 0.6
	if drifting:
		for index: int in drifting.get_child_count():
			var drifter: Node3D = drifting.get_child(index) as Node3D
			var along: float = drift.normalized().dot(_homes[drifter]) + drift.length() * _time
			var wrapped: float = fposmod(along + drift_span, drift_span * 2.0) - drift_span
			var bob: float = sin(_time * 0.9 + index * 2.0) * 0.05
			drifter.position = _homes[drifter] + drift.normalized() * (wrapped - drift.normalized().dot(_homes[drifter])) + Vector3.UP * bob

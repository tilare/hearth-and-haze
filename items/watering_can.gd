class_name WateringCan
extends HeldItem
## Hold to pour. Never empty; it is that kind of can.

const REACH: float = 2.5
## Cosine of how far off the middle of the view still counts.
const AIM: float = 0.82
const SILENT_DB: float = -50.0
const FLOOR_SECONDS: float = 1.6
## How far ahead of the spout the water lands without a target.
const SPILL: Vector2 = Vector2(0.35, -0.9)

const FLOOR_LINES: Array[String] = [
	"The floor thanks you, but it is made of wood that has already finished.",
	"You water the floor. Nothing comes up. Give it time.",
	"Somewhere below, a mouse opens an umbrella.",
]

var _floor_seconds: float = 0.0
var _refused: bool = false

@onready var _water: GPUParticles3D = %Water
@onready var _sound: AudioStreamPlayer3D = %PourSound
@onready var _flow: ParticleProcessMaterial = _water.process_material as ParticleProcessMaterial


func _ready() -> void:
	_water.emitting = false
	_sound.volume_db = SILENT_DB


func use() -> void:
	super()
	raised = true
	_floor_seconds = 0.0
	_refused = false


func stop_using() -> void:
	super()
	raised = false


func _process(delta: float) -> void:
	super(delta)
	var pouring: bool = is_pouring()
	_water.emitting = pouring
	_sound.volume_db = move_toward(_sound.volume_db, -4.0 if pouring else SILENT_DB, delta * 140.0)
	if pouring and not _sound.playing:
		_sound.play(randf() * _sound.stream.get_length())
	elif not pouring and _sound.volume_db <= SILENT_DB:
		_sound.stop()


## Stays level with the room while pouring, wherever the player looks.
func pose() -> Transform3D:
	var held_pose: Transform3D = super()
	var pitch: float = eyes().basis.get_euler().x
	held_pose.basis = Basis(Vector3.RIGHT, -pitch * smoothstep(0.0, 1.0, lift)) * held_pose.basis
	return held_pose


func is_pouring() -> bool:
	return held and raised and lift > 0.8 and not _refused


func _held_process(delta: float) -> void:
	if not is_pouring():
		return
	var target: Waterable = _find_target()
	_aim(target)
	if not target:
		_floor_seconds += delta
		if _floor_seconds > FLOOR_SECONDS:
			_floor_seconds = -INF
			Events.remarked.emit(FLOOR_LINES.pick_random())
	elif target.refuses:
		_refused = true
		target.refused.emit()
	else:
		target.watered.emit(delta)


func _puppet_process(_delta: float) -> void:
	if is_pouring():
		_aim(_find_target())


## It is that kind of can: the water always arrives where it was meant to go.
func _aim(target: Waterable) -> void:
	var from: Vector3 = _water.global_position
	var ahead: Vector3 = -global_basis.z
	ahead.y = 0.0
	var landing: Vector3 = from + ahead.normalized() * SPILL.x + Vector3.UP * SPILL.y
	if target:
		landing = target.global_position
	var seconds: float = _water.lifetime
	var velocity: Vector3 = (landing - from) / seconds - _flow.gravity * seconds * 0.5
	_flow.direction = _water.global_basis.inverse() * velocity.normalized()
	_flow.initial_velocity_min = velocity.length() * 0.96
	_flow.initial_velocity_max = velocity.length() * 1.04


## The thing closest to the middle of the view.
func _find_target() -> Waterable:
	var camera: Transform3D = eyes()
	var best: Waterable = null
	var best_aim: float = AIM
	for node: Node in get_tree().get_nodes_in_group(Waterable.GROUP):
		var target: Waterable = node as Waterable
		var toward: Vector3 = target.global_position - camera.origin
		var aim: float = toward.normalized().dot(-camera.basis.z)
		if toward.length() < REACH and aim > best_aim:
			best = target
			best_aim = aim
	return best

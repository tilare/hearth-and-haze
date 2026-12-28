class_name Embrace
extends Node3D
## The light of a hug: it swells between the two, and a ring of it spreads over the floor for
## everybody to see. Slow, and never a flash.

const SCENE: String = "res://net/embrace.tscn"
const SECONDS: float = 5.0
const RING_FROM: float = 0.9
const RING_REACH: float = 6.0
const RING_HEIGHT: float = 0.34
const LIGHT_ENERGY: float = 1.5

var _size: float = 1.0
var _time: float = 0.0
var _look: ShaderMaterial

@onready var _ring: MeshInstance3D = $Ring
@onready var _light: OmniLight3D = $Light


static func begin(room: Node, place: Vector3, size: float) -> Embrace:
	var made: Embrace = (load(SCENE) as PackedScene).instantiate() as Embrace
	made._size = size
	made.position = place
	room.add_child(made)
	return made


func _ready() -> void:
	_look = _ring.material_override.duplicate() as ShaderMaterial
	_ring.material_override = _look
	_light.position *= _size
	_light.omni_range *= _size
	_light.light_size *= _size
	($Sound as AudioStreamPlayer3D).play()
	_show()


func _process(delta: float) -> void:
	_time += delta
	_show()
	if _time > SECONDS:
		queue_free()


func _show() -> void:
	var along: float = clampf(inverse_lerp(RING_FROM, SECONDS, _time), 0.0, 1.0)
	var reach: float = lerpf(0.25, RING_REACH, 1.0 - pow(1.0 - along, 1.7)) * _size
	_ring.scale = Vector3(reach, RING_HEIGHT * _size * (1.0 - 0.4 * along), reach)
	_ring.position.y = _ring.scale.y * 0.5
	_look.set_shader_parameter("strength", smoothstep(0.0, 0.18, along) * pow(1.0 - along, 1.3))
	_light.light_energy = LIGHT_ENERGY * _size * smoothstep(0.3, 1.8, _time) * (1.0 - smoothstep(2.6, SECONDS, _time))

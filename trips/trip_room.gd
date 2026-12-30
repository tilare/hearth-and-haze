class_name TripRoom
extends Node3D
## What trips add to the room: glowing fungi, falling stardust, breathing furniture and an open roof.

const BREATH: float = 0.055
const BREATH_SPEED: float = 1.25
const FUNGUS_GLOW: float = 0.62

## Every child with a node called Visual breathes.
@export var props: Node3D
@export var record_player: Node3D
@export var fungus_materials: Array[ShaderMaterial] = []

var _time: float = 0.0
var _breathing: Array[Node3D] = []
var _was_breathing: bool = false

@onready var _fungi: Node3D = %Fungi
@onready var _fungus_lights: Node3D = %FungusLights
@onready var _spores: GPUParticles3D = %Spores
@onready var _stardust: GPUParticles3D = %Stardust
@onready var _stardust_outside: GPUParticles3D = %StardustOutside
@onready var _starlight: OmniLight3D = %Starlight


func _ready() -> void:
	(%MusicNotes as MusicNotes).horn = (record_player as RecordPlayer).horn_mouth
	(%OpenSky as OpenSky).lantern = props.get_node("MagicLantern") as MagicLantern
	for prop: Node in props.get_children():
		if prop.has_node("Visual"):
			_breathing.append(prop.get_node("Visual") as Node3D)


func _process(delta: float) -> void:
	_time += delta
	_grow_fungi(Trips.amount(&"fungi"))
	_breathe(Trips.amount(&"breathing"))
	var dust: float = Trips.amount(&"stardust")
	_show_amount(_stardust, dust)
	_show_amount(_stardust_outside, dust)
	_starlight.visible = dust > 0.01
	_starlight.light_energy = dust * 1.5


## Each fungus sprouts in its turn, following the strength up and back down.
func _grow_fungi(amount: float) -> void:
	_fungi.visible = amount > 0.01
	_fungus_lights.visible = _fungi.visible
	_show_amount(_spores, amount)
	if not _fungi.visible:
		return
	var count: int = _fungi.get_child_count()
	for index: int in count:
		var fungus: Node3D = _fungi.get_child(index) as Node3D
		var turn: float = float(index) / count * 0.7
		var grown: float = smoothstep(turn, turn + 0.25, amount)
		var sway: float = sin(_time * 0.8 + index * 2.1) * 0.05
		fungus.visible = grown > 0.01
		fungus.scale = Vector3(grown, grown * (1.0 + sway * 0.6), grown) + Vector3.ONE * 0.001
	for index: int in fungus_materials.size():
		var pulse: float = 0.75 + 0.25 * sin(_time * 0.9 + index * 2.1)
		fungus_materials[index].set_shader_parameter("emission_energy", FUNGUS_GLOW * pulse * amount)
	for index: int in _fungus_lights.get_child_count():
		var light: OmniLight3D = _fungus_lights.get_child(index) as OmniLight3D
		light.light_energy = amount * (0.75 + 0.25 * sin(_time * 0.9 + index * 2.1)) * 1.3


func _breathe(amount: float) -> void:
	var breathing: bool = amount > 0.0
	if not breathing and not _was_breathing:
		return
	_was_breathing = breathing
	for index: int in _breathing.size():
		# Neighbors are out of step, as sleepers are.
		var breath: float = sin(_time * BREATH_SPEED * (0.85 + 0.06 * (index % 5)) + index * 1.7) * amount * BREATH
		_breathing[index].scale = Vector3(1.0 + breath * 0.7, 1.0 + breath, 1.0 + breath * 0.7)


func _show_amount(particles: GPUParticles3D, amount: float) -> void:
	particles.emitting = amount > 0.02
	particles.amount_ratio = clampf(amount, 0.02, 1.0)

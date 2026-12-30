class_name TripRoom
extends Node3D
## What trips add to the room: spores (the forest itself is Grove), falling stardust, breathing furniture and an open roof.

const BREATH: float = 0.055
const BREATH_SPEED: float = 1.25

## Every child with a node called Visual breathes.
@export var props: Node3D
@export var record_player: Node3D

var _time: float = 0.0
var _breathing: Array[Node3D] = []
var _was_breathing: bool = false

@onready var _spores: GPUParticles3D = %Spores
@onready var _stardust: GPUParticles3D = %Stardust
@onready var _stardust_outside: GPUParticles3D = %StardustOutside
@onready var _starlight: OmniLight3D = %Starlight


func _ready() -> void:
	(%MusicNotes as MusicNotes).horn = (record_player as RecordPlayer).horn_mouth
	(%OpenSky as OpenSky).lantern = props.get_node("MagicLantern") as MagicLantern
	var places: Array[Vector3] = []
	for prop: Node in props.get_children():
		if prop is Node3D and not prop is MouseClub and not prop is Railway:
			places.append((prop as Node3D).global_position)
		if prop.has_node("Visual"):
			_breathing.append(prop.get_node("Visual") as Node3D)
	(%Threads as GroveThreads).join(places)


func _process(delta: float) -> void:
	_time += delta
	_show_amount(_spores, Trips.grown())
	_breathe(Trips.amount(&"breathing"))
	var dust: float = Trips.amount(&"stardust")
	_show_amount(_stardust, dust)
	_show_amount(_stardust_outside, dust)
	_starlight.visible = dust > 0.01
	_starlight.light_energy = dust * 1.5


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

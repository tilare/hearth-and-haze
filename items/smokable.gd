class_name Smokable
extends HeldItem
## Shared by the joint and the pipe: hold to draw, release to exhale.

const FULL_DRAW_SECONDS: float = 2.6
const EMBER_IDLE: float = 0.5
const EMBER_DRAWING: float = 7.0
const SILENT_DB: float = -50.0

## How long the current draw is, from 0 to 1.
var charge: float = 0.0

var _ember_energy: float = 0.0
var _ember_material: ShaderMaterial

@onready var _ember: MeshInstance3D = %Ember
@onready var _draw_sound: AudioStreamPlayer3D = %DrawSound
@onready var _curl: GPUParticles3D = %Curl


func _ready() -> void:
	_ember_material = _ember.material_override as ShaderMaterial
	_draw_sound.volume_db = SILENT_DB


func use() -> void:
	super()
	if not _can_draw():
		return
	raised = true
	charge = 0.0


func stop_using() -> void:
	super()
	if not raised:
		return
	raised = false
	if charge > 0.0:
		_exhale(charge)
	charge = 0.0


func set_held(value: bool) -> void:
	super(value)
	charge = 0.0
	_curl.emitting = value and _can_draw()


func _process(delta: float) -> void:
	super(delta)
	var drawing: bool = raised and lift > 0.75
	if drawing:
		charge = minf(charge + delta / FULL_DRAW_SECONDS, 1.0)
		if not _draw_sound.playing:
			_draw_sound.play()
	_draw_sound.volume_db = move_toward(_draw_sound.volume_db, 0.0 if drawing else SILENT_DB, delta * 160.0)
	if _draw_sound.playing and _draw_sound.volume_db <= SILENT_DB:
		_draw_sound.stop()
	var target: float = 0.0
	if held and _can_draw():
		target = EMBER_IDLE + (EMBER_DRAWING * (0.35 + 0.65 * charge) if drawing else 0.0)
	_ember_energy = lerpf(_ember_energy, target, 1.0 - exp(-6.0 * delta))
	_ember_material.set_shader_parameter("emission_energy", _ember_energy)


func _puppet_process(_delta: float) -> void:
	if not raised:
		charge = 0.0
	_curl.emitting = _can_draw()


func _can_draw() -> bool:
	return true


func _exhale(_amount: float) -> void:
	pass

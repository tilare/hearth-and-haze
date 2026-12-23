class_name Watcher
extends Node3D
## Somebody in the village, who also has a telescope and also is not asleep. When the
## two telescopes meet at night, they wave and swing their lantern.

const SIGHT: StringName = &"sight:watcher"
const WAVE_SECONDS: float = 5.0
const GLOW: float = 5.0
const LIGHT: float = 3.0

var _waving: float = 0.0
var _time: float = 0.0

@onready var _arm: Node3D = %Arm
@onready var _lantern: ShaderMaterial = (%Lantern as MeshInstance3D).material_override
@onready var _light: OmniLight3D = %LanternLight


func _ready() -> void:
	Events.happened.connect(_on_happened)


func _process(delta: float) -> void:
	_time += delta
	_waving = maxf(_waving - delta, 0.0)
	var raised: float = smoothstep(0.0, 0.6, _waving) * smoothstep(WAVE_SECONDS, WAVE_SECONDS - 0.7, _waving)
	_arm.rotation.z = -lerpf(0.3, 2.4 + 0.35 * sin(_time * 7.0), raised)
	# Three long blinks, slow enough for anybody's eyes.
	var blink: float = 0.55 + 0.45 * cos(_time * 4.0) if raised > 0.0 else 0.8 + 0.1 * sin(_time * 1.7)
	var glow: float = blink * Climate.look.village_lights
	_lantern.set_shader_parameter("emission_energy", GLOW * glow)
	_light.light_energy = LIGHT * glow
	_light.visible = glow > 0.01


func _on_happened(moment: StringName) -> void:
	if moment == SIGHT and _waving <= 0.0:
		_waving = WAVE_SECONDS

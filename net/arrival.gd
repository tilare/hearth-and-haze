class_name Arrival
extends Node3D
## Somebody comes into the tower by magic: a circle draws itself on the floor, ribbons of light
## rise from it, and the wizard is drawn upward out of them. The others see all of it, whoever
## arrives sees the light around them sink. Nothing flashes: it swells and fades.

const SCENE: String = "res://net/arrival.tscn"
const SECONDS: float = 3.4
## When the body begins to appear, and when it is there.
const BODY: Vector2 = Vector2(0.55, 1.95)
const LIGHT_ENERGY: float = 2.2
const ABOVE_FLOOR: float = 0.02
## A long picture, as when a room has just been built, must not swallow the beginning.
const LONGEST_STEP: float = 0.05

## Who appears, or null for the player, who has no body to look at.
var figure: WizardFigure

var _time: float = 0.0
var _circle_look: ShaderMaterial
var _ribbon_look: ShaderMaterial

@onready var _circle: MeshInstance3D = $Circle
@onready var _ribbons: MeshInstance3D = $Ribbons
@onready var _light: OmniLight3D = $Light


## Lets somebody appear at `place`, which is on the floor of `room`.
static func begin(room: Node, place: Vector3, who: WizardFigure = null) -> Arrival:
	var made: Arrival = (load(SCENE) as PackedScene).instantiate() as Arrival
	made.figure = who
	made.position = place + Vector3.UP * ABOVE_FLOOR
	room.add_child(made)
	return made


func _ready() -> void:
	# Two may arrive at once.
	_circle_look = _circle.material_override.duplicate() as ShaderMaterial
	_circle.material_override = _circle_look
	_ribbon_look = _ribbons.material_override.duplicate() as ShaderMaterial
	_ribbons.material_override = _ribbon_look
	($Sparks as GPUParticles3D).emitting = true
	($Sound as AudioStreamPlayer3D).play()
	_show()


func _process(delta: float) -> void:
	_time += minf(delta, LONGEST_STEP)
	_show()
	if _time >= SECONDS:
		queue_free()


func _show() -> void:
	var rising: float = smoothstep(0.15, 0.9, _time)
	var sinking: float = smoothstep(1.7, 2.9, _time)
	_circle_look.set_shader_parameter("open", smoothstep(0.0, 0.8, _time))
	_circle_look.set_shader_parameter("strength", smoothstep(0.0, 0.2, _time) * (1.0 - smoothstep(2.3, SECONDS, _time)))
	_ribbon_look.set_shader_parameter("open", rising * (1.0 - sinking))
	_ribbon_look.set_shader_parameter("strength", rising * (1.0 - sinking))
	_light.light_energy = LIGHT_ENERGY * smoothstep(0.1, 1.1, _time) * (1.0 - smoothstep(1.6, 3.0, _time))
	if is_instance_valid(figure):
		figure.arrive(clampf(inverse_lerp(BODY.x, BODY.y, _time), 0.0, 1.0))

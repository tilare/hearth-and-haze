class_name VillageLights
extends Node3D
## Pools of light under the lamps of village and farms, and the glow of the forge. What shines itself is
## painted on the models (materials/village_window.tres); this is only what falls on the ground around it.
## Where they are is written by dev/props36/pots.py, above the floor of the valley.

const LAMP: Color = Color(1.0, 0.74, 0.45)
const LAMP_ENERGY: float = 1.5
const LAMP_RANGE: float = 8.5
const FIRE: Color = Color(1.0, 0.42, 0.14)
const FIRE_ENERGY: float = 2.2
const FIRE_RANGE: float = 6.0
## Further away than this a pool of light is not worth drawing.
const TOO_FAR: float = 330.0

@export var lamps: PackedVector3Array
@export var forge: Vector3

var _lights: Array[OmniLight3D] = []
var _fire: OmniLight3D
var _seconds: float = 0.0


func _ready() -> void:
	for place: Vector3 in lamps:
		_lights.append(_light(place, LAMP, LAMP_RANGE))
	_fire = _light(forge, FIRE, FIRE_RANGE)


func _process(delta: float) -> void:
	_seconds += delta
	# On Star Tincture the land drifts apart, and the lights would stay behind.
	var there: float = 1.0 - Trips.opened()
	var dusk: float = smoothstep(0.15, 0.7, Climate.seen_look.village_lights) * there
	for light: OmniLight3D in _lights:
		light.visible = dusk > 0.0
		light.light_energy = LAMP_ENERGY * dusk
	_fire.visible = there > 0.0
	_fire.light_energy = FIRE_ENERGY * there * (0.85 + 0.10 * sin(_seconds * 5.1) + 0.05 * sin(_seconds * 11.7))


func _light(place: Vector3, color: Color, reach: float) -> OmniLight3D:
	var light: OmniLight3D = OmniLight3D.new()
	light.position = place
	light.light_color = color
	light.omni_range = reach
	light.light_specular = 0.2
	light.distance_fade_enabled = true
	light.distance_fade_begin = TOO_FAR
	light.distance_fade_length = 40.0
	light.light_bake_mode = Light3D.BAKE_DISABLED
	add_child(light)
	return light

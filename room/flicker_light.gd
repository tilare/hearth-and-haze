class_name FlickerLight
extends OmniLight3D
## Firelight that breathes and flickers, moving slightly so its shadows live.

@export var amount: float = 0.22
@export var speed: float = 1.0
@export var sway: float = 0.03
## Candles hold back by day, and come forward again when clouds gather.
@export var follows_time: bool = false

## Scales the light. At 0 it switches off entirely.
var intensity: float = 1.0

var _noise: FastNoiseLite = FastNoiseLite.new()
var _time: float = randf() * 100.0

@onready var _base_energy: float = light_energy
@onready var _base_position: Vector3 = position


func _ready() -> void:
	_noise.frequency = 1.0


func _process(delta: float) -> void:
	_time += delta * speed
	visible = intensity > 0.01
	light_energy = _base_energy * intensity * _share() * (1.0 + _noise.get_noise_2d(_time * 2.5, 0.0) * amount)
	position = _base_position + Vector3(
			_noise.get_noise_2d(_time * 1.5, 10.0),
			_noise.get_noise_2d(_time * 1.5, 20.0),
			_noise.get_noise_2d(_time * 1.5, 30.0)) * sway


func _share() -> float:
	return lerpf(Climate.seen_look.candles, 1.0, Climate.seen_air.overcast * 0.45) if follows_time else 1.0

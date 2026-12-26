extends Node
## Air movement anywhere in the tower. A breeze enters by the balcony arch and
## fades with distance. The weather changes `strength` from stage 4.

const ARCH: Vector3 = Vector3(0.0, 1.7, -5.4)
const OUTSIDE_Z: float = -6.0

var strength: float = 1.0
## How well the arch is closed by a ward, from 0 to 1. Then hardly any air moves inside.
var sealed: float = 0.0

## Under the dome over the hot tub the air stands still: its middle and radius, 0 without a dome.
var calm: Vector4 = Vector4.ZERO

var _noise: FastNoiseLite = FastNoiseLite.new()
var _time: float = 0.0


func _ready() -> void:
	_noise.frequency = 0.25


func _process(delta: float) -> void:
	_time += delta


## Velocity of the air in m/s.
func at(point: Vector3) -> Vector3:
	var gust: float = 0.75 + 0.6 * _noise.get_noise_1d(_time * 2.0)
	if calm.w > 0.0 and point.distance_to(Vector3(calm.x, calm.y, calm.z)) < calm.w:
		return Vector3(-(point.z - calm.z), 0.25, point.x - calm.x) * 0.05
	if point.z < OUTSIDE_Z:
		return Vector3(0.42, 0.05, -0.12) * gust * strength
	var from_arch: Vector3 = point - ARCH
	var inflow: Vector3 = from_arch.normalized() * 0.32 * exp(-from_arch.length() / 2.2) * gust
	# A lazy swirl around the room, plus warmth rising.
	var swirl: Vector3 = Vector3(-point.z, 0.0, point.x) * 0.006
	return (inflow * (1.0 - sealed) + swirl * (1.0 - 0.6 * sealed)) * strength + Vector3.UP * 0.015

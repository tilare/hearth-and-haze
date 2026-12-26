extends FishHabit
## The goldfish: sets off with great purpose, forgets, and turns around.

const FAR: float = 0.34

var _left: float = 0.0
var _way: float = randf() * TAU


func think(delta: float) -> void:
	_left -= delta
	if _left < 0.0 and fish.haste > 0.9:
		_left = randf_range(1.0, 1.8)
		fish.haste = 0.0
	elif _left < 0.0:
		# The other way, then. It must have been over there.
		_left = randf_range(2.5, 6.0)
		_way += PI + randf_range(-0.7, 0.7)
		fish.haste = 1.6
		fish.think_again()


func idea() -> Vector3:
	return Vector3(cos(_way) * FAR, randf_range(-0.15, 0.17), sin(_way) * FAR)

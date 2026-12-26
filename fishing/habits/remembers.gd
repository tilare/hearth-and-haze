extends FishHabit
## The ordinary fish: now and then it stops, as if it had just remembered that it is a fish.

var _until: float = randf_range(5.0, 14.0)
var _pause: float = 0.0


func think(delta: float) -> void:
	_until -= delta
	_pause -= delta
	if _until <= 0.0:
		_until = randf_range(9.0, 22.0)
		_pause = randf_range(1.2, 2.2)
	fish.haste = move_toward(fish.haste, 0.0 if _pause > 0.0 else 1.0, delta * 3.0)

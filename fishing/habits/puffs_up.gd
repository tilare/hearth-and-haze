extends FishHabit
## The pufferfish: does not flee. It makes itself large and hopes that settles it.

const HOLD_SECONDS: float = 3.4

var _wanted: float = 0.0
var _speed: float = 0.0


func think(delta: float) -> void:
	_wanted = maxf(_wanted - delta, 0.0)
	# Overshoots a little on the way up, and lets the water out slowly.
	var goal: float = 1.0 if _wanted > 0.0 else 0.0
	var pull: float = 160.0 if goal > fish.puffed else 3.0
	_speed += ((goal - fish.puffed) * pull - _speed * (14.0 if goal > 0.0 else 4.5)) * delta
	fish.puffed = clampf(fish.puffed + _speed * delta, 0.0, 1.15)
	fish.haste = lerpf(1.0, 0.12, clampf(fish.puffed, 0.0, 1.0))
	fish.roll = 0.16 * sin(Time.get_ticks_msec() * 0.004) * fish.puffed


func startled() -> bool:
	_wanted = HOLD_SECONDS
	return false

extends FishHabit
## The impossible fish: three sides, and each time it turns another one is the front.

var _side: int = 0


func think(delta: float) -> void:
	fish.roll_around = lerpf(fish.roll_around, _side * TAU / 3.0, 1.0 - exp(-1.6 * delta))


func idea() -> Vector3:
	_side += 1
	return Vector3.INF

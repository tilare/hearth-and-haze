extends FishHabit
## The frost char: sheds tiny crystals, and stays well away from the koi.

const COMFORT: float = 0.26


func begin() -> void:
	FishTrail.make(FishTrail.Kind.CRYSTALS, fish)


func push() -> Vector3:
	var koi: Fish = other(&"ember_koi")
	if not koi:
		return Vector3.ZERO
	var between: Vector3 = fish.position - koi.position
	return between.normalized() * 0.16 * (1.0 - smoothstep(COMFORT * 0.5, COMFORT, between.length()))

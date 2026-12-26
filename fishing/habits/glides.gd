extends FishHabit
## The mist ray: long, slow circles, with something like weather behind it.

var _angle: float = randf() * TAU


func begin() -> void:
	FishTrail.make(FishTrail.Kind.WISPS, fish)


func think(_delta: float) -> void:
	# Leans into its turns.
	fish.roll = lerpf(fish.roll, clampf(fish.turning * 0.8, -0.5, 0.5), 0.02)


func idea() -> Vector3:
	_angle = atan2(fish.position.z, fish.position.x) + 0.8
	return Vector3(cos(_angle) * 0.27, 0.03 + 0.12 * sin(_angle * 0.7), sin(_angle) * 0.27)

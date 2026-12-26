extends FishHabit
## The moonfish: up and shining at night, half asleep behind the tower by day.

const BED: Vector3 = Vector3(-0.02, -0.17, 0.10)

var _awake: float = -1.0


func think(delta: float) -> void:
	var night: float = clampf(Climate.look.stars * 1.4, 0.0, 1.0)
	_awake = night if _awake < 0.0 else move_toward(_awake, night, delta * 0.12)
	fish.haste = lerpf(0.35, 1.0, _awake)
	fish.glow = lerpf(0.14, 1.0, _awake)
	# Leans a little in its sleep.
	fish.roll = lerpf(0.22 + 0.05 * sin(Time.get_ticks_msec() * 0.0007), 0.0, _awake)


func idea() -> Vector3:
	return BED + Vector3(randf(), randf(), randf()) * 0.05 if _awake < 0.4 else Vector3.INF

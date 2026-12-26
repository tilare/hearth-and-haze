extends FishHabit
## The ember koi: glows, brighter while the hearth is lit, and leaves sparks behind.

var _trail: FishTrail


func begin() -> void:
	_trail = FishTrail.make(FishTrail.Kind.EMBERS, fish)


func think(delta: float) -> void:
	var breath: float = 0.12 * sin(Time.get_ticks_msec() * 0.0013)
	var hearth: float = 1.0 if Codex.holds(&"fire_lit") else 0.28
	fish.glow = move_toward(fish.glow, hearth + breath * hearth, delta * 0.4)
	_trail.amount_ratio = fish.glow * 0.9

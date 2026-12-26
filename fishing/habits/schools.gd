extends FishHabit
## Puddle minnows: a school that keeps together, and every so often chases somebody ten times its size.

const APART: float = 0.045

var _hunt: float = 0.0
var _until: float = randf_range(12.0, 25.0)
var _prey: Fish


func think(delta: float) -> void:
	var first: Fish = siblings()[0]
	if first != fish:
		var ahead: FishHabit = first.habit
		_hunt = ahead.get(&"_hunt")
		_prey = ahead.get(&"_prey")
	else:
		_until -= delta
		_hunt -= delta
		if _until <= 0.0:
			_until = randf_range(20.0, 45.0)
			_prey = _somebody_large()
			_hunt = randf_range(4.0, 7.0) if _prey else 0.0
	fish.haste = 1.7 if _hunt > 0.0 else 1.0
	if first != fish:
		# Whoever falls behind hurries.
		fish.haste += clampf((fish.position.distance_to(first.position) - 0.10) * 8.0, 0.0, 1.5)
	if _hunt > 0.0 or first != fish:
		fish.think_again()
	if _hunt > 0.0 and is_instance_valid(_prey):
		_prey.chased = 0.3


func idea() -> Vector3:
	var place: int = rank()
	if _hunt > 0.0 and is_instance_valid(_prey):
		return _prey.position + _spread(place)
	if place > 0:
		return siblings()[0].position + _spread(place)
	return Vector3.INF


func push() -> Vector3:
	var away: Vector3 = Vector3.ZERO
	for one: Fish in siblings():
		var between: Vector3 = fish.position - one.position
		if one != fish and between.length() < APART:
			away += between.normalized() * (APART - between.length()) * 3.0
	return away


func _spread(place: int) -> Vector3:
	var seconds: float = Time.get_ticks_msec() / 1000.0
	var angle: float = place * 2.4 + seconds * 0.5
	return Vector3(cos(angle), 0.6 * sin(angle * 1.3), sin(angle)) * (0.03 + 0.012 * place)


func _somebody_large() -> Fish:
	var large: Array[Fish] = fish.tank.filter(func(one: Fish) -> bool:
		return one.length() > fish.length() * 1.7 and not one is HermitCrab)
	return large.pick_random() if large else null

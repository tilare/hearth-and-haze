class_name FishHabit
extends RefCounted
## What one kind of fish does differently from the others. Each has a script of its own in
## fishing/habits/, named in its CatchData. A fish without one simply swims about.

var fish: Fish


## Once it is in the water.
func begin() -> void:
	pass


## Every frame. It may change the fish's `haste`, `glow`, `puffed` and `roll`.
func think(_delta: float) -> void:
	pass


## Where to go next. Vector3.INF leaves it to chance.
func idea() -> Vector3:
	return Vector3.INF


## Somebody tapped the glass. False: it does not flee.
func startled() -> bool:
	return true


## What drives it away or draws it, in meters per second.
func push() -> Vector3:
	return Vector3.ZERO


## The others of its kind, itself included, in order of arrival.
func siblings() -> Array[Fish]:
	return fish.tank.filter(func(other: Fish) -> bool: return other.data == fish.data)


## The first of another kind, or null.
func other(id: StringName) -> Fish:
	for one: Fish in fish.tank:
		if one.data.id == id:
			return one
	return null


## Its place among its kind.
func rank() -> int:
	return siblings().find(fish)

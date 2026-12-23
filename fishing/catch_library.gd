class_name CatchLibrary
## Everything in fishing/catches/, and the decision what bites. It is rarely fish.
## Clothes for the wardrobe take their chances with the keepsakes.

const DIR: String = "res://fishing/catches"
const FIRST: StringName = &"left_boot"
const FISH_SHARE: float = 0.17
const KEEPSAKE_SHARE: float = 0.22
## After this many other things in a row it is a fish.
const PATIENCE: int = 8
## Odd things do not come back before this many others.
const MEMORY: int = 9

static var _all: Array[CatchData] = []
static var _recent: Array[CatchData] = []


static func all() -> Array[CatchData]:
	if _all.is_empty():
		for file: String in ResourceLoader.list_directory(DIR):
			_all.append(load(DIR.path_join(file)) as CatchData)
	return _all


static func of_kind(kind: CatchData.Kind) -> Array[CatchData]:
	return all().filter(func(data: CatchData) -> bool: return data.kind == kind)


static func find(id: StringName) -> CatchData:
	for data: CatchData in all():
		if data.id == id:
			return data
	return null


## What bites now, after `fishless` catches without a fish.
static func next(fishless: int) -> CatchData:
	var first: CatchData = find(FIRST)
	if not Progress.has(first.progress_id()):
		return first
	if fishless >= PATIENCE or randf() < FISH_SHARE:
		return next_fish()
	var keepsakes: Array[CatchData] = of_kind(CatchData.Kind.KEEPSAKE).filter(_is_due)
	keepsakes.append_array(of_kind(CatchData.Kind.CLOTHES).filter(_is_due))
	if keepsakes and randf() < KEEPSAKE_SHARE:
		return keepsakes.pick_random()
	return _next_odd()


## Fish that need this very moment come first, then those there is still room for.
static func next_fish() -> CatchData:
	var possible: Array[CatchData] = of_kind(CatchData.Kind.FISH).filter(
			func(data: CatchData) -> bool: return data.is_possible())
	var weights: PackedFloat32Array = PackedFloat32Array()
	for data: CatchData in possible:
		var special: bool = data.needs or data.any_of or data.effect
		weights.append((4.0 if special else 1.0) if data.is_wanted() else 0.04)
	return possible[RandomNumberGenerator.new().rand_weighted(weights)]


static func _next_odd() -> CatchData:
	var odd: Array[CatchData] = of_kind(CatchData.Kind.ODD).filter(
			func(data: CatchData) -> bool: return data.is_possible() and data not in _recent)
	var picked: CatchData = odd.pick_random()
	_recent.append(picked)
	if _recent.size() > MEMORY:
		_recent.pop_front()
	return picked


static func _is_due(data: CatchData) -> bool:
	return data.is_wanted() and data.is_possible()

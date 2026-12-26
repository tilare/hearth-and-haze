class_name CatchData
extends Resource
## Something that may be on the end of the line. Save it in fishing/catches/ and it bites.
## A keepsake also needs a Keepsake node where it ends up.

enum Kind { ODD, KEEPSAKE, FISH }

@export var id: StringName
@export var title: String
@export_multiline var text: String
@export var kind: Kind = Kind.ODD
## Hangs from its origin.
@export var scene: PackedScene
## Codex states that must all hold for it to bite, and states of which one is enough.
@export var needs: Array[StringName] = []
@export var any_of: Array[StringName] = []
## Only bites while this effect of a trip is strong.
@export var effect: StringName
@export_group("Fish")
## How many of them the aquarium takes.
@export_range(1, 5) var most: int = 1
## Compared to its size on the hook.
@export var swimming_size: float = 0.42
## Meters per second, in the aquarium.
@export var pace: float = 0.09
## What it does differently, a script in fishing/habits/.
@export var habit: GDScript
## On the sand instead of through the water.
@export var walks: bool = false


func progress_id() -> String:
	return "catch/%s" % id


## Under this name Progress counts how many are in the aquarium.
func count_key() -> String:
	return "fish/%s" % id


func moment() -> StringName:
	return StringName("caught:%s" % id)


func is_possible() -> bool:
	if effect and Trips.amount(effect) < 0.3:
		return false
	return needs.all(Codex.holds) and (any_of.is_empty() or any_of.any(Codex.holds))


## Whether there is still a place for it in the tower.
func is_wanted() -> bool:
	match kind:
		Kind.FISH:
			return Progress.count(count_key()) < most
		Kind.KEEPSAKE:
			return not Progress.has(progress_id())
	return false

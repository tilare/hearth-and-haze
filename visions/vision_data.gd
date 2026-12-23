class_name VisionData
extends Resource
## One thing the orb can show, and when. Visions with conditions come first.

@export var id: StringName
@export_multiline var text: String
@export var scene: PackedScene
## Looks at the real room instead of at a small world of its own.
@export var live: bool = false
@export_group("When")
## States that must all hold; see codex.gd for their names.
@export var needs: Array[StringName] = []
## At least one of these must hold, if there are any.
@export var any_of: Array[StringName] = []


func is_possible() -> bool:
	return needs.all(Codex.holds) and (any_of.is_empty() or any_of.any(Codex.holds))


func is_special() -> bool:
	return not (needs.is_empty() and any_of.is_empty())


func progress_id() -> String:
	return "vision_seen:%s" % id

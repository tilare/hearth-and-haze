class_name CodexEntry
extends Resource
## One entry of the Grimoire. Save it in codex/entries/ and it appears in the book.
## It is found when `trigger` happens while every state in `needs` holds.
## codex.gd lists the moments and states there are.

enum Section { SMOKE, VISIONS, ELIXIRS, CONSTELLATIONS, MELODIES, SECRETS }

@export var id: StringName
@export var section: Section
@export var order: int = 0
@export var title: String
## Shown until the entry is found.
@export_multiline var riddle: String
@export_multiline var text: String
@export_group("Found when")
## The moment that reveals it. Leave empty to only wait for the states below.
@export var trigger: StringName
## How often the moment has to happen, counted over every session.
@export var times: int = 1
@export var needs: Array[StringName] = []


func progress_id() -> String:
	return "codex/%s" % id


## Marks that the player has watched it being written.
func seen_id() -> String:
	return "seen/%s" % id

class_name CodexEntry
extends Resource
## One thing in the Grimoire: a picture with a page of its own, or a note in the margin of one.
## Save it in codex/entries/ and it appears in the book; a picture also needs
## grimoire/pictures/<id>.png. dev/book69.py writes all of them.
## It is found when `trigger` happens while every state in `needs` holds.
## codex.gd lists the moments and states there are.

enum Chapter { SMOKE, CREATURES, BREWS, SKY, WATER, CURIOSITIES, MUSIC }

@export var id: StringName
@export var chapter: Chapter
@export var order: int = 0
## The picture in whose margin this is written. Empty for a picture.
@export var note_of: StringName
@export var title: String
## Shown beside the silhouette until it is found. Notes have none.
@export_multiline var riddle: String
@export_multiline var text: String
## Counted below the picture: what it says, and which moment is counted.
@export var tally: String
@export var tally_of: StringName
@export_group("Found when")
## The moment that reveals it. Leave empty to only wait for the states below.
@export var trigger: StringName
## How often the moment has to happen, counted over every session.
@export var times: int = 1
@export var needs: Array[StringName] = []


func is_note() -> bool:
	return note_of != &""


func progress_id() -> String:
	return "codex/%s" % id


## Marks that the player has looked at it.
func seen_id() -> String:
	return "seen/%s" % id

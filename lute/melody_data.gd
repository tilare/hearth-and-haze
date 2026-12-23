class_name MelodyData
extends Resource
## A melody the room knows. Save it in lute/melodies/ and the lute listens for it.
## What it does is up to whoever listens to Events.melody_played.
##
## A phrase is a list of notes, separated by spaces:
##   1 to 8   that string            *   any string
##   +1, -2   that many strings above or below the note before
##   =        the same as the note before
##   > and <  higher or lower than the note before
##   @        the same as the first note of the phrase
##   ^        higher than the first note of the phrase

@export var id: StringName
@export var title: String
## Any one of these will do.
@export var phrases: PackedStringArray
@export_multiline var remark: String
## States from codex.gd that must hold, and what is said if they do not.
@export var needs: Array[StringName] = []
@export_multiline var refusal: String


func moment() -> StringName:
	return StringName("melody:%s" % id)


## Whether these notes (strings 1 to 8) end with one of the phrases.
func ends(notes: PackedInt32Array) -> bool:
	for phrase: String in phrases:
		if _fits(phrase.split(" ", false), notes):
			return true
	return false


func _fits(phrase: PackedStringArray, notes: PackedInt32Array) -> bool:
	var start: int = notes.size() - phrase.size()
	if start < 0:
		return false
	for index: int in phrase.size():
		var before: int = notes[start + index - 1] if index > 0 else 0
		if not _is(phrase[index], notes[start + index], before, notes[start]):
			return false
	return true


func _is(symbol: String, note: int, before: int, first: int) -> bool:
	match symbol:
		"*":
			return true
		"=":
			return note == before
		">":
			return note > before
		"<":
			return note < before
		"@":
			return note == first
		"^":
			return note > first
	if symbol.begins_with("+") or symbol.begins_with("-"):
		return note == before + int(symbol)
	return note == int(symbol)

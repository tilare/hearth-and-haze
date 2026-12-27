class_name ChronicleLine
extends Resource
## Something the self-turning book may write about The Wizard.
##
## With a `moment` it is written some time after that has happened. With `foretells` it is
## written as soon as that state begins, before anybody can have seen what it is about.
## Otherwise it fits whenever all of `needs` hold.

enum When { BEFORE, NOW, LATER }

## What it says it is about. Not always the truth.
@export var when: When = When.NOW
## `{old|new}`: the first is crossed out, and the second written after it.
@export_multiline var text: String
## Moment from codex.gd.
@export var moment: StringName
## State from codex.gd.
@export var foretells: StringName
## States from codex.gd.
@export var needs: Array[StringName] = []
## Picture of the Grimoire that is drawn beside it, by the id of its entry.
@export var picture: StringName


func fits() -> bool:
	return needs.all(Codex.holds)


## Whether it may be written at any time that it fits.
func is_about_now() -> bool:
	return moment.is_empty() and foretells.is_empty()

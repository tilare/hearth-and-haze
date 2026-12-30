class_name Interactable
extends Area3D
## Makes its parent usable. Add as a child with a collision shape slightly larger
## than the parent's solid shapes, so the player's ray reaches it first.

signal interacted
## The key was held down, for things with a `held_prompt`.
signal held

## Physics layer 2 (as a mask).
const LAYER: int = 2
## Those with a leeway.
const FORGIVING: StringName = &"forgiving"
## Those one sits down on.
const SEATS: StringName = &"seat_uses"
const TAKEN: String = "Somebody is using it"

## Unique name, used by the event bus and later the codex.
@export var id: StringName
## Shown after the key hint, e.g. "Sit in the armchair".
@export var prompt: String
@export var enabled: bool = true
## How far away it can be used, in meters. 0 is as far as an arm reaches.
@export var reach: float = 0.0
## Found even when the look is this far off, as long as nothing else is looked at. For
## things too close to aim at; the area's origin must then be at the middle of the thing.
@export_range(0.0, 90.0, 1.0, "radians_as_degrees") var leeway: float = 0.0

## Another wizard has it at the moment.
var taken: bool = false
## What holding the key does, if that is something else. Then a tap counts on release,
## and letting go halfway does nothing.
var held_prompt: String = ""


func _ready() -> void:
	if leeway > 0.0:
		add_to_group(FORGIVING)


## What to show to somebody who looks at it.
func shown_prompt() -> String:
	return TAKEN if taken else prompt


func hold() -> void:
	if enabled and not taken:
		held.emit()


func interact() -> void:
	if not enabled or taken:
		return
	interacted.emit()
	Events.interacted.emit(id)

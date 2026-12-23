class_name TripPlace
extends Resource
## One place Toad Venom can lead to, and what is understood there. The picture itself is a
## function in breakthrough.gdshader, found by its slot.

## The way in, somewhere on the way, or the way out.
enum Part { OPENING, MIDDLE, CLOSING }

@export var id: StringName
@export var part: Part = Part.MIDDLE
## Position in the shader's list of places.
@export var slot: int = 0
## One of these is written in the view during each stay. None returns before all have been
## had. The way in has none.
@export_multiline var revelations: Array[String] = []

class_name CatSpot
extends Marker3D
## Somewhere the cat may turn out to be. Its +Z should face open floor.

const GROUP: StringName = &"cat_spots"
## How much better a spot gets when something it is good for is going on.
const LIKED: float = 4.0

## How much the cat likes it here in general.
@export var charm: float = 1.0
## States from codex.gd that make this spot much better, or out of the question.
@export var likes: Array[StringName] = []
@export var hates: Array[StringName] = []
## A lap is only there while somebody sits, so the cat never wanders to it by itself.
@export var is_lap: bool = false
## A seat in the same place. Whoever comes first has it.
@export var seat: Seat


func _ready() -> void:
	if not is_lap:
		add_to_group(GROUP)


func appeal() -> float:
	if hates.any(Codex.holds) or seat and seat.is_busy():
		return 0.0
	return charm * (LIKED if likes.any(Codex.holds) else 1.0)

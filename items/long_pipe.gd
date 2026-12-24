class_name LongPipe
extends Smokable
## Blows the selected smoke shape in the color of the pipeweed it is packed with. Pipeweed is
## weed: it gives the same buzz as a joint.

const BUZZ_PER_DRAW: float = 0.12

@export var weed: PipeweedData


func scroll(step: int) -> void:
	tricks.select(step)


func variety() -> String:
	return weed.resource_path.get_file().get_basename()


func _exhale(amount: float) -> void:
	tricks.exhale(amount, weed.smoke_color)
	Events.buzz_added.emit(&"joint", BUZZ_PER_DRAW * amount)

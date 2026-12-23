class_name Waterable
extends Node3D
## Something the watering can notices when it is poured nearby. Place it where the water lands.

## Emitted every frame while water lands here.
signal watered(seconds: float)
## The can was tipped over something that will not have it.
signal refused

const GROUP: StringName = &"waterable"

@export var refuses: bool = false


func _ready() -> void:
	add_to_group(GROUP)

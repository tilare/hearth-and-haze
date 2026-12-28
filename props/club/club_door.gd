class_name ClubDoor
extends Node3D
## A door of the washroom. It opens for whoever comes, away from the hall, and falls shut behind them. Origin at the
## hinge, the leaf along +Z.

const OPEN: float = deg_to_rad(-100.0)
const NEAR: float = 0.17
## Whoever is further through than this no longer holds it open.
const RATE: float = 7.0
const MIDDLE: Vector3 = Vector3(-0.04, 0.09, 0.0475)

var _is_open: bool = false

@onready var _leaf: Node3D = $Leaf
@onready var _sound: AudioStreamPlayer3D = $Sound


## Once a frame while the club is there.
func live(delta: float) -> void:
	var middle: Vector3 = to_global(MIDDLE)
	var wanted: bool = Party.heads().any(func(head: Vector3) -> bool: return head.distance_to(middle) < (NEAR * 1.15 if _is_open else NEAR))
	if wanted != _is_open:
		_is_open = wanted
		_sound.pitch_scale = randf_range(1.4, 1.6) * (1.0 if wanted else 0.85)
		_sound.play()
	_leaf.rotation.y = lerpf(_leaf.rotation.y, OPEN if _is_open else 0.0, 1.0 - exp(-RATE * delta))

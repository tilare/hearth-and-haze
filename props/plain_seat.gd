class_name PlainSeat
extends Node3D
## Somewhere to sit without any tricks: a stool, a cushion, a chair, the window. What it says is
## set in its scene. Whatever is soft gives way under anybody.

## A cushion under somebody: lower and a little wider.
const PRESSED: Vector3 = Vector3(1.05, 0.66, 1.05)
const PRESS_AFTER: float = 0.7
const PRESS_SECONDS: float = 0.35
const RISE_SECONDS: float = 1.6

@export var lines: Array[String] = []
## Gives way, if there is one.
@export var cushion: Node3D
## The same cushion in another color.
@export var other_look: Mesh
## Where the cat lies, if it takes the whole seat. Then it stays.
@export var cat_spot: CatSpot
@export var cat_lines: Array[String] = []
## Another name for the second of its kind, since each has to be unique.
@export var other_id: StringName

var _squash: Tween

@onready var _seat: Seat = $Seat


func _ready() -> void:
	if other_look:
		(cushion as MeshInstance3D).mesh = other_look
	if other_id:
		_seat.interactable.id = other_id
	_seat.occupied_changed.connect(_on_occupied_changed)
	if cat_spot:
		_seat.refusal = _refuse


## Nobody has ever moved a cat.
func _refuse() -> String:
	for node: Node in get_tree().get_nodes_in_group(Cat.GROUP):
		if (node as Cat).lies_on(cat_spot):
			return cat_lines.pick_random()
	return ""


func _on_occupied_changed(occupied: bool) -> void:
	if occupied and not lines.is_empty():
		Events.remarked.emit(lines.pick_random())
	if not cushion:
		return
	if _squash:
		_squash.kill()
	_squash = create_tween()
	if occupied:
		_squash.tween_interval(PRESS_AFTER)
		_squash.tween_property(cushion, "scale", PRESSED, PRESS_SECONDS).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	else:
		_squash.tween_property(cushion, "scale", Vector3.ONE, RISE_SECONDS).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC)

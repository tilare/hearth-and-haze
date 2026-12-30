class_name Islands
extends Node3D
## On Star Tincture the valley breaks into islands that float in space (`Trips.islands()`). The land
## itself does that in its shaders (trips/islands.gdshaderinc); here are the ground it needs then,
## which can break where the one large disc cannot, and the rock below.

## Roots of everything that may drift off.
const LAND_GROUP: StringName = &"land"
const DISC_GROUP: StringName = &"land_disc"
## So far something may be from where the engine believes it is.
const DRIFT: float = 95.0

var _land: Array[GeometryInstance3D] = []

@onready var _keels: MeshInstance3D = %Keels


func _ready() -> void:
	hide()
	_keels.extra_cull_margin = DRIFT


func _process(_delta: float) -> void:
	var amount: float = Trips.islands()
	if (amount > 0.0) != visible:
		_break(amount > 0.0)
	# They grow out of the ground from below.
	_keels.scale.y = maxf(minf(amount * 3.0, 1.0), 0.01)


func _break(broken: bool) -> void:
	visible = broken
	for disc: Node in get_tree().get_nodes_in_group(DISC_GROUP):
		(disc as Node3D).visible = not broken
	if _land.is_empty():
		for root: Node in get_tree().get_nodes_in_group(LAND_GROUP):
			_land.assign(_land + root.find_children("*", "GeometryInstance3D", true, false))
	for thing: GeometryInstance3D in _land:
		if is_instance_valid(thing):
			thing.extra_cull_margin = DRIFT if broken else 0.0

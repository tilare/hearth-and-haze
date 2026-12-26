class_name TrinketData
extends Resource
## Something shiny from the raven. Save it in trinkets/data/ and it will be delivered.
## The shelf needs one slot for each.

@export var id: StringName
## Position in the order of delivery.
@export var order: int = 0
@export var title: String
@export_multiline var text: String
@export var scene: PackedScene


func progress_id() -> String:
	return "trinket/%s" % id

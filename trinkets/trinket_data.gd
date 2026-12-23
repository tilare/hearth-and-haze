class_name TrinketData
extends Resource
## Something shiny from the raven. Save it in trinkets/data/ and it will be delivered.
## The shelf needs one slot for each. Files in trinkets/parcels/ hold something to wear
## and go to the wardrobe.

@export var id: StringName
## Position in the order of delivery.
@export var order: int = 0
@export var title: String
@export_multiline var text: String
@export var scene: PackedScene
@export var wearable: bool = false


func progress_id() -> String:
	return "trinket/%s" % id

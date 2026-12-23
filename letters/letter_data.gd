class_name LetterData
extends Resource
## A letter from the raven. Save it in letters/data/ and it will be delivered.

@export var id: StringName
## Position in the order of delivery.
@export var order: int = 0
@export var sender: String
@export_multiline var text: String
@export var seal_color: Color = Color("8a2f3c")


func progress_id() -> String:
	return "letter/%s" % id

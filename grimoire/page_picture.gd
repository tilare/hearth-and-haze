class_name PagePicture
extends Control
## One of the pictures of a chapter, with its name below.

const UNKNOWN: String = "?"
const LIGHT: Color = Color(1.0, 0.97, 0.88, 0.5)
const LINE: Color = Color("7b3a6e")
const GROWS: float = 1.06
const SECONDS: float = 0.12

var entry: CodexEntry
var is_pointed_at: bool = false:
	set(value):
		if value == is_pointed_at:
			return
		is_pointed_at = value
		var tween: Tween = create_tween().set_trans(Tween.TRANS_SINE)
		tween.tween_property(_plate, "scale", Vector2.ONE * (GROWS if value else 1.0), SECONDS)
var is_chosen: bool = false:
	set(value):
		is_chosen = value
		queue_redraw()

@onready var _plate: PagePlate = %Plate
@onready var _name: Label = %Name
@onready var _new: Label = %New


func show_entry(new_entry: CodexEntry) -> void:
	entry = new_entry
	is_pointed_at = false
	var known: bool = Codex.is_found(entry)
	_plate.show_picture(entry)
	_plate.pivot_offset = _plate.size * Vector2(0.5, 1.0)
	_name.text = entry.title if known else UNKNOWN
	refresh()


func refresh() -> void:
	_new.visible = Codex.is_new(entry)


func _draw() -> void:
	if not is_chosen:
		return
	# A soft patch of light, and a stroke under the name.
	var middle: Vector2 = _plate.position + _plate.size * 0.5
	for ring: int in 12:
		draw_circle(middle, _plate.size.x * 0.56 * (1.0 - ring / 12.0), Color(LIGHT, LIGHT.a / 9.0), true, -1.0, true)
	var y: float = _name.position.y + _name.get_line_count() * _name.get_line_height() + 3.0
	draw_line(Vector2(size.x * 0.32, y), Vector2(size.x * 0.68, y - 1.5), LINE, 4.0, true)

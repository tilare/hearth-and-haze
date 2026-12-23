class_name TextBacking
extends Panel
## A dark plate behind a label, just as large as its words. For whoever switched it on in the
## settings. Fades with the label, being its child.

const PLATE: StyleBox = preload("res://ui/text_backing.tres")

var _label: Label


func _init(label: Label) -> void:
	_label = label
	show_behind_parent = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_stylebox_override("panel", PLATE)
	label.add_child(self)


func _process(_delta: float) -> void:
	visible = Settings.text_backing and not _label.text.strip_edges().is_empty()
	if not visible:
		return
	var width: float = _label.size.x if _label.autowrap_mode != TextServer.AUTOWRAP_OFF else -1.0
	var words: Vector2 = _label.get_theme_font("font").get_multiline_string_size(
			_label.text, HORIZONTAL_ALIGNMENT_CENTER, width, _label.get_theme_font_size("font_size"))
	if _label is KeyText:
		words = (_label as KeyText).words_size()
	size = words + PLATE.get_minimum_size()
	position = (_label.size - size) * 0.5
	if _label.horizontal_alignment == HORIZONTAL_ALIGNMENT_RIGHT:
		position.x = _label.size.x - size.x + PLATE.get_margin(SIDE_RIGHT)
	if _label.vertical_alignment == VERTICAL_ALIGNMENT_TOP:
		position.y = -PLATE.get_margin(SIDE_TOP)

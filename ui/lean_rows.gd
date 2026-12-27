class_name LeanRows
extends PanelContainer
## The list beside a close-up in which there is more than one thing to choose. W and S go from
## row to row, A and D or the wheel change what is in it. See LeanIn.has_rows.

const SIZE: float = 24.0
const COUNT_SHARE: float = 0.75
const TITLE_WIDTH: float = 100.0
const VALUE_WIDTH: float = 290.0
const COUNT_WIDTH: float = 52.0
const ARROW_WIDTH: float = 16.0
const INK: Color = Color("f6e6c8")
const CHOSEN: Color = Color("ffd08a")
const FAINT: Color = Color("a893b0")
const PENDING: Color = Color("8fe6dc")

var _lines: Array[PanelContainer] = []
var _bar: StyleBoxFlat = StyleBoxFlat.new()
var _no_bar: StyleBoxEmpty = StyleBoxEmpty.new()

@onready var _list: VBoxContainer = $List


func _ready() -> void:
	_bar.bg_color = Color(0.39, 0.23, 0.4, 0.75)
	_bar.border_color = Color(0.85, 0.58, 0.25, 0.8)
	_bar.set_border_width_all(1)
	_bar.set_corner_radius_all(8)
	for box: StyleBox in [_bar, _no_bar]:
		box.content_margin_left = 12.0
		box.content_margin_right = 12.0
		box.content_margin_top = 2.0
		box.content_margin_bottom = 2.0


func show_rows(rows: Array[LeanRow], chosen: int) -> void:
	while _lines.size() < rows.size():
		_lines.append(_make_line())
	for index: int in _lines.size():
		_lines[index].visible = index < rows.size()
		if index < rows.size():
			_fill(_lines[index], rows[index], index == chosen)
	# Smaller again after a longer list.
	reset_size()


## What stands in a row, for tests.
func text_of(index: int) -> String:
	return (_lines[index].get_child(0).get_child(2) as Label).text


func _make_line() -> PanelContainer:
	var line: PanelContainer = PanelContainer.new()
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var parts: HBoxContainer = HBoxContainer.new()
	line.add_child(parts)
	for index: int in 5:
		var label: Label = Label.new()
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		parts.add_child(label)
	(parts.get_child(0) as Label).horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	(parts.get_child(4) as Label).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_list.add_child(line)
	return line


func _fill(line: PanelContainer, row: LeanRow, is_chosen: bool) -> void:
	line.add_theme_stylebox_override(&"panel", _bar if is_chosen else _no_bar)
	var texts: PackedStringArray = [row.title, "‹", row.value, "›", "%d / %d" % [row.index + 1, row.count]]
	var widths: PackedFloat32Array = [TITLE_WIDTH, ARROW_WIDTH, VALUE_WIDTH, ARROW_WIDTH, COUNT_WIDTH]
	var value: Color = PENDING if row.is_pending else CHOSEN if is_chosen else INK
	var colors: PackedColorArray = [CHOSEN if is_chosen else FAINT, CHOSEN, value, CHOSEN, FAINT]
	for index: int in texts.size():
		var label: Label = line.get_child(0).get_child(index) as Label
		label.text = texts[index]
		label.custom_minimum_size.x = widths[index] * Settings.text_size
		var font_size: int = roundi(SIZE * Settings.text_size * (COUNT_SHARE if index == 4 else 1.0))
		# A long title becomes smaller instead of widening the list.
		var wide: float = label.get_theme_font(&"font").get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_size).x
		label.add_theme_font_size_override(&"font_size", floori(font_size * minf(1.0, label.custom_minimum_size.x / maxf(wide, 1.0))))
		label.add_theme_color_override(&"font_color", colors[index])
		# Arrows and numbers keep their room, so nothing moves from row to row.
		label.self_modulate.a = 1.0 if is_chosen or index == 0 or index == 2 else 0.0

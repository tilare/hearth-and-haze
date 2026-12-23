class_name Veil
extends CanvasLayer
## The dark between two towers, with a line to read meanwhile. Building a room takes a moment.

const FADE_SECONDS: float = 0.6
const LAYER: int = 20
const DARK: Color = Color(0.03, 0.015, 0.045)
const INK: Color = Color(0.965, 0.902, 0.784)
const FONT: FontFile = preload("res://assets/fonts/im_fell_english/IMFellEnglish-Italic.ttf")

var _dark: ColorRect = ColorRect.new()
var _line: Label = Label.new()


func _ready() -> void:
	layer = LAYER
	process_mode = Node.PROCESS_MODE_ALWAYS
	_dark.color = DARK
	_dark.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_dark)
	_line.set_anchors_preset(Control.PRESET_FULL_RECT)
	_line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_line.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_line.add_theme_font_override("font", FONT)
	_line.add_theme_font_size_override("font_size", 40)
	_line.add_theme_color_override("font_color", INK)
	_dark.add_child(_line)
	_dark.modulate.a = 0.0
	hide()


func close(text: String) -> void:
	_line.text = text
	show()
	await _fade(1.0)
	# One more picture, so the darkness is on the screen before everything stops for a moment.
	await get_tree().process_frame


func open() -> void:
	await get_tree().process_frame
	await _fade(0.0)
	hide()


func _fade(to: float) -> void:
	var fade: Tween = create_tween()
	fade.tween_property(_dark, "modulate:a", to, FADE_SECONDS)
	await fade.finished

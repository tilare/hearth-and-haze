class_name ChronicleSpread
extends SubViewport
## Two facing pages of the self-turning book: a drawing on the left, and on the right what it
## is about, written while somebody looks. It is drawn only while something changes.

signal finished

const PICTURES_DIR: String = "res://grimoire/pictures"
const LETTERS_PER_SECOND: float = 34.0
const DRAWING_SECONDS: float = 2.4
## Before and after it crosses something out.
const DOUBT_SECONDS: float = 0.55
const HEADINGS: Dictionary[ChronicleLine.When, String] = {
	ChronicleLine.When.BEFORE: "Some pages back",
	ChronicleLine.When.NOW: "On this page",
	ChronicleLine.When.LATER: "Some pages ahead",
}
## Short texts are written larger: size of the letters, by how many there are at most.
const LETTER_SIZES: Dictionary[int, int] = {70: 52, 120: 46, 155: 42, 999: 38}

var line: ChronicleLine
var page: int = 1

var _writing: Tween
## The text, and the text with the words crossed out, which have the same letters.
var _plain: String
var _crossed: String

@onready var _drawing: ChronicleDrawing = %Drawing
@onready var _heading: Label = %Heading
@onready var _text: RichTextLabel = %Text
@onready var _left_number: Label = %LeftNumber
@onready var _right_number: Label = %RightNumber
@onready var _refusal: Label = %Refusal


## Pages with this on them, complete, or empty until write() is called.
func show_line(next: ChronicleLine, number: int, is_written: bool) -> void:
	_stop()
	line = next
	page = number
	_refusal.hide()
	_heading.text = HEADINGS[line.when]
	_left_number.text = str(page - 1)
	_right_number.text = str(page)
	_split()
	for most: int in LETTER_SIZES:
		if _plain.length() <= most:
			_text.add_theme_font_size_override("normal_font_size", LETTER_SIZES[most])
			break
	_drawing.show_picture(line.picture)
	_set_done(1.0 if is_written else 0.0)
	_redraw()


## Two empty pages, with only this in the middle of the right one.
func show_refusal(words: String) -> void:
	_stop()
	line = null
	_drawing.show_picture(&"")
	_heading.text = ""
	_text.text = ""
	_left_number.text = ""
	_right_number.text = ""
	_refusal.text = words
	_refusal.show()
	_redraw()


func write() -> void:
	_stop()
	render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_writing = create_tween()
	_writing.tween_property(_heading, "visible_ratio", 1.0, 0.45)
	var drawing: Tween = create_tween()
	drawing.tween_property(_drawing, "drawn", 1.0, DRAWING_SECONDS).set_trans(Tween.TRANS_SINE)
	_writing.parallel().tween_subtween(drawing)
	# The words begin while it is still drawing.
	var words: Tween = create_tween()
	words.tween_interval(0.5)
	var struck: int = _end_of_struck()
	if struck > 0:
		words.tween_property(_text, "visible_characters", struck, struck / LETTERS_PER_SECOND)
		words.tween_interval(DOUBT_SECONDS)
		words.tween_callback(func() -> void: _text.text = _crossed)
		words.tween_interval(DOUBT_SECONDS)
	var letters: int = _text.get_total_character_count()
	words.tween_property(_text, "visible_characters", letters, (letters - maxi(struck, 0)) / LETTERS_PER_SECOND)
	_writing.parallel().tween_subtween(words)
	_writing.tween_callback(finish)


func is_writing() -> bool:
	return _writing != null


## Holds the quill still, for as long as somebody must not look.
func hold(still: bool) -> void:
	if _writing:
		if still:
			_writing.pause()
		else:
			_writing.play()


## Everything is there at once.
func finish() -> void:
	_stop()
	_set_done(1.0)
	_redraw()
	finished.emit()


func _stop() -> void:
	if _writing:
		_writing.kill()
		_writing = null


func _redraw() -> void:
	render_target_update_mode = SubViewport.UPDATE_ONCE


func _set_done(share: float) -> void:
	_drawing.drawn = share
	_heading.visible_ratio = share
	_text.text = _crossed if share >= 1.0 else _plain
	_text.visible_characters = -1 if share >= 1.0 else 0


func _split() -> void:
	_plain = line.text
	_crossed = line.text
	var from: int = line.text.find("{")
	if from < 0:
		return
	var between: int = line.text.find("|", from)
	var to: int = line.text.find("}", between)
	var before: String = line.text.substr(0, from)
	var old: String = line.text.substr(from + 1, between - from - 1)
	var after: String = line.text.substr(between + 1, to - between - 1) + line.text.substr(to + 1)
	_plain = "%s%s %s" % [before, old, after]
	_crossed = "%s[s]%s[/s] %s" % [before, old, after]


## How many letters there are up to the end of what will be crossed out, or 0.
func _end_of_struck() -> int:
	var from: int = line.text.find("{")
	return line.text.find("|", from) - 1 if from >= 0 else 0

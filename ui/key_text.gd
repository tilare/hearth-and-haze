class_name KeyText
extends Label
## A line of text whose keys look like keys: whatever stands in square brackets, such as
## "[E]  Pet the cat", is drawn as the same cap that the settings and the list of keys use.
## Everything else about it is a label, so whoever writes into it need not know.

const THEME: Theme = preload("res://ui/theme.tres")
const CAP: StringName = &"KeyLabel"
## Letters on a cap are a little smaller than those beside it.
const CAP_SHARE: float = 0.86

var _find: RegEx = RegEx.create_from_string("\\[([^\\]]+)\\]")


func _ready() -> void:
	# The label keeps its text but leaves the drawing to _draw().
	visible_characters = 0


func _draw() -> void:
	var needed: Vector2 = words_size()
	if get_parent() is Container and not custom_minimum_size.is_equal_approx(needed.ceil()):
		set_deferred(&"custom_minimum_size", needed.ceil())
	if needed.x <= 0.0:
		return
	var font: Font = get_theme_font(&"font")
	var font_size: int = get_theme_font_size(&"font_size")
	var color: Color = get_theme_color(&"font_color")
	var outline: int = get_theme_constant(&"outline_size")
	var outline_color: Color = get_theme_color(&"font_outline_color")
	var cap: StyleBox = THEME.get_stylebox(&"normal", CAP)
	# Whatever is too long for its place becomes smaller instead of leaving the screen.
	var share: float = minf(1.0, size.x / needed.x)
	var start: Vector2 = Vector2(0.0, (size.y - needed.y * share) * 0.5)
	if horizontal_alignment == HORIZONTAL_ALIGNMENT_CENTER:
		start.x = (size.x - needed.x * share) * 0.5
	elif horizontal_alignment == HORIZONTAL_ALIGNMENT_RIGHT:
		start.x = size.x - needed.x * share
	draw_set_transform(start, 0.0, Vector2(share, share))
	var x: float = 0.0
	for piece: Array in _pieces():
		var words: String = piece[0]
		var width: float = piece[2]
		if piece[1]:
			var letters: int = _cap_font_size(font_size)
			var high: float = _cap_height(font, letters, cap)
			draw_style_box(cap, Rect2(x, (needed.y - high) * 0.5, width, high))
			var wide: float = font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1.0, letters).x
			draw_string(font, Vector2(x + (width - wide) * 0.5, (needed.y - high) * 0.5 + cap.get_margin(SIDE_TOP) + font.get_ascent(letters)),
					words, HORIZONTAL_ALIGNMENT_LEFT, -1.0, letters, color)
		else:
			var base: Vector2 = Vector2(x, (needed.y - font.get_height(font_size)) * 0.5 + font.get_ascent(font_size))
			if outline > 0:
				draw_string_outline(font, base, words, HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_size, outline, outline_color)
			draw_string(font, base, words, HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_size, color)
		x += width


## Room that text and caps take together.
func words_size() -> Vector2:
	var font: Font = get_theme_font(&"font")
	var font_size: int = get_theme_font_size(&"font_size")
	var needed: Vector2 = Vector2.ZERO
	for piece: Array in _pieces():
		needed.x += piece[2]
		needed.y = maxf(needed.y, _cap_height(font, _cap_font_size(font_size), THEME.get_stylebox(&"normal", CAP)) if piece[1] else font.get_height(font_size))
	return needed


## What it is made of, from left to right: [words, whether it is a key, width].
func _pieces() -> Array[Array]:
	var pieces: Array[Array] = []
	var from: int = 0
	for found: RegExMatch in _find.search_all(text):
		_add_words(pieces, text.substr(from, found.get_start() - from))
		_add_cap(pieces, found.get_string(1))
		from = found.get_end()
	_add_words(pieces, text.substr(from))
	return pieces


func _add_words(pieces: Array[Array], words: String) -> void:
	if words:
		var width: float = get_theme_font(&"font").get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1.0, get_theme_font_size(&"font_size")).x
		pieces.append([words, false, width])


func _add_cap(pieces: Array[Array], key: String) -> void:
	var font: Font = get_theme_font(&"font")
	var letters: int = _cap_font_size(get_theme_font_size(&"font_size"))
	var cap: StyleBox = THEME.get_stylebox(&"normal", CAP)
	var width: float = font.get_string_size(key, HORIZONTAL_ALIGNMENT_LEFT, -1.0, letters).x + cap.get_minimum_size().x
	# A single letter gets a square key.
	pieces.append([key, true, maxf(width, _cap_height(font, letters, cap))])


func _cap_font_size(font_size: int) -> int:
	return roundi(font_size * CAP_SHARE)


func _cap_height(font: Font, letters: int, cap: StyleBox) -> float:
	return font.get_height(letters) + cap.get_minimum_size().y

class_name KeyText
extends Label
## A line of text whose keys look like keys: whatever stands in square brackets, such as
## "[E]  Pet the cat", is drawn as the same cap that the settings and the list of keys use.
## Everything else about it is a label, so whoever writes into it need not know.

const THEME: Theme = preload("res://ui/theme.tres")
const CAP: StringName = &"KeyLabel"
## Letters on a cap are a little smaller than those beside it.
const CAP_SHARE: float = 0.86
## The ring around a key that is held down: its thickness and its distance from the cap, as shares
## of the size of the letters.
const RING_WIDTH: float = 0.15
const RING_GAP: float = 0.06
const RING_COLOR: Color = Color(1.0, 1.0, 1.0, 0.95)
const RING_TRACK: Color = Color(1.0, 1.0, 1.0, 0.22)
const RING_POINTS: int = 64
const FULL_SECONDS: float = 0.35

## Which key has room for a ring around it, counted from 0, or -1.
var ringed: int = -1:
	set(value):
		if ringed != value:
			ringed = value
			_full_for = -1.0
			queue_redraw()
## How far the ring is closed, clockwise from the top, from 0 to 1.
var ring: float = 0.0:
	set(value):
		if ring != value:
			ring = value
			queue_redraw()

## Since when a completed ring has been fading, or below 0.
var _full_for: float = -1.0

var _find: RegEx = RegEx.create_from_string("\\[([^\\]]+)\\]")


func _ready() -> void:
	# The label keeps its text but leaves the drawing to _draw().
	visible_characters = 0


func _process(delta: float) -> void:
	if _full_for < 0.0:
		return
	_full_for += delta / FULL_SECONDS
	if _full_for >= 1.0:
		_full_for = -1.0
	queue_redraw()


## The key was held for long enough: the closed ring widens and is gone.
func complete_ring() -> void:
	ring = 0.0
	_full_for = 0.0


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
	var key: int = -1
	for piece: Array in _pieces():
		var words: String = piece[0]
		var width: float = piece[2]
		if piece[1]:
			key += 1
		if piece[1] and key == ringed:
			var room: float = _ring_room(width)
			_draw_ring(Vector2(x + width * 0.5 + room, needed.y * 0.5), width)
			x += room
			_draw_cap(words, x, width, needed.y, font, font_size, cap, color)
			x += width + room
			continue
		if piece[1]:
			_draw_cap(words, x, width, needed.y, font, font_size, cap, color)
		else:
			var base: Vector2 = Vector2(x, (needed.y - font.get_height(font_size)) * 0.5 + font.get_ascent(font_size))
			if outline > 0:
				draw_string_outline(font, base, words, HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_size, outline, outline_color)
			draw_string(font, base, words, HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_size, color)
		x += width


func _draw_cap(words: String, x: float, width: float, tall: float, font: Font, font_size: int, cap: StyleBox, color: Color) -> void:
	var letters: int = _cap_font_size(font_size)
	var high: float = _cap_height(font, letters, cap)
	draw_style_box(cap, Rect2(x, (tall - high) * 0.5, width, high))
	var wide: float = font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1.0, letters).x
	draw_string(font, Vector2(x + (width - wide) * 0.5, (tall - high) * 0.5 + cap.get_margin(SIDE_TOP) + font.get_ascent(letters)),
			words, HORIZONTAL_ALIGNMENT_LEFT, -1.0, letters, color)


func _draw_ring(middle: Vector2, width: float) -> void:
	var thick: float = RING_WIDTH * get_theme_font_size(&"font_size")
	var radii: Vector2 = _ring_radii(width)
	if _full_for >= 0.0:
		var away: float = 1.0 - (1.0 - _full_for) * (1.0 - _full_for)
		draw_polyline(_arc(middle, radii * (1.0 + 0.35 * away), 1.0), Color(RING_COLOR, RING_COLOR.a * (1.0 - away)), thick * (1.0 - 0.6 * away), true)
		return
	draw_polyline(_arc(middle, radii, 1.0), RING_TRACK, thick * 0.6, true)
	if ring > 0.0:
		var line: PackedVector2Array = _arc(middle, radii, minf(ring, 1.0))
		draw_polyline(line, RING_COLOR, thick, true)
		for tip: Vector2 in [line[0], line[-1]]:
			draw_circle(tip, thick * 0.5, RING_COLOR, true, -1.0, true)


## Clockwise from the top.
static func _arc(middle: Vector2, radii: Vector2, share: float) -> PackedVector2Array:
	var line: PackedVector2Array = PackedVector2Array()
	var count: int = maxi(ceili(RING_POINTS * share), 2)
	for i: int in count + 1:
		line.append(middle + Vector2.from_angle(TAU * share * i / count - PI * 0.5) * radii)
	return line


## Around the corners of the cap, to the middle of the line. A circle, but wide around wide keys.
func _ring_radii(width: float) -> Vector2:
	var font_size: int = get_theme_font_size(&"font_size")
	var high: float = _cap_height(get_theme_font(&"font"), _cap_font_size(font_size), THEME.get_stylebox(&"normal", CAP))
	var gap: float = (RING_GAP + RING_WIDTH * 0.5) * font_size
	return Vector2(width, high) * sqrt(0.5) + Vector2(gap, gap)


## How much wider the ring makes a key, on either side.
func _ring_room(width: float) -> float:
	return _ring_radii(width).x + RING_WIDTH * get_theme_font_size(&"font_size") * 0.5 - width * 0.5


## Room that text and caps take together.
func words_size() -> Vector2:
	var font: Font = get_theme_font(&"font")
	var font_size: int = get_theme_font_size(&"font_size")
	var needed: Vector2 = Vector2.ZERO
	var key: int = -1
	for piece: Array in _pieces():
		needed.x += piece[2]
		if piece[1]:
			key += 1
			if key == ringed:
				needed.x += 2.0 * _ring_room(piece[2] as float)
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

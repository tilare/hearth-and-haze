class_name ClubDesk
extends Control
## What is on the DJ's small screen: the page, and beside it the list of songs. Drawn by itself,
## since the pointer on it is not that of the computer.

signal closed

const PAGE: Rect2 = Rect2(0.0, 0.0, 1920.0, 1080.0)
const LIST_X: float = 1952.0
const LIST_WIDTH: float = 496.0
const FIRST_ROW: float = 306.0
const ROW: float = 57.0
const NOTE_SECONDS: float = 6.0

const BACK: Color = Color("1a1020")
const PANEL: Color = Color("2a1a33")
const LINE: Color = Color("5a3a68")
const AMBER: Color = Color("ffd18a")
const TEAL: Color = Color("6fe0d0")
const PALE: Color = Color("e8dcef")
const DIM: Color = Color("a08fb0")

var queue: ClubQueue
## What the DJ plays when nobody has asked for anything.
var beat: ClubBeat

var _texture: Texture2D
var _pointer: Vector2 = -Vector2.ONE
var _note: String = ""
var _note_until: float = 0.0
var _possible: bool = true
## Everything that can be clicked: where it is, and what happens then.
var _spots: Array[Dictionary] = []

@onready var _caps: Font = load("res://assets/fonts/im_fell_english/IMFellEnglishSC-Regular.ttf")
@onready var _plain: Font = _titles()


## Titles come in every script of the world, which the font of the game does not have.
func _titles() -> Font:
	var font: SystemFont = SystemFont.new()
	font.font_names = PackedStringArray(["Segoe UI", "Noto Sans", "Arial"])
	font.font_weight = 500
	return font


func start(possible: bool) -> void:
	_possible = possible
	refresh()


func refresh() -> void:
	queue_redraw()


func show_time() -> void:
	queue_redraw()


func show_page(texture: Texture2D) -> void:
	if texture != _texture:
		_texture = texture
		queue_redraw()


func note(text: String) -> void:
	_note = text
	_note_until = Time.get_ticks_msec() / 1000.0 + NOTE_SECONDS
	queue_redraw()


func point_at(place: Vector2) -> void:
	_pointer = place
	queue_redraw()


func click(place: Vector2) -> void:
	for spot: Dictionary in _spots:
		if (spot["at"] as Rect2).has_point(place):
			(spot["go"] as Callable).call()
			return


func _draw() -> void:
	_spots.clear()
	draw_rect(Rect2(Vector2.ZERO, size), BACK)
	_draw_page()
	draw_rect(Rect2(PAGE.end.x, 0.0, size.x - PAGE.end.x, size.y), PANEL)
	draw_rect(Rect2(PAGE.end.x, 0.0, 3.0, size.y), LINE)
	_write(_caps, "The DJ's list", 62.0, 46, AMBER)
	_draw_current()
	_draw_waiting()
	_draw_foot()
	if _pointer.x >= 0.0:
		_draw_pointer()


func _draw_page() -> void:
	if _texture:
		draw_texture_rect(_texture, PAGE, false)
		return
	var words: String = "The Squeakeasy"
	var below: String = "" if _pointer.x < 0.0 else "Looking for the outside world…" if _possible else "The browser of the magic lantern is missing."
	draw_string(_caps, Vector2(0.0, 520.0), words, HORIZONTAL_ALIGNMENT_CENTER, PAGE.size.x, 150, Color("c9568f"))
	draw_string(_caps, Vector2(0.0, 640.0), below, HORIZONTAL_ALIGNMENT_CENTER, PAGE.size.x, 48, DIM)


func _draw_current() -> void:
	draw_rect(Rect2(LIST_X, 92.0, LIST_WIDTH, 176.0), BACK)
	var song: ClubQueue.Song = queue.current()
	if not song:
		_draw_own()
		return
	_write(_plain, song.title, 138.0, 27, PALE, 16.0)
	var state: String = "Coming up…"
	if queue.begun:
		state = _clock(minf(queue.elapsed(), queue.length) if queue.length > 0.0 else queue.elapsed())
		if queue.length > 0.0:
			state += " of " + _clock(queue.length)
			_draw_bar(160.0, queue.elapsed() / queue.length)
	_write(_caps, state, 212.0, 28, DIM, 16.0)
	_button("Skip", Rect2(LIST_X + LIST_WIDTH - 136.0, 184.0, 120.0, 52.0), queue.skip)


## His own music: what it is called, how far it is, and what follows.
func _draw_own() -> void:
	var track: ClubTrack = beat.playing()
	var lasts: float = track.seconds() - ClubBeat.MIX_SECONDS
	_write(_caps, track.title, 134.0, 31, PALE, 16.0)
	_write(_caps, track.style, 164.0, 23, TEAL, 16.0)
	_draw_bar(180.0, beat.seconds_in() / lasts)
	_write(_caps, "%s of %s" % [_clock(beat.seconds_in()), _clock(lasts)], 217.0, 24, DIM, 16.0)
	_write(_caps, "Next: " + beat.coming().title, 252.0, 24, DIM, 16.0)
	_write(_caps, "DJ Whiskers plays his own.", 330.0, 28, PALE)
	_write(_caps, "Click a video, and he plays yours.", 368.0, 28, DIM)


func _draw_bar(y: float, share: float) -> void:
	var bar: Rect2 = Rect2(LIST_X + 16.0, y, LIST_WIDTH - 32.0, 8.0)
	draw_rect(bar, LINE)
	bar.size.x *= clampf(share, 0.0, 1.0)
	draw_rect(bar, TEAL)


func _draw_waiting() -> void:
	for index: int in range(1, queue.songs.size()):
		var song: ClubQueue.Song = queue.songs[index]
		var top: float = FIRST_ROW + (index - 1) * ROW
		if index % 2:
			draw_rect(Rect2(LIST_X, top, LIST_WIDTH, ROW), Color(BACK, 0.45))
		var can: bool = queue.can_remove(song, Party.own_id())
		_write(_caps, str(index), top + 38.0, 28, DIM, 12.0, 40.0)
		_write(_plain, song.title, top + 37.0, 23, PALE, 52.0, LIST_WIDTH - (112.0 if can else 64.0))
		if can:
			_button("×", Rect2(LIST_X + LIST_WIDTH - 52.0, top + 7.0, 44.0, ROW - 14.0), queue.remove.bind(song))


func _draw_foot() -> void:
	if _note and Time.get_ticks_msec() / 1000.0 < _note_until:
		draw_multiline_string(_caps, Vector2(LIST_X, 976.0), _note, HORIZONTAL_ALIGNMENT_LEFT, LIST_WIDTH, 26, 3, AMBER)
		return
	var words: String = "%d of %d" % [queue.songs.size(), ClubQueue.MOST_SONGS]
	_write(_caps, words, 1040.0, 28, DIM)
	_button("Step back", Rect2(LIST_X + LIST_WIDTH - 180.0, 1000.0, 180.0, 56.0), closed.emit)


func _write(font: Font, text: String, y: float, letters: int, color: Color, inset: float = 0.0, width: float = 0.0) -> void:
	var line: TextLine = TextLine.new()
	line.add_string(text, font, letters)
	line.width = width if width > 0.0 else LIST_WIDTH - inset * 2.0
	line.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	line.draw(get_canvas_item(), Vector2(LIST_X + inset, y - line.get_line_ascent()), color)


func _button(text: String, at: Rect2, go: Callable) -> void:
	var under: bool = at.has_point(_pointer)
	var plate: StyleBoxFlat = StyleBoxFlat.new()
	plate.bg_color = Color("643a66") if under else Color("452a50")
	plate.border_color = AMBER if under else LINE
	plate.set_border_width_all(2)
	plate.set_corner_radius_all(10)
	draw_style_box(plate, at)
	draw_string(_caps, Vector2(at.position.x, at.get_center().y + 10.0), text, HORIZONTAL_ALIGNMENT_CENTER, at.size.x, 30, AMBER if under else PALE)
	_spots.append({"at": at, "go": go})


func _draw_pointer() -> void:
	var shape: PackedVector2Array = PackedVector2Array([Vector2(0, 0), Vector2(0, 40), Vector2(10, 31), Vector2(18, 47), Vector2(25, 44), Vector2(17, 28), Vector2(30, 28)])
	for index: int in shape.size():
		shape[index] += _pointer
	draw_colored_polygon(shape, TEAL)
	shape.append(shape[0])
	draw_polyline(shape, Color("10202a"), 3.0, true)


static func _clock(seconds: float) -> String:
	var whole: int = int(seconds)
	return "%d:%02d:%02d" % [whole / 3600, whole / 60 % 60, whole % 60] if whole >= 3600 else "%d:%02d" % [whole / 60, whole % 60]

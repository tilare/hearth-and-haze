class_name PageView
extends SubViewport
## Draws one page of the Grimoire: the pictures of a chapter, or one of them with all that is
## known about it. What is new is written by hand while the player looks.

const LETTERS_PER_SECOND: float = 60.0
const COLOR_SECONDS: float = 1.5
## Until a page shows something else.
const FADE_SECONDS: float = 0.11
const NOT_YET: String = "Not yet written"
const COLUMNS: int = 3
const FIRST_CELL: Vector2 = Vector2(52.0, 286.0)
const CELL_STEP: Vector2 = Vector2(308.0, 346.0)
## The page as it is laid out; it is drawn finer than that.
const LAYOUT: Vector2 = Vector2(1024.0, 1422.0)
## Notes are by hand, so none is quite straight.
const SLANTS: Array[float] = [-0.8, 0.6, -0.4, 0.7, -0.5]

var cells: Array[PagePicture] = []

var _entry: CodexEntry
var _writing: Tween
var _change: Tween

@onready var _left: Control = %Left
@onready var _right: Control = %Right
@onready var _heading: Label = %Heading
@onready var _remark: Label = %Remark
@onready var _count: Label = %Count
@onready var _plate: PagePlate = %Plate
@onready var _title: Label = %Title
@onready var _text: Label = %Text
@onready var _notes: VBoxContainer = %Notes
@onready var _tally: Label = %Tally


func _ready() -> void:
	for child: Node in %Cells.get_children():
		var cell: PagePicture = child as PagePicture
		var index: int = cells.size()
		cell.position = FIRST_CELL + CELL_STEP * Vector2(index % COLUMNS, floori(index / float(COLUMNS)))
		cells.append(cell)
	# The container straightens them every time.
	_notes.sort_children.connect(func() -> void:
		for index: int in _notes.get_child_count():
			(_notes.get_child(index) as Label).rotation_degrees = SLANTS[index % SLANTS.size()])


## The left page.
func show_chapter(chapter: GrimoireChapter, chosen: CodexEntry) -> void:
	stop_writing()
	_left.show()
	_right.hide()
	_heading.text = chapter.title()
	_remark.text = chapter.remark()
	_count.text = chapter.tally()
	var pictures: Array[CodexEntry] = chapter.pictures()
	for index: int in cells.size():
		cells[index].visible = index < pictures.size()
		if cells[index].visible:
			cells[index].show_entry(pictures[index])
	choose(chosen)


func choose(chosen: CodexEntry) -> void:
	for cell: PagePicture in cells:
		if cell.visible:
			cell.is_chosen = cell.entry == chosen
			cell.refresh()


## The picture at a place of the left page, from (0, 0) to (1, 1), or nothing.
func picture_at(place: Vector2) -> PagePicture:
	for cell: PagePicture in cells:
		if cell.visible and Rect2(cell.position, cell.size).has_point(place * LAYOUT):
			return cell
	return null


## The right page. Without an entry it is empty.
func show_entry(entry: CodexEntry) -> void:
	stop_writing()
	_entry = entry
	_left.hide()
	_right.visible = entry != null
	_right.modulate.a = 1.0
	if not entry:
		return
	var known: bool = Codex.is_found(entry)
	_plate.show_picture(entry)
	_title.text = entry.title if known else NOT_YET
	_text.text = entry.text if known else entry.riddle
	_text.theme_type_variation = &"PageText" if known else &"PageRiddle"
	_tally.text = _count_of(entry) if known else ""
	var notes: Array[CodexEntry] = []
	if known:
		notes = Codex.notes_of(entry)
	for index: int in _notes.get_child_count():
		var label: Label = _notes.get_child(index) as Label
		label.visible = index < notes.size()
		if label.visible:
			label.text = notes[index].text
			# Blank until it is written in front of the player.
			label.visible_ratio = 0.0 if Codex.is_new(notes[index]) else 1.0
	if Codex.is_new(entry):
		_plate.found = 0.0
		_title.visible_ratio = 0.0
		_text.visible_ratio = 0.0


## Another entry on the same page. Returns once it is there.
func change_to(entry: CodexEntry) -> void:
	if _change:
		_change.kill()
	_change = create_tween()
	_change.tween_property(_right, "modulate:a", 0.0, FADE_SECONDS)
	await _change.finished
	show_entry(entry)
	_right.modulate.a = 0.0
	_change = create_tween()
	_change.tween_property(_right, "modulate:a", 1.0, FADE_SECONDS)


## Writes down whatever the player has not seen yet. Returns how long the quill is busy.
func write() -> float:
	if not _entry or not Codex.is_found(_entry):
		return 0.0
	var seconds: float = 0.0
	if Codex.is_new(_entry):
		Codex.mark_seen(_entry)
		_begin_writing().tween_property(_plate, "found", 1.0, COLOR_SECONDS).set_trans(Tween.TRANS_SINE)
		seconds += COLOR_SECONDS + _write_label(_title) + _write_label(_text)
	var notes: Array[CodexEntry] = Codex.notes_of(_entry)
	for index: int in mini(notes.size(), _notes.get_child_count()):
		if Codex.is_new(notes[index]):
			Codex.mark_seen(notes[index])
			seconds += _write_label(_notes.get_child(index) as Label)
	return seconds


func stop_writing() -> void:
	if _writing:
		_writing.kill()
		_writing = null
	if _entry and Codex.is_found(_entry):
		_plate.found = 1.0
	_title.visible_ratio = 1.0
	_text.visible_ratio = 1.0
	for label: Node in _notes.get_children():
		(label as Label).visible_ratio = 1.0


func _begin_writing() -> Tween:
	if not _writing:
		_writing = create_tween()
	return _writing


func _write_label(label: Label) -> float:
	var seconds: float = label.text.length() / LETTERS_PER_SECOND
	_begin_writing().tween_property(label, "visible_ratio", 1.0, seconds)
	return seconds


func _count_of(entry: CodexEntry) -> String:
	if not entry.tally:
		return ""
	if entry.tally_of == &"seated":
		return "%s: %s" % [entry.tally, _duration(Codex.seated_seconds)]
	return "%s: %d" % [entry.tally, Progress.count(entry.tally_of)]


func _duration(seconds: float) -> String:
	var minutes: int = floori(seconds / 60.0)
	if minutes < 1:
		return "barely any"
	if minutes < 60:
		return "%d min" % minutes
	return "%d h %d min" % [floori(minutes / 60.0), minutes % 60]

class_name PageView
extends SubViewport
## Draws one page of the Grimoire, and writes newly found entries by hand.

const LETTERS_PER_SECOND: float = 46.0
const INK: Color = Color("33202b")
const FAINT_INK: Color = Color(0.2, 0.125, 0.17, 0.8)

var _page: GrimoirePage
var _writing: Tween

@onready var _heading: Label = %Heading
@onready var _emblem: SectionEmblem = %Emblem
@onready var _body: RichTextLabel = %Body
@onready var _titles: Array[Label] = [%Title1, %Title2]
@onready var _texts: Array[Label] = [%Text1, %Text2]
@onready var _divider: Control = %Divider
@onready var _number: Label = %Number


func show_page(page: GrimoirePage, number: int) -> void:
	stop_writing()
	_page = page
	_heading.text = page.heading()
	_heading.visible = not _heading.text.is_empty()
	_emblem.visible = page.kind == GrimoirePage.Kind.SECTION
	_emblem.section = page.section
	_body.text = page.body()
	_body.visible = not _body.text.is_empty()
	_divider.visible = page.entries.size() > 1
	for index: int in _titles.size():
		var used: bool = index < page.entries.size()
		_titles[index].visible = used
		_texts[index].visible = used
		if used:
			_show_entry(index)
	_number.text = str(number + 1)


## Writes out what the player has not read yet, after a delay. Returns how long that takes.
func write(delay: float) -> float:
	var seconds: float = 0.0
	for index: int in _page.entries.size():
		var entry: CodexEntry = _page.entries[index]
		if not _is_unread(entry):
			continue
		Progress.discover(entry.seen_id())
		if not _writing:
			_writing = create_tween()
			_writing.tween_interval(maxf(delay, 0.01))
		for label: Label in [_titles[index], _texts[index]]:
			var time: float = label.text.length() / LETTERS_PER_SECOND
			_writing.tween_property(label, "visible_ratio", 1.0, time)
			seconds += time
	return seconds


func stop_writing() -> void:
	if _writing:
		_writing.kill()
		_writing = null
	for label: Label in _titles + _texts:
		label.visible_ratio = 1.0


func _show_entry(index: int) -> void:
	var entry: CodexEntry = _page.entries[index]
	var found: bool = Codex.is_found(entry)
	_titles[index].text = entry.title if found else "Not yet written"
	_texts[index].text = entry.text if found else entry.riddle
	_texts[index].theme_type_variation = &"PageText" if found else &"PageRiddle"
	for label: Label in [_titles[index], _texts[index]]:
		label.modulate = INK if found else FAINT_INK
		# Blank until it is written in front of the player.
		label.visible_ratio = 0.0 if _is_unread(entry) else 1.0


func _is_unread(entry: CodexEntry) -> bool:
	return Codex.is_found(entry) and not Progress.has(entry.seen_id())

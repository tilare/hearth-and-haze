class_name Hud
extends CanvasLayer
## Crosshair, interaction prompt, control hints and short remarks.

const REMARK_SECONDS: float = 4.5
const HINT_SECONDS: float = 5.0
const SHAPE_SECONDS: float = 1.6
const NOTE_SECONDS: float = 6.0
## So many names at once.
const MOST_NEWS: int = 3
## The prompt and crosshair ease in and out instead of blinking.
const FOCUS_SECONDS: float = 0.12
const LEAN_SIZE: float = 24.0

var _tween: Tween
var _seat_tween: Tween
var _focus_tween: Tween
var _shape_tween: Tween
var _controls_tween: Tween
var _note_tween: Tween
var _focused: Interactable
var _seated: bool = false
var _leaning: bool = false
## What a close-up says about itself, while a remark takes its place.
var _described: String = ""
var _hears: bool = false
var _heard_tween: Tween
var _reading: bool = false
var _adrift: bool = false
var _note_waits: bool = false
## Pictures found since the note was last read or gone.
var _news: PackedStringArray = []
## Sitting, with nothing else going on.
var _at_ease: bool = false

@onready var _crosshair: Label = %Crosshair
@onready var _prompt: KeyText = %Prompt
## How to get up has a place of its own, so it never replaces a prompt.
@onready var _seat_hint: Label = %SeatHint
@onready var _remark: Label = %Remark
@onready var _shape: Label = %Shape
@onready var _controls: Label = %Controls
@onready var _note: Label = %Note
## What is being offered to everybody. It stays until it is answered.
@onready var _offer: Label = %Offer
@onready var _note_sound: AudioStreamPlayer = %NoteSound
@onready var _lean_panel: Control = %LeanPanel
@onready var _lean_text: RichTextLabel = %LeanText
@onready var _lean_hint: KeyText = %LeanHint
@onready var _lean_rows: LeanRows = %LeanRows
@onready var _get_up_text: String = _seat_hint.text
@onready var _note_text: String = _note.text
## Everything that grows with the text size, and how large it is in the scene.
@onready var _first_sizes: Dictionary[Label, int] = _measure()


func _ready() -> void:
	_seat_hint.modulate.a = 0.0
	_remark.modulate.a = 0.0
	_shape.modulate.a = 0.0
	_controls.modulate.a = 0.0
	_note.modulate.a = 0.0
	_lean_panel.hide()
	_lean_rows.hide()
	_refresh()
	Party.circle.changed.connect(_show_offer)
	Party.closeness.changed.connect(_show_offer)
	Settings.changed.connect(_on_setting_changed)
	for key: StringName in [&"text_size", Settings.KEYS]:
		_on_setting_changed(key)
	for label: Label in [_prompt, _seat_hint, _remark, _shape, _controls, _note, _offer]:
		TextBacking.new(label)
	Events.focus_changed.connect(_on_focus_changed)
	Events.hold_changed.connect(_on_hold_changed)
	Events.menu_opened.connect(func(open: bool) -> void: visible = not open)
	Party.told.connect(_on_remarked)
	Events.seated_changed.connect(_on_seated_changed)
	Events.remarked.connect(_on_remarked)
	Events.hinted.connect(_on_hinted)
	Events.lean_changed.connect(_on_lean_changed)
	Events.reading_changed.connect(_on_reading_changed)
	Events.adrift_changed.connect(_on_adrift_changed)
	Events.codex_entry_found.connect(_on_codex_entry_found)
	Events.lean_described.connect(_on_lean_described)
	Events.lean_listed.connect(_lean_rows.show_rows)
	Events.smoke_shape_selected.connect(_on_shape_selected)


func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED:
		hide()
	elif what == NOTIFICATION_UNPAUSED:
		show()


func _measure() -> Dictionary[Label, int]:
	var sizes: Dictionary[Label, int] = {}
	for label: Label in [_prompt, _seat_hint, _remark, _shape, _controls, _note, _offer, _lean_hint]:
		sizes[label] = label.get_theme_font_size("font_size")
	return sizes


func _on_setting_changed(key: StringName) -> void:
	match key:
		&"text_size":
			for label: Label in _first_sizes:
				label.add_theme_font_size_override("font_size", roundi(_first_sizes[label] * Settings.text_size))
			for style: String in ["normal", "bold"]:
				_lean_text.add_theme_font_size_override(style + "_font_size", roundi(LEAN_SIZE * Settings.text_size))
		Settings.KEYS:
			_seat_hint.text = KeyNames.fill(_get_up_text)
			_name_news()
			_show_offer()
			_refresh()


func _on_focus_changed(interactable: Interactable) -> void:
	_focused = interactable
	_refresh()


## The ring around the key closes while it is held down.
func _on_hold_changed(share: float) -> void:
	var line: KeyText = _lean_hint if _leaning else _prompt
	if share >= 1.0:
		line.complete_ring()
	else:
		line.ring = share


func _on_seated_changed(seat: Seat) -> void:
	_seated = seat != null
	_refresh()


func _on_lean_changed(lean: LeanIn) -> void:
	_leaning = lean != null
	_lean_panel.visible = _leaning
	_lean_rows.visible = _leaning and lean.has_rows
	_hears = _leaning and lean.hears
	if _heard_tween:
		_heard_tween.kill()
	_lean_hint.ring = 0.0
	_lean_hint.ringed = lean.ringed if lean else -1
	if lean:
		_lean_hint.text = KeyNames.fill(lean.hint)
		# The panel takes the place of whatever was being said.
		if _tween:
			_tween.kill()
		_remark.modulate.a = 0.0
	_refresh()


func _on_lean_described(text: String) -> void:
	_described = text
	if not (_heard_tween and _heard_tween.is_running()):
		_write_lean_text(text)


func _write_lean_text(text: String) -> void:
	_lean_text.text = text
	_lean_text.visible = text != ""


## Said by somebody else during a close-up. What it is about returns afterwards.
func _overhear(text: String) -> void:
	if _heard_tween:
		_heard_tween.kill()
	_write_lean_text(text.replace("[", "[lb]"))
	_heard_tween = create_tween()
	_heard_tween.tween_interval(REMARK_SECONDS)
	_heard_tween.tween_callback(func() -> void: _write_lean_text(_described))


func _on_reading_changed(reading: bool) -> void:
	_reading = reading
	# Whatever the note was about is about to be read.
	if reading and _note_tween:
		_note_tween.kill()
		_note.modulate.a = 0.0
	if reading:
		_news.clear()
		# It would lie across the pages.
		if _tween:
			_tween.kill()
			_remark.modulate.a = 0.0
	_refresh()


## Nothing there can be used, so nothing should be in front of it.
func _on_adrift_changed(adrift: bool) -> void:
	_adrift = adrift
	if adrift:
		for tween: Tween in [_tween, _note_tween]:
			if tween:
				tween.kill()
		_remark.modulate.a = 0.0
		_note.modulate.a = 0.0
	elif _note_waits:
		_note_waits = false
		_show_news()
	_refresh()


## Only pictures are news. What appears in a margin is for whoever looks there.
func _on_codex_entry_found(entry: CodexEntry) -> void:
	if entry.is_note():
		return
	if not _note_waits and not (_note_tween and _note_tween.is_running()):
		_news.clear()
	_news.append(entry.title)
	if _adrift:
		_note_waits = true
		return
	_show_news()


func _show_news() -> void:
	_name_news()
	_note_tween = _flash(_note, _note_tween, NOTE_SECONDS)
	if not _note_sound.playing:
		_note_sound.play()


func _name_news() -> void:
	_note.text = KeyNames.fill(_note_text) % ", ".join(_news.slice(-MOST_NEWS))


func _refresh() -> void:
	if _focus_tween:
		_focus_tween.kill()
	_refresh_seat_hint()
	var brightness: float = 0.9 if _focused else 0.35
	if _leaning or _reading or _adrift:
		brightness = 0.0
	_focus_tween = create_tween().set_parallel()
	_focus_tween.tween_property(_crosshair, "modulate:a", brightness, FOCUS_SECONDS)
	_focus_tween.tween_property(_prompt, "modulate:a", 1.0 if _focused and _focused.shown_prompt() else 0.0, FOCUS_SECONDS)
	if _focused and _focused.shown_prompt():
		_prompt.ringed = -1
		_prompt.text = "[%s]  %s" % [KeyNames.of_action(&"interact"), _focused.prompt] if not _focused.taken else _focused.shown_prompt()
		if _focused.held_prompt and not _focused.taken:
			_prompt.text += "          Hold  [%s]  %s" % [KeyNames.of_action(&"interact"), _focused.held_prompt]
			_prompt.ringed = 1
	else:
		_focus_tween.chain().tween_callback(func() -> void: _prompt.text = "")
		if _at_ease:
			# Out of the way of the view.
			_focus_tween.chain().tween_property(_crosshair, "modulate:a", 0.0, 1.0).set_delay(HINT_SECONDS)


## Shown once on sitting down, and again on returning to the seat from something else.
func _refresh_seat_hint() -> void:
	var at_ease: bool = _seated and not _reading and not _leaning and not _adrift
	if at_ease == _at_ease:
		return
	_at_ease = at_ease
	if at_ease:
		_seat_tween = _flash(_seat_hint, _seat_tween, HINT_SECONDS)
		return
	if _seat_tween:
		_seat_tween.kill()
	_seat_hint.modulate.a = 0.0


## News of the room does not reach whoever is elsewhere.
func _on_remarked(text: String) -> void:
	if _adrift or _reading or Party.shown.is_echo:
		return
	if _hears:
		_overhear(text)
		return
	_remark.text = text
	_tween = _flash(_remark, _tween, REMARK_SECONDS)


func _on_hinted(text: String) -> void:
	if _adrift:
		return
	_controls.text = KeyNames.fill(text)
	_controls_tween = _flash(_controls, _controls_tween, HINT_SECONDS)


func _show_offer() -> void:
	_offer.text = KeyNames.fill(Party.circle.line() if Party.circle.line() else Party.closeness.line())


func _on_shape_selected(data: SmokeShapeData, index: int, count: int) -> void:
	_shape.text = "%s   %d / %d" % [data.title, index + 1, count]
	_shape_tween = _flash(_shape, _shape_tween, SHAPE_SECONDS)


## Fades a label in, holds it and fades it out, replacing its earlier fade.
func _flash(label: Label, previous: Tween, seconds: float) -> Tween:
	if previous:
		previous.kill()
	var tween: Tween = create_tween()
	tween.tween_property(label, "modulate:a", 1.0, 0.25)
	tween.tween_interval(seconds)
	tween.tween_property(label, "modulate:a", 0.0, 0.8)
	return tween

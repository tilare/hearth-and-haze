class_name EmoteWheel
extends Control
## The wheel of gestures and dances. Hold its key, move the mouse, let go; or tap the key and click.
## In the middle the player's own wizard shows what is meant, and while it lasts they stay in the
## corner of the view in small, since nobody sees themselves dance.

const DIAMETER: float = 400.0
const SMALL: float = 210.0
## From the corner of the screen to the small picture.
const MARGIN: Vector2 = Vector2(36.0, 36.0)
const RING: float = 226.0
const RING_WIDTH: float = 10.0
const LABELS: float = 262.0
const GAP: float = 0.018
## How far the mouse has to go before it points at anything, and how far it can go.
const POINTS_FROM: float = 34.0
const FARTHEST: float = 110.0
## Shorter than this is a tap: the wheel stays open until something is clicked.
const TAP_SECONDS: float = 0.22
const FADE_SECONDS: float = 0.14
const MOVE_SECONDS: float = 0.45
## A gesture is shown again after this long.
const AGAIN_AFTER: float = 0.7
const TITLE_SIZE: float = 27.0
const HEADING_SIZE: float = 32.0
const HINT_SIZE: float = 19.0
const INK: Color = Color("f6e6c8")
const CHOSEN: Color = Color("ffd08a")
const FAINT: Color = Color("a893b0")
const SEGMENT: Color = Color(0.42, 0.25, 0.42, 0.95)
const BEHIND: Color = Color(0.05, 0.025, 0.07, 0.55)
const OUTLINE: Color = Color(0.1, 0.05, 0.12, 0.8)
const HINT: String = "Move the mouse to choose"
const HINT_STOP: String = "Let go here to stop dancing"

var is_open: bool = false
## Which one the mouse points at, or nothing.
var chosen: StringName = &""

var _emotes: Emotes
var _pointer: Vector2
var _opened_at: int = 0
## Tapped, so it stays without holding the key.
var _stays: bool = false
var _shown: float = 0.0
## 0 for the picture in the middle, 1 in the corner.
var _aside: float = 0.0
var _portrait_shown: float = 0.0
var _pause: float = 0.0
var _heading_font: Font

@onready var _portrait: TextureRect = %Portrait
@onready var _view: SubViewport = %PortraitView
@onready var _figure: WizardFigure = %PortraitFigure
@onready var _motion: WizardMotion = %PortraitMotion
@onready var _tick: AudioStreamPlayer = %Tick


func _ready() -> void:
	_heading_font = get_theme_font(&"font", &"SectionLabel")
	_motion.music = DanceBeat.now
	_motion.restless = false
	_portrait.texture = _view.get_texture()
	_portrait.hide()
	hide()
	Events.lean_changed.connect(func(_lean: LeanIn) -> void: close())
	Events.reading_changed.connect(func(_reading: bool) -> void: close())
	Events.adrift_changed.connect(func(_adrift: bool) -> void: close())
	Events.menu_opened.connect(func(_open: bool) -> void: close())


func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED:
		close()


## Before anything else hears of the mouse.
func _input(event: InputEvent) -> void:
	if not is_open:
		if event.is_action_pressed("emote") and _find_emotes() and _emotes.can_perform():
			open()
			get_viewport().set_input_as_handled()
		return
	var motion: InputEventMouseMotion = event as InputEventMouseMotion
	if motion:
		_point(_pointer + motion.relative / maxf(get_viewport_transform().get_scale().x, 0.01))
	elif event.is_action_released("emote"):
		if Time.get_ticks_msec() - _opened_at < TAP_SECONDS * 1000.0 and not chosen and not Emotes.is_dance(_emotes.current):
			_stays = true
		else:
			_decide()
	elif event.is_action_pressed("emote") or event is InputEventMouseButton and event.is_pressed() and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		if _stays or event is InputEventMouseButton:
			_decide()
	elif event is InputEventMouseButton and event.is_pressed() and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_RIGHT:
		close()
	elif not event is InputEventMouseButton:
		# Everything else goes on as usual.
		return
	get_viewport().set_input_as_handled()


func open() -> void:
	is_open = true
	_stays = false
	_opened_at = Time.get_ticks_msec()
	_pointer = Vector2.ZERO
	chosen = &""
	if _portrait_shown <= 0.0:
		_dress()
	show()


func close() -> void:
	is_open = false


func _decide() -> void:
	if chosen:
		_emotes.perform(chosen)
	else:
		_emotes.stop()
	close()


func _find_emotes() -> bool:
	if not is_instance_valid(_emotes):
		var player: Player = Party.own_player()
		_emotes = player.emotes() if player else null
		if _emotes:
			_emotes.changed.connect(_on_emote_changed)
	return _emotes != null


func _dress() -> void:
	WizardFigure.dress_like_own(_figure)
	_motion.fresh = true
	_motion.gesture = &""


func _point(to: Vector2) -> void:
	_pointer = to.limit_length(FARTHEST)
	var now: StringName = _at(_pointer)
	if now == chosen:
		return
	chosen = now
	_pause = 0.0
	if chosen:
		_tick.play()
	_show_off(chosen)


## Gestures share the left half, dances the right one.
func _at(place: Vector2) -> StringName:
	if place.length() < POINTS_FROM:
		return &""
	var ids: Array = Emotes.GESTURES.keys() if place.x < 0.0 else Emotes.DANCES.keys()
	var turned: float = absf(place.angle_to(Vector2.UP))
	return ids[mini(floori(turned / PI * ids.size()), ids.size() - 1)]


func _show_off(id: StringName) -> void:
	_motion.dance = id if Emotes.is_dance(id) else &""
	if id and not Emotes.is_dance(id):
		_motion.act(id)


func _on_emote_changed() -> void:
	if _emotes.current:
		if _portrait_shown <= 0.0:
			_dress()
		_show_off(_emotes.current)
	elif not is_open:
		_motion.dance = &""


func _process(delta: float) -> void:
	var lasts: bool = is_instance_valid(_emotes) and _emotes.current != &""
	_shown = move_toward(_shown, 1.0 if is_open else 0.0, delta / FADE_SECONDS)
	_portrait_shown = move_toward(_portrait_shown, 1.0 if is_open or lasts else 0.0, delta / (FADE_SECONDS if is_open else 0.35))
	visible = _shown > 0.0 or _portrait_shown > 0.0
	_quiet_others()
	_portrait.visible = visible
	_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS if visible else SubViewport.UPDATE_DISABLED
	if not visible:
		_aside = 0.0
		return
	# From the middle into the corner, unless it was only just called up again.
	_aside = move_toward(_aside, 0.0 if is_open else 1.0, delta / (FADE_SECONDS if is_open else MOVE_SECONDS)) if is_open or lasts else _aside
	if is_open and chosen and not Emotes.is_dance(chosen) and not _motion.gesture:
		_pause += delta
		if _pause > AGAIN_AFTER:
			_pause = 0.0
			_motion.act(chosen)
	_place_portrait()
	_figure.show_state(Trips.amount(&"faces"), Trips.amount(&"cosmos"), 0.0, Trips.amount(&"cosmos"))
	_motion.advance(delta)
	_figure.rotation.y = _motion.spin
	queue_redraw()


## Hints and remarks wait while the wheel lies over them.
func _quiet_others() -> void:
	for other: Node in get_parent().get_children():
		if other is Label:
			(other as Label).self_modulate.a = 1.0 - _shown


func _place_portrait() -> void:
	var along: float = smoothstep(0.0, 1.0, _aside)
	var wide: float = lerpf(DIAMETER, SMALL, along)
	var middle: Vector2 = (size * 0.5).lerp(size - MARGIN - Vector2.ONE * SMALL * 0.5, along)
	_portrait.size = Vector2.ONE * wide
	_portrait.position = middle - Vector2.ONE * wide * 0.5
	_portrait.modulate.a = _portrait_shown
	var pixels: int = roundi(wide * get_viewport_transform().get_scale().x)
	# In steps, since every new size is a new texture.
	pixels = maxi(ceili(pixels / 64.0) * 64, 64)
	if _view.size.x != pixels:
		_view.size = Vector2i(pixels, pixels)


func _draw() -> void:
	if _shown <= 0.0:
		return
	draw_rect(Rect2(Vector2.ZERO, size), Color(BEHIND, BEHIND.a * _shown))
	_draw_half(Emotes.GESTURES, -1.0, "Gestures")
	_draw_half(Emotes.DANCES, 1.0, "Dances")
	var stops: bool = is_instance_valid(_emotes) and Emotes.is_dance(_emotes.current)
	var words: String = "" if chosen else HINT_STOP if stops else HINT
	var letters: int = roundi(HINT_SIZE * Settings.text_size)
	_write(get_theme_default_font(), size * 0.5 + Vector2(0.0, (LABELS + 66.0) * _tall()), words, 0.0, letters, FAINT)
	if chosen:
		var tip: Vector2 = size * 0.5 + _pointer.normalized() * (RING - 16.0)
		draw_circle(tip, 5.0, Color(CHOSEN, _shown), true, -1.0, true)


## Larger letters need more room from line to line.
func _tall() -> float:
	return maxf(Settings.text_size, 1.0)


func _draw_half(titles: Dictionary[StringName, String], side: float, heading: String) -> void:
	var middle: Vector2 = size * 0.5
	var step: float = PI / titles.size()
	var font: Font = get_theme_default_font()
	var letters: int = roundi(TITLE_SIZE * Settings.text_size)
	var index: int = 0
	for id: StringName in titles:
		var from: float = step * index
		var is_chosen: bool = id == chosen
		var runs: bool = is_instance_valid(_emotes) and id == _emotes.current
		var arc: PackedVector2Array = PackedVector2Array()
		for part: int in 17:
			var angle: float = from + GAP + (step - 2.0 * GAP) * part / 16.0
			arc.append(middle + Vector2(side * sin(angle), -cos(angle)) * (RING + (3.0 if is_chosen else 0.0)))
		draw_polyline(arc, Color(CHOSEN if is_chosen else SEGMENT, _shown), RING_WIDTH + (6.0 if is_chosen else 0.0), true)
		var at: float = from + step * 0.5
		var place: Vector2 = middle + Vector2(side * sin(at), -cos(at) * _tall()) * (LABELS + (6.0 if is_chosen else 0.0))
		_write(font, place, titles[id], side, letters, CHOSEN if is_chosen or runs else INK)
		index += 1
	_write(_heading_font, middle + Vector2(side * 470.0, -(LABELS + 40.0) * _tall()), heading, 0.0, roundi(HEADING_SIZE * Settings.text_size), CHOSEN)


## Words that begin (1), end (-1) or have their middle (0) at a place.
func _write(font: Font, place: Vector2, words: String, side: float, letters: int, color: Color) -> void:
	var wide: float = font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1.0, letters).x
	place.x -= wide * (0.5 - 0.5 * side)
	place.y += (font.get_ascent(letters) - font.get_descent(letters)) * 0.5
	draw_string_outline(font, place, words, HORIZONTAL_ALIGNMENT_LEFT, -1.0, letters, 6, Color(OUTLINE, OUTLINE.a * _shown))
	draw_string(font, place, words, HORIZONTAL_ALIGNMENT_LEFT, -1.0, letters, Color(color, _shown))

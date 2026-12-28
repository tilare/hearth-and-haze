class_name Talker
extends Node3D
## Gives its parent a voice: text floats at this node while the character mumbles.
## If the player is looking elsewhere, the line also appears at the bottom of the screen.
##
## Characters comment on moments they have lines for, and now and then on nothing at
## all, but never over each other.

signal started
signal finished

const GROUP: StringName = &"talkers"
const IDLE_TOPIC: StringName = &"idle"
const LETTERS_PER_SECOND: float = 30.0
const LINE_LETTERS: int = 32
## Reading time after the last letter.
const LINGER_SECONDS: float = 1.7
const LINGER_PER_LETTER: float = 0.045
const FADE_SECONDS: float = 0.5
## Silence in the room before anyone may speak unasked.
const QUIET_FOR_REACTION: float = 5.0
const QUIET_FOR_IDLE: float = 25.0
const REACTION_DELAY: Vector2 = Vector2(0.9, 1.9)
const EARSHOT: float = 8.5
## Everybody has these at the same time, and one answer to them is enough: the host's.
const OF_THE_ROOM: Array[StringName] = [&"raven_landed", &"egg_wiggled", &"egg_glowed", &"egg_excited", &"picture"]
## The text keeps the same size on screen up to this far away.
## Text floating in the room gets a thick dark rim instead of a backing.
const OUTLINE: int = 18
const BACKED_OUTLINE: int = 44
const TEXT_SCALE: float = 0.00092
const TEXT_DISTANCE: Vector2 = Vector2(0.7, 5.0)

@export var character: CharacterData
## Seconds between unprompted remarks.
@export var idle_gap: Vector2 = Vector2(120.0, 280.0)

## Speaks to the player alone, even in company.
@export var is_private: bool = false
## How far away they can be heard, in meters. Mice have small voices.
@export var earshot: float = EARSHOT

## Off while the character is not there.
var present: bool = true
var talking: bool = false
## How far the mouth is open, from 0 to 1, for the character to show.
var mouth: float = 0.0
## Seconds since this character last spoke.
var quiet_seconds: float = 0.0

var _text: String
var _shown: float = 0.0
var _left: float = 0.0
var _mumble_in: float = 0.0
var _open: float = 0.0
var _idle_in: float
var _reaction: StringName
var _reaction_in: float = 0.0
var _busy_player: bool = false
var _player_adrift: bool = false
## Recently used lines, so they do not repeat too soon.
var _recent: Array[SpokenLine] = []

@onready var _label: Label3D = $Label
@onready var _voice: AudioStreamPlayer3D = $Voice


func _ready() -> void:
	add_to_group(GROUP)
	if not is_private:
		Party.room.share(self, {&"say": [TYPE_STRING]})
	_label.hide()
	_label.top_level = true
	_label.modulate = character.color
	_voice.stream = character.mumbles
	_voice.volume_db = character.volume_db
	# A small voice is a small voice from close by as well.
	if earshot < EARSHOT:
		_voice.unit_size *= earshot / EARSHOT
		_voice.max_db = minf(_voice.max_db, character.volume_db + 3.0)
	_idle_in = randf_range(idle_gap.x, idle_gap.y) * 0.6
	Codex.moment_passed.connect(_on_moment_passed)
	Events.reading_changed.connect(func(reading: bool) -> void: _busy_player = reading)
	Events.lean_changed.connect(func(lean: LeanIn) -> void: _busy_player = lean != null and not lean.hears)
	Events.adrift_changed.connect(func(adrift: bool) -> void: _player_adrift = adrift)


func _process(delta: float) -> void:
	mouth = lerpf(mouth, _open if talking else 0.0, 1.0 - exp(-22.0 * delta))
	if talking:
		_speak(delta)
	else:
		quiet_seconds += delta
		_consider_speaking(delta)
	if _label.visible:
		_place_label()


## Says something now, over whoever is talking.
func say(text: String) -> void:
	_utter(text, true)
	if not is_private:
		Party.room.tell(self, &"say", [text])


## Somebody made it talk, on another computer.
func perform(_action: StringName, args: Array, _mine: bool) -> void:
	if present and args[0]:
		_utter(args[0], can_be_heard())


func _utter(text: String, matters: bool) -> void:
	for other: Talker in _others():
		other.hush()
	_text = text
	_shown = 0.0
	_mumble_in = 0.0
	_left = LINGER_SECONDS + LINGER_PER_LETTER * text.length() + FADE_SECONDS
	talking = true
	quiet_seconds = 0.0
	_label.text = ""
	_set_alpha(1.0)
	_lay_out(_wrap(text))
	_label.show()
	_place_label()
	if matters and not _is_in_view():
		Events.remarked.emit("%s:  %s" % [character.title, text])
	started.emit()


## Picks a fitting line. `values` fill in placeholders such as {score}.
## Returns false if there is nothing to say about it.
func say_about(topic: StringName, values: Dictionary = {}) -> bool:
	var line: SpokenLine = _pick(topic)
	if not line:
		return false
	say(line.text.format(values))
	return true


func hush() -> void:
	if not talking:
		return
	talking = false
	_label.hide()
	finished.emit()


## Whether nobody has spoken for a while.
func is_room_quiet(seconds: float) -> bool:
	if talking or quiet_seconds < seconds:
		return false
	return _others().all(func(other: Talker) -> bool: return not other.talking and other.quiet_seconds >= seconds)


func can_be_heard() -> bool:
	return present and not _busy_player and not _player_adrift \
			and global_position.distance_to(_camera().global_position) < earshot


## Whether any wizard at all is near enough.
func has_listeners() -> bool:
	return can_be_heard() or present and Party.guests().any(func(guest: Guest) -> bool:
		return is_instance_valid(guest) and guest.body.state.eyes.distance_to(global_position) < earshot)


func _speak(delta: float) -> void:
	var length: int = _text.length()
	if _shown < length:
		_shown = minf(_shown + LETTERS_PER_SECOND * delta, length)
		_label.text = _wrap(_text).left(int(_shown))
		_mumble(delta)
		return
	_open = 0.0
	_left -= delta
	_set_alpha(clampf(_left / FADE_SECONDS, 0.0, 1.0))
	if _left <= 0.0:
		hush()


func _mumble(delta: float) -> void:
	_mumble_in -= delta
	_open = maxf(_open - delta * 5.0, 0.0)
	if _mumble_in > 0.0:
		return
	_mumble_in = randf_range(0.8, 1.2) / character.pace
	# Punctuation is a breath.
	if _text[mini(int(_shown), _text.length() - 1)] in ".,?!:;":
		_mumble_in += 0.12
		return
	_open = randf_range(0.55, 1.0)
	# The tune of a sentence: it sinks toward the end, or rises for a question.
	var along: float = _shown / _text.length()
	var tune: float = 1.06 - 0.12 * along
	if _text.ends_with("?"):
		tune = 0.96 + 0.16 * along
	_voice.pitch_scale = character.pitch * tune * randf_range(0.95, 1.05)
	_voice.play()


func _consider_speaking(delta: float) -> void:
	if _reaction:
		_reaction_in -= delta
		if _reaction_in <= 0.0:
			var topic: StringName = _reaction
			_reaction = &""
			if can_be_heard() and is_room_quiet(QUIET_FOR_REACTION):
				say_about(topic)
		return
	_idle_in -= delta
	# What is said without a reason is up to the host.
	if _idle_in > 0.0 or Party.is_visiting() and not is_private:
		return
	if has_listeners() and is_room_quiet(QUIET_FOR_IDLE) and say_about(IDLE_TOPIC):
		_idle_in = randf_range(idle_gap.x, idle_gap.y)
	else:
		_idle_in = 5.0


func _on_moment_passed(moment: StringName) -> void:
	if talking or _reaction or not can_be_heard() or randf() > character.chattiness:
		return
	if character.about(moment).is_empty() or Party.is_visiting() and moment in OF_THE_ROOM:
		return
	_reaction = moment
	_reaction_in = randf_range(REACTION_DELAY.x, REACTION_DELAY.y)


## Lines that fit the situation closely are more likely.
func _pick(topic: StringName) -> SpokenLine:
	var options: Array[SpokenLine] = character.about(topic)
	if options.is_empty():
		return null
	var fresh: Array[SpokenLine] = options.filter(func(line: SpokenLine) -> bool: return line not in _recent)
	while fresh.is_empty():
		# Everything was said lately, so the oldest may come back.
		var oldest: SpokenLine = _recent.pop_front()
		if oldest in options:
			fresh.append(oldest)
	var weights: PackedFloat32Array = PackedFloat32Array()
	for line: SpokenLine in fresh:
		weights.append(1.0 + 3.0 * line.needs.size())
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	var picked: SpokenLine = fresh[rng.rand_weighted(weights)]
	_recent.append(picked)
	return picked


func _others() -> Array[Talker]:
	var others: Array[Talker] = []
	for node: Node in get_tree().get_nodes_in_group(GROUP):
		if node != self:
			others.append(node as Talker)
	return others


func _camera() -> Camera3D:
	return get_viewport().get_camera_3d()


func _is_in_view() -> bool:
	return _camera().is_position_in_frustum(global_position)


## Breaks the text into short lines up front, so words do not jump while it appears.
func _wrap(text: String) -> String:
	var lines: PackedStringArray = PackedStringArray()
	for paragraph: String in text.split("\n"):
		var line: String = ""
		for word: String in paragraph.split(" "):
			if line and line.length() + word.length() >= LINE_LETTERS:
				lines.append(line)
				line = word
			else:
				line = word if line.is_empty() else "%s %s" % [line, word]
		lines.append(line)
	return "\n".join(lines)


## Centers the finished block, although it is written from the left.
func _lay_out(text: String) -> void:
	var size: Vector2 = _label.font.get_multiline_string_size(
			text, HORIZONTAL_ALIGNMENT_LEFT, -1, _label.font_size)
	_label.offset = Vector2(-size.x * 0.5, size.y)


func _place_label() -> void:
	var camera: Camera3D = _camera()
	var distance: float = global_position.distance_to(camera.global_position)
	var size: float = TEXT_SCALE * clampf(distance, TEXT_DISTANCE.x * _nearness(), TEXT_DISTANCE.y) / _label.pixel_size * Settings.text_size
	_label.outline_size = BACKED_OUTLINE if Settings.text_backing else OUTLINE
	_label.global_transform = Transform3D(camera.global_basis.orthonormalized().scaled(Vector3.ONE * size), global_position)


## Whoever is tiny reads from as near as they talk.
func _nearness() -> float:
	var player: Player = Party.own_player()
	return player.size if player else 1.0


func _set_alpha(alpha: float) -> void:
	_label.modulate.a = alpha
	_label.outline_modulate.a = alpha * 0.85

class_name Emotes
extends Node
## What the player lets their wizard do for its own sake: gestures, which end by themselves, and
## dances, which go on until one walks off. They are chosen on the wheel (ui/emote_wheel.gd) and
## seen by others and in the mirror; the player feels a little of it in the view.

signal changed

## In the order of the wheel, from the top down. Others are told the place in this list, gestures first.
const GESTURES: Dictionary[StringName, String] = {
	&"wave": "Wave", &"bow": "Bow", &"hat": "Tip the hat", &"nod": "Nod", &"no": "Shake your head",
	&"point": "Point", &"finger": "Middle finger", &"shrug": "Shrug", &"applaud": "Applaud", &"laugh": "Laugh",
}
const DANCES: Dictionary[StringName, String] = {
	&"sway": "The Gentle Sway", &"waltz": "The Toad's Waltz", &"cauldron": "Stir the Cauldron", &"jig": "The Hearthside Jig",
	&"raven": "The Raven", &"fever": "Midsummer Fever", &"twist": "The Robe Twist", &"candle": "The Slow Candle",
}
const WAYS: Array[StringName] = [&"move_forward", &"move_back", &"move_left", &"move_right"]
## Whoever holds a key while choosing may let go of it first.
const GRACE: float = 0.6
## Shorter than this is trying things on, not dancing.
const COUNTS_AFTER: float = 4.0
## How much of a dance reaches the view.
const FELT: Vector3 = Vector3(0.45, 0.55, 0.0)
const TILTED: float = 0.25

@export var player: Player
@export var hands: Hands

## What is being done, or nothing.
var current: StringName = &""
## Counts up, so that doing the same twice is noticed.
var turn: int = 0
var seconds: float = 0.0
## How the view moves along, and turns.
var shift: Vector3
var tilt: Vector3

var _steps: WizardDance = WizardDance.new()
var _weight: float = 0.0
var _counted: bool = false

@onready var _sound: EmoteSound = %EmoteSound


func _ready() -> void:
	Events.seated_changed.connect(func(_seat: Seat) -> void: stop())


func _exit_tree() -> void:
	Codex.set_state(&"dancing", false)


static func is_dance(id: StringName) -> bool:
	return DANCES.has(id)


static func title(id: StringName) -> String:
	return DANCES[id] if is_dance(id) else GESTURES.get(id, "")


## For sending: 0 is nothing.
static func number_of(id: StringName) -> int:
	return DANCES.keys().find(id) + GESTURES.size() + 1 if is_dance(id) else GESTURES.keys().find(id) + 1


static func name_of(number: int) -> StringName:
	if number < 1 or number > GESTURES.size() + DANCES.size():
		return &""
	return GESTURES.keys()[number - 1] if number <= GESTURES.size() else DANCES.keys()[number - 1 - GESTURES.size()]


## Whether body and mind are free for it.
func can_perform() -> bool:
	return player.can_read() and not player.is_reading() and not Party.in_menu


func perform(id: StringName) -> void:
	if not can_perform() or not title(id):
		return
	current = id
	turn = (turn + 1) % WizardState.TURNS
	seconds = 0.0
	_counted = false
	Codex.set_state(&"dancing", is_dance(id))
	if not is_dance(id):
		Events.happened.emit(StringName("emote:%s" % id))
	changed.emit()


func stop() -> void:
	if not current:
		return
	current = &""
	Codex.set_state(&"dancing", false)
	changed.emit()


func _process(delta: float) -> void:
	if current:
		seconds += delta
		if not can_perform() and not Party.in_menu or (seconds > WizardMotion.GESTURES[current] if not is_dance(current) else _walks_off()):
			stop()
		elif is_dance(current) and not _counted and seconds > COUNTS_AFTER:
			_count()
		if is_dance(current) and _counted:
			Trips.hurry_wave()
	_feel(delta)
	_sound.follow(current, seconds, hands.home.item if hands.home else null)


func _walks_off() -> bool:
	if player.state != Player.State.WALKING or Party.in_menu:
		return false
	if Input.is_action_just_pressed("jump") or Input.is_action_just_pressed("crouch"):
		return true
	return WAYS.any(func(way: StringName) -> bool:
		return Input.is_action_just_pressed(way) or seconds > GRACE and Input.is_action_pressed(way))


func _count() -> void:
	_counted = true
	Progress.discover("dance/%s" % current)
	Events.happened.emit(&"danced")
	if DANCES.keys().all(func(id: StringName) -> bool: return Progress.has("dance/%s" % id)):
		Events.happened.emit(&"every_dance")


## A little of everything reaches the eyes, for whoever likes the view to move at all.
func _feel(delta: float) -> void:
	var dances: bool = is_dance(current) and Settings.head_bob
	_weight = move_toward(_weight, 1.0 if dances else 0.0, delta * 1.6)
	shift = Vector3.ZERO
	tilt = Vector3.ZERO
	if _weight > 0.0:
		var what: StringName = current if dances else _steps.kind
		_steps.step(what, DanceBeat.now().x, delta)
		var part: float = smoothstep(0.0, 1.0, _weight)
		# The wizard's left is +X, that of a camera is not.
		shift = Vector3(-_steps.hips.x, _steps.hips.y, 0.0) * FELT * part
		tilt = Vector3(0.0, 0.0, _steps.head.z) * TILTED * part
	if not Settings.head_bob:
		return
	var length: float = WizardMotion.GESTURES.get(current, 0.0)
	var along: float = sin(PI * clampf(seconds / length, 0.0, 1.0)) if length > 0.0 else 0.0
	match current:
		&"bow":
			tilt.x -= 0.30 * smoothstep(0.0, 1.0, along)
			shift.y -= 0.10 * smoothstep(0.0, 1.0, along)
		&"nod":
			tilt.x -= 0.045 * sin(seconds * TAU / 0.62) * along
		&"no":
			tilt.y += 0.07 * sin(seconds * TAU / 0.72) * along
		&"laugh":
			shift.y += 0.006 * absf(sin(seconds * 12.0)) * along

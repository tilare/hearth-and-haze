class_name SmallerDoor
extends Node3D
## Under the stairs of the small house lives somebody even smaller, who has the same complaint as
## everybody else in this tower: whoever lives next door is far too large. Everything here is in
## meters of the small house (props/small_home.tscn), which hangs in the tower at .09.

const KNOCKS: Array[String] = [
	"\"Who is it?\" says an even smaller voice. \"No, do not tell me. I can only see your boots. Hello, boots.\"",
	"\"Ah, the weather,\" says the even smaller wizard, looking up at you. \"I thought I heard weather.\"",
	"\"If it is about the noise,\" says the even smaller wizard, \"it is not me. It is never me. I wear slippers.\"",
	"\"You again,\" says the even smaller wizard. \"I have measured you. You are eleven doors tall.\"",
	"\"Mind the fence,\" says the even smaller wizard. \"It took me all of spring.\"",
]
const TALKS: Array[String] = [
	"\"The large one up there snores,\" says the even smaller wizard. \"You must be hearing it in the next house.\"",
	"\"They sweep my roof,\" says the even smaller wizard. \"From below. With the wrong end.\"",
	"\"There is a door at the back of my parlor,\" says the even smaller wizard. \"Somebody lives in there. Tiny fellow. You would not believe the noise.\"",
	"\"I went up those stairs once,\" says the even smaller wizard. \"I turned back at the second step. My supplies ran out.\"",
	"\"Somebody even larger than you?\" says the even smaller wizard, and laughs for some time. \"No. Where would they put the ladder?\"",
	"\"I pay my rent in crumbs,\" says the even smaller wizard. \"Half of one, in advance.\"",
	"\"That is not a picture of a dot,\" says the even smaller wizard. \"That is my neighbor. It is a very good likeness.\"",
]
## By the names in WizardFigure.DYES: dressed for bed, since somebody always knocks.
const CLOTHES: Dictionary[StringName, Color] = {
	&"robe": Color("3f7f86"), &"mid": Color("2f656d"), &"deep": Color("1f474f"), &"lining": Color("17343b"),
	&"trim": Color("e0c07a"), &"hat": Color("478c92"), &"hat_trim": Color("d9a14a"), &"hat_lining": Color("17343b"),
	&"hair": Color("f0ece2"), &"boot": Color("8a4a5a"), &"sock": Color("d8c39a"), &"sock2": Color("b6403c"),
}
const INSIDE: Vector3 = Vector3(-0.02, 0.012, -0.32)
const OUTSIDE: Vector3 = Vector3(0.0, 0.034, 0.085)
const SIZE: float = 0.19
const STROLL: float = 0.42
const TURN_RATE: float = 6.0
const LOOK_RATE: float = 6.0
const NECK: Vector2 = Vector2(0.8, 0.75)
const OPEN_ANGLE: float = -1.95
const ANSWER_SECONDS: float = 0.8
const TALK_SECONDS: float = 4.5
const TALK_GAP: float = 1.9
## The door is shut again after this long without a word.
const PATIENCE: float = 9.0
const LAMP: float = 0.012
const GESTURES: Array[StringName] = [&"wave", &"nod", &"shrug", &"beard", &"laugh", &"nod"]
const PROMPT_SHUT: String = "Knock on the even smaller door"
const PROMPT_OPEN: String = "Talk to the even smaller wizard"

## The house this is in, which says so itself.
var house: SmallDoor

var _is_open: bool = false
var _busy: bool = false
var _knocks: int = 0
var _chats: int = 0
var _time: float = 0.0
var _speaks: float = 0.0
var _quiet_for: float = 0.0
var _next_gesture: float = 0.0
var _gestures: int = 0

@onready var _door: Node3D = %Leaf
@onready var _wizard: Node3D = %Smaller
@onready var _figure: WizardFigure = %SmallerFigure
@onready var _motion: WizardMotion = %SmallerMotion
@onready var _interactable: Interactable = %SmallerKnocker
@onready var _light: OmniLight3D = %SmallerLight
@onready var _knock_sound: AudioStreamPlayer3D = %SmallerKnock
@onready var _door_sound: AudioStreamPlayer3D = %SmallerHinge


func _ready() -> void:
	Party.room.share(self, {&"call": []})
	_interactable.interacted.connect(func() -> void: Party.room.ask(self, &"call"))
	_figure.robe = &"Night"
	_figure.trinket = &"Star"
	_figure.boots = &"round"
	WizardFigure.dye(_figure.cloth, CLOTHES)
	_motion.restless = false
	_wizard.position = INSIDE
	_show()


func _process(delta: float) -> void:
	_interactable.enabled = house and house.is_mine_inside() and not _busy
	if _is_open and not _busy:
		_quiet_for += delta
		if _quiet_for > PATIENCE:
			_close()
	if not is_visible_in_tree():
		_motion.fresh = true
		return
	_time += delta
	_show()
	if _wizard.visible:
		_live(delta)
	else:
		_motion.fresh = true


func _show() -> void:
	var ajar: float = clampf(_door.rotation.y / OPEN_ANGLE, 0.0, 1.0)
	_wizard.visible = ajar > 0.001
	_light.visible = _wizard.visible
	_light.light_energy = LAMP * ajar
	_interactable.prompt = PROMPT_OPEN if _is_open else PROMPT_SHUT


## Out onto the step, chin up, and back in again.
func _live(delta: float) -> void:
	var before: Vector3 = _wizard.position
	var goal: Vector3 = OUTSIDE if _is_open and _door.rotation.y < OPEN_ANGLE * 0.75 else INSIDE
	_wizard.position = before.move_toward(goal, STROLL * delta)
	var step: Vector3 = _wizard.position - before
	_motion.velocity = global_basis * step / maxf(delta, 0.001)
	var eyes: Vector3 = Party.nearest_eyes(global_position)
	var way: Vector3 = to_local(eyes) - _wizard.position
	if step.length() > 0.0001:
		way = step
	_wizard.rotation.y = lerp_angle(_wizard.rotation.y, atan2(way.x, way.z), 1.0 - exp(-TURN_RATE * delta))
	_wizard.scale = Vector3.ONE * SIZE
	var seen: Vector3 = _wizard.to_local(eyes) - Vector3.UP * WizardFigure.EYE_HEIGHT
	var look: Vector2 = Vector2(atan2(seen.x, seen.z), -atan2(seen.y, Vector2(seen.x, seen.z).length())).clamp(-NECK, NECK)
	_motion.look = _motion.look.lerp(look, 1.0 - exp(-LOOK_RATE * delta))
	_speaks = maxf(_speaks - delta, 0.0)
	_motion.talk = maxf(sin(_time * 15.0) * sin(_time * 5.3), 0.0) * 0.8 if _speaks > 0.0 else 0.0
	_motion.cheer = 0.3
	if _speaks > 0.0:
		_next_gesture -= delta
		if _next_gesture <= 0.0:
			_next_gesture = TALK_GAP
			_motion.act(GESTURES[_gestures % GESTURES.size()])
			_gestures += 1
	_motion.advance(delta)


func perform(_action: StringName, _args: Array, mine: bool) -> void:
	if _busy:
		return
	_quiet_for = 0.0
	if _is_open:
		_speak(TALKS[_chats % TALKS.size()], mine)
		_chats += 1
		return
	_busy = true
	_knock_sound.play()
	await get_tree().create_timer(ANSWER_SECONDS, false).timeout
	_is_open = true
	_door_sound.play()
	var swing: Tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	swing.tween_property(_door, "rotation:y", OPEN_ANGLE, 0.7)
	await swing.finished
	_busy = false
	_speak(KNOCKS[_knocks % KNOCKS.size()], mine)
	_knocks += 1
	if mine:
		Events.happened.emit(&"smaller_door")


func shared_state() -> Dictionary:
	return {"open": _is_open}


func take_state(state: Dictionary) -> void:
	if bool(state.get("open", false)):
		_is_open = true
		_quiet_for = 0.0
		_door.rotation.y = OPEN_ANGLE
		_wizard.position = OUTSIDE


func _speak(words: String, mine: bool) -> void:
	if mine:
		Events.remarked.emit(words)
	_speaks = TALK_SECONDS
	_next_gesture = 0.3
	_quiet_for = 0.0


## First in, then the door.
func _close() -> void:
	_is_open = false
	_busy = true
	var shut: Tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	shut.tween_interval(OUTSIDE.distance_to(INSIDE) / STROLL + 0.2)
	shut.tween_callback(_door_sound.play)
	shut.tween_property(_door, "rotation:y", 0.0, 0.5)
	await shut.finished
	_busy = false

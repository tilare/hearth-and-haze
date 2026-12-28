class_name SmallDoor
extends Node3D
## Somebody lives behind the wall. They only receive visitors of a reasonable size, who may come
## in and go upstairs, where the noise is. For everybody else the door opens a crack.
##
## Inside is the ground floor and the landing, both real and behind the wall of the tower. What
## lies behind the curtain upstairs is another matter, see props/mouse_club.gd.

const VISITS_KEY: String = "small_door_visits"
## How much of the Moon Caps it takes to be let in.
const SMALL_ENOUGH: float = 0.45
const ANSWER_SECONDS: float = 1.1
const VISIT_SECONDS: float = 7.0
const PEEK_ANGLE: float = -0.22
const OPEN_ANGLE: float = -1.9
const WINDOW_GLOW: float = 2.2
const LAMP: float = 0.105
## What comes in through the window of the ground floor, by day.
const DAY_GLOW: float = 0.55
const LANDING_LAMP: float = 0.05
## What they wear, by the names in WizardFigure.DYES. A walking coat of red wool, and a beard that is still
## the color it came in.
const CLOTHES: Dictionary[StringName, Color] = {
	&"robe": Color("a83a34"), &"mid": Color("86292a"), &"deep": Color("571a1e"), &"lining": Color("3f1418"),
	&"trim": Color("d9b25c"), &"hat": Color("b23c34"), &"hat_trim": Color("4d6b45"), &"hat_lining": Color("4a171a"),
	&"hair": Color("c9703a"), &"pants": Color("4d6b45"), &"sock": Color("d8c39a"), &"sock2": Color("4d6b45"),
	&"boot": Color("5b3a22"),
}
## Where they wait, greet, and stand once somebody comes in. In meters of the house.
const WAITS: Vector3 = Vector3(-0.04, 0.0085, 0.03)
const GREETS: Vector3 = Vector3(-0.04, 0.0085, 0.075)
const ASIDE: Vector3 = Vector3(0.092, 0.0085, -0.068)
const STROLL: float = 0.11
const TURN_RATE: float = 5.0
## The house, from the doorstep to the back wall, and how much further out one still counts as
## in it. Then where upstairs begins.
const ROOMS: AABB = AABB(Vector3(-0.25, -0.03, -0.60), Vector3(0.50, 0.56, 0.745))
const DOORSTEP: float = 0.075
const UPSTAIRS: float = 0.19
## The door stays open for whoever is this close, and a little longer.
const CALLERS_WITHIN: float = 0.5
const CLOSES_AFTER: float = 4.0
const SMALL: float = 0.3
## Farther than this no neck turns, sideways and up or down.
const NECK: Vector2 = Vector2(0.9, 0.6)
const LOOK_RATE: float = 5.0
## Seconds between two things they do while talking.
const TALK_GAP: float = 2.4
const GESTURES: Array[StringName] = [&"wave", &"nod", &"shrug", &"laugh", &"beard", &"nod"]

const TALL_LINES: Array[String] = [
	"\"We are not buying anything,\" says a very small voice.",
	"The door opens a crack, sees your ankles, and closes again.",
	"\"Come back when you are a reasonable size,\" says a very small voice.",
	"Somebody in there turns a very small key, meaningfully.",
]
const SMALL_LINES: Array[String] = [
	"\"Oh, good, a normal person,\" says the very small wizard. \"Come in, come in. And listen to that ceiling.\"",
	"\"You again. Same hat,\" says the very small wizard. \"Mind the step. It is upstairs, and it is worse.\"",
	"\"Come in, quickly,\" says the very small wizard, \"before the Weather sees you.\" They mean the cat.",
	"\"Wipe your feet,\" says the very small wizard. \"Not that they do.\"",
	"\"In or out,\" says the very small wizard. \"The next train goes to the Upper Shelf, if you would rather have quiet.\"",
]
const INDOOR_LINES: Array[String] = [
	"\"I went up once to complain,\" says the very small wizard. \"I was home by Thursday.\"",
	"\"Every night,\" says the very small wizard. \"I have worn out two brooms on that ceiling.\"",
	"\"The door upstairs was a linen cupboard when I moved in,\" says the very small wizard. \"I still have the linen.\"",
	"\"The large one next door stomps, these ones thump,\" says the very small wizard. \"I live in a drum.\"",
	"\"I have somebody even smaller under the stairs,\" says the very small wizard. \"They complain about me.\"",
	"\"The rent is one button a month,\" says the very small wizard. \"The mice pay it. I do not ask with what.\"",
]

var _visits: int = 0
var _knocks: int = 0
var _chats: int = 0
var _busy: bool = false
var _is_open: bool = false
var _alone_for: float = 0.0
var _time: float = 0.0
var _speaks: float = 0.0
var _next_gesture: float = 0.0
var _gestures: int = 0
## Whether the player is in here or in the club.
var _mine_is_in: bool = false

@onready var _interactable: Interactable = $Interactable
@onready var _door: Node3D = %Door
@onready var _wizard: Node3D = %SmallWizard
@onready var _figure: WizardFigure = %Figure
@onready var _motion: WizardMotion = %Motion
@onready var _talk_to: Interactable = %TalkTo
@onready var _home: Node3D = %Inside
@onready var _upstairs: Node3D = %Upstairs
@onready var _passage: ClubPassage = %Passage
@onready var _bouncer: ClubBouncer = %Bouncer
@onready var _leaf_shape: CollisionShape3D = %LeafShape
@onready var _light: OmniLight3D = %HallLight
@onready var _fire_light: OmniLight3D = %FireLight
@onready var _landing_light: OmniLight3D = %LandingLight
@onready var _neon: OmniLight3D = %Neon
@onready var _window: ShaderMaterial = (%SmallWindow as MeshInstance3D).material_override
@onready var _pane: ShaderMaterial = (_home.get_node("Pane") as MeshInstance3D).material_override
@onready var _knock_sound: AudioStreamPlayer3D = %Knock
@onready var _door_sound: AudioStreamPlayer3D = %DoorSound
@onready var _applause: AudioStreamPlayer3D = %Applause


func _ready() -> void:
	_visits = int(Progress.recall(VISITS_KEY, 0))
	Progress.saving.connect(func() -> void: Progress.remember(VISITS_KEY, _visits))
	Party.room.share(self, {&"open": []})
	_interactable.interacted.connect(_on_knocked)
	_talk_to.interacted.connect(_on_spoken_to)
	Events.happened.connect(_on_happened)
	(_home.get_node("SmallerDoor") as SmallerDoor).house = self
	_wizard.position = WAITS
	_show_rooms()
	_dress()


func _process(delta: float) -> void:
	_time += delta
	# Home in the evenings, like sensible people.
	_window.set_shader_parameter("emission_energy", WINDOW_GLOW * maxf(Climate.look.village_lights, 0.12))
	_pane.set_shader_parameter("emission_energy", DAY_GLOW * (1.0 - 0.9 * Climate.look.village_lights))
	_mine_is_in = _is_in(Party.own_player().global_position) if Party.own_player() else false
	_show_rooms()
	if _is_open:
		_alone_for = 0.0 if _anybody_about() else _alone_for + delta
		if _alone_for > CLOSES_AFTER:
			_close()
	_leaf_shape.disabled = _is_open and Party.own_player() != null and Party.own_player().size < SMALL
	if _wizard.visible:
		_live(delta)
	else:
		_motion.fresh = true
	if _upstairs.visible:
		_bouncer.live(delta)


# The house

## Whether this place is in the house. With `still`, also just before its door.
func holds(place: Vector3, still: bool = false) -> bool:
	var here: Vector3 = to_local(place)
	return ROOMS.has_point(here) or still and AABB(ROOMS.position, ROOMS.size + Vector3.BACK * DOORSTEP).has_point(here)


func is_upstairs(place: Vector3) -> bool:
	return holds(place) and to_local(place).y > UPSTAIRS


func passage() -> ClubPassage:
	return %Passage as ClubPassage


## Whether the player is in the house or in the club.
func is_mine_inside() -> bool:
	return _mine_is_in


## Whether any wizard is on the landing or in the club.
func anybody_upstairs() -> bool:
	return Party.heads().any(func(eyes: Vector3) -> bool: return is_upstairs(eyes) or MouseClub.is_below(eyes))


func _is_in(place: Vector3) -> bool:
	return holds(place, true) or MouseClub.is_below(place)


func _anybody_about() -> bool:
	return Party.heads().any(func(eyes: Vector3) -> bool:
		return MouseClub.is_below(eyes) or eyes.y < 0.8 and eyes.distance_to(global_position) < CALLERS_WITHIN or holds(eyes))


func _show_rooms() -> void:
	var ajar: float = clampf(_door.rotation.y / OPEN_ANGLE, 0.0, 1.0)
	var flicker: float = 1.0 + 0.10 * sin(_time * 9.0) * sin(_time * 5.3)
	_home.visible = ajar > 0.001
	_light.visible = ajar > 0.02
	_light.light_energy = ajar * LAMP * flicker
	_fire_light.visible = _light.visible
	_fire_light.light_energy = ajar * LAMP * 0.8 * (2.0 - flicker)
	# The wizard is at home, not on the stairs of a club.
	var below: bool = MouseClub.is_below(get_viewport().get_camera_3d().global_position) if is_inside_tree() and get_viewport().get_camera_3d() else false
	_wizard.visible = _home.visible and not below
	_upstairs.visible = _home.visible and not below and (_mine_is_in or anybody_upstairs())
	_passage.visible = _upstairs.visible
	_bouncer.visible = _upstairs.visible
	_landing_light.light_energy = LANDING_LAMP
	_landing_light.visible = _upstairs.visible
	_neon.visible = _upstairs.visible
	_interactable.enabled = not _is_open and not _busy
	_talk_to.enabled = _is_open and _mine_is_in


# Who lives there

func _dress() -> void:
	_figure.robe = &"Coat"
	_figure.trinket = &"Mushroom"
	_figure.boots = &"round"
	WizardFigure.dye(_figure.cloth, CLOTHES)
	for part: Node in _figure.find_children("*", "MeshInstance3D", true, false):
		(part as MeshInstance3D).layers |= ShadowCasters.HOUSE_LAYER
	_motion.restless = false


## Comes to the doorstep, looks whoever knocked in the face, and talks with both hands. Then
## stands aside, so that nobody has to push past.
func _live(delta: float) -> void:
	var before: Vector3 = _wizard.position
	var goal: Vector3 = WAITS
	if _is_open:
		goal = ASIDE if _speaks <= 0.0 or _mine_is_in else GREETS
	# Around the doorpost, not through the furniture.
	if goal == ASIDE and _wizard.position.z > -0.02:
		goal = Vector3(-0.005, ASIDE.y, -0.045)
	_wizard.position = _wizard.position.move_toward(goal, STROLL * delta)
	var step: Vector3 = _wizard.position - before
	_motion.velocity = global_basis * step / maxf(delta, 0.001)
	var way: Vector3 = to_local(Party.nearest_eyes(global_position)) - _wizard.position
	if step.length() > 0.0001:
		way = step
	_wizard.rotation.y = lerp_angle(_wizard.rotation.y, atan2(way.x, way.z), 1.0 - exp(-TURN_RATE * delta))
	_wizard.scale = Vector3.ONE * Player.TINY_SIZE
	var eyes: Vector3 = _wizard.to_local(Party.nearest_eyes(global_position)) - Vector3.UP * WizardFigure.EYE_HEIGHT
	var look: Vector2 = Vector2(atan2(eyes.x, eyes.z), -atan2(eyes.y, Vector2(eyes.x, eyes.z).length())).clamp(-NECK, NECK)
	_motion.look = _motion.look.lerp(look, 1.0 - exp(-LOOK_RATE * delta))
	_speaks = maxf(_speaks - delta, 0.0)
	_motion.talk = maxf(sin(_time * 13.0) * sin(_time * 4.7), 0.0) * 0.8 if _speaks > 0.0 else 0.0
	_motion.cheer = 0.45 if _is_open else 0.0
	if _speaks > 0.0:
		_next_gesture -= delta
		if _next_gesture <= 0.0:
			_next_gesture = TALK_GAP
			_motion.act(GESTURES[_gestures % GESTURES.size()])
			_gestures += 1
	_motion.advance(delta)


func _begin_to_talk(seconds: float) -> void:
	_speaks = seconds
	_next_gesture = 0.0
	_gestures = 0


func _on_spoken_to() -> void:
	Events.remarked.emit(INDOOR_LINES[_chats % INDOOR_LINES.size()])
	_chats += 1
	_begin_to_talk(4.5)


# The door

func _on_knocked() -> void:
	if _busy:
		return
	_busy = true
	_knock_sound.play()
	await get_tree().create_timer(ANSWER_SECONDS, false).timeout
	if Trips.amount(&"shrink") > SMALL_ENOUGH:
		Party.room.ask(self, &"open")
	else:
		await _refuse()
	_busy = false


func _refuse() -> void:
	Events.remarked.emit(TALL_LINES[_knocks % TALL_LINES.size()])
	_knocks += 1
	_door_sound.play()
	var peek: Tween = create_tween().set_trans(Tween.TRANS_SINE)
	peek.tween_property(_door, "rotation:y", PEEK_ANGLE, 0.35)
	peek.tween_interval(1.3)
	peek.tween_property(_door, "rotation:y", 0.0, 0.2)
	await peek.finished


func perform(_action: StringName, _args: Array, mine: bool) -> void:
	if _is_open:
		return
	_is_open = true
	_alone_for = 0.0
	_door_sound.play()
	var visit: Tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	visit.tween_property(_door, "rotation:y", OPEN_ANGLE, 0.9)
	visit.tween_callback(_begin_to_talk.bind(VISIT_SECONDS))
	if mine:
		visit.tween_callback(_greet)


func shared_state() -> Dictionary:
	return {"open": _is_open}


func take_state(state: Dictionary) -> void:
	if bool(state.get("open", false)):
		_is_open = true
		_door.rotation.y = OPEN_ANGLE


func _close() -> void:
	_is_open = false
	_door_sound.play()
	var shut: Tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	shut.tween_property(_door, "rotation:y", 0.0, 0.7)


func _greet() -> void:
	Events.remarked.emit(SMALL_LINES[_visits % SMALL_LINES.size()])
	_visits += 1
	Events.happened.emit(&"small_door")


## The neighbors have opinions about music, and this once they are good ones.
func _on_happened(moment: StringName) -> void:
	if moment != &"recital":
		return
	await get_tree().create_timer(1.2, false).timeout
	_applause.play()
	Events.remarked.emit("From somewhere behind the wall comes very small applause.")

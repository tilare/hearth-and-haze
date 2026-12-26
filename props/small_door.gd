class_name SmallDoor
extends Node3D
## Somebody lives behind the wall. They only receive visitors of a reasonable size.

const VISITS_KEY: String = "small_door_visits"
## How much of the Moon Caps it takes to be let in.
const SMALL_ENOUGH: float = 0.45
const ANSWER_SECONDS: float = 1.1
const VISIT_SECONDS: float = 9.0
const PEEK_ANGLE: float = -0.22
const OPEN_ANGLE: float = -1.9
const WINDOW_GLOW: float = 2.2
const LAMP: float = 0.075
## What they wear, by the names in WizardFigure.DYES. A walking coat of red wool, and a beard that is still
## the color it came in.
const CLOTHES: Dictionary[StringName, Color] = {
	&"robe": Color("a83a34"), &"mid": Color("86292a"), &"deep": Color("571a1e"), &"lining": Color("3f1418"),
	&"trim": Color("d9b25c"), &"hat": Color("b23c34"), &"hat_trim": Color("4d6b45"), &"hat_lining": Color("4a171a"),
	&"hair": Color("c9703a"), &"pants": Color("4d6b45"), &"sock": Color("d8c39a"), &"sock2": Color("4d6b45"),
	&"boot": Color("5b3a22"),
}
## How far out they come, and how long that takes. In meters and seconds.
const STEP_OUT: float = 0.045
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
	"\"Oh, good, a normal person,\" says the very small wizard. \"Have you heard the noise from upstairs?\"",
	"\"They stomp,\" says the very small wizard. \"And the lute. Do you know them? You have the same hat.\"",
	"\"I would invite you in,\" says the very small wizard, \"but I have somebody even smaller living under the stairs.\"",
	"\"Mind the cat,\" says the very small wizard. \"We call it the Weather.\"",
	"\"The next one goes to the Upper Shelf,\" says the very small wizard. \"Sit on the right, if you like heights.\"",
]

var _visits: int = 0
var _knocks: int = 0
var _busy: bool = false
var _time: float = 0.0
var _out: float = 0.0
var _speaks: float = 0.0
var _next_gesture: float = 0.0
var _gestures: int = 0

@onready var _interactable: Interactable = $Interactable
@onready var _door: Node3D = %Door
@onready var _wizard: Node3D = %SmallWizard
@onready var _figure: WizardFigure = %Figure
@onready var _motion: WizardMotion = %Motion
@onready var _home: Node3D = %Inside
@onready var _light: OmniLight3D = %HallLight
@onready var _window: ShaderMaterial = (%SmallWindow as MeshInstance3D).material_override
@onready var _knock_sound: AudioStreamPlayer3D = %Knock
@onready var _door_sound: AudioStreamPlayer3D = %DoorSound
@onready var _applause: AudioStreamPlayer3D = %Applause
@onready var _inside: Vector3 = _wizard.position


func _ready() -> void:
	_visits = int(Progress.recall(VISITS_KEY, 0))
	Progress.saving.connect(func() -> void: Progress.remember(VISITS_KEY, _visits))
	_interactable.interacted.connect(_on_knocked)
	Events.happened.connect(_on_happened)
	_light.light_energy = 0.0
	_dress()


func _process(delta: float) -> void:
	_time += delta
	# Home in the evenings, like sensible people.
	_window.set_shader_parameter("emission_energy", WINDOW_GLOW * maxf(Climate.look.village_lights, 0.12))
	var ajar: float = clampf(_door.rotation.y / OPEN_ANGLE, 0.0, 1.0)
	_light.visible = ajar > 0.02
	_light.light_energy = ajar * LAMP * (1.0 + 0.10 * sin(_time * 9.0) * sin(_time * 5.3))
	_home.visible = ajar > 0.001
	_wizard.visible = _home.visible
	if _wizard.visible:
		_live(delta)
	else:
		_motion.fresh = true


func _dress() -> void:
	_figure.robe = &"Coat"
	_figure.trinket = &"Mushroom"
	_figure.boots = &"round"
	WizardFigure.dye(_figure.cloth, CLOTHES)
	_motion.restless = false


## Comes to the doorstep, looks whoever knocked in the face, and talks with both hands.
func _live(delta: float) -> void:
	var before: Vector3 = _wizard.global_position
	_wizard.position = _inside + Vector3(0.0, 0.0, STEP_OUT * _out)
	_motion.velocity = (_wizard.global_position - before) / maxf(delta, 0.001)
	var eyes: Vector3 = _wizard.to_local(Party.nearest_eyes(global_position)) - Vector3.UP * WizardFigure.EYE_HEIGHT
	var goal: Vector2 = Vector2(atan2(eyes.x, eyes.z), -atan2(eyes.y, Vector2(eyes.x, eyes.z).length())).clamp(-NECK, NECK)
	_motion.look = _motion.look.lerp(goal, 1.0 - exp(-LOOK_RATE * delta))
	_speaks = maxf(_speaks - delta, 0.0)
	_motion.talk = maxf(sin(_time * 13.0) * sin(_time * 4.7), 0.0) * 0.8 if _speaks > 0.0 else 0.0
	_motion.cheer = 0.45 * _out
	if _speaks > 0.0:
		_next_gesture -= delta
		if _next_gesture <= 0.0:
			_next_gesture = TALK_GAP
			_motion.act(GESTURES[_gestures % GESTURES.size()])
			_gestures += 1
	_motion.advance(delta)


func _on_knocked() -> void:
	if _busy:
		return
	_busy = true
	_interactable.enabled = false
	_knock_sound.play()
	await get_tree().create_timer(ANSWER_SECONDS, false).timeout
	if Trips.amount(&"shrink") > SMALL_ENOUGH:
		await _receive()
	else:
		await _refuse()
	_interactable.enabled = true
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


func _receive() -> void:
	_door_sound.play()
	var visit: Tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	visit.tween_property(_door, "rotation:y", OPEN_ANGLE, 0.9)
	visit.tween_property(self, "_out", 1.0, 0.7)
	visit.tween_callback(_greet)
	visit.tween_interval(VISIT_SECONDS)
	visit.tween_property(self, "_out", 0.0, 0.7)
	visit.tween_callback(_door_sound.play)
	visit.tween_property(_door, "rotation:y", 0.0, 0.7)
	await visit.finished


func _greet() -> void:
	Events.remarked.emit(SMALL_LINES[_visits % SMALL_LINES.size()])
	_visits += 1
	_speaks = VISIT_SECONDS - 1.5
	_next_gesture = 0.0
	_gestures = 0
	Events.happened.emit(&"small_door")


## The neighbors have opinions about music, and this once they are good ones.
func _on_happened(moment: StringName) -> void:
	if moment != &"recital":
		return
	await get_tree().create_timer(1.2, false).timeout
	_applause.play()
	Events.remarked.emit("From somewhere behind the wall comes very small applause.")

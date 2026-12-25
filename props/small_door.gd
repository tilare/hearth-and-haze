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

@onready var _interactable: Interactable = $Interactable
@onready var _door: Node3D = %Door
@onready var _wizard: Node3D = %SmallWizard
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


func _process(delta: float) -> void:
	_time += delta
	# Home in the evenings, like sensible people.
	_window.set_shader_parameter("emission_energy", WINDOW_GLOW * maxf(Climate.look.village_lights, 0.12))
	var ajar: float = clampf(_door.rotation.y / OPEN_ANGLE, 0.0, 1.0)
	_light.visible = ajar > 0.02
	_light.light_energy = ajar * 0.55
	_wizard.visible = ajar > 0.02
	_wizard.position = _inside + Vector3(0.0, absf(sin(_time * 3.1)) * 0.003 * _out, 0.045 * _out)
	_wizard.rotation.z = sin(_time * 1.55) * 0.05 * _out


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
	Events.happened.emit(&"small_door")


## The neighbors have opinions about music, and this once they are good ones.
func _on_happened(moment: StringName) -> void:
	if moment != &"recital":
		return
	await get_tree().create_timer(1.2, false).timeout
	_applause.play()
	Events.remarked.emit("From somewhere behind the wall comes very small applause.")

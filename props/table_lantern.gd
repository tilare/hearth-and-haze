class_name TableLantern
extends Node3D
## The lantern on the balcony table. A flick of the wand lights it and puts it
## out, nothing else does, and it stays that way.

const LIT_KEY: String = "lantern_lit"
const LIGHT_SECONDS: float = 0.7
const SNUFF_SECONDS: float = 0.35
const LIT_LINES: Array[String] = [
	"A small light, for looking at large darkness.",
	"The lantern catches. Every moth in the valley receives a letter.",
	"Lit. The night takes one step back, out of courtesy.",
]
const SNUFFED_LINES: Array[String] = [
	"Out. The dark was waiting just behind it.",
	"You turn the lantern down. The stars turn up.",
	"A thread of smoke, and then the whole sky.",
]

var lit: bool = false

## A spell is on its way.
var _waiting: bool = false
var _glow: float = 0.0
## Counts down from 1 after a knock; the flame gutters.
var _knocked: float = 0.0

@onready var _interactable: Interactable = $Interactable
@onready var _light: FlickerLight = %LanternLight
@onready var _flame: Node3D = %LanternFlame
@onready var _smoke: GPUParticles3D = %LanternSmoke
@onready var _light_sound: AudioStreamPlayer3D = %LightSound
@onready var _snuff_sound: AudioStreamPlayer3D = %SnuffSound


func _ready() -> void:
	lit = bool(Progress.recall(LIT_KEY, false))
	Progress.saving.connect(func() -> void: Progress.remember(LIT_KEY, lit))
	_glow = 1.0 if lit else 0.0
	_interactable.interacted.connect(_cast)
	($Bump as Bump).bumped.connect(func(_push: Vector3, _strength: float) -> void: _knocked = 1.0)
	Party.room.share(self, {&"set": [TYPE_BOOL]})
	_show()


func _process(delta: float) -> void:
	var goal: float = 1.0 if lit else 0.0
	if _knocked > 0.0:
		_knocked = maxf(_knocked - delta * 1.1, 0.0)
		_show()
	if _glow != goal:
		_glow = move_toward(_glow, goal, delta / (LIGHT_SECONDS if lit else SNUFF_SECONDS))
		_show()


func _cast() -> void:
	if _waiting:
		return
	_waiting = true
	Events.spell_requested.emit(Wand.PINCH if lit else Wand.EMBER, _flame, Party.room.ask.bind(self, &"set", [not lit]))


func perform(_action: StringName, args: Array, mine: bool) -> void:
	if mine:
		_waiting = false
	if lit == args[0]:
		return
	lit = args[0]
	if lit:
		_light_sound.play()
	else:
		_snuff_sound.play()
		_smoke.restart()
	if mine:
		Events.remarked.emit((LIT_LINES if lit else SNUFFED_LINES).pick_random())
	_show()


func _show() -> void:
	var gutter: float = 1.0 - 0.6 * _knocked * absf(sin(_knocked * 17.0))
	_light.intensity = _glow * gutter
	_flame.visible = _glow > 0.01
	_flame.scale = Vector3(1.0, gutter, 1.0) * maxf(_glow, 0.01)
	_interactable.prompt = "Put out the lantern" if lit else "Light the lantern"

class_name Orrery
extends Node3D
## Hangs under the roof in place of a chandelier: a small sun, four planets and a moon in rings of
## brass, with candles on them. All of it goes around with the clock of the tower, so whoever turns the
## hourglass turns this. The wand lights and puts out sun and candles; the planets do not mind.

const LIT_KEY: String = "orrery_lit"
const LIGHT_SECONDS: float = 1.6
const SNUFF_SECONDS: float = 0.8
## How often each planet goes around in one day. Whole numbers, so midnight is nowhere to be seen.
const ROUNDS: Array[int] = [13, 8, 5, 3]
const STARTS: Array[float] = [0.6, 2.9, 4.4, 1.7]
## The planets follow the clock a little late, as brass does.
const FOLLOW: float = 3.0
## By day, sun and flames hold back a little.
const DAY_GLOW: float = 0.72
## With the roof open there is nothing up here to point a wand at.
const GONE_FROM: float = 0.4
const LIT_LINES: Array[String] = [
	"Sun first, then the candles, in order of importance.",
	"The solar system comes on. It takes a moment to remember where it was.",
	"Lit. Somewhere in there, somebody very small says good morning.",
]
const SNUFFED_LINES: Array[String] = [
	"You put out the sun. It is easier than expected.",
	"Dark. The planets carry on, out of habit.",
	"A universe with the lights off. They say that is most of them.",
]

var lit: bool = true

## A spell is on its way.
var _waiting: bool = false
var _glow: float = 1.0
var _clock: float = 0.0

@onready var _interactable: Interactable = $Interactable
@onready var _light: FlickerLight = %OrreryLight
@onready var _sun: MeshInstance3D = %Sun
@onready var _sun_material: ShaderMaterial = preload("res://props/orrery_sun.tres")
@onready var _flames: Node3D = %Flames
@onready var _hand: Node3D = %Hand
@onready var _moon: Node3D = %Moon
@onready var _planets: Array[Node3D] = [%Planet1, %Planet2, %Planet3, %Planet4]
@onready var _light_sound: AudioStreamPlayer3D = %LightSound
@onready var _snuff_sound: AudioStreamPlayer3D = %SnuffSound


func _ready() -> void:
	lit = bool(Progress.recall(LIT_KEY, true))
	Progress.saving.connect(func() -> void: Progress.remember(LIT_KEY, lit))
	_glow = 1.0 if lit else 0.0
	_clock = Climate.clock
	_interactable.interacted.connect(_cast)
	Party.room.share(self, {&"set": [TYPE_BOOL]})
	_turn()
	_show()


func _process(delta: float) -> void:
	_interactable.enabled = Trips.amount(&"cosmos") < GONE_FROM
	# The short way around, also across midnight.
	_clock = wrapf(_clock + wrapf(Climate.clock - _clock, -0.5, 0.5) * (1.0 - exp(-FOLLOW * delta)), 0.0, 1.0)
	_turn()
	_glow = move_toward(_glow, 1.0 if lit else 0.0, delta / (LIGHT_SECONDS if lit else SNUFF_SECONDS))
	_show()


func _cast() -> void:
	if _waiting:
		return
	_waiting = true
	Events.spell_requested.emit(Wand.PINCH if lit else Wand.EMBER, _sun, Party.room.ask.bind(self, &"set", [not lit]))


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
	if mine:
		Events.remarked.emit((LIT_LINES if lit else SNUFFED_LINES).pick_random())


func _turn() -> void:
	for index: int in _planets.size():
		_planets[index].rotation.y = STARTS[index] + TAU * _clock * ROUNDS[index]
	# Once around in a day, with the sun of the hand toward where the real one stands.
	_hand.rotation.y = -TAU * _clock
	# Its light side goes around with the hours, whatever its planet does meanwhile.
	_moon.global_rotation = Vector3(0.0, TAU * _clock, 0.0)


func _show() -> void:
	_light.intensity = _glow
	_sun_material.set_shader_parameter("glow", smoothstep(0.0, 0.5, _glow) * lerpf(DAY_GLOW, 1.0, Climate.seen_look.candles))
	# One candle after the other.
	var count: int = _flames.get_child_count()
	for index: int in count:
		var flame: Node3D = _flames.get_child(index) as Node3D
		var size: float = smoothstep(0.0, 1.0, clampf((_glow - 0.3) / 0.7 * (count + 1.0) - index, 0.0, 1.0))
		# Whoever opens the roof hides the holder, not the flames: they only grow and shrink here.
		flame.scale = Vector3.ONE * maxf(size, 0.001)
	_interactable.prompt = "Put out the orrery" if lit else "Light the orrery"

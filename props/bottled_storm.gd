class_name BottledStorm
extends Node3D
## A flask with some lightning in it. The bolts follow a finger on the glass, it can be let go
## all at once, and only a real thunderstorm fills it up again.

const CHARGE_KEY: String = "storm_charge"
const LEAST: float = 0.12
## Loses this much a minute when it is full, and always less the emptier it is.
const LEAK: float = 0.02
const PER_LIGHTNING: float = 0.14
const LET_GO: float = 0.30
const REACH: Vector2 = Vector2(0.066, 0.066)
const PIXELS: float = 0.00042
const TEXT: String = "One thunderstorm, reduced. Shake before use has been crossed out."
const EMPTY_TEXT: String = "There is hardly any storm left in it. It could do with some weather."
const FULL_TEXT: String = "It is full, and lets everybody know."
const LET_GO_LINES: Array[String] = [
	"The room smells of metal and rain. Your hair takes a while to come down.",
	"A crack, a flash, and somewhere a spoon is magnetic now.",
	"All at once. The tower across the valley, if there were one, would have counted the seconds.",
]
const TOO_LITTLE: String = "A tired spark. It needs a thunderstorm to look up to."
const FED_LINE: String = "The flask on the shelf has caught some of that."

var charge: float = 0.6

var _finger: Vector2 = Vector2.ZERO
var _touched: float = 0.0
var _burst: float = 0.0
var _seconds: float = 0.0
var _let_go: int = 0
var _has_told: bool = false

@onready var _lean: LeanIn = $LeanIn
@onready var _bolts: ShaderMaterial = preload("res://props/curiosities/storm.tres")
@onready var _light: OmniLight3D = %StormLight
@onready var _hum: AudioStreamPlayer3D = %Hum
@onready var _crack: AudioStreamPlayer3D = %Crack


func _ready() -> void:
	charge = clampf(float(Progress.recall(CHARGE_KEY, charge)), LEAST, 1.0)
	Progress.saving.connect(func() -> void: Progress.remember(CHARGE_KEY, charge))
	_lean.entered.connect(_on_entered)
	_lean.looked.connect(_point)
	_lean.confirmed.connect(func() -> void: Party.room.ask(self, &"let_go"))
	Party.room.share(self, {&"let_go": []})
	Events.lightning_flashed.connect(_on_lightning)
	Events.tower_struck.connect(func() -> void: charge = 1.0)


func _process(delta: float) -> void:
	_seconds += delta
	charge = maxf(charge - LEAK * charge * delta / 60.0, LEAST)
	_burst *= exp(-3.4 * delta)
	_touched = move_toward(_touched, 1.0 if _lean.active else 0.0, delta * 2.5)
	_bolts.set_shader_parameter("charge", charge)
	_bolts.set_shader_parameter("finger", _finger)
	_bolts.set_shader_parameter("touched", _touched)
	_bolts.set_shader_parameter("burst", _burst)
	_bolts.set_shader_parameter("clock", _seconds)
	# Wavers like a candle in a draft rather than flickering.
	var wavering: float = 0.82 + 0.12 * sin(_seconds * 2.3) + 0.06 * sin(_seconds * 5.9)
	_light.light_energy = 0.42 * charge * wavering + 1.7 * _burst * Settings.flashing
	_hum.volume_db = linear_to_db(maxf(0.05, 0.10 + 0.30 * charge * (0.6 + 0.4 * _touched)))


func perform(_action: StringName, _args: Array, mine: bool) -> void:
	var is_enough: bool = charge > LEAST + 0.08
	_burst = clampf(charge, 0.15, 1.0)
	_crack.volume_db = -6.0 if is_enough else -20.0
	_crack.pitch_scale = randf_range(0.94, 1.06) if is_enough else 1.5
	_crack.play()
	charge = maxf(charge - LET_GO, LEAST)
	if not mine:
		return
	if is_enough:
		Events.lean_described.emit(LET_GO_LINES[_let_go % LET_GO_LINES.size()])
		_let_go += 1
		Events.happened.emit(&"storm_let_go")
	else:
		Events.lean_described.emit(TOO_LITTLE)


func drift() -> Dictionary:
	return {"charge": charge}


func follow(state: Dictionary) -> void:
	charge = clampf(float(state.get("charge", charge)), LEAST, 1.0)


## Every computer sees the same lightning, so nobody has to send this.
func _on_lightning(_direction: Vector3, strength: float) -> void:
	var before: float = charge
	charge = minf(charge + PER_LIGHTNING * clampf(strength, 0.3, 1.0), 1.0)
	_burst = maxf(_burst, 0.45)
	if before < 1.0 and charge >= 1.0:
		Events.happened.emit(&"storm_fed")
		if not _has_told:
			_has_told = true
			Events.remarked.emit(FED_LINE)


func _on_entered() -> void:
	_finger = Vector2(0.03, 0.03)
	Events.lean_described.emit(FULL_TEXT if charge > 0.95 else (EMPTY_TEXT if charge < 0.25 else TEXT))


## The finger stays on the glass.
func _point(motion: Vector2) -> void:
	_finger += Vector2(motion.x, -motion.y) * PIXELS * Settings.mouse_sensitivity
	var share: float = (_finger / REACH).length()
	if share > 1.0:
		_finger /= share

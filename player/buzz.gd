class_name Buzz
extends CanvasLayer
## Beer and joint effects: warmer light, softer focus and a lazy head sway.
## Each stacks toward a soft cap and wears off over a few minutes.

## However strong it got: this long after the last sip or hit it is gone.
const WEAR_OFF_SECONDS: float = 420.0
const SOBER_SECONDS: float = 2.0
const SWAY: Vector3 = Vector3(0.022, 0.026, 0.036)
## How much of the sway a trip adds at most.
const TRIP_SWAY: float = 0.9

@export var player: Player

var levels: Dictionary[StringName, float] = {&"beer": 0.0, &"joint": 0.0}

## How strong each was when it was last added to.
var _peaks: Dictionary[StringName, float] = {&"beer": 0.0, &"joint": 0.0}
var _shown: float = 0.0
var _sobering: bool = false
var _time: float = 0.0

@onready var _filter: ColorRect = %Filter
@onready var _material: ShaderMaterial = _filter.material


func _ready() -> void:
	_filter.hide()
	Events.buzz_added.connect(_on_buzz_added)
	Events.sober_requested.connect(func() -> void: _sobering = true)


func _process(delta: float) -> void:
	_time += delta
	for kind: StringName in levels:
		if levels[kind] <= 0.0:
			continue
		var fading: float = 1.0 / SOBER_SECONDS if _sobering else _peaks[kind] / WEAR_OFF_SECONDS
		levels[kind] = move_toward(levels[kind], 0.0, delta * fading)
		if levels[kind] <= 0.0:
			Events.buzz_worn_off.emit(kind)
	if _sobering and is_zero_approx(total()):
		_sobering = false
	# Effects creep in rather than snap on, but clear quickly.
	var rate: float = 4.0 if total() < _shown else 0.8
	_shown = lerpf(_shown, total(), 1.0 - exp(-rate * delta))
	_filter.visible = _shown > 0.005
	_material.set_shader_parameter("amount", _shown)
	_material.set_shader_parameter("haze", levels[&"joint"])
	var swaying: float = _shown + Trips.amount(&"sway") * TRIP_SWAY
	player.lean = SWAY * swaying * Settings.head_sway * Vector3(
			sin(_time * 0.53) + 0.4 * sin(_time * 1.13), sin(_time * 0.41 + 1.0), sin(_time * 0.37 + 2.0))


## How bloodshot the eyes are, from 0 to 1. One hit shows, a whole joint shows from across the room.
func redness() -> float:
	return 1.0 - exp(-8.0 * levels[&"joint"])


## Both effects combined, from 0 to 1.
func total() -> float:
	return 1.0 - (1.0 - levels[&"beer"]) * (1.0 - levels[&"joint"])


func _on_buzz_added(kind: StringName, amount: float) -> void:
	_sobering = false
	levels[kind] += (1.0 - levels[kind]) * amount
	_peaks[kind] = levels[kind]

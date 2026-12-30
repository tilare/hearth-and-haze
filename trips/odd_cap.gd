class_name OddCap
extends Node3D
## One mushroom that comes up during Wisecaps and is not like the others. It stands beside the
## neighbor's house, and a bite of it makes the wizard as small as whoever lives there; another one
## makes them large again. Everybody sees and eats their own.
## **A secret:** nothing announces it.

const MOMENT: StringName = &"odd_cap"
## Seconds into the trip. Early, since some only come for the train.
const SPROUTS_AT: float = 12.0
const SPROUT_SECONDS: float = 4.0
const BITE_SECONDS: float = 1.6
const SMALL_LINES: Array[String] = [
	"It tastes of keyholes. The ceiling leaves without moving.",
	"The footstool is a landmark now. Somebody ought to draw a map.",
]
const LARGE_LINES: Array[String] = [
	"The other side tastes of attics. The Wizard is upstairs of everything again.",
	"The furniture comes back down to a reasonable opinion of itself.",
]

## How far it has come up, from 0 to 1.
var grown: float = 0.0

var _bitten: float = 0.0
var _bites: int = 0

@onready var _interactable: Interactable = $Interactable
@onready var _model: Node3D = $Model
@onready var _sound: AudioStreamPlayer3D = $Sound


func _ready() -> void:
	_interactable.interacted.connect(_bite)
	_show()


func _process(delta: float) -> void:
	var goal: float = 1.0 if _is_due() else 0.0
	if grown == goal and grown == 0.0:
		return
	# The bell takes it away as fast as everything else.
	var pace: float = 2.5 if Trips.stage in [Trips.Stage.NONE, Trips.Stage.SOBERING] else 1.0
	grown = move_toward(grown, goal, delta * pace / SPROUT_SECONDS)
	_bitten = move_toward(_bitten, 0.0, delta / BITE_SECONDS)
	_show()


func _is_due() -> bool:
	if not Trips.current or Trips.current.id != Trips.SHRINKING or Trips.stage == Trips.Stage.SOBERING:
		return false
	return Trips.seconds_in() > SPROUTS_AT and not Trips.is_growing_back()


func _show() -> void:
	visible = grown > 0.01
	_interactable.enabled = grown > 0.8 and Trips.current != null
	var up: float = smoothstep(0.0, 1.0, grown)
	var squash: float = sin(_bitten * PI) * 0.22
	_model.scale = Vector3(up * (1.0 + squash * 0.5), up * (1.0 - squash), up * (1.0 + squash * 0.5)) + Vector3.ONE * 0.001


func _bite() -> void:
	_bitten = 1.0
	_sound.play()
	Trips.small = not Trips.small
	Events.remarked.emit((SMALL_LINES if Trips.small else LARGE_LINES)[_bites / 2 % SMALL_LINES.size()])
	_bites += 1
	if Trips.small:
		Events.happened.emit(MOMENT)

class_name TripHalo
extends RefCounted
## Lights bloom further than they should. Every Environment one looks through has one of these:
## the room (room/room_environment.gd) and the club (props/mouse_club.gd).

const EFFECT: StringName = &"halo"
## At full strength, on top of what the Environment has anyway.
const INTENSITY: float = 0.78
const BLOOM: float = 0.035
const THRESHOLD: float = -0.22
## The widest rings of light, which are off as a rule.
const WIDE_LEVELS: Array[int] = [5, 6]
const WIDTH: float = 0.9
## How much the music moves them.
const SWELL: float = 0.22

var _air: Environment
var _intensity: float
var _bloom: float
var _threshold: float
var _wide: Array[float] = []
var _applied: float = 0.0


func _init(air: Environment) -> void:
	_air = air
	_intensity = air.glow_intensity
	_bloom = air.glow_bloom
	_threshold = air.glow_hdr_threshold
	for level: int in WIDE_LEVELS:
		_wide.append(air.get_glow_level(level))


## `limit` holds it back where everything is bright already.
func update(limit: float = 1.0) -> void:
	# Well to be seen between the waves already.
	var amount: float = pow(Trips.amount(EFFECT), 0.6) * limit
	if amount <= 0.0 and _applied <= 0.0:
		return
	_applied = amount
	var now: float = amount * (1.0 + SWELL * (MusicPulse.swell - 0.5)) if amount > 0.0 else 0.0
	_air.glow_intensity = _intensity + INTENSITY * now
	_air.glow_bloom = _bloom + BLOOM * now
	_air.glow_hdr_threshold = _threshold + THRESHOLD * amount
	for index: int in WIDE_LEVELS.size():
		_air.set_glow_level(WIDE_LEVELS[index], lerpf(_wide[index], maxf(_wide[index], WIDTH), amount))

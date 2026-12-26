extends FishHabit
## The storm eel: winds around the drowned tower, and lights up with every flash outside.

const CIRCLE: float = 0.225
const REST: float = 0.22
const FADE_SECONDS: float = 1.6

var _angle: float = 0.0
var _turn: float = 1.0
var _height: float = 0.0
var _flash: float = 0.0
var _charge: float = 0.0
var _sparks: FishTrail


func begin() -> void:
	_sparks = FishTrail.make(FishTrail.Kind.SPARKS, fish)
	Events.lightning_flashed.connect(_on_lightning)


func think(delta: float) -> void:
	# Rises softly and fades slowly, as all light here.
	_flash = move_toward(_flash, _charge, delta * 5.0)
	_charge = maxf(_charge - delta / FADE_SECONDS, 0.0)
	fish.glow = REST + 0.05 * sin(Time.get_ticks_msec() * 0.003) + _flash * Settings.flashing * 1.6
	_sparks.amount_ratio = clampf(_flash, 0.02, 1.0)
	fish.haste = 1.0 + _flash


func idea() -> Vector3:
	var out: Vector3 = fish.position - Fish.TOWER
	_angle = atan2(out.z, out.x) + 0.75 * _turn
	_height += randf_range(-0.05, 0.05)
	_height = clampf(_height, -0.17, 0.14)
	if randf() < 0.03:
		_turn = -_turn
	return Fish.TOWER + Vector3(cos(_angle) * CIRCLE, _height, sin(_angle) * CIRCLE)


func _on_lightning(_direction: Vector3, strength: float) -> void:
	_charge = clampf(strength, 0.4, 1.0)

class_name WindowDrops
extends MeshInstance3D
## The rain outside, on the glass of a window: as heavy as it falls out there, and pushed the same way
## by the wind. Lingers a while after the rain stops.

const WET_SECONDS: float = 6.0
const DRY_SECONDS: float = 25.0
## The wind over the valley for a strength of 1, as rain and leaves take it.
const WIND_WAY: Vector3 = Vector3(1.1, 0.0, -0.25)
const LEAN: float = 0.16
const MOST_LEAN: float = 0.5
## How fast drops run in the lightest rain and in the heaviest.
const PACE: Vector2 = Vector2(0.55, 1.9)

var _amount: float = 0.0
var _seconds: float = 0.0
var _material: ShaderMaterial


func _ready() -> void:
	# Each window faces the wind in its own way.
	_material = material_override.duplicate()
	material_override = _material
	Events.slow_changes_skipped.connect(func() -> void: _amount = Climate.seen_air.rain)


func _process(delta: float) -> void:
	var target: float = Climate.seen_air.rain
	_amount = move_toward(_amount, target, delta / (WET_SECONDS if target > _amount else DRY_SECONDS))
	visible = _amount > 0.0
	if not visible:
		return
	_seconds = fposmod(_seconds + delta * lerpf(PACE.x, PACE.y, _amount * lerpf(0.7, 1.0, Climate.gust)), 4000.0)
	_material.set_shader_parameter("amount", _amount)
	_material.set_shader_parameter("seconds", _seconds)
	_material.set_shader_parameter("slant", slant())


## Seen from inside, how far to the right for every meter down.
func slant() -> float:
	var blown: float = (WIND_WAY * Climate.seen_air.wind).dot(global_basis.x.normalized())
	return clampf(blown * LEAN, -MOST_LEAN, MOST_LEAN)

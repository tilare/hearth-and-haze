class_name WindowFrost
extends MeshInstance3D
## Frost creeps over the glass while the fire is out and melts once it is lit.
## In cold weather some of it stays regardless.

const FREEZE_SECONDS: float = 55.0
const MELT_SECONDS: float = 18.0
## Frost that the coldest weather keeps on the glass beside a lit fire.
const COLD_FROST: float = 0.45

## Whoever drinks this keeps the glass clear, fire or no fire.
const WARMING: StringName = &"tea:hearthroot"

## How frozen the window is, from 0 to 1.
var frost: float = 0.0:
	set(value):
		frost = clampf(value, 0.0, 1.0)
		visible = frost > 0.0
		_material.set_shader_parameter("frost", frost)

var _fire_lit: bool = true

@onready var _material: ShaderMaterial = material_override


func _ready() -> void:
	frost = float(Progress.recall("frost", 0.0))
	Progress.saving.connect(func() -> void: Progress.remember("frost", frost))
	Events.fire_changed.connect(func(lit: bool) -> void: _fire_lit = lit)
	Events.slow_changes_skipped.connect(func() -> void: frost = _target())


func _process(delta: float) -> void:
	var target: float = _target()
	if frost == target:
		return
	frost = move_toward(frost, target, delta / (FREEZE_SECONDS if target > frost else MELT_SECONDS))


func _target() -> float:
	if Codex.holds(WARMING):
		return 0.0
	return Climate.air.cold * COLD_FROST if _fire_lit else 1.0

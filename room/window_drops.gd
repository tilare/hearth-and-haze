class_name WindowDrops
extends MeshInstance3D
## Rain on the outside of the glass. Lingers a while after the rain stops.

const WET_SECONDS: float = 6.0
const DRY_SECONDS: float = 25.0

var _amount: float = 0.0

@onready var _material: ShaderMaterial = material_override


func _ready() -> void:
	Events.slow_changes_skipped.connect(func() -> void: _amount = Climate.seen_air.rain)


func _process(delta: float) -> void:
	var target: float = Climate.seen_air.rain
	_amount = move_toward(_amount, target, delta / (WET_SECONDS if target > _amount else DRY_SECONDS))
	visible = _amount > 0.0
	_material.set_shader_parameter("amount", _amount)

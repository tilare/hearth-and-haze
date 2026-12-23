class_name TripLens
extends CanvasLayer
## What a trip does to the eyes: color, softness, a slow warp and light trails.

@export var camera: Camera3D

var _trails: TripTrails = TripTrails.new()

@onready var _filter: ColorRect = %TripFilter
@onready var _material: ShaderMaterial = _filter.material


func _ready() -> void:
	hide()
	var compositor: Compositor = Compositor.new()
	compositor.compositor_effects = [_trails]
	camera.compositor = compositor


func _process(delta: float) -> void:
	_trails.enabled = Trips.amount(&"trails") > 0.01
	_trails.strength = Trips.amount(&"trails")
	_trails.frame_seconds = delta
	visible = Trips.is_active()
	if not visible:
		return
	var level: float = Trips.strength * Settings.trip_intensity
	_material.set_shader_parameter("tint", Color.WHITE.lerp(Trips.current.tint, level))
	_material.set_shader_parameter("softness", Trips.amount(&"softness"))
	_material.set_shader_parameter("color_shift", Trips.amount(&"color_shift"))
	_material.set_shader_parameter("warp", Trips.amount(&"warp"))
	# The room folds in on itself just before it opens.
	_material.set_shader_parameter("fold", smoothstep(0.08, 0.5, Trips.amount(&"breakthrough")))
	_material.set_shader_parameter("afterglow", Trips.afterglow * Settings.trip_intensity)

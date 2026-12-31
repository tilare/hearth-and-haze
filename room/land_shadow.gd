class_name LandShadow
extends Node
## Shadows of hills, trees and houses on the whole valley, for next to nothing: a map of how high every
## place is shaded, drawn anew only when sun or moon have moved on. Materials read it through
## room/land.gdshaderinc. What stands where comes from assets/land/, written by dev/land.sh.

const GROUP: StringName = &"land_shadow"
const SIZE: int = 1024
const SMALL: int = 512
## Half the width of the land the maps cover, also in room/land.gdshaderinc.
const HALF: float = 420.0
## The mountains have a map of their own, wider and coarser. Also in room/land.gdshaderinc.
const RANGE_HALF: float = 1320.0
const RANGE_SIZE: int = 1024
const TALLEST: float = 330.0
## The light has to turn this far, in degrees, before the map is drawn anew.
const STEP: float = 0.12
## Lower light would throw shadows without end.
const LEAST_CLIMB: float = 0.09

@export var tops: Image
@export var paint: Image
@export var range_tops: Image

## Where the light comes from now, and how strong its shadows are.
var light_from: Vector3 = Vector3.UP
var strength: float = 0.0

var _drawn: Vector3 = Vector3.ZERO
var _view: SubViewport
var _range_view: SubViewport
var _material: ShaderMaterial = ShaderMaterial.new()
var _range_material: ShaderMaterial = ShaderMaterial.new()
## Global textures are only borrowed by the shaders, so they have to live here.
var _paint_texture: ImageTexture


func _ready() -> void:
	add_to_group(GROUP)
	_paint_texture = ImageTexture.create_from_image(paint)
	_view = _make_map(_material, tops, HALF)
	_range_view = _make_map(_range_material, range_tops, RANGE_HALF)
	_range_material.set_shader_parameter("stride", RANGE_HALF / HALF)
	_range_material.set_shader_parameter("tallest", TALLEST)
	_range_material.set_shader_parameter("with_tower", false)
	_resize()
	Settings.quality_changed.connect(_resize)
	RenderingServer.global_shader_parameter_set(&"land_paint", _paint_texture.get_rid())
	RenderingServer.global_shader_parameter_set(&"land_shadow", _view.get_texture().get_rid())
	RenderingServer.global_shader_parameter_set(&"range_shadow", _range_view.get_texture().get_rid())


func _make_map(material: ShaderMaterial, heights: Image, half: float) -> SubViewport:
	material.shader = preload("res://room/land_shadow.gdshader")
	material.set_shader_parameter("tops", ImageTexture.create_from_image(heights))
	material.set_shader_parameter("half_width", half)
	var view: SubViewport = SubViewport.new()
	view.disable_3d = true
	view.use_hdr_2d = true
	view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	var sheet: ColorRect = ColorRect.new()
	sheet.material = material
	sheet.set_anchors_preset(Control.PRESET_FULL_RECT)
	view.add_child(sheet)
	add_child(view)
	return view


## `toward` points to the light, `amount` is how strong its shadows are, `clouds` how far theirs have
## drifted and how strong they are.
func cast(toward: Vector3, amount: float, color: Color, clouds: Vector3) -> void:
	light_from = toward
	strength = amount
	RenderingServer.global_shader_parameter_set(&"land_shade", Vector4(color.r, color.g, color.b, amount))
	RenderingServer.global_shader_parameter_set(&"land_clouds", Vector4(clouds.x, clouds.y, clouds.z, 0.0))
	var is_same: bool = _drawn != Vector3.ZERO and rad_to_deg(toward.angle_to(_drawn)) < STEP
	if amount <= 0.0 or is_same:
		return
	_drawn = toward
	var flat: Vector2 = Vector2(toward.x, toward.z)
	for material: ShaderMaterial in [_material, _range_material]:
		material.set_shader_parameter("toward", flat.normalized())
		material.set_shader_parameter("climb", maxf(toward.y / maxf(flat.length(), 0.001), LEAST_CLIMB))
	for view: SubViewport in [_view, _range_view]:
		view.render_target_update_mode = SubViewport.UPDATE_ONCE


## Height of the ground at a place, in the room's own measure.
func ground_at(place: Vector3) -> float:
	var at: Vector2 = (Vector2(place.x, place.z) / (2.0 * HALF) + Vector2(0.5, 0.5)) * float(tops.get_width()) - Vector2(0.5, 0.5)
	var corner: Vector2i = Vector2i(at.floor()).clampi(0, tops.get_width() - 2)
	var part: Vector2 = (at - Vector2(corner)).clampf(0.0, 1.0)
	var near: float = lerpf(tops.get_pixelv(corner).g, tops.get_pixelv(corner + Vector2i.RIGHT).g, part.x)
	var far: float = lerpf(tops.get_pixelv(corner + Vector2i.DOWN).g, tops.get_pixelv(corner + Vector2i.ONE).g, part.x)
	return lerpf(near, far, part.y) - 70.0


func _resize() -> void:
	var size: int = SMALL if Settings.shadows == 0 else SIZE
	_view.size = Vector2i(size, size)
	_range_view.size = _view.size.min(Vector2i(RANGE_SIZE, RANGE_SIZE))
	_drawn = Vector3.ZERO

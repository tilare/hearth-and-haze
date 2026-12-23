class_name WizardClothes
extends RefCounted
## The materials of the wizard, one set for the whole game: whatever is worn or happens to
## it shows on the reflection and on the arms the player sees. Clothes that nobody wears
## yet, as in the wardrobe, have a set of their own.

const CLOTH: Shader = preload("res://player/wizard/wizard_cloth.gdshader")
const EYE: Shader = preload("res://player/wizard/wizard_eye.gdshader")
const FIRST_OUTFIT: WizardOutfit = preload("res://player/wizard/outfits/plum.tres")
const EYES: StringName = &"eye"
const PARTS: Array[StringName] = [
	&"robe", &"lining", &"trim", &"cape_trim", &"cuff_trim", &"hat", &"hat_lining", &"hat_band",
	&"gold", &"skin", &"beard", &"boot", &"sole", &"stocking", &"mouth", &"cord", &"eye",
]
## The stripes are the fifth pattern of the shader.
const STRIPES: int = 4
## How much of each part turns to toad, and to night. Everything else is cloth.
const SHARES: Dictionary[StringName, Vector2] = {
	&"skin": Vector2(0.95, 0.0), &"mouth": Vector2(0.3, 0.0), &"beard": Vector2(0.3, 0.85),
	&"gold": Vector2(0.0, 0.25), &"cord": Vector2(0.0, 0.25), &"boot": Vector2(0.1, 0.7), &"sole": Vector2(0.1, 0.7),
}
const CLOTH_SHARE: Vector2 = Vector2(0.12, 1.0)

static var worn: WizardOutfit

static var _materials: Dictionary[StringName, ShaderMaterial] = {}


## Gives every surface of a model the material of its part, by the name it has in the file.
## Without a set of its own it wears what the wizard wears.
static func dress(mesh: MeshInstance3D, own: Dictionary[StringName, ShaderMaterial] = {}) -> void:
	_prepare()
	var from: Dictionary[StringName, ShaderMaterial] = own if not own.is_empty() else _materials
	for surface: int in mesh.mesh.get_surface_count():
		var part: StringName = StringName(mesh.mesh.surface_get_material(surface).resource_name)
		mesh.set_surface_override_material(surface, from[part])


static func wear(outfit: WizardOutfit) -> void:
	worn = outfit
	_prepare()
	color(_materials, outfit)


static func color(own: Dictionary[StringName, ShaderMaterial], outfit: WizardOutfit) -> void:
	for part: StringName in own:
		_color(part, own[part], outfit)


static func material(part: StringName) -> ShaderMaterial:
	_prepare()
	return _materials[part]


static func show_trip(faces: float, cosmos: float, red: float, own: Dictionary[StringName, ShaderMaterial] = {}) -> void:
	_prepare()
	var on: Dictionary[StringName, ShaderMaterial] = own if not own.is_empty() else _materials
	for part: StringName in on:
		on[part].set_shader_parameter("toad", faces)
	on[EYES].set_shader_parameter("glow", cosmos)
	on[EYES].set_shader_parameter("red", red)


static func _prepare() -> void:
	if not _materials.is_empty():
		return
	if not worn:
		worn = FIRST_OUTFIT
	_materials = new_set(worn)


static func new_set(outfit: WizardOutfit) -> Dictionary[StringName, ShaderMaterial]:
	var made_set: Dictionary[StringName, ShaderMaterial] = {}
	for part: StringName in PARTS:
		var made: ShaderMaterial = ShaderMaterial.new()
		made.shader = EYE if part == EYES else CLOTH
		if part != EYES:
			var shares: Vector2 = SHARES.get(part, CLOTH_SHARE)
			made.set_shader_parameter("toad_share", shares.x)
			made.set_shader_parameter("night_share", shares.y)
		made_set[part] = made
	color(made_set, outfit)
	return made_set


static func _color(part: StringName, made: ShaderMaterial, outfit: WizardOutfit) -> void:
	match part:
		&"eye":
			made.set_shader_parameter("iris", outfit.eyes)
		&"robe":
			_dye(made, outfit.robe, outfit.robe_folds)
		&"lining":
			_dye(made, outfit.lining, outfit.lining.darkened(0.5))
		&"trim", &"cape_trim", &"cuff_trim":
			_dye(made, outfit.robe_band, outfit.robe_band.darkened(0.5), outfit.robe_thread, outfit.robe_pattern)
		&"hat":
			_dye(made, outfit.hat, outfit.hat_folds)
		&"hat_lining":
			_dye(made, outfit.lining, outfit.lining.darkened(0.5))
		&"hat_band":
			_dye(made, outfit.hat_band, outfit.hat_band.darkened(0.5), outfit.hat_thread, outfit.hat_pattern)
		&"gold":
			_dye(made, outfit.gold, outfit.gold.darkened(0.45))
			made.set_shader_parameter("roughness", 0.45)
		&"cord":
			_dye(made, outfit.cord, outfit.cord.darkened(0.45))
			made.set_shader_parameter("roughness", 0.5)
		&"stocking":
			_dye(made, outfit.stockings, outfit.stockings.darkened(0.5), outfit.stripes, STRIPES)
			if not outfit.striped:
				made.set_shader_parameter("thread", outfit.stockings)
		&"boot":
			_dye(made, outfit.boots, outfit.boots.darkened(0.6))
			made.set_shader_parameter("roughness", 0.7)
		&"sole":
			_dye(made, outfit.soles, outfit.soles.darkened(0.5))
		&"beard":
			_dye(made, outfit.beard, outfit.beard.lerp(Color("5a4a58"), 0.6))
		&"skin":
			_dye(made, outfit.skin, outfit.skin.lerp(Color("6a2a24"), 0.6))
			made.set_shader_parameter("roughness", 0.62)
			made.set_shader_parameter("softness", 0.25)
		&"mouth":
			_dye(made, Color("2a0c18"), Color("12040a"))


static func _dye(made: ShaderMaterial, color: Color, folds: Color, thread: Color = color, pattern: int = 0) -> void:
	made.set_shader_parameter("albedo", color)
	made.set_shader_parameter("depth_color", folds)
	made.set_shader_parameter("thread", thread)
	made.set_shader_parameter("pattern", pattern)

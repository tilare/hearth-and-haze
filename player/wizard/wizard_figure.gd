class_name WizardFigure
extends Node3D
## The slim wizard: one skeleton, and a mesh for every robe, pair of boots and trinket, of which
## only what is worn is shown. Made by dev/wizard56/make.py. It faces -Z.

const CLOTH: Shader = preload("res://player/wizard/wizard_figure.gdshader")
const EYE: Shader = preload("res://player/wizard/wizard_eye.gdshader")
## From the floor to the eyes.
const EYE_HEIGHT: float = 1.6
## The colors of the outfit, in the order of IDS in make.py: color, roughness, metal, sheen of
## cloth, light of its own.
const DYES: Array[Array] = [
	["robe", "6a3a96", 0.88, 0.0, 1.0, 0.0], ["trim", "43215f", 0.88, 0.0, 1.0, 0.0],
	["lining", "32184f", 0.9, 0.0, 0.6, 0.0], ["deep", "3d1f5c", 0.88, 0.0, 1.0, 0.0],
	["mid", "54307c", 0.88, 0.0, 1.0, 0.0], ["cream", "c9b083", 0.9, 0.0, 0.5, 0.0],
	["amber", "b8762c", 0.88, 0.0, 0.7, 0.0], ["night", "1f2750", 0.9, 0.0, 0.5, 0.0],
	["pants", "3b2c52", 0.9, 0.0, 0.8, 0.0], ["sock", "4a3766", 0.9, 0.0, 0.8, 0.0],
	["sock2", "d9a14a", 0.9, 0.0, 0.5, 0.0], ["boot", "7d4a2b", 0.62, 0.0, 0.0, 0.0],
	["sole", "402616", 0.75, 0.0, 0.0, 0.0], ["leather", "6b3d22", 0.62, 0.0, 0.0, 0.0],
	["gold", "e0a23c", 0.4, 0.55, 0.0, 0.0], ["starlight", "f4cf7a", 0.5, 0.0, 0.0, 0.9],
	["hat", "653691", 0.88, 0.0, 1.0, 0.0], ["hat_trim", "43215f", 0.88, 0.0, 1.0, 0.0],
	["hat_lining", "32184f", 0.9, 0.0, 0.6, 0.0], ["skin", "d99a70", 0.55, 0.0, 0.0, 0.0],
	["hair", "efe8dc", 0.68, 0.0, 0.25, 0.0], ["dark", "1d0c14", 0.8, 0.0, 0.0, 0.0],
	["wood", "6f4a2e", 0.7, 0.0, 0.0, 0.0], ["teal", "4fb3a5", 0.15, 0.0, 0.0, 0.25],
	["red", "a34a3a", 0.45, 0.0, 0.0, 0.0], ["tongue", "b0525a", 0.4, 0.0, 0.0, 0.0],
	["bone", "efe8dc", 0.6, 0.0, 0.0, 0.0], ["glass", "9fc4c4", 0.12, 0.0, 0.0, 0.05],
	["lip", "b8644e", 0.45, 0.0, 0.0, 0.0],
]
## What goes with each robe.
const ROBES: Dictionary[StringName, Array] = {
	&"Panel": ["Legs_stockings", "Boots_point"], &"Coat": ["Legs_trousers", "Boots_round"],
	&"Walk": ["Legs_trousers", "Boots_round"], &"Night": ["Legs_stockings", "Boots_point"],
}
const TRINKETS: Array[StringName] = [&"Moon", &"Star", &"Bell", &"Crystal", &"Mushroom"]

@export var robe: StringName = &"Panel":
	set(value):
		robe = value
		_dress()
@export var trinket: StringName = &"Moon":
	set(value):
		trinket = value
		_dress()

## The robe the player wears.
static var worn: StringName = &"Panel"
static var _own: ShaderMaterial

var cloth: ShaderMaterial = new_cloth()
var eyes: ShaderMaterial = ShaderMaterial.new()
var skeleton: Skeleton3D

var _parts: Dictionary[String, MeshInstance3D] = {}


func _ready() -> void:
	skeleton = $Model.find_children("*", "Skeleton3D", true, false)[0]
	eyes.shader = EYE
	eyes.set_shader_parameter("iris", Color("f0a01e"))
	eyes.set_shader_parameter("iris_reach", 0.235)
	eyes.set_shader_parameter("pupil_reach", 0.118)
	for found: Node in $Model.find_children("*", "MeshInstance3D", true, false):
		var part: MeshInstance3D = found as MeshInstance3D
		part.material_override = eyes if part.name == "Eyes" else cloth
		part.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		_parts[String(part.name)] = part
	_dress()


## A material in the colors of the outfit.
static func new_cloth() -> ShaderMaterial:
	var made: ShaderMaterial = ShaderMaterial.new()
	var colors: PackedColorArray = []
	var nature: PackedVector4Array = []
	for dye: Array in DYES:
		colors.append(Color(dye[1] as String))
		nature.append(Vector4(dye[2] as float, dye[3] as float, dye[4] as float, dye[5] as float))
	made.shader = CLOTH
	made.set_shader_parameter("colors", colors)
	made.set_shader_parameter("nature", nature)
	return made


## The one that everything the player wears shares.
static func own_cloth() -> ShaderMaterial:
	if not _own:
		_own = new_cloth()
	return _own


func _dress() -> void:
	if _parts.is_empty():
		return
	var shown: PackedStringArray = ["Body", "Eyes"]
	shown.append("Robe_" + String(robe))
	shown.append("Trinket_" + String(trinket))
	shown.append_array(PackedStringArray(ROBES[robe]))
	for part: String in _parts:
		_parts[part].visible = shown.has(part)

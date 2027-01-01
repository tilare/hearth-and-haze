class_name WizardFigure
extends Node3D
## The slim wizard: one skeleton, and a mesh for every robe, pair of boots and trinket, of which
## only what is worn is shown. Made by dev/wizard56/make.py. It faces -Z.

const CLOTH: Shader = preload("res://player/wizard/wizard_figure.gdshader")
const EYE: Shader = preload("res://player/wizard/wizard_eye.gdshader")
## For the hands before the player's eyes.
const SKIN: Texture2D = preload("res://player/wizard/skin.png")
const SKIN_TINT: Texture2D = preload("res://player/wizard/tint.png")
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
## What the legs wear below each robe.
const LEGS: Dictionary[StringName, String] = {
	&"Panel": "Legs_stockings", &"Coat": "Legs_trousers", &"Walk": "Legs_trousers", &"Night": "Legs_stockings",
	&"Swim": "Legs_bare",
}
## In these no boots are worn.
const BAREFOOT: Array[StringName] = [&"Swim"]
const TRINKETS: Array[StringName] = [&"Moon", &"Star", &"Bell", &"Crystal", &"Mushroom"]
const BOOTS: Array[StringName] = [&"point", &"round"]
## What is left out of clothes that nobody wears: in the head and hands, and in the robes.
const FLESH: Array[StringName] = [&"skin", &"hair", &"dark", &"lip", &"tongue", &"bone"]
const BEARD: Array[StringName] = [&"hair"]
## Everybody in here is told when the player puts something on.
const OWN_ARMS: StringName = &"own_arms"
## How much of each color turns to toad, and to night. Everything else is cloth.
const SHARES: Dictionary[StringName, Vector2] = {
	&"skin": Vector2(0.95, 0.0), &"lip": Vector2(0.6, 0.0), &"hair": Vector2(0.3, 0.85), &"tongue": Vector2.ZERO,
	&"dark": Vector2.ZERO, &"bone": Vector2.ZERO, &"glass": Vector2.ZERO, &"teal": Vector2.ZERO, &"red": Vector2.ZERO,
	&"starlight": Vector2.ZERO, &"gold": Vector2(0.0, 0.2), &"leather": Vector2(0.1, 0.5), &"wood": Vector2(0.1, 0.5),
	&"boot": Vector2(0.1, 0.7), &"sole": Vector2(0.1, 0.7),
}
const CLOTH_SHARE: Vector2 = Vector2(0.12, 1.0)
## Seen only by the mirror.
const MIRROR_LAYERS: int = 32

@export var robe: StringName = &"Panel":
	set(value):
		robe = value
		_dress()
@export var trinket: StringName = &"Moon":
	set(value):
		trinket = value
		_dress()

@export var boots: StringName = &"point":
	set(value):
		boots = value
		_dress()
## Clothes with nobody in them, as in the wardrobe.
@export var is_empty: bool = false
## The player's own likeness: always in what the player wears, and only for the mirror.
@export var is_own: bool = false
## Without the robe one sees the legs.
var has_robe: bool = true:
	set(value):
		has_robe = value
		_dress()

## The robe the player wears.
static var worn: StringName = &"Panel"
static var _own: ShaderMaterial
static var _own_clothes: Array[WizardClothing] = []

var cloth: ShaderMaterial = new_cloth()
var eyes: ShaderMaterial = ShaderMaterial.new()
var skeleton: Skeleton3D

var _parts: Dictionary[String, MeshInstance3D] = {}
## Hat and hands have a material of their own if nobody is in them.
var _head: ShaderMaterial
var _lap: float = 0.0
var _rests: Vector4
var _eye_bone: int = -1
var third_eye: float = 0.0


func _ready() -> void:
	if is_own:
		cloth = own_cloth()
		add_to_group(OWN_ARMS)
	skeleton = $Model.find_children("*", "Skeleton3D", true, false)[0]
	eyes.shader = EYE
	eyes.set_shader_parameter("iris", Color("f0a01e"))
	eyes.set_shader_parameter("iris_reach", 0.235)
	eyes.set_shader_parameter("pupil_reach", 0.118)
	for found: Node in $Model.find_children("*", "MeshInstance3D", true, false):
		var part: MeshInstance3D = found as MeshInstance3D
		part.material_override = eyes if part.name == "Eyes" else cloth
		if is_empty and part.name == "Body":
			_head = new_cloth()
			_leave_out(_head, FLESH)
			_head.set_shader_parameter("tucked", true)
			part.material_override = _head
		part.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		_parts[String(part.name)] = part
	if is_empty:
		_leave_out(cloth, BEARD)
	if is_own:
		for part: String in _parts:
			_parts[part].layers = MIRROR_LAYERS
			_parts[part].cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for part: String in _parts:
		_parts[part].set_instance_shader_parameter("swell", 1.0)
	_eye_bone = skeleton.find_bone("hat_eye")
	open_third_eye(0.0)
	_dress()
	if is_own:
		dress()


## Whoever is told that the player has put something on.
func dress() -> void:
	if not _own_clothes.is_empty():
		wear(_own_clothes)


## What trips and smoke do to somebody, from 0 to 1. The night on the robe comes by itself. `stars` are those
## in the eyes of whoever took Star Tincture, `bliss` opens the pupils of whoever took a Bliss Bomb.
func show_state(faces: float, cosmos: float, red: float, stars: float = 0.0, bliss: float = 0.0) -> void:
	# The mirror never shows more than about half of it: beyond that, the breakthrough hides everything.
	cloth.set_shader_parameter("toad", smoothstep(0.05, 0.6, faces))
	eyes.set_shader_parameter("toad", faces)
	eyes.set_shader_parameter("glow", cosmos)
	eyes.set_shader_parameter("red", red)
	eyes.set_shader_parameter("stars", stars)
	eyes.set_shader_parameter("wide", smoothstep(0.0, 0.5, bliss))


## On the hat, from 0 (nothing there) to 1.
func open_third_eye(share: float) -> void:
	third_eye = share
	# It opens like a slit.
	skeleton.set_bone_pose_scale(_eye_bone, Vector3(minf(share * 4.0, 1.0), minf(share * 4.0, 1.0), minf(share * 4.0, 1.0)).max(Vector3.ONE * 0.001) * Vector3(1.0, 1.0, maxf(share, 0.001)))


## Drawn out of light, from 0 (nobody) to 1 (all there).
func arrive(share: float) -> void:
	cloth.set_shader_parameter("arrived", share)
	eyes.set_shader_parameter("arrived", share)


## Cloth lies flat on a seat of that height, between two places along the way he looks. See WizardMotion.
func rest_on(height: float, from: float, to: float, share: float) -> void:
	var rests: Vector4 = Vector4(height, from, to, share)
	if rests.is_equal_approx(_rests) or (share <= 0.0 and _rests.w <= 0.0):
		return
	_rests = rests
	for part: String in _parts:
		if part != "Eyes":
			_parts[part].set_instance_shader_parameter("rests", rests)


## Lays the robe over folded legs, `crossed` if they are crossed on the floor. See WizardDrape.folded_legs().
func lay_over(legs: PackedVector4Array, share: float, crossed: float) -> void:
	if share <= 0.0 and _lap <= 0.0:
		return
	_lap = share
	cloth.set_shader_parameter("lap", share)
	cloth.set_shader_parameter("tucks", crossed)
	cloth.set_shader_parameter("folded", legs)


## Puts on one of each slot.
func wear(clothes: Array[WizardClothing]) -> void:
	robe = clothes[WizardClothing.Slot.ROBE].part
	trinket = clothes[WizardClothing.Slot.TRINKET].part
	boots = clothes[WizardClothing.Slot.BOOTS].part
	color(cloth, clothes)
	if _head:
		color(_head, clothes)


## What the player has on, as far as they can see it themselves.
static func wear_own(clothes: Array[WizardClothing], tree: SceneTree) -> void:
	worn = clothes[WizardClothing.Slot.ROBE].part
	_own_clothes = clothes
	color(own_cloth(), clothes)
	tree.call_group(OWN_ARMS, &"dress")


## Puts what the player wears on somebody else.
static func dress_like_own(other: WizardFigure) -> void:
	if not _own_clothes.is_empty():
		other.wear(_own_clothes)


static func color(made: ShaderMaterial, clothes: Array[WizardClothing]) -> void:
	for each: WizardClothing in clothes:
		dye(made, each.dyes)


static func dye(made: ShaderMaterial, dyes: Dictionary[StringName, Color]) -> void:
	var colors: PackedColorArray = made.get_shader_parameter("colors")
	for each: StringName in dyes:
		colors[_index_of(each)] = dyes[each]
	made.set_shader_parameter("colors", colors)


static func _index_of(dye: StringName) -> int:
	for index: int in DYES.size():
		if DYES[index][0] == dye:
			return index
	push_error("No dye is called %s" % dye)
	return 0


## Less than no light of its own means that the shader leaves it out.
static func _leave_out(made: ShaderMaterial, dyes: Array[StringName]) -> void:
	var nature: PackedVector4Array = made.get_shader_parameter("nature")
	for dye: StringName in dyes:
		nature[_index_of(dye)].w = -1.0
	made.set_shader_parameter("nature", nature)


## A material in the colors of the outfit.
static func new_cloth() -> ShaderMaterial:
	var made: ShaderMaterial = ShaderMaterial.new()
	var colors: PackedColorArray = []
	var nature: PackedVector4Array = []
	var shares: PackedVector2Array = []
	for dye: Array in DYES:
		shares.append(SHARES.get(StringName(dye[0] as String), CLOTH_SHARE))
		colors.append(Color(dye[1] as String))
		nature.append(Vector4(dye[2] as float, dye[3] as float, dye[4] as float, dye[5] as float))
	made.shader = CLOTH
	made.set_shader_parameter("colors", colors)
	made.set_shader_parameter("nature", nature)
	made.set_shader_parameter("shares", shares)
	return made


## The one that everything the player wears shares.
static func own_cloth() -> ShaderMaterial:
	if not _own:
		_own = new_cloth()
		_own.set_shader_parameter("skin", SKIN)
		_own.set_shader_parameter("skin_tint", SKIN_TINT)
	return _own


func _dress() -> void:
	if _parts.is_empty():
		return
	var shown: PackedStringArray = ["Body", LEGS[robe]]
	if not is_empty:
		shown.append("Eyes")
	if has_robe:
		shown.append("Robe_" + String(robe))
	shown.append("Trinket_" + String(trinket))
	if robe not in BAREFOOT:
		shown.append("Boots_" + String(boots))
	for part: String in _parts:
		_parts[part].visible = shown.has(part)

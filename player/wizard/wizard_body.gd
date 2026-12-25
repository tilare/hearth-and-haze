class_name WizardBody
extends Node3D
## The wizard as a figure: model, clips, clothes, face and swinging cloth. It faces -Z.
## Whoever uses it sets `pose` and `play`; the reflection in the mirror does.
## The model is made by dev/wizard28/make.py on a skeleton and clips by KayKit.

## Seen only by the mirror.
const LAYERS: int = 32
## From the floor to the eyes.
const EYE_HEIGHT: float = 1.554
const BLEND: float = 0.35
## Breath on a trip: how much the body swells.
const SWELL: float = 0.5

## Clothes with nobody in them, for the wardrobe.
const NOBODY: Shader = preload("res://player/wizard/wizard_nobody.gdshader")
const FLESH: Array[StringName] = [&"skin", &"beard", &"mouth", &"eye"]

@export_flags_3d_render var layers: int = LAYERS
@export var is_empty: bool = false
## Another player's wizard, dressed by themselves. Set before this enters the tree.
@export var own_clothes: bool = false

## Nobody looks: neither clips nor cloth are worth computing.
var awake: bool = true:
	set(value):
		if awake == value:
			return
		awake = value
		_clips.active = value
		pose.active = value and not is_empty
		swing.active = value and not is_empty
		swing.fresh = true

var pose: WizardPose = WizardPose.new()
var swing: WizardSwing = WizardSwing.new()

var _playing: StringName
var _own: Dictionary[StringName, ShaderMaterial] = {}

@onready var _skeleton: Skeleton3D = $Model.find_children("*", "Skeleton3D", true, false)[0]
@onready var _clips: AnimationPlayer = $Model.find_children("*", "AnimationPlayer", true, false)[0]
@onready var _mesh: MeshInstance3D = $Model.find_children("*", "MeshInstance3D", true, false)[0]


func _ready() -> void:
	_mesh.layers = layers
	_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_mesh.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	for clip: StringName in _clips.get_animation_list():
		_clips.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
	_skeleton.add_child(pose)
	_skeleton.add_child(swing)
	if is_empty:
		pose.active = false
		swing.active = false
		_skeleton.add_child(WizardHang.new())
		_undress()
	elif own_clothes:
		_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		_own = WizardClothes.new_set(WizardClothes.FIRST_OUTFIT)
		WizardClothes.dress(_mesh, _own)
	else:
		WizardClothes.dress(_mesh)
	_mesh.set_instance_shader_parameter(&"swell", SWELL)
	play(&"Idle")


## Changes the clip, or only its speed.
func play(clip: StringName, speed: float = 1.0) -> void:
	_clips.speed_scale = speed
	if clip != _playing:
		_playing = clip
		_clips.play(clip, BLEND)


## Changes what is worn. Only for those who do not wear what the player does.
func show_outfit(outfit: WizardOutfit) -> void:
	WizardClothes.color(_own, outfit)


## Drawn out of light, from 0 (nobody) to 1 (all there). Only for those with clothes of their own.
func arrive(share: float) -> void:
	for part: StringName in _own:
		_own[part].set_shader_parameter("arrived", share)


## Empty for whoever wears what the player wears.
func own_materials() -> Dictionary[StringName, ShaderMaterial]:
	return _own


func _undress() -> void:
	_own = WizardClothes.new_set(WizardClothes.FIRST_OUTFIT)
	for part: StringName in FLESH:
		_own[part].shader = NOBODY
	WizardClothes.dress(_mesh, _own)


func playing() -> StringName:
	return _playing

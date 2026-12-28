class_name Warmth
extends Node
## Lights up whatever the player holds, and the hand that holds it, while a trip has "warmth".
## Only in the player's own eyes. Their materials are shared with the rest of the tower, so nothing
## about them is changed: the light is one more, transparent layer over every mesh.

const EFFECT: StringName = &"warmth"
const LIGHT: Shader = preload("res://trips/warmth.gdshader")
## Things drawn with these keep the shape of their mesh. Others are bent, poured or burnt by their
## shader, and a second layer would not fit them.
const PLAIN: Array[String] = ["res://materials/smooth.gdshader", "res://materials/tinted.gdshader", "res://player/wizard/wizard_figure.gdshader"]
const REACH: float = 0.13

var _hands: Hands
var _wand: Node3D
var _player: Player
var _lit: Array[GeometryInstance3D] = []
## What it was put on last.
var _thing: Node3D
var _layer: ShaderMaterial = ShaderMaterial.new()


func _init(player: Player, hands: Hands, wand: Node3D) -> void:
	_player = player
	_hands = hands
	_wand = wand
	_layer.shader = LIGHT


func _exit_tree() -> void:
	_take_off()


func _process(_delta: float) -> void:
	var amount: float = Trips.amount(EFFECT)
	var thing: Node3D = _held() if amount > 0.0 else null
	if thing != _thing:
		_take_off()
		_thing = thing
		if thing:
			_put_on(thing)
	if not thing:
		return
	_layer.set_shader_parameter("strength", amount * (0.8 + 0.45 * MusicPulse.swell))
	_layer.set_shader_parameter("wave", Trips.wave)
	_layer.set_shader_parameter("touch", _touch(thing))
	_layer.set_shader_parameter("reach", REACH * _player.view().basis.get_scale().x)


func _held() -> Node3D:
	if _wand.visible:
		return _wand
	return _hands.home.item if _hands.home else null


## Between the hands, if there are two.
func _touch(thing: Node3D) -> Vector3:
	var sum: Vector3 = Vector3.ZERO
	var count: int = 0
	for arm: Node in thing.find_children("*", "Node3D", true, false):
		if arm is WizardOwnArm and (arm as Node3D).is_visible_in_tree():
			sum += (arm as Node3D).global_position
			count += 1
	return sum / count if count else thing.global_position


func _put_on(thing: Node3D) -> void:
	for node: Node in thing.find_children("*", "MeshInstance3D", true, false):
		var mesh: MeshInstance3D = node as MeshInstance3D
		if mesh.mesh and not mesh.material_overlay and _is_plain(mesh):
			mesh.material_overlay = _layer
			_lit.append(mesh)


func _take_off() -> void:
	for mesh: GeometryInstance3D in _lit:
		if is_instance_valid(mesh) and mesh.material_overlay == _layer:
			mesh.material_overlay = null
	_lit.clear()


static func _is_plain(mesh: MeshInstance3D) -> bool:
	for surface: int in mesh.mesh.get_surface_count():
		var material: ShaderMaterial = mesh.get_active_material(surface) as ShaderMaterial
		if not material or material.shader.resource_path not in PLAIN:
			return false
	return true

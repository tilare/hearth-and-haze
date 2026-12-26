class_name HeldTwin
extends Node3D
## Shows in the mirror what the player holds. The real thing floats before the camera, far
## too high for so short a wizard, so it gets a layer only the player sees, and a twin
## with the same meshes and materials goes into the wizard's hands.

const TWIN_LAYERS: int = 32
const OWN_EYES_LAYERS: int = 64
const HANDS: Array[StringName] = [&"Hand", &"LeftHand", &"RightHand", &"Arm", &"Own", &"Below"]
## Lines and trails have their ends out in the world.
const LEFT_OUT: Array[StringName] = [&"Line", &"Lure", &"Float"]

## In the hands of another player's wizard: no twin, the thing itself goes there.
var is_real: bool = false
var source: Node3D

var _originals: Array[MeshInstance3D] = []
var _twins: Array[MeshInstance3D] = []
var _layers: Dictionary[VisualInstance3D, int] = {}


## Copies another thing, or nothing.
func follow(thing: Node3D) -> void:
	if thing == source:
		return
	_let_go()
	source = thing
	if not thing or is_real:
		return
	for node: Node in [thing as Node] + thing.find_children("*", "VisualInstance3D", true, false):
		var part: VisualInstance3D = node as VisualInstance3D
		if not part or part is Light3D:
			continue
		_layers[part] = part.layers
		part.layers = OWN_EYES_LAYERS
		var mesh: MeshInstance3D = part as MeshInstance3D
		if mesh and not _is_left_out(mesh):
			_originals.append(mesh)
			var twin: MeshInstance3D = MeshInstance3D.new()
			twin.layers = TWIN_LAYERS
			twin.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			twin.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
			_twins.append(twin)
			add_child(twin)


func display(shown: bool) -> void:
	visible = shown
	if is_real and is_instance_valid(source):
		source.visible = shown


## Puts the twin in a place in the world. `squeeze` shortens it along its length, without
## making whatever sits at the end any smaller.
func place(at: Transform3D, squeeze: float = 1.0) -> void:
	if not source:
		return
	if is_real:
		source.global_transform = at
		if source is FishingRod:
			(source as FishingRod).placed()
		return
	global_transform = at
	var back: Transform3D = source.global_transform.affine_inverse()
	for i: int in _twins.size():
		var original: MeshInstance3D = _originals[i]
		if not is_instance_valid(original):
			_twins[i].hide()
			continue
		var twin: MeshInstance3D = _twins[i]
		twin.visible = original.is_visible_in_tree()
		if not twin.visible:
			continue
		if twin.mesh != original.mesh:
			twin.mesh = original.mesh
			for surface: int in original.get_surface_override_material_count():
				twin.set_surface_override_material(surface, original.get_surface_override_material(surface))
		if twin.material_override != original.material_override:
			twin.material_override = original.material_override
		var local: Transform3D = back * original.global_transform
		if squeeze != 1.0:
			local.origin.z *= squeeze
			if original.name.begins_with("Stem"):
				local.basis = Basis.from_scale(Vector3(1.0, 1.0, squeeze)) * local.basis
		twin.transform = local


func _is_left_out(part: Node) -> bool:
	var node: Node = part
	while node and node != source:
		if node.name in HANDS or node.name in LEFT_OUT:
			return true
		node = node.get_parent()
	return false


func _let_go() -> void:
	for part: VisualInstance3D in _layers:
		if is_instance_valid(part):
			part.layers = _layers[part]
	_layers.clear()
	_originals.clear()
	for twin: MeshInstance3D in _twins:
		twin.queue_free()
	_twins.clear()

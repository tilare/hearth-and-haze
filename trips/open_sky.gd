class_name OpenSky
extends Node
## Star Tincture opens the roof, and the sky above it as well. An edge comes down from the tip of the
## roof to a little over one's head; everything solid of the tower and its balcony that lies above it
## is really cut away, so that one sees the same sky, mountains and islands from everywhere, indoors
## and out. For that, the materials all things share wear a shader that can do it for as long as the
## trip lasts (`OPENING`).
##
## What is in the group `overhead` (or below something in it) hangs from the roof and would be left
## in the air by that edge, so it goes further down, a little ahead, with copies of its materials.

const GROUP: StringName = &"overhead"
## Of what stands at the wall only words, glass and flames go as a whole; the rest is cut.
const WALL_GROUP: StringName = &"night_wall"
## Window glass.
const PANE_GROUP: StringName = &"night_pane"
## The edge of the night, from no trip to the whole of it. Also in materials/surface.gdshaderinc.
const EDGE_FROM: float = 11.6
const EDGE_TO: float = 0.9
const CEILING_EDGE_TO: float = 2.25
## The glass of a window goes before the wall around it does.
const PANE_EDGE_TO: float = -2.5
const TINTED: Shader = preload("res://materials/tinted.gdshader")
const SMOOTH: Shader = preload("res://materials/smooth.gdshader")
const WILTING: Shader = preload("res://materials/wilting.gdshader")
const CUTTING: Dictionary[Shader, Shader] = {
	TINTED: preload("res://materials/overhead_tinted.gdshader"),
	SMOOTH: preload("res://materials/overhead_smooth.gdshader"),
}
const OPENING: Dictionary[Shader, Shader] = {
	TINTED: preload("res://materials/open_tinted.gdshader"),
	SMOOTH: preload("res://materials/open_smooth.gdshader"),
	WILTING: preload("res://materials/open_wilting.gdshader"),
}

var lantern: MagicLantern

var _is_open: bool = false
var _was_running: bool = false
## What each mesh wore before: [mesh, surface or -1 for the whole, material].
var _worn: Array[Array] = []
## Flames, glass and words cannot be cut, so they go as a whole.
var _whole: Array[GeometryInstance3D] = []
var _at_wall: Array[GeometryInstance3D] = []
var _panes: Array[GeometryInstance3D] = []
var _copies: Dictionary[Material, ShaderMaterial] = {}
## Shared materials that can be cut now, with the shader they had.
var _opened: Dictionary[ShaderMaterial, Shader] = {}


func _process(_delta: float) -> void:
	var amount: float = Trips.opened()
	# A lantern with a film in it stays, or the film would come from nowhere.
	if _is_open and (amount <= 0.0 or lantern.running != _was_running):
		_close()
	if amount <= 0.0:
		return
	if not _is_open:
		_open()
	_hide_above(_whole, lerpf(EDGE_FROM, EDGE_TO, amount))
	_hide_above(_at_wall, lerpf(EDGE_FROM, CEILING_EDGE_TO, amount))
	_hide_above(_panes, lerpf(EDGE_FROM, PANE_EDGE_TO, amount))


## Materials outlive the room.
func _exit_tree() -> void:
	if _is_open:
		_close()


func _hide_above(things: Array[GeometryInstance3D], edge: float) -> void:
	for thing: GeometryInstance3D in things:
		if is_instance_valid(thing):
			thing.visible = (thing.global_transform * thing.get_aabb().get_center()).y < edge


func _open() -> void:
	_is_open = true
	_was_running = lantern.running
	for root: Node in get_tree().get_nodes_in_group(GROUP):
		if lantern.is_ancestor_of(root) and lantern.running:
			continue
		for thing: GeometryInstance3D in _all_in(root):
			_change(thing)
	for words: Node in lantern.get_parent().find_children("*", "Label3D", true, false):
		if (words as Label3D).visible:
			_at_wall.append(words as Label3D)
	for root: Node in get_tree().get_nodes_in_group(WALL_GROUP):
		for thing: GeometryInstance3D in _all_in(root):
			if thing.visible and not _can_be_cut(thing as MeshInstance3D):
				_at_wall.append(thing)
	for root: Node in get_tree().get_nodes_in_group(PANE_GROUP):
		for thing: GeometryInstance3D in _all_in(root):
			if thing.visible and not _can_be_cut(thing as MeshInstance3D):
				_panes.append(thing)
	for thing: GeometryInstance3D in _all_in(owner.get_parent()):
		for material: Material in _materials_of(thing):
			var shared: ShaderMaterial = material as ShaderMaterial
			if shared and shared.shader and OPENING.has(shared.shader):
				_opened[shared] = shared.shader
	for material: ShaderMaterial in _opened:
		material.shader = OPENING[_opened[material]]


func _all_in(root: Node) -> Array[GeometryInstance3D]:
	var things: Array[GeometryInstance3D] = []
	things.assign(root.find_children("*", "GeometryInstance3D", true, false))
	if root is GeometryInstance3D:
		things.append(root as GeometryInstance3D)
	return things


func _materials_of(thing: GeometryInstance3D) -> Array[Material]:
	var found: Array[Material] = [thing.material_override]
	var mesh: MeshInstance3D = thing as MeshInstance3D
	var many: MultiMeshInstance3D = thing as MultiMeshInstance3D
	if mesh and mesh.mesh:
		for surface: int in mesh.mesh.get_surface_count():
			found.append(mesh.get_active_material(surface))
	elif many and many.multimesh and many.multimesh.mesh:
		for surface: int in many.multimesh.mesh.get_surface_count():
			found.append(many.multimesh.mesh.surface_get_material(surface))
	elif thing is CSGShape3D and &"material" in thing:
		found.append(thing.get(&"material") as Material)
	return found


func _can_be_cut(mesh: MeshInstance3D) -> bool:
	if not mesh or not mesh.mesh:
		return false
	for surface: int in mesh.mesh.get_surface_count():
		if not _copy_of(mesh.get_active_material(surface)):
			return false
	return true


func _change(thing: GeometryInstance3D) -> void:
	var mesh: MeshInstance3D = thing as MeshInstance3D
	var cut: Array[Array] = []
	if mesh and mesh.mesh:
		if mesh.material_override:
			cut.append([mesh, -1, mesh.material_override])
		else:
			for surface: int in mesh.mesh.get_surface_count():
				cut.append([mesh, surface, mesh.get_surface_override_material(surface)])
	var can_cut: bool = not cut.is_empty()
	for one: Array in cut:
		var worn: Material = mesh.material_override if one[1] == -1 else mesh.get_active_material(one[1] as int)
		can_cut = can_cut and _copy_of(worn) != null
	if not can_cut:
		# What is hidden anyway has a life of its own.
		if thing.visible:
			_whole.append(thing)
		return
	for one: Array in cut:
		_worn.append(one)
		if one[1] == -1:
			mesh.material_override = _copy_of(mesh.material_override)
		else:
			mesh.set_surface_override_material(one[1] as int, _copy_of(mesh.get_active_material(one[1] as int)))


## The same material with the shader that cuts, or null if there is none for it.
func _copy_of(material: Material) -> ShaderMaterial:
	var painted: ShaderMaterial = material as ShaderMaterial
	if not painted or not painted.shader or not CUTTING.has(painted.shader):
		return null
	if not _copies.has(painted):
		var copy: ShaderMaterial = painted.duplicate() as ShaderMaterial
		copy.shader = CUTTING[painted.shader]
		_copies[painted] = copy
	return _copies[painted]


func _close() -> void:
	_is_open = false
	for material: ShaderMaterial in _opened:
		material.shader = _opened[material]
	for one: Array in _worn:
		if not is_instance_valid(one[0]):
			continue
		var mesh: MeshInstance3D = one[0] as MeshInstance3D
		if one[1] == -1:
			mesh.material_override = one[2] as Material
		else:
			mesh.set_surface_override_material(one[1] as int, one[2] as Material)
	for thing: GeometryInstance3D in _whole + _at_wall + _panes:
		if is_instance_valid(thing):
			thing.visible = true
	_opened.clear()
	_worn.clear()
	_whole.clear()
	_at_wall.clear()
	_panes.clear()
	_copies.clear()

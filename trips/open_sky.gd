class_name OpenSky
extends Node
## Star Tincture opens the roof. Everything solid shows the night where the night has come down to,
## but the haze in the room gave away whatever hangs in front of it: beams, chandelier, herbs. So
## what is in the group `overhead` (or below something in it) is really cut away, along the same
## edge and a little ahead of it. During the trip it wears a copy of its materials that can do that.

const GROUP: StringName = &"overhead"
## Of what stands at the wall only words, glass and flames go: the rest shows the night by itself.
const WALL_GROUP: StringName = &"night_wall"
## The panes of the dormers: behind them is the real sky, so they turn solid and show the night like a wall.
const PANE_GROUP: StringName = &"night_pane"
const SOLID: Material = preload("res://materials/ink.tres")
## The edge of the night, from no trip to the whole of it. Also in materials/surface.gdshaderinc.
const EDGE_FROM: float = 11.6
const EDGE_TO: float = 0.9
const CEILING_EDGE_TO: float = 2.25
const CUTTING: Dictionary[String, String] = {
	"res://materials/tinted.gdshader": "res://materials/overhead_tinted.gdshader",
	"res://materials/smooth.gdshader": "res://materials/overhead_smooth.gdshader",
}

var lantern: MagicLantern

var _is_open: bool = false
var _was_running: bool = false
## What each mesh wore before: [mesh, surface or -1 for the whole, material].
var _worn: Array[Array] = []
## Flames, glass and words cannot be cut, so they go as a whole.
var _whole: Array[GeometryInstance3D] = []
var _at_wall: Array[GeometryInstance3D] = []
## Each pane with its glass.
var _panes: Dictionary[MeshInstance3D, Material] = {}
var _copies: Dictionary[Material, ShaderMaterial] = {}


func _process(_delta: float) -> void:
	var amount: float = Trips.amount(&"cosmos")
	# A lantern with a film in it stays, or the film would come from nowhere.
	if _is_open and (amount <= 0.0 or lantern.running != _was_running):
		_close()
	if amount <= 0.0:
		return
	if not _is_open:
		_open()
	_hide_above(_whole, lerpf(EDGE_FROM, EDGE_TO, amount))
	_hide_above(_at_wall, lerpf(EDGE_FROM, CEILING_EDGE_TO, amount))
	for pane: MeshInstance3D in _panes:
		if pane.global_position.y >= lerpf(EDGE_FROM, CEILING_EDGE_TO, amount):
			pane.material_override = SOLID
		else:
			pane.material_override = _panes[pane]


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
		var all: Array[Node] = root.find_children("*", "GeometryInstance3D", true, false)
		all.append(root)
		for node: Node in all:
			var thing: GeometryInstance3D = node as GeometryInstance3D
			if thing:
				_change(thing)
	for words: Node in lantern.get_parent().find_children("*", "Label3D", true, false):
		if (words as Label3D).visible:
			_at_wall.append(words as Label3D)
	for pane: Node in get_tree().get_nodes_in_group(PANE_GROUP):
		_panes[pane as MeshInstance3D] = (pane as MeshInstance3D).material_override
	for root: Node in get_tree().get_nodes_in_group(WALL_GROUP):
		var all: Array[Node] = root.find_children("*", "GeometryInstance3D", true, false)
		all.append(root)
		for node: Node in all:
			var thing: GeometryInstance3D = node as GeometryInstance3D
			if thing and thing.visible and not _shows_the_night(thing as MeshInstance3D):
				_at_wall.append(thing)


func _shows_the_night(mesh: MeshInstance3D) -> bool:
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
	if not painted or not painted.shader or not CUTTING.has(painted.shader.resource_path):
		return null
	if not _copies.has(painted):
		var copy: ShaderMaterial = painted.duplicate() as ShaderMaterial
		copy.shader = load(CUTTING[painted.shader.resource_path]) as Shader
		_copies[painted] = copy
	return _copies[painted]


func _close() -> void:
	_is_open = false
	for one: Array in _worn:
		var mesh: MeshInstance3D = one[0] as MeshInstance3D
		if one[1] == -1:
			mesh.material_override = one[2] as Material
		else:
			mesh.set_surface_override_material(one[1] as int, one[2] as Material)
	for thing: GeometryInstance3D in _whole + _at_wall:
		if is_instance_valid(thing):
			thing.visible = true
	for pane: MeshInstance3D in _panes:
		pane.material_override = _panes[pane]
	_panes.clear()
	_worn.clear()
	_whole.clear()
	_at_wall.clear()
	_copies.clear()

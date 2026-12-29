class_name VisionCopy
extends Node3D
## Something from the tower inside a vision: takes the model out of its own scene, so a vision always
## shows the cat, the toad or the lute as they really look. Only the model comes along; whatever has
## a script stays behind, and nothing of it ever runs.

@export_file("*.tscn") var scene: String
@export var part: NodePath = ^"Visual"
## Pieces of it that are not wanted here.
@export var without: Array[NodePath] = []
## Turns single pieces, in degrees, on top of how they are.
@export var turned: Dictionary[NodePath, Vector3] = {}
## For the cat: how far the eyelids are open.
@export_range(0.0, 1.0) var eyes_open: float = 1.0
## Something put onto one of its pieces, such as spectacles.
@export var worn: Mesh
@export var worn_by: NodePath
@export var worn_at: Transform3D


func _ready() -> void:
	var whole: Node = (load(scene) as PackedScene).instantiate()
	var model: Node3D = whole.get_node(part) as Node3D
	model.get_parent().remove_child(model)
	model.owner = null
	model.transform = Transform3D.IDENTITY
	model.show()
	for path: NodePath in without:
		model.get_node(path).free()
	for path: NodePath in turned:
		var piece: Node3D = model.get_node(path) as Node3D
		piece.rotation_degrees += turned[path]
	for node: Node in model.find_children("*", "", true, false):
		if node.get_script() or node is Light3D or node is AudioStreamPlayer3D:
			node.set_script(null)
			node.queue_free()
	for node: Node in model.find_children("*", "MeshInstance3D", true, false):
		var mesh: MeshInstance3D = node as MeshInstance3D
		mesh.layers = 1
		if mesh.name == &"Lid":
			mesh.set_instance_shader_parameter(&"open", eyes_open)
	if worn:
		var extra: MeshInstance3D = MeshInstance3D.new()
		extra.mesh = worn
		extra.transform = worn_at
		model.get_node(worn_by).add_child(extra)
	add_child(model)
	whole.free()

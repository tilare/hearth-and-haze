class_name RoomMaterials
extends RefCounted
## Gives the materials all things share another shader for as long as a trip lasts, and takes it back.
## So whatever a trip does to every surface costs nothing without it.


## Everything below `root` whose shared materials are in `shaders` wears the shader named there.
## Returns what each wore before, for take_off().
static func wear(root: Node, shaders: Dictionary[Shader, Shader]) -> Dictionary[ShaderMaterial, Shader]:
	var before: Dictionary[ShaderMaterial, Shader] = {}
	for thing: GeometryInstance3D in all_in(root):
		for material: Material in of(thing):
			var shared: ShaderMaterial = material as ShaderMaterial
			if shared and shared.shader and shaders.has(shared.shader):
				before[shared] = shared.shader
	for material: ShaderMaterial in before:
		material.shader = shaders[before[material]]
	return before


static func take_off(before: Dictionary[ShaderMaterial, Shader]) -> void:
	for material: ShaderMaterial in before:
		material.shader = before[material]


static func all_in(root: Node) -> Array[GeometryInstance3D]:
	var things: Array[GeometryInstance3D] = []
	things.assign(root.find_children("*", "GeometryInstance3D", true, false))
	if root is GeometryInstance3D:
		things.append(root as GeometryInstance3D)
	return things


static func of(thing: GeometryInstance3D) -> Array[Material]:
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

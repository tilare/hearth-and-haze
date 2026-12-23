extends SceneTree
# Writes every faceted mesh of the scenes named on the command line to props36/in/, for props36/round.py.
func _initialize() -> void:
	for path in OS.get_cmdline_user_args(): dump(path)
	quit()
func mat_name(m: Material) -> Array:
	if m is ShaderMaterial and m.shader and m.shader.resource_path.get_file() in ["tinted.gdshader","flat.gdshader"]:
		return [m.resource_path.get_file().get_basename() if m.resource_path.begins_with("res://materials/") else "own", int(m.get_shader_parameter("stuff")) if m.get_shader_parameter("stuff") != null else 0]
	return []
func arr(v: PackedVector3Array) -> Array:
	var o := []
	for q in v: o.append_array([snappedf(q.x,1e-6),snappedf(q.y,1e-6),snappedf(q.z,1e-6)])
	return o
func dump(path: String) -> void:
	var r: Node = load("res://"+path).instantiate(PackedScene.GEN_EDIT_STATE_MAIN); var out := []
	for n in [r]+r.find_children("*","MeshInstance3D",true,false):
		if not n is MeshInstance3D or not n.mesh or (n != r and n.owner != r) or n.mesh.resource_path.get_extension() == "res" and not n.mesh.resource_path.contains("::"): continue
		var up: Node = n; var skip := false
		while up != r and up:
			if up.scene_file_path != "": skip = true
			up = up.get_parent()
		if skip: continue
		var t := Transform3D.IDENTITY; up = n
		while up and up != r:
			if up is Node3D: t = up.transform*t
			up = up.get_parent()
		var d := {"path": str(r.get_path_to(n)), "t": [t.basis.x.x,t.basis.x.y,t.basis.x.z,t.basis.y.x,t.basis.y.y,t.basis.y.z,t.basis.z.x,t.basis.z.y,t.basis.z.z,t.origin.x,t.origin.y,t.origin.z], "kind": n.mesh.get_class(), "surfaces": [], "seen": n.visible}
		var any := false
		for i in n.mesh.get_surface_count():
			var m: Material = n.material_override if n.material_override else n.get_active_material(i); var mn := mat_name(m); any = any or not mn.is_empty()
			var a: Array = n.mesh.surface_get_arrays(i); var idx: PackedInt32Array = a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(a[0].size()))
			var own: Material = n.mesh.surface_get_material(i)
			d.surfaces.append({"mat": mn, "res": own.resource_path if own and own.resource_path.begins_with("res://materials/") else ("" if not own else "OWN"), "v": arr(a[0]), "n": arr(a[1]) if a[1] != null else [], "i": idx, "extra": a[Mesh.ARRAY_COLOR] != null or a[Mesh.ARRAY_BONES] != null})
		if any: out.append(d)
	var f := FileAccess.open("res://dev/props36/in/"+path.replace("/","__").get_basename()+".json", FileAccess.WRITE); f.store_string(JSON.stringify(out)); f.close(); print("DUMP %s %d meshes" % [path, out.size()]); r.free()

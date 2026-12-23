extends SceneTree
# Second round: what has a moving shader of its own (fish, water plants, dragon, witch, rod).
# Writes props36/in/zz_moving.json; materials that live inside a scene become files of their own.
func arr(v: PackedVector3Array) -> Array:
	var o := []
	for q in v: o.append_array([snappedf(q.x,1e-6),snappedf(q.y,1e-6),snappedf(q.z,1e-6)])
	return o
func _initialize() -> void:
	var out := []; var places := []; var seen := {}
	var scenes: Array = ["climate/passers_by","props/aquarium","items/fishing_rod"]
	for f in DirAccess.get_files_at("res://fishing/models"): if f.ends_with(".tscn"): scenes.append("fishing/models/"+f.get_basename())
	for sc in scenes:
		var r: Node = load("res://"+sc+".tscn").instantiate(PackedScene.GEN_EDIT_STATE_MAIN)
		for n in r.find_children("*","MeshInstance3D",true,false):
			if n.owner != r or not n.mesh or n.mesh.resource_path.get_extension() == "res" and not n.mesh.resource_path.contains("::"): continue
			var sf := []; var hit := false; var name: String = (sc.get_file()+"_"+String(n.name)).to_lower()
			for i in n.mesh.get_surface_count():
				var m: Material = n.get_surface_override_material(i) if n.get_surface_override_material(i) else n.mesh.surface_get_material(i) if n.mesh.surface_get_material(i) else n.material_override; var sh := ""
				if m is ShaderMaterial: sh = m.shader.resource_path.get_file()
				if not sh in ["fish.gdshader","weed.gdshader","flyer.gdshader","rod.gdshader","tinted.gdshader"]: sf.clear(); break
				if sh != "tinted.gdshader": hit = true
				if m.resource_path.contains("::") or m.resource_path == "":
					if not seen.has(m): var p := "res://assets/models/wizard_props/%s_%d.tres" % [name,i]; var d: ShaderMaterial = m.duplicate(); ResourceSaver.save(d, p); seen[m] = p
				var a: Array = n.mesh.surface_get_arrays(i); var idx: PackedInt32Array = a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(a[0].size()))
				sf.append({"mat":[seen.get(m, m.resource_path), 5 if sh != "rod.gdshader" else 1], "res": seen.get(m, m.resource_path), "v": arr(a[0]), "n": arr(a[1]) if a[1] != null else [], "i": idx, "extra": false})
			if not hit or sf.is_empty(): continue
			out.append({"path": name, "t": [1.0,0,0,0,1.0,0,0,0,1.0,out.size()*60.0,0,0], "kind": n.mesh.get_class(), "surfaces": sf, "seen": true}); places.append({"scene": sc, "node": str(r.get_path_to(n)), "mesh": name, "remove": [], "keep": false, "at": null, "stay": true, "over": n.get_surface_override_material(0) != null})
		r.free()
	for q in [["in/zz_moving",out],["out/place_moving",places]]: var f := FileAccess.open("res://dev/props36/"+q[0]+".json", FileAccess.WRITE); f.store_string(JSON.stringify(q[1])); f.close()
	for o in out: print("MOVING ", o.path, " ", o.surfaces.size())
	quit()

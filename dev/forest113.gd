extends SceneTree
# Saves what props36/trees.py and forest.py made: every kind of tree with its simpler versions, and where they stand (bash dev/forest.sh).
# With the word crops the same for props36/crops.py (bash dev/crops.sh)
const IN := "res://dev/props36/out_slim/"
func read(n: String) -> Array: return [JSON.parse_string(FileAccess.get_file_as_string(IN+n+".json")), FileAccess.get_file_as_bytes(IN+n+".bin")]
func _initialize() -> void:
	var crops := "crops" in OS.get_cmdline_user_args(); var t := read("crop_models" if crops else "trees"); var b: PackedByteArray = t[1]; var o := 0; var plan := ForestPlan.new()
	for h in t[0]:
		var c := int(h[2]); var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = b.slice(o,o+c*12).to_vector3_array(); o += c*12; a[Mesh.ARRAY_NORMAL] = b.slice(o,o+c*12).to_vector3_array(); o += c*12; a[Mesh.ARRAY_COLOR] = b.slice(o,o+c*16).to_color_array(); o += c*16
		var k := int(h[3]); a[Mesh.ARRAY_INDEX] = b.slice(o,o+k*4).to_int32_array(); o += k*4; var lods := {}
		for l in h[4]: k = int(l[1]); lods[float(l[0])] = b.slice(o,o+k*4).to_int32_array(); o += k*4
		var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], lods); m.surface_set_material(0, load(h[1])); m.resource_name = h[0]
		var f := "res://assets/models/wizard_props/%s_%s.res" % ["crop" if crops else "tree", h[0]]; ResourceSaver.save(m, f, ResourceSaver.FLAG_COMPRESS); m.take_over_path(f); plan.trees.append(m)
	var w := read("crops" if crops else "forest"); b = w[1]; o = 0
	for g in w[0]: var n := int(g[3])*64; plan.kinds.append(int(g[0])); plan.slices.append(int(g[1])); plan.rings.append(int(g[2])); plan.places.append(b.slice(o,o+n).to_float32_array()); o += n
	ResourceSaver.save(plan, "res://assets/land/%s.res" % ("crops" if crops else "forest"), ResourceSaver.FLAG_COMPRESS); print("FOREST SAVED ", plan.kinds.size()); quit()

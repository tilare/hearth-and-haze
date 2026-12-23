extends SceneTree
# Turns every cone of flame_core inside a merged mesh into a real candle flame (materials/candle_flame.gdshader), and
# makes the mesh for single flames. round36.sh calls it, because the converter brings the cones back.
const SIZE := Vector2(.046,.078)
func quad(st: Array, at: Vector3, size: Vector2) -> void:
	var o: int = st[0].size()
	for c in [Vector2(0,0),Vector2(1,0),Vector2(1,1),Vector2(0,1)]: st[0].append(at); st[1].append(Vector3.UP); st[2].append(c); st[3].append(size)
	for i in [0,2,1,0,3,2]: st[4].append(o+i)
func arrays(st: Array) -> Array:
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = PackedVector3Array(st[0]); a[Mesh.ARRAY_NORMAL] = PackedVector3Array(st[1]); a[Mesh.ARRAY_TEX_UV] = PackedVector2Array(st[2]); a[Mesh.ARRAY_TEX_UV2] = PackedVector2Array(st[3]); a[Mesh.ARRAY_INDEX] = PackedInt32Array(st[4]); return a
func files(d: String, out: Array) -> void:
	for f in DirAccess.get_files_at(d): if f.ends_with(".res"): out.append(d+"/"+f)
	for s in DirAccess.get_directories_at(d): files(d+"/"+s, out)
func _initialize() -> void:
	var flame: Material = load("res://materials/candle_flame.tres"); var st := [[],[],[],[],[]]; quad(st, Vector3(0,-.030,0), SIZE); var one := ArrayMesh.new(); one.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays(st)); one.surface_set_material(0, flame); one.custom_aabb = AABB(Vector3(-.04,-.05,-.04),Vector3(.08,.12,.08)); ResourceSaver.save(one, "res://assets/models/wizard_props/candle_flame.res")
	var all := []; files("res://assets/models/rounded", all); var n := 0
	for f in all:
		var m: ArrayMesh = load(f) as ArrayMesh
		if not m: continue
		var hit := -1
		for i in m.get_surface_count(): if m.surface_get_material(i) and m.surface_get_material(i).resource_path.ends_with("flame_core.tres"): hit = i
		if hit < 0: continue
		var c: Array = []
		for p in m.surface_get_arrays(hit)[0]:
			var k := -1
			for j in c.size(): if Vector2(c[j].get_center().x-p.x, c[j].get_center().z-p.z).length() < .035 and absf(c[j].get_center().y-p.y) < .09: k = j
			if k < 0: c.append(AABB(p,Vector3.ZERO))
			else: c[k] = c[k].expand(p)
		var o := ArrayMesh.new()
		for i in m.get_surface_count():
			if i == hit:
				var s := [[],[],[],[],[]]
				for b in c: quad(s, Vector3(b.get_center().x, b.position.y+b.size.y*.08, b.get_center().z), SIZE*clampf(b.size.y/.056,.55,1.15))
				o.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays(s)); o.surface_set_material(i, flame); print("FLAMES ", f.get_base_dir().get_file(), "/", f.get_file(), " ", c.size(), " ", c[0])
			else:
				var im := ImporterMesh.new(); im.add_surface(Mesh.PRIMITIVE_TRIANGLES, m.surface_get_arrays(i), [], {}, m.surface_get_material(i), "", m.surface_get_format(i) & (Mesh.ARRAY_CUSTOM0 | Mesh.ARRAY_CUSTOM1)); if m.surface_get_array_len(i) > 300: im.generate_lods(40, 0, [])
				var q: ArrayMesh = im.get_mesh(); var lod := {}
				for l in im.get_surface_lod_count(0): lod[im.get_surface_lod_size(0,l)] = im.get_surface_lod_indices(0,l)
				o.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, m.surface_get_arrays(i), [], lod); o.surface_set_material(i, m.surface_get_material(i))
		o.take_over_path(f); ResourceSaver.save(o, f, ResourceSaver.FLAG_COMPRESS); n += 1
	print("FLAMES37 ", n); quit()

extends SceneTree
# What snow lies on and rain hits around the tower (bash dev/tops.sh): first writes the stone out for props36/tops.py, then saves what that made
const OUT := "res://dev/props36/out_slim/"
const PARTS := {"rail": "TowerRoom/Balcony/Railing", "terrace": "TowerRoom/Balcony/TerraceRailing", "frames": "TowerRoom/Outside/Frames", "cover": "TowerRoom/Balcony/Cover/Roof"}
func _initialize() -> void:
	if "save" in OS.get_cmdline_user_args(): save()
	else: await dump()
	quit()
func dump() -> void:
	var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); await process_frame; var head := {}
	for n in PARTS:
		var m: MeshInstance3D = main.get_node(PARTS[n]); var all := PackedVector3Array(); var at := m.global_transform
		for v in m.mesh.get_faces(): all.append(at * v)
		var f := FileAccess.open(OUT+"tops_%s.bin" % n, FileAccess.WRITE); f.store_buffer(all.to_byte_array()); head[n] = all.size()
	print("DUMPED ", head)
func save() -> void:
	DirAccess.make_dir_recursive_absolute("res://assets/weather")
	for h in JSON.parse_string(FileAccess.get_file_as_string(OUT+"snow.json")):
		var b := FileAccess.get_file_as_bytes(OUT+"%s.bin" % h[0]); var c := int(h[1]); var k := int(h[2]); var a := []; a.resize(Mesh.ARRAY_MAX); var o := 0
		a[Mesh.ARRAY_VERTEX] = b.slice(o,o+c*12).to_vector3_array(); o += c*12; a[Mesh.ARRAY_NORMAL] = b.slice(o,o+c*12).to_vector3_array(); o += c*12; a[Mesh.ARRAY_COLOR] = b.slice(o,o+c*16).to_color_array(); o += c*16; a[Mesh.ARRAY_INDEX] = b.slice(o,o+k*4).to_int32_array()
		var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); m.resource_name = h[0]; ResourceSaver.save(m, "res://assets/weather/%s.res" % h[0], ResourceSaver.FLAG_COMPRESS)
	var p := FileAccess.get_file_as_bytes(OUT+"splash.bin"); ResourceSaver.save(ImageTexture.create_from_image(Image.create_from_data(p.size()/12, 1, false, Image.FORMAT_RGBF, p)), "res://assets/weather/splash_points.res", ResourceSaver.FLAG_COMPRESS)
	var i := Image.create_from_data(768, 870, false, Image.FORMAT_RGB8, FileAccess.get_file_as_bytes(OUT+"frost.bin")); i.generate_mipmaps(); ResourceSaver.save(ImageTexture.create_from_image(i), "res://assets/weather/frost_ferns.res", ResourceSaver.FLAG_COMPRESS)
	for n in ["maple","oak","beech","birch"]: leaf(n)
	print("WEATHER SAVED")
# The fallen leaves have thousands of points; those in the air come by the hundred, so points close together become one.
func leaf(n: String) -> void:
	var from: Mesh = load("res://assets/models/wizard_props/litter_%s.res" % n); var mid := from.get_aabb().get_center(); var P := {}; var tris := {}; var before := 0
	for s in from.get_surface_count():
		var a := from.surface_get_arrays(s); var I: PackedInt32Array = a[Mesh.ARRAY_INDEX]; before += I.size()/3; var key := func(i): return Vector3i((a[Mesh.ARRAY_VERTEX][i]/Vector3(.0062, .03, .0062)).floor())
		for i in a[Mesh.ARRAY_VERTEX].size():
			var k = key.call(i); var q: Array = P.get(k, [Vector3.ZERO, Color(0,0,0,0), 0.0]); q[0] += a[Mesh.ARRAY_VERTEX][i]; q[1] += a[Mesh.ARRAY_COLOR][i]; q[2] += 1.0; P[k] = q
		for t in range(0, I.size(), 3):
			var k := [key.call(I[t]), key.call(I[t+1]), key.call(I[t+2])]
			if k[0] == k[1] or k[1] == k[2] or k[0] == k[2]: continue
			var o := k.duplicate(); o.sort(); tris[str(o)] = k
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); st.set_smooth_group(0)
	for k in tris.values():
		var A := []; for q in k: A.append(P[q][0]/P[q][2] - mid)
		if (A[2]-A[0]).cross(A[1]-A[0]).y < 0: k = [k[0], k[2], k[1]]
		for q in k: st.set_color(P[q][1]/P[q][2]); st.add_vertex(P[q][0]/P[q][2] - mid)
	st.index(); st.generate_normals(); var m := st.commit(); m.resource_name = "leaf_"+n; ResourceSaver.save(m, "res://assets/weather/leaf_%s.res" % n, ResourceSaver.FLAG_COMPRESS); print("LEAF SAVED ", n, " ", before, " to ", tris.size())

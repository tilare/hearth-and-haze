extends SceneTree
# Saves what props36/ground.py made: the ground in slices, the water, and the two maps the land's shaders ask (bash dev/land.sh)
const DIR := "res://assets/models/wizard_props/"
const IN := "res://dev/props36/out_slim/"
func _initialize() -> void:
	if "maps" in OS.get_cmdline_user_args(): maps()
	elif "range" in OS.get_cmdline_user_args(): meshes("range"); save_map("range_tops", Image.FORMAT_RGH)
	else: meshes()
	quit()
func meshes(which := "land") -> void:
	var b := FileAccess.get_file_as_bytes(IN+which+".bin"); var o := 0
	for h in JSON.parse_string(FileAccess.get_file_as_string(IN+which+".json")):
		var c := int(h[2]); var k := int(h[3]); var a := []; a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = b.slice(o,o+c*12).to_vector3_array(); o += c*12; a[Mesh.ARRAY_NORMAL] = b.slice(o,o+c*12).to_vector3_array(); o += c*12; a[Mesh.ARRAY_COLOR] = b.slice(o,o+c*16).to_color_array(); o += c*16
		a[Mesh.ARRAY_TEX_UV2] = b.slice(o,o+c*8).to_vector2_array(); o += c*8; a[Mesh.ARRAY_INDEX] = b.slice(o,o+k*4).to_int32_array(); o += k*4
		if "falls" in h[0] or "scarves" in h[0]: a[Mesh.ARRAY_TEX_UV] = b.slice(o,o+c*8).to_vector2_array(); o += c*8
		var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); m.surface_set_material(0, load(h[1])); m.resource_name = h[0]; ResourceSaver.save(m, DIR+h[0]+".res", ResourceSaver.FLAG_COMPRESS)
	print("LAND SAVED")
func maps() -> void:
	DirAccess.make_dir_recursive_absolute("res://assets/land")
	for q in [["land_tops", Image.FORMAT_RGH], ["land_paint", Image.FORMAT_RGBA8]]:
		save_map(q[0], q[1])
	print("MAPS SAVED")
func save_map(n: String, f: int) -> void: ResourceSaver.save(Image.create_from_data(1024, 1024, false, f, FileAccess.get_file_as_bytes(IN+n+".bin")), "res://assets/land/%s.res" % n, ResourceSaver.FLAG_COMPRESS)

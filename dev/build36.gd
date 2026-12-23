extends SceneTree
# Turns what props36/ made (out/*.json and *.bin) into meshes, with simpler versions for far away.
# round36 <scene names>: shapes made by round.py, one file per node in assets/models/rounded/<scene>/.
# made36 <names>: models made by hand in props36/make_*.py, in assets/models/wizard_props/.
var LAYOUT := 0
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); var what := a[0]
	for n in a.slice(1): call(what, n)
	print("BUILD36 DONE"); quit()
func v3(b: PackedByteArray) -> PackedVector3Array: return b.to_vector3_array() if b.size() else PackedVector3Array()
func surface(im: ImporterMesh, b: PackedByteArray, o: int, c: int, k: int, mat: Material, name: String) -> int:
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = v3(b.slice(o,o+c*12)); o += c*12; a[Mesh.ARRAY_NORMAL] = v3(b.slice(o,o+c*12)); o += c*12
	var t := v3(b.slice(o,o+c*12)); o += c*12; var tt := PackedFloat32Array(); tt.resize(c*4)
	for i in c: tt[i*4] = t[i].x; tt[i*4+1] = t[i].y; tt[i*4+2] = t[i].z; tt[i*4+3] = 1.0
	a[Mesh.ARRAY_TANGENT] = tt; a[Mesh.ARRAY_COLOR] = b.slice(o,o+c*16).to_color_array(); o += c*16; a[Mesh.ARRAY_INDEX] = b.slice(o,o+k*4).to_int32_array(); o += k*4
	im.add_surface(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, mat, name); return o
func round36(n: String) -> void:
	var head: Array = JSON.parse_string(FileAccess.get_file_as_string("res://dev/props36/out_slim/"+n+".json")); var b := FileAccess.get_file_as_bytes("res://dev/props36/out_slim/"+n+".bin"); var o := 0; var dir := "res://assets/models/rounded/"+n; DirAccess.make_dir_recursive_absolute(dir); var i := 0
	for m in head:
		var im := ImporterMesh.new(); var c := 0
		for s in m[1]: o = surface(im, b, o, int(s[1]), int(s[2]), load(s[0]) if str(s[0]).begins_with("res://") else null, ""); c += int(s[1])
		if c > 300: im.generate_lods(40, 0, [])
		var am := im.get_mesh(); am.resource_name = str(m[0]).get_file(); ResourceSaver.save(am, "%s/%03d.res" % [dir,i], ResourceSaver.FLAG_COMPRESS); i += 1
	print("MESHES ", n, " ", i)

## Hand-made models: group names, such as "four".
func made36(n: String) -> void:
	var head: Array = JSON.parse_string(FileAccess.get_file_as_string("res://dev/props36/out_slim/hero_"+n+".json")); var b := FileAccess.get_file_as_bytes("res://dev/props36/out_slim/hero_"+n+".bin"); var o := 0
	for m in head:
		var im := ImporterMesh.new(); var c := 0
		for s in m[1]: o = surface(im, b, o, int(s[1]), int(s[2]), load(s[0]) if ResourceLoader.exists(str(s[0])) else null, str(s[0]).get_file().get_basename()); c += int(s[1])
		if c > 300: im.generate_lods(40, 0, [])
		var am := im.get_mesh(); am.resource_name = str(m[0]); ResourceSaver.save(am, "res://assets/models/wizard_props/%s.res" % m[0], ResourceSaver.FLAG_COMPRESS)
	print("MADE ", n, " ", head.size())

## The painted models of props33/: fewer points, simpler versions for far away, materials as they are.
func slim33(n: String) -> void:
	var file := "res://assets/models/wizard_props/%s.res" % n; var old: ArrayMesh = load(file); var head: Array = JSON.parse_string(FileAccess.get_file_as_string("res://dev/props36/out_slim/33_"+n+".json")); var b := FileAccess.get_file_as_bytes("res://dev/props36/out_slim/33_"+n+".bin"); var o := 0; var im := ImporterMesh.new(); var i := 0
	for h in head:
		var c := int(h[1]); var k := int(h[2]); var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = v3(b.slice(o,o+c*12)); o += c*12; a[Mesh.ARRAY_NORMAL] = v3(b.slice(o,o+c*12)); o += c*12; a[Mesh.ARRAY_COLOR] = b.slice(o,o+c*16).to_color_array(); o += c*16
		a[Mesh.ARRAY_TEX_UV] = b.slice(o,o+c*8).to_vector2_array(); o += c*8; a[Mesh.ARRAY_INDEX] = b.slice(o,o+k*4).to_int32_array(); o += k*4; im.add_surface(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, old.surface_get_material(i), old.surface_get_name(i)); i += 1
	im.generate_lods(40, 0, []); var am := im.get_mesh(); am.resource_name = n; am.custom_aabb = old.custom_aabb; ResourceSaver.save(am, file, ResourceSaver.FLAG_COMPRESS)

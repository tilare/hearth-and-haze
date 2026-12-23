extends "build31.gd"
# Slimmer clothes on the rail of the wardrobe; the models from props33/make.py put into their scenes.
func _initialize() -> void:
	for f in DirAccess.get_files_at("res://materials"):
		if f.ends_with(".tres"): M[f.get_basename()] = load("res://materials/" + f)
	rng.seed = 33
	for step in ["rail33","mats33","beer33","joint33","table33","hourglass33"]:
		if step in OS.get_cmdline_user_args(): call(step)
	print("BUILD33 DONE"); quit()
func edit33(path: String) -> Node: return load("res://"+path).instantiate(PackedScene.GEN_EDIT_STATE_MAIN)
func rail33() -> void:
	# like build30, but flat against the back, out of the way of whatever turns before them
	var r := edit33("props/wardrobe.tscn"); var k = kit(); var Z := -.186
	k.rod("brass", V(-WW/2+.02,1.66,Z), V(WW/2-.02,1.66,Z), .008)
	var cols := ["plum","pine","slate","red_cap","sage","lavender","amber","plum_dark"]
	for i in 8:
		var x := -.295+.084*i; var l := .62+.13*absf(sin(i*2.3)); k.rope("brass", [V(x,1.672,Z),V(x+.006,1.64,Z),V(x,1.612,Z)], .003, 4)
		k.cyl(cols[i], .046+.008*sin(i*1.7), l, V(x,1.61-l/2,Z-.004), V(0,0,0), .030, 12, V(.80,1,.42))
	r.get_node("Visual/Others").mesh = k.mesh(); save(r, "props/wardrobe.tscn")
# ---- what make.py wrote
const PAINT := {"wood":"painted_wood","brass":"painted_brass","silver":"painted_silver","stone":"painted_stone","matte":"painted_matte","card":"painted_card","glaze":"painted_glaze","glow":"painted_glow","glowm":"painted_glow","paper":"painted_paper"}
func made(name: String) -> Mesh: return load("res://assets/models/wizard_props/%s.res" % name)
func mats33() -> void:
	# numbers to meshes
	for f in DirAccess.get_files_at("res://dev/props33/out"):
		if not f.ends_with(".json"): continue
		var n := f.get_basename(); var head: Array = JSON.parse_string(FileAccess.get_file_as_string("res://dev/props33/out/"+f)); var b := FileAccess.get_file_as_bytes("res://dev/props33/out/"+n+".bin"); var o := 0; var am := ArrayMesh.new()
		for h in head:
			var c := int(h[1]); var a := []; a.resize(Mesh.ARRAY_MAX); var next := func(k: int) -> PackedByteArray: o += k; return b.slice(o-k, o)
			a[Mesh.ARRAY_VERTEX] = v3(b.slice(o,o+c*12)); o += c*12; a[Mesh.ARRAY_NORMAL] = v3(b.slice(o,o+c*12)); o += c*12
			var cs := b.slice(o,o+c*16).to_float32_array(); o += c*16; var cols := PackedColorArray(); for i in c: cols.append(Color(cs[i*4],cs[i*4+1],cs[i*4+2],cs[i*4+3])); a[Mesh.ARRAY_COLOR] = cols
			var us := b.slice(o,o+c*8).to_float32_array(); o += c*8; var uv := PackedVector2Array(); for i in c: uv.append(Vector2(us[i*2],us[i*2+1])); a[Mesh.ARRAY_TEX_UV] = uv
			a[Mesh.ARRAY_INDEX] = b.slice(o,o+int(h[2])*4).to_int32_array(); o += int(h[2])*4
			am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
			if PAINT.has(h[0]): am.surface_set_material(am.get_surface_count()-1, M[PAINT[h[0]]])
		if n == "beer_top": am.custom_aabb = AABB(V(-.06,-.12,-.06), V(.12,.24,.12))
		if n == "hourglass_sand": am.custom_aabb = AABB(V(-.12,0,-.12), V(.24,.27,.24))
		am.resource_name = n; ResourceSaver.save(am, "res://assets/models/wizard_props/%s.res" % n, ResourceSaver.FLAG_COMPRESS)
func v3(b: PackedByteArray) -> PackedVector3Array:
	var f := b.to_float32_array(); var o := PackedVector3Array(); for i in range(0,f.size(),3): o.append(Vector3(f[i],f[i+1],f[i+2]))
	return o
func shade33(path: String) -> ShaderMaterial: var m := ShaderMaterial.new(); m.shader = load("res://"+path); return m
func put33(p: Node, mesh: String, name: String, pos := Vector3.ZERO, m: Material = null) -> MeshInstance3D:
	var n := MeshInstance3D.new(); n.mesh = made(mesh); n.material_override = m; add(p, n, name, pos); return n
func swap33(n: Node) -> void: n.get_parent().remove_child(n); n.free()
func beer33() -> void:
	var r := edit33("items/tankard.tscn"); var b := r.get_node("Beer"); for c in b.get_children(): swap33(c)
	uniq(put33(b, "beer_top", "BeerTop", Vector3.ZERO, shade33("items/beer.gdshader"))).cast_shadow = 0; var old := r.get_node_or_null("Lace"); if old: swap33(old)
	var l = uniq(put33(r, "beer_lace", "Lace", Vector3.ZERO, shade33("items/beer_lace.gdshader"))); l.cast_shadow = 0; r.move_child(l, b.get_index()+1); save(r, "items/tankard.tscn")
func joint33() -> void:
	var r := edit33("items/joint.tscn"); var i := r.get_node("Filter").get_index(); for n in ["Filter","Paper"]: swap33(r.get_node(n))
	r.move_child(put33(r, "joint_filter", "Filter"), i); var p = uniq(put33(r, "joint_paper", "Paper", Vector3.ZERO, shade33("items/joint_paper.gdshader"))); r.move_child(p, i+1)
	var e: MeshInstance3D = r.get_node("Ember"); e.mesh = made("joint_ember"); e.material_override = shade33("items/joint_ember.gdshader"); e.transform = Transform3D(Basis.from_scale(Vector3.ONE*.0109), V(0,0,-.119)); save(r, "items/joint.tscn")
func table33() -> void:
	var r := edit33("props/apothecary_table.tscn"); var v := r.get_node("Visual"); var i := v.get_node("RollingTray").get_index()
	for n in ["RollingTray","Part8","Part9","Part10","Part11","Part12","Part13","Part14","Part15","Part16","Part17","Papers","Ashtray","MoonCapStem","MoonCap","MoonCapStem2","MoonCap2","MoonCapStem3","MoonCap3","TrayThings","MoonCaps"]: if v.has_node(n): swap33(v.get_node(n))
	for q in [["tray","RollingTray",V(.02,.82,.18)],["tray_things","TrayThings",V(.02,.82,.18)],["ashtray","Ashtray",V(.29,.82,.2)],["moon_caps","MoonCaps",V(0,.82,-.205)]]: v.move_child(put33(v, q[0], q[1], q[2]), i); i += 1
	var a: MeshInstance3D = v.get_node("Ash"); a.mesh = made("ash"); a.material_override = null; a.position = V(.29,.8258,.2)
	r.get_node("JointHome").position.y = .8434
	var m := r.get_node("MoonCapsDose/Morsel"); for c in m.get_children(): swap33(c)
	put33(m, "moon_cap_one", "Cap"); save(r, "props/apothecary_table.tscn")
func hourglass33() -> void:
	var r := edit33("props/hourglass.tscn"); var v := r.get_node("Visual"); for c in v.get_children(): if c is MeshInstance3D: swap33(c)
	var g := v.get_node("Glass"); var sand: ShaderMaterial = shade33("materials/hourglass_sand.gdshader"); for c in g.get_children(): swap33(c)
	sand.set_shader_parameter("albedo", Color("d9943f")); sand.set_shader_parameter("emission", Color("ffc86b"))
	v.move_child(put33(v, "hourglass_foot", "Foot"), 0); put33(g, "hourglass_cradle", "Cradle"); uniq(put33(g, "hourglass_ring", "StarRing"))
	var s := un(g, "Sand"); var cy := CylinderMesh.new(); cy.top_radius = .0030; cy.bottom_radius = .0040; cy.height = 1.0; cy.radial_segments = 8; cy.rings = 24
	for q in [["SandTop",0.0],["SandBottom",-.262],["SandStream",-.1]]:
		var n := un(s, q[0], V(0,q[1],0)); var mi3 := MeshInstance3D.new(); mi3.mesh = cy if q[0] == "SandStream" else made("hourglass_sand"); mi3.material_override = sand; add(n, mi3, "Sand"); mi3.cast_shadow = 0
	var gl := put33(g, "hourglass_glass", "BlownGlass", Vector3.ZERO, shade33("materials/blown_glass.gdshader")); gl.cast_shadow = 0; save(r, "props/hourglass.tscn")

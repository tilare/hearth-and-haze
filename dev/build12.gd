extends "build11.gd"
# Stage 9 part 2. Steps: smoke12 (after node dev/smoke.js and an import), react12.
const STEPS12 := ["smoke12","react12"]
func _initialize() -> void:
	for f in DirAccess.get_files_at("res://materials"):
		if f.ends_with(".tres"): M[f.get_basename()] = load("res://materials/" + f)
	rng.seed = 12
	var only := OS.get_cmdline_user_args()
	for step in STEPS12:
		if step in only: call(step)
	print("BUILD12 DONE"); quit()
func smoke12() -> void:
	var noise: Texture3D = load("res://smoke/volumes/noise.png")
	# motion, half size of the box or volume name, thickness, curl, fray, softness, cloud
	var defs := {
		puff=[0, V(.23,.23,.23), 17.0, .045, .075, .022, .10, 2.6], ring=[1, V(.33,.33,.16), 42.0, .016, .034, .009, .10, 2.2], leapfrog=[5, V(.42,.42,.36), 42.0, .016, .034, .009, .12, 2.2],
		ship=[2, "ship", 72.0, .009, .013, .0060, .15, 3.4], jellyfish=[3, "jellyfish", 44.0, .012, .013, .0070, .13, 3.0], dragon=[4, "dragon", 64.0, .010, .016, .0065, .14, 3.4]}
	var fields := {ship=[V(-.19,-.15,-.46),V(.3848,.6708,.8736)], jellyfish=[V(-.21,-.45,-.21),V(.4212,.6344,.4576)], dragon=[V(-.43,-.17,-.40),V(.8642,.3828,.8816)]}
	for id in defs:
		var d: Array = defs[id]; var m := ShaderMaterial.new(); m.shader = load("res://smoke/smoke.gdshader"); m.set_shader_parameter("noise", noise); m.set_shader_parameter("motion", d[0])
		var low: Vector3; var size: Vector3
		if d[1] is String:
			var f: Array = fields[d[1]]; var pad := V(.06,.17 if id == "dragon" else .07,.06); low = f[0]-pad; size = f[1]+pad*2
			m.set_shader_parameter("volume", load("res://smoke/volumes/%s.png" % id)); m.set_shader_parameter("volume_low", f[0]); m.set_shader_parameter("volume_size", f[1])
		else: low = -d[1]; size = d[1]*2
		m.set_shader_parameter("box_low", low); m.set_shader_parameter("box_size", size)
		for i in 6: m.set_shader_parameter(["thickness","curl","fray","softness","cloud_radius","detail"][i], d[2+i])
		var mp := "res://smoke/volumes/smoke_%s.tres" % id; ResourceSaver.save(m, mp)
		var sp := "res://smoke/shapes/%s.tscn" % id; var s: Node = (load(sp) as PackedScene).instantiate(); var model: Node3D = s.get_node("Model")
		for c in model.get_children(): model.remove_child(c); c.free()
		var n := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = size; n.mesh = b; n.name = "Smoke"; n.material_override = load(mp)
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		# the box mesh is centered, so the shader's box has to be too
		n.mesh = shifted(b, low+size*.5); model.add_child(n); n.owner = s
		var w: GPUParticles3D = s.get_node("Wisps"); w.amount = 18 if id == "puff" else 30
		var q: StandardMaterial3D = w.draw_pass_1.surface_get_material(0); q.albedo_color.a = .09
		var ps := PackedScene.new(); ps.pack(s); print(id, " ", ResourceSaver.save(ps, sp)); s.free()
func shifted(b: Mesh, by: Vector3) -> ArrayMesh:
	var a := b.surface_get_arrays(0); var vs: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	for i in vs.size(): vs[i] += by
	a[Mesh.ARRAY_VERTEX] = vs; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); return m
func react12() -> void:
	for q in [["skull", [["bumped:hearth","Mind the mantel. Some of us are not attached to it."],["bumped:hearth","You have found the fireplace with your knee. It was the warm one."],["bumped:hearth","I felt that. I have no nerves, and I felt that."]]],
		["toad", [["bumped:toad","I am between you and where you were going. I often am."],["bumped:toad","Yes. This is also a toad."],["bumped:toad","I did not move. I want that written down."]]],
		["raven", [["bumped:perch","My perch! My PERCH! Mind your enormous feet."],["bumped:perch","Do that again and the next letter arrives chewed."]]]]:
		var p := "res://characters/data/%s.tres" % q[0]; var c: Resource = load(p); var lines: Array[SpokenLine] = []; var had := {}
		for l in c.lines: lines.append(l); had[l.text] = 1
		for w in q[1]:
			if had.has(w[1]): continue
			var l: Resource = load("res://characters/spoken_line.gd").new(); l.topic = StringName(w[0]); l.text = w[1]; lines.append(l)
		c.lines = lines; print(q[0], " ", ResourceSaver.save(c, p))

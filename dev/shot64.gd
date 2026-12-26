extends "res://dev/shot62.gd"
# The fish. fishes64 <mesh names>: single models in even light, without the game's; tank64 <time> [weather] the full aquarium; near64 <time> <ids> one at the glass
func fishes64(a) -> void:
	await calm("day","clear"); var box := Node3D.new(); root.add_child(box); var o := V(0,40,0)
	var e: Environment = Environment.new(); e.background_mode = 1; e.background_color = Color("1b3a42"); e.ambient_light_source = 2; e.ambient_light_color = Color(.6,.75,.85); e.ambient_light_energy = .55; e.tonemap_mode = 4; e.glow_enabled = true
	for x in [[V(-45,40,0),Color(1,.92,.8),1.5],[V(-10,-130,0),Color(.5,.8,.9),.6]]: var l := DirectionalLight3D.new(); l.rotation_degrees = x[0]; l.light_color = x[1]; l.light_energy = x[2]; box.add_child(l)
	await cam33(o+V(0,0,1),o,40); c33.environment = e; main.hide(); for n in main.find_children("*","Light3D",true,false): n.hide()
	for n in a:
		var m := MeshInstance3D.new(); m.mesh = load("res://assets/models/wizard_props/%s.res" % n); box.add_child(m); m.set_instance_shader_parameter("beat", 1.0); m.set_instance_shader_parameter("glow", .8); m.basis = Basis(V(0,1,0),PI*.5); var s: AABB = m.mesh.get_aabb(); var r: float = max(s.size.z, s.size.y*1.6, s.size.x*1.6); m.position = o-m.basis*s.get_center()
		var t := 0; for i in m.mesh.get_surface_count(): t += m.mesh.surface_get_array_index_len(i)/3
		print("FISH ", n, " ", s.size, " tris ", t)
		await cam33(o+V(.0,.10,1.0).normalized()*r*1.45, o, 40, "%s_side" % n); await cam33(o+V(-.85,.30,.65).normalized()*r*1.35, o, 40, "%s_near" % n)
		m.set_instance_shader_parameter("puffed", 1.0); if "puffer" in n: await cam33(o+V(-.75,.2,.75).normalized()*r*1.35, o, 40, "%s_puffed" % n)
		if n == "hermit_crab_cup":
			var k := MeshInstance3D.new(); k.mesh = load("res://assets/models/wizard_props/hermit_crab.res"); m.add_child(k); k.set_instance_shader_parameter("beat", .7)
			await cam33(o+V(-.75,.35,.75).normalized()*r*1.6, o, 40, "crab_1"); await cam33(o+V(-1.0,.25,.05).normalized()*r*1.6, o+V(-.02,0,0), 40, "crab_2"); await cam33(o+V(0,.12,1).normalized()*r*1.7, o+V(-.01,0,0), 40, "crab_3"); k.set_instance_shader_parameter("hidden", 1.0); await cam33(o+V(-.9,.25,.5).normalized()*r*1.4, o, 40, "crab_4")
		m.queue_free(); await process_frame

# everybody at home: tank64 <time> [weather]
func fill() -> Node:
	var g = N("Aquarium"); for d in lib(): if d.kind == 2: for n in d.most: g._add(d, V(randf()*.4-.2,randf()*.3-.1,randf()*.4-.2))
	return g
func tank64(a) -> void:
	await calm(a[0], a[1] if a.size() > 1 else "clear"); var g = fill(); await secs(9.0); var W: Transform3D = g.get_node("%Water").global_transform.orthonormalized(); var w := Vector3.ZERO; var t: String = a[0]
	await cam33(W*(w+V(0,.10,1.22)),W*(w),50,"ta_1_"+t); await cam33(W*(w+V(.9,.25,.8)),W*(w),46,"ta_2_"+t); await secs(3.0); await cam33(W*(w+V(-.75,.05,.75)),W*(w+V(0,-.08,0)),42,"ta_3_"+t); await cam33(W*(w+V(0,.95,.45)),W*(w+V(0,.1,0)),42,"ta_4_"+t); await cam33(W*(w+V(2.2,.6,1.6)),W*(w+V(0,-.2,0)),50,"ta_5_"+t); await cam33(W*(w+V(.1,-.12,.80)),W*(w+V(0,-.2,0)),42,"ta_6_"+t)
# in the drop of water on its way in, and hanging from the line: hook64 <time> <ids>
func hook64(a) -> void:
	await calm(a[0], "clear"); var o := V(1.4,1.6,-8.0)
	for id in a.slice(1):
		var d = lib().filter(func(x): return str(x.id) == id)[0]; var m = d.scene.instantiate(); root.add_child(m); m.global_position = o; await cam33(o+V(.55,-.05,.75),o+V(0,-.10,0),34,"ho_"+id); m.queue_free()
# the crab from close by: crab64 <time>
func crab64(a) -> void:
	await calm(a[0], "clear"); var g = fill(); await secs(6.0); var f = g.fish.filter(func(x): return x.data.walks)[0]; f.position = V(-.02,-.29,.20); f._heading = PI*.75; f._pause = 60.0; await secs(4.0); var w: Transform3D = g.get_node("%Water").global_transform.orthonormalized()
	await cam33(w*(f.position+V(.02,.06,.36)), w*(f.position+V(0,.02,0)), 30, "cr_1"); await cam33(w*(f.position+V(.10,.16,.36)), w*(f.position+V(0,.02,0)), 30, "cr_2"); f.startle(V(0,0,.4)); await secs(1.0); await cam33(w*(f.position+V(.10,.10,.36)), w*(f.position+V(0,.02,0)), 30, "cr_3")
# one at a time before the glass, as when leaning in: near64 <time> <ids>
func near64(a) -> void:
	await calm(a[0], "clear"); var g = fill(); await secs(2.0); g.set_process(false); var W: Transform3D = g.get_node("%Water").global_transform.orthonormalized(); var w := Vector3.ZERO
	for id in a.slice(1):
		var f = g.fish.filter(func(x): return str(x.data.id) == id)[0]; f.called_to = V(0,.02,.26); await secs(40.0 if id == "hermit_crab" else 7.0); var p: Vector3 = f.global_position
		await cam33(p+W.basis*V(0,.05,.42),p,40,"ne_"+id)
		if id in ["pufferfish","hermit_crab"]: f.startle(V(0,0,.4)); await secs(1.2); p = f.global_position; await cam33(p+W.basis*V(0,.05,.42),p,40,"ne_"+id+"_tap")
		f.called_to = Vector3.INF

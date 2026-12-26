extends "shot61.gd"
# The six points of 2026-12-26: SHOT=shot62 bash dev/snap.sh
func lookaround62(a) -> void:
	await calm(a[0], "clear"); var t = main.find_child("HotTub",true,false); print("TUB ", t.global_transform)
	await cam33(V(-1.9,2.0,-6.6),V(-4.7,.6,-7.6),64,"ter_1"); await cam33(V(-3.0,1.7,-8.8),V(-5.6,.4,-6.2),64,"ter_2"); await cam33(V(-4.7,3.2,-7.12),V(-4.71,0,-7.1),90,"ter_3")
# the globe from above: above62 <time>
func above62(a) -> void:
	await calm(a[0], "clear"); var g = N("Aquarium"); for d in lib(): if d.kind == 2: g._add(d, V(randf()*.3-.15,randf()*.3-.1,randf()*.3-.1))
	await secs(2.0); var w: Vector3 = g.get_node("%Water").global_position
	await cam33(w+V(0,.35,.9),w,42,"ab_1_"+a[0]); await cam33(w+V(.1,.75,.55),w+V(0,.1,0),42,"ab_2_"+a[0]); await cam33(w+V(0,1.0,.12),w+V(0,.1,0),42,"ab_3_"+a[0]); await cam33(w+V(.05,.05,1.0),w,42,"ab_4_"+a[0]); await cam33(w+V(-.5,.42,.0),w+V(0,.15,0),60,"ab_5_"+a[0]); g._stir(.22,V(1,0,0)); await cam33(w+V(.1,.6,.7),w+V(0,.1,0),42,"ab_6_"+a[0])
# the little house open: house62 <time>
func house62(a) -> void:
	await calm(a[0], "clear"); var d = N("SmallDoor"); d._door.rotation.y = -1.9; d._out = 1.0; await secs(.5)
	await cam33(d.to_global(V(.1,.3,.8)), d.to_global(V(0,.18,0)), 36, "ho_1"); await cam33(d.to_global(V(-.04,.15,.42)), d.to_global(V(-.04,.12,0)), 36, "ho_2"); d._out = 0.0; d._wizard.hide(); d.set_process(false); await cam33(d.to_global(V(-.02,.15,.34)), d.to_global(V(-.04,.11,0)), 40, "ho_3"); await cam33(d.to_global(V(-.5,.3,.5)), d.to_global(V(0,.18,0)), 36, "ho_4"); d._wizard.show(); await cam33(d.to_global(V(.0,.14,.30)), d.to_global(V(-.036,.1,.08)), 36, "ho_5")
# what hangs on the mirror: hang62 <time>
func hang62(a) -> void:
	await calm(a[0], "clear"); var m = N("Mirror").global_transform.orthonormalized()
	await cam33(m*V(.2,1.7,2.6), m*V(.1,1.45,0), 56, "ha_1"); await cam33(m*V(1.4,1.7,1.6), m*V(.45,1.6,0), 56, "ha_2"); await cam33(m*V(-1.3,1.7,1.4), m*V(.1,1.6,0), 56, "ha_3"); await cam33(m*V(.6,1.75,1.1), m*V(.47,2.05,0), 50, "ha_4"); await cam33(m*V(.55,1.6,.9), m*V(.50,1.62,0), 45, "ha_5"); await cam33(m*V(1.5,1.2,.1), m*V(.4,1.1,0), 50, "ha_6")
# every fish alone, large, swimming: fish62
func fish62(_a) -> void:
	await calm("day", "clear"); var i := 0; var box := Node3D.new(); root.add_child(box); var o := V(0,40,0)
	var e: Environment = Environment.new(); e.background_mode = 1; e.background_color = Color("16323a"); e.ambient_light_source = 2; e.ambient_light_color = Color(.6,.75,.85); e.ambient_light_energy = .55; e.tonemap_mode = 4
	for x in [[V(-45,40,0),Color(1,.92,.8),1.5],[V(-10,-130,0),Color(.5,.8,.9),.6]]: var l := DirectionalLight3D.new(); l.rotation_degrees = x[0]; l.light_color = x[1]; l.light_energy = x[2]; box.add_child(l)
	await cam33(o+V(0,0,1),o,40); c33.environment = e; main.hide(); for n in main.find_children("*","Light3D",true,false): n.hide()
	for d in lib().filter(func(x): return x.kind == 2):
		var m = d.scene.instantiate(); box.add_child(m); m.global_position = o; var b = m.get_node("Model"); b.transform = Transform3D(Basis(V(0,1,0),PI*.5),Vector3.ZERO); var s: AABB = b.get_aabb(); var r: float = max(s.size.z, s.size.y*1.6, s.size.x*1.6); b.position = -(b.basis*s.get_center())
		print("FISH ", d.id, " long ", s.size, " tris ", b.mesh.get_faces().size()/3, " on hook")
		await cam33(o+V(.0,.12,1.0).normalized()*r*1.55, o, 40, "fi_%s_side" % d.id); await cam33(o+V(-.85,.35,.75).normalized()*r*1.55, o, 40, "fi_%s_near" % d.id); m.queue_free(); await process_frame; i += 1
# stars in the eyes of somebody else: eyes62 <time>
func eyes62(a) -> void:
	await calm(a[0], "clear"); var g = guest47("Vera", outfits()[1], V(0,0,0), PI); await secs(1.5); g.set_process(false); var rf = g.body; rf.set_process(false); var f = rf.figure()
	for i in 4: f.show_state(0,0,0,[0.0,.3,.65,1.0][i]); f.reset_physics_interpolation(); await cam33(V(.18,1.62,.95),V(0,1.58,0),34,"ey_%d" % i)
	await cam33(V(.08,1.62,.5),V(0,1.6,0),30,"ey_4"); await cam33(V(.6,1.62,2.6),V(0,1.4,0),45,"ey_5")
# the bathing suit: swim62, on seats: sit61 Swim Hot, in all colors: suits62
func swim62(_a) -> void:
	await pre("day"); N("Cat").hide(); var f = fig(V(0,.02,.9), 0); f.robe = &"Swim"; await secs(.5); var o := V(0,1.0,.9)
	var b := 0
	for d in [V(0,0,-2.6),V(1.9,.3,-1.9),V(2.6,0,0),V(.8,.4,2.5)]: b += 1; await cam33(o+d, o, 50, "sw_%d" % b)
	await cam33(o+V(.3,.4,-1.0), o+V(0,.25,0), 45, "sw_5"); await cam33(o+V(.4,-.5,-.9), o+V(0,-.85,0), 45, "sw_6")
# changing at the stool: stool62 <time>
func stool62(a) -> void:
	await calm(a[0], "clear"); var t = N("HotTub"); var o: Vector3 = t.to_global(V(1.64,.45,.62)); await cam33(o+V(1.1,1.1,.9), o, 48, "st_1")
	t._towels.interacted.emit(); await secs(.6); await cam33(o+V(1.1,1.1,.9), o, 48, "st_2"); await cam33(o+V(.25,.55,.95), o+V(0,-.02,0), 40, "st_3")
	var m = N("Mirror").global_transform.orthonormalized(); pl.set_physics_process(false); main.get_node("Hud").hide(); before61(1.7); pl.get_node("Head/Camera").current = true; pl.get_node("Head/Camera").fov = 62; await secs(1.2); await snap("st_4")
	pl._head.rotation = Vector3(-.25,0,0); root.get_node("Events").item_requested.emit(hold("Tankard")); await secs(2.5); pl.get_node("Head/Camera/Hands").show(); await secs(.5); await snap("st_5")
# the legs of the bathing suit from close up: legs62
func legs62(_a) -> void:
	await pre("day"); N("Cat").hide(); var f = walker("Swim", V(0,.02,.9), 0); f.global_position = V(0,.02,.9)
	for q in [["stand",V(0,0,0),0.0,60],["walk",V(0,0,-1.4),0.0,70],["walkb",V(0,0,-1.4),0.0,83],["run",V(0,0,-3.2),0.0,74],["sneak",V(0,0,-.9),1.0,80],["side",V(1.2,0,0),0.0,78]]:
		mo.fresh = true; mo.velocity = q[1]; mo.crouch = q[2]; f.global_position = V(0,.02,.9)-q[1]*(q[3]/60.0)
		for k in q[3]: f.global_position += q[1]/60.0; mo.advance(1.0/60.0)
		var o: Vector3 = V(0,.78 if q[0] != "sneak" else .55,.9); var i := 0
		for d in [V(1.0,.05,-.1),V(-1.0,.0,.1),V(.65,-.25,-.75),V(.7,.1,.75)]: i += 1; await cam33(o+d*.95, o, 44, "lg_%s_%d" % [q[0],i])
# arms and sleeves of the bathing suit from close up, in the poses of legs62: arms64
func arms64(_a) -> void:
	await pre("day"); N("Cat").hide(); var f = walker("Swim", V(0,.02,.9), 0)
	for q in [["stand",V(0,0,0),60],["w1",V(0,0,-1.4),64],["w2",V(0,0,-1.4),74],["w3",V(0,0,-1.4),84],["w4",V(0,0,-1.4),94],["r1",V(0,0,-3.2),70],["r2",V(0,0,-3.2),80]]:
		mo.fresh = true; mo.velocity = q[1]; f.global_position = V(0,.02,.9)-q[1]*(q[2]/60.0)
		for k in q[2]: f.global_position += q[1]/60.0; mo.advance(1.0/60.0)
		var o := V(0,1.12,.9); var i := 0
		for d in [V(1.0,.1,-.3),V(-1.0,.1,-.3),V(.5,.05,-1.0),V(.8,.2,.8)]: i += 1; await cam33(o+d*.95, o, 42, "ar_%s_%d" % [q[0],i])

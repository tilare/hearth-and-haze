extends "shot82.gd"
# The twelve points about the club. SHOT=shot83 bash dev/snap.sh
func still83() -> Node:
	await in74("night"); await skip74(4, 20); var c = club79(); pl.global_position = c.to_global(V(-1.25,.004,.95)); await secs(1); return c
func corners83(_a) -> void:
	var c = await still83()
	await c74(V(.95,.17,-.60), V(1.2,.26,-1.02), 60, "e_speaker"); await c74(V(-1.18,.17,-.12), V(-1.43,.07,-.27), 55, "e_cheese"); await c74(V(-1.20,.16,-.42), V(-1.50,.08,-.30), 60, "e_cheese2"); await c74(V(-1.35,.32,-.20), V(-1.50,.05,-.30), 60, "e_cheese3")
	await c74(V(-1.14,.17,.92), V(-1.05,.24,1.35), 65, "e_cloak"); await c74(V(-.95,.27,1.05), V(-.95,.27,1.35), 60, "e_cloak2")
	await c74(V(.42,.60,1.0), V(.42,.58,1.35), 60, "e_shelf"); await c74(V(.15,.62,1.08), V(.42,.58,1.35), 60, "e_shelf2"); await c74(V(1.05,.17,.05), V(1.31,.12,.09), 45, "e_acorn"); await c74(V(1.13,.16,.36), V(1.285,.11,.36), 40, "e_pipe")
	pl.global_position = c.to_global(V(-1.85,.01,.28)); await secs(1)
	await c74(V(-1.86,.16,.14), V(-1.88,.14,-.03), 80, "e_basin"); await c74(V(-1.78,.16,.04), V(-1.82,.10,-.04), 70, "e_basin2"); await c74(V(-1.72,.14,.02), V(-1.71,.11,-.05), 70, "e_rag"); await c74(V(-2.10,.14,.31), V(-2.25,.07,.31), 80, "e_stall"); await c74(V(-2.10,.14,.52), V(-2.25,.07,.50), 80, "e_stall2")
# what shows through: everything beyond the club is a glaring green, and nothing hides what is behind
func holes83(a) -> void:
	var c = await still83(); c._air.background_mode = Environment.BG_COLOR; c._air.background_color = Color(0,1,0); c._air.background_energy_multiplier = 6.0; c._air.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; c._air.ambient_light_color = Color.WHITE; c._air.ambient_light_energy = 2.5; c._air.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED; c._air.glow_enabled = false; c._air.ssr_enabled = false; c._air.fog_enabled = false; c._air.volumetric_fog_enabled = false; c._crowd.hide()
	for q in [["n",V(0,.5,-.3),V(0,.5,-1.35),100],["n2",V(-1.0,.5,-.6),V(-1.1,.45,-1.35),95],["n3",V(1.0,.55,-.5),V(1.1,.55,-1.35),95],["e",V(.75,.5,0),V(1.6,.5,0),100],["e2",V(.8,.5,-.6),V(1.6,.5,-1.0),90],["e3",V(1.0,.6,.7),V(1.6,.4,.95),95],["s",V(-.6,.75,.5),V(-.6,.75,1.35),95],["s2",V(.4,.75,.5),V(.4,.75,1.35),95],["s3",V(1.1,.5,.75),V(1.1,.5,1.35),100],["w",V(-.8,.75,.2),V(-1.6,.75,.2),95],["w2",V(-.95,.5,-.7),V(-1.6,.5,-.8),100],["w3",V(-.8,.75,.7),V(-1.6,.8,.9),95],["w4",V(-1.2,.2,-.95),V(-1.6,.3,-1.1),95],
		["f0",V(-1.3,.2,.9),V(-1.31,0,.9),100],["f1",V(-.9,.25,.8),V(-.9,0,.81),100],["f2",V(0,.25,.85),V(0,0,.86),100],["f3",V(1.1,.25,.8),V(1.1,0,.81),100],["f4",V(1.1,.25,-.4),V(1.1,0,-.41),100],["f5",V(-1.1,.25,-.4),V(-1.1,0,-.41),100],["f6",V(-1.1,.25,.3),V(-1.1,0,.31),100],["f7",V(1.52,.25,.8),V(1.52,0,.81),100],["f8",V(-1.35,.15,-1.1),V(-1.45,0,-1.25),100],["f9",V(1.3,.2,.2),V(1.45,0,.2),100],["g1",V(-1.35,.62,.1),V(-1.36,.44,.1),100],["g2",V(.2,.62,1.05),V(.2,.44,1.06),100],["g3",V(-1.3,.25,.6),V(-1.3,.44,.61),100],["g4",V(.1,.25,1.0),V(.1,.44,1.01),100],["st",V(.6,.35,-.95),V(.6,.09,-1.1),100],["st2",V(-.7,.25,-1.1),V(-.86,.1,-1.3),100],
		["j1",V(-1.95,.28,-.62),V(-2.2,.10,-.55),100],["j2",V(-2.2,.28,-.52),V(-1.6,.25,-.66),95],["c1",V(-.8,.6,0),V(-.79,1.05,0),110],["c2",V(.8,.6,0),V(.81,1.05,0),110],["c3",V(0,.6,.9),V(.01,1.05,.9),110],["j3",V(-1.35,.35,-.95),V(-1.62,.25,-.6),80],["j4",V(-1.35,.1,-.35),V(-1.62,.25,-.62),80],["b1",V(1.0,.144,.62),V(1.55,.55,.5),80],["b2",V(1.0,.144,-.55),V(1.55,.5,-.55),80],["b3",V(1.45,.18,-.62),V(1.55,.02,-.60),100],["wj",V(-1.2,.2,-.62),V(-1.6,.22,-.62),75],["wd",V(-1.25,.15,.97),V(-1.6,.12,.97),75],
		["ws",V(-1.85,.2,.3),V(-2.2,.0,.5),100],["ws2",V(-1.95,.2,.2),V(-1.7,.18,.3),100],["ws3",V(-1.9,.15,.35),V(-1.9,.05,-.06),100],["ws4",V(-1.95,.2,.2),V(-1.75,.37,.6),100]]:
		if a.size() and a[0] != "" and not (q[0] in a): continue
		if q[0].begins_with("ws") or q[0] in ["j1", "j2"]: pl.global_position = c.to_global(V(-1.85,.01,.28)) if not (q[0] in ["j1", "j2"]) else c.to_global(V(-1.9,.13,-.62)); await secs(.6)
		await c74(q[1], q[2], q[3], "h_" + q[0])
	c.get_node("Hall/Hall").hide(); await c74(V(0,.5,-.3), V(0,.5,-1.35), 100, "hx_control")	# must be found: proves that a hole would be seen
func surf83(a) -> void:
	await in74("night"); await skip74(0, 30); var c = club79(); c._air.ambient_light_energy = 1.5; c.get_node("%Confetti").hide(); pl.global_position = c.to_global(V(-1.25,.004,.95)); await secs(1.0); c._crowd.call_up(3); var t0 := Time.get_ticks_msec()
	for t in a:
		while Time.get_ticks_msec() - t0 < float(t) * 1000: await process_frame
		var m = c._crowd.mouse_called(c._crowd._star()); var p: Vector3 = m.position; await c74(p + V(.30,.10,.30), p - V(0,.03,0), 60, "s_%s" % t); await c74(V(.62,.20,.62), V(-.15,.08,-.25), 72, "s_%s_far" % t)
func pipe83(_a) -> void:
	var c = await still83(); var out := {}
	for m in home74("PipeHome").find_children("*", "MeshInstance3D", true, false):
		if not m.is_visible_in_tree() or not m.mesh or str(m.get_path()).contains("Own"): continue
		var b = m.get_aabb(); print("PIPE ", m.name, " ", c.to_local(m.global_transform * b.position), " ", c.to_local(m.global_transform * b.end))
		for s in m.mesh.get_surface_count():
			for v in m.mesh.surface_get_arrays(s)[0]: var p = c.to_local(m.global_transform * v); var k := int(round(p.z*250)); if not out.has(k): out[k] = [p, p]; 
			for v in m.mesh.surface_get_arrays(s)[0]: var p = c.to_local(m.global_transform * v); var k := int(round(p.z*250)); if out.has(k): out[k] = [out[k][0].min(p), out[k][1].max(p)]
	var ks = out.keys(); ks.sort(); for k in ks: print("Z %.3f x %.4f..%.4f y %.4f..%.4f" % [k/250.0, out[k][0].x, out[k][1].x, out[k][0].y, out[k][1].y])
	for m in c.get_node("Bar/Tap").find_children("*", "MeshInstance3D", true, false): var b = m.global_transform * m.get_aabb(); print("TAP ", m.name, " ", c.to_local(b.position), c.to_local(b.end))
	var L = c.get_node("Hall"); for n in ["CheeseLight"]: print(n, " ", L.get_node_or_null(n))

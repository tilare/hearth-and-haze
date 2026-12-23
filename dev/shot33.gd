extends "mir33.gd"
# The things from props33: things <time>: the table and the hourglass from near and from eye height. beer: every level and tilt. joint: burning down. flip: the hourglass turning.
var c33: Camera3D
func cam33(from: Vector3, to: Vector3, fov := 40.0, n := "") -> void:
	if not c33: c33 = Camera3D.new(); root.add_child(c33); c33.near = .01; c33.cull_mask = pl.get_node("Head/Camera").cull_mask
	c33.make_current(); c33.fov = fov; c33.global_position = from; c33.look_at(to); await secs(.25)
	if n: await snap(n)
func things(a) -> void:
	var t := str(a[0]); main.get_node("Hud").hide(); await sky(t,"clear"); at(V(-.4,.02,.4), 20, -8); await secs(1.5); var T = N("ApothecaryTable"); var j = T.get_node("JointHome/Joint"); j.left = 1.0; j.visible = true; T._ash = 1.0; T._show_ash(); var g := func(x,y,z) -> Vector3: return T.to_global(V(x,y,z))
	await cam33(g.call(.02,1.6,1.05), g.call(.05,.85,0), 50, "t_table_"+t); await cam33(g.call(.02,1.16,.46), g.call(.02,.83,.17), 42, "t_tray_"+t); await cam33(g.call(-.10,.93,.36), g.call(-.055,.835,.16), 40, "t_buds_"+t)
	await cam33(g.call(.20,.95,.42), g.call(.12,.83,.22), 38, "t_papers_"+t); await cam33(g.call(.29,.98,.40), g.call(.29,.83,.2), 40, "t_ash_"+t)
	await cam33(g.call(.02,1.08,.28), g.call(-.005,.93,-.2), 42, "t_caps_"+t); await cam33(g.call(.10,.89,.12), g.call(-.01,.95,-.2), 42, "t_gills_"+t)
	var h = N("Hourglass"); var k := func(x,y,z) -> Vector3: return h.to_global(V(x,y,z)); at(V(0,.02,0),0,0)
	await cam33(k.call(.45,1.6,1.9), k.call(0,.8,0), 45, "t_hour_"+t); await cam33(k.call(0,1.33,.98), k.call(0,1.10,0), 50, "t_hlean_"+t); await cam33(k.call(.35,1.30,.42), k.call(0,1.14,0), 50, "t_hnear_"+t); await cam33(k.call(0,.85,.8), k.call(0,.5,0), 50, "t_hfoot_"+t)
func flip(_a) -> void:
	main.get_node("Hud").hide(); await sky("day","clear"); at(V(0,.02,0),0,0); var h = N("Hourglass"); var k := func(x,y,z) -> Vector3: return h.to_global(V(x,y,z)); h.set_process(true)
	var i := 0
	for r in [.05,.5,.95]: h.set_process(false); h._run = r; h._pour_sand(); await cam33(k.call(.1,1.25,.75), k.call(0,1.12,0), 46, "f_run%d" % i); i += 1
	h.set_process(true); h._on_entered(); h._flip(); await secs(.55); await snap("f_mid"); await secs(1.5); await snap("f_after")
func beer(_a) -> void:
	main.get_node("Hud").hide(); await sky("day","clear"); at(V(-.4,.02,.4), 20, -6); await secs(.5); var it = N("ApothecaryTable")._tankard; it.fill = 1.0; it.foam = 1.0;
	var T = N("ApothecaryTable"); var p: Vector3 = it.global_position
	var i := 0
	for q in [[1.0,1.0],[1.0,.5],[.8,.24],[.4,.2],[.12,.1]]:
		it._mark = .143; it._sticks = .9; it.fill = q[0]; it.foam = q[1]; await cam33(p+T.global_basis*V(.05,.34,.22), p+V(0,.11,0), 34); it.foam = q[1]; await snap("b_%d" % i); i += 1
	T._tankard_home.request(); await secs(1.2); pl.get_node("Head/Camera").make_current(); it.fill = .8; it.foam = .5; await secs(.4); await snap("b_own"); it.set_process(false); it.lift = 1.0; await secs(.6); await snap("b_drink"); it.lift = .6; await secs(.4); await snap("b_lift")
func pour(_a) -> void:
	main.get_node("Hud").hide(); await sky("day","clear"); at(V(-.4,.02,.4), 20, -6); await secs(.5); var T = N("ApothecaryTable"); T._tankard.fill = 0; T._pour(); await secs(.9); var s: Vector3 = T.get_node("Visual/PourSpot").global_position
	for i in 3: await cam33(s+T.global_basis*V(.18,.30,.30), s+V(0,.12,0), 42, "p_%d" % i); await secs(.35)
func burn(_a) -> void:
	main.get_node("Hud").hide(); await sky("day","clear"); at(V(-.4,.02,.4), 20, -6); var T = N("ApothecaryTable"); T.get_node("Tray").interact(); await secs(3.0); var it = T._joint; var cam: Node3D = pl.get_node("Head/Camera"); var i := 0
	for q in [[1.0,.5],[.8,7.0],[.45,.5],[.05,7.0]]:
		it.left = q[0]; it.set_process(false); it._ember_energy = q[1]; it._ember_material.set_shader_parameter("emission_energy", q[1]); it._paper.set_shader_parameter("heat", q[1]); await secs(.2); var m: Vector3 = it.to_global(V(0,0,-.07)); await cam33(m+cam.global_basis*V(-.04,.09,.17), m, 36, "j_%d" % i); i += 1
# twin: a full mug and a burning joint in the hands of the wizard in the mirror
func twin(a) -> void:
	var n := str(a[0]); await take32(n); var it = pl.get_node("Head/Camera/Hands").home.item
	if n == "Tankard": it.fill = .8; it.foam = .7
	else: it.left = .5
	var c := Camera3D.new(); root.add_child(c); c.cull_mask = 1048575-64; c.near = .05; c.make_current(); M().set_process(false); R().watched = true; await secs(.8)
	var key := OmniLight3D.new(); root.add_child(key); key.omni_range = 4.5; key.light_energy = .9; key.light_cull_mask = 32; key.global_position = R()._body.global_transform*V(.6,2.2,-2.0)
	for u in 2:
		await lift_to(n, u); var h: Vector3 = R()._pose.reach_at[1]; var b: Basis = R()._body.global_basis.orthonormalized()
		var i := 0
		for q in [V(.1,.55,-.35),V(0,.1,-.6)]: c.global_position = h+b*q; c.look_at(h); c.fov = 34; await secs(.1); await snap("tw_%s_%d%d" % [n,u,i]); i += 1

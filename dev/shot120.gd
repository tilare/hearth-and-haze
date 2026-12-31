extends "shot102.gd"
# The rug during trips. rug120 <prism_tabs|wisecaps|star_tincture> <time>: from above, across and close by.
func rug120(a) -> void:
	await ready86(str(a[1])); T = root.get_node("Trips")
	if str(a[0]) == "wisecaps": await wise102(.45, .7)
	else:
		T.begin(T.all.filter(func(t): return str(t.id) == str(a[0]))[0]); T.skip_stage(); await secs(.2); T._elapsed = T.current.peak_seconds*.45; await secs(2.0)
	var i := 0
	for q in [[V(-1.9,1.65,2.6), V(.5,0,-.2), 62], [V(.9,.8,1.9), V(.5,0,.8), 50], [V(.3,1.9,1.5), V(.3,0,.1), 62]]:
		await cam33(q[0], q[1], q[2], "rt_%s%d" % [str(a[0]).left(4), i]); i += 1
# planets120 <name>: the three planets of Star Tincture, each close up, and the giant as one sees it from the room
func planets120(a) -> void:
	await ready86("night"); T = root.get_node("Trips"); T.begin(T.all.filter(func(t): return str(t.id) == "star_tincture")[0]); T.skip_stage(); T._process(.01); T._process(.01); await secs(4.0)
	var axis := V(.25,1,.15).normalized(); var o := V(0,1.65,.6); var i := 0
	for q in [[V(.45,.85,-.35), 62], [V(.45,.85,-.35), 34], [V(-.62,.62,.35), 16], [V(.1,.8,.62), 10]]:
		var d: Vector3 = q[0].normalized().rotated(axis, -Time.get_ticks_msec()*.001*.022); await cam33(o, o+d, q[1], "pl_%s%d" % [a[0], i]); i += 1
# turn120 <name> <degrees a second>: Prism Tabs while the head turns, through the wizard's own eyes
func turn120(a) -> void:
	await ready86("night"); T = root.get_node("Trips"); T.begin(T.all.filter(func(t): return str(t.id) == "prism_tabs")[0]); T.skip_stage(); await secs(.2); T._elapsed = T.current.peak_seconds*.45; await secs(2.0)
	pl.set_physics_process(false); var h = pl.get_node("Head"); h.global_position = V(-1.2,1.6,1.6); pl.get_node("Head/Camera").make_current(); h.global_rotation = V(0,deg_to_rad(60),0)
	for i in 4:
		var t0 := Time.get_ticks_msec()
		while Time.get_ticks_msec()-t0 < 350: h.rotate_y(-deg_to_rad(float(a[1]))*root.get_process_delta_time()); await process_frame
		main.get_node("Hud").hide(); root.get_texture().get_image().save_png(out+"tu_%s%d.png" % [a[0], i])
# room120: the land in islands, the same frozen moment with exact boxes and with 95 m around everything, in twelve directions
func room120(_a) -> void:
	await ready86("day"); T = root.get_node("Trips"); T.begin(T.all.filter(func(t): return str(t.id) == "star_tincture")[0]); T.skip_stage(); T._process(.01); var worst := 0.0
	var I = main.find_child("Islands", true, false); var cam := Camera3D.new(); root.add_child(cam); cam.make_current(); cam.far = 4000.0; main.get_node("Hud").hide(); root.msaa_3d = 0; root.use_taa = false; pl.get_node("Head/Camera/Hands").hide()
	for share in [.13, .5]:
		T._elapsed = share*T.current.peak_seconds; T.set_process(false); T._update_shaders(); await secs(1.5); Engine.time_scale = 0.0
		for k in 12:
			cam.fov = 70 if k < 8 else 20; cam.look_at_from_position(V(0,6,-9), V(0,6,-9)+V(sin(k*TAU/8.0+.3),-.35,-cos(k*TAU/8.0+.3))); var im := []
			for w in 3:
				if w == 1: for t in I._large+I._small: t.custom_aabb = AABB(); t.extra_cull_margin = 95.0
				if w == 2: I._break(true)
				for i in 12: await process_frame
				var g := root.get_texture().get_image(); g.resize(64,36,Image.INTERPOLATE_LANCZOS); im.append(g); if k in [1,5]: root.get_texture().get_image().save_png(out+"bx_%d_%d%d.png" % [int(share*100),k,w])
			var off := func(a, b) -> float:
				var m := 0.0
				for x in 64: for y in 36: var p: Color = a.get_pixel(x,y); var q: Color = b.get_pixel(x,y); m = maxf(m, absf(p.r-q.r)+absf(p.g-q.g)+absf(p.b-q.b))
				return m
			print("BOXES %d%% view %d: exact against wide %.3f, exact against itself %.3f" % [int(share*100), k, off.call(im[2],im[1]), off.call(im[0],im[2])])
		Engine.time_scale = 1.0; T.set_process(true)
# orbit120: the companion of the ringed giant, all the way around, eight times
func orbit120(_a) -> void:
	await ready86("night"); T = root.get_node("Trips"); T.begin(T.all.filter(func(t): return str(t.id) == "star_tincture")[0]); T.skip_stage(); T._process(.01); T._elapsed = .02*T.current.peak_seconds; T.set_process(false); T._update_shaders(); await secs(2.0)
	var cam := Camera3D.new(); root.add_child(cam); cam.fov = 78; cam.make_current(); main.get_node("Hud").hide(); var axis := V(.25,1,.15).normalized(); var t := Time.get_ticks_msec()*.001
	for k in 8:
		var until := t + 17.5; Engine.time_scale = 12.0
		while t < until: await process_frame; t += root.get_process_delta_time()
		Engine.time_scale = 1.0; cam.look_at_from_position(V(0,2,-7), V(0,2,-7)+V(.45,.85,-.35).normalized().rotated(axis, -t*.022)); await process_frame; await process_frame; root.get_texture().get_image().save_png(out+"or_%d.png" % k)

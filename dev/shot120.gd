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

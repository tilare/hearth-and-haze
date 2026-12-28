extends "perf33.gd"
# The club of the mice: whole frames in it on High and Max Beauty, and what it costs a wizard upstairs who has nothing to do with it.
func one(_n: String) -> Array:
	for i in 40: await process_frame
	var all: Array = []; var N := 150; var g := 0.0; var t := Time.get_ticks_usec()
	for i in N: await process_frame; var now := Time.get_ticks_usec(); all.append((now-t)/1e3); t = now; g += RenderingServer.viewport_get_measured_render_time_gpu(vp)
	all.sort(); return [all[N/2], g/N, all[int(N*.98)]]
func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0
	vp = root.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true); pl = main.get_node("Player"); var C = root.get_node("Climate"); C.speed = 0; var P = main.get_node("TowerRoom/Props"); h = pl.get_node("Head"); var c = P.get_node("MouseClub"); var d = P.get_node("SmallDoor")
	for i in 200: await process_frame
	pl.set_physics_process(false); pl.set_process(false)
	for q in [1, 0]:
		quality(q); pl.global_position = Vector3(0,.02,0); for i in 90: await process_frame
		look(Vector3(1.5,1.7,.5), Vector3(-5,1.6,.3)); var s := [0.0,0.0]
		for turn in 4: for on in [0,1]: c.visible = on == 1; c.process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED; var r: Array = await one(""); s[on] += r[0]/4
		print("%s, across the room: %.2f without, %.2f with it" % [["High","Max Beauty"][q], s[0], s[1]])
	pl.set_physics_process(true); pl.set_process(true); c.bring(pl); for i in 400: await process_frame
	var b = c._beat; b.skipped = 40*4*60/138.0 + 94.4+96+96-18 - root.get_node("Party").shared_seconds(); pl.set_physics_process(false); pl.set_process(false)
	for q in [1, 0]:
		quality(q); for i in 90: await process_frame
		for v in [["door", Vector3(-1.5,.144,.97), Vector3(.4,.24,-.3)], ["dance floor", Vector3(0,.144,.45), Vector3(0,.3,-1.1)], ["bar", Vector3(.7,.144,.35), Vector3(1.5,.17,-.05)], ["corner", Vector3(1.1,.144,-.62), Vector3(-1.0,.3,1.0)], ["gallery", Vector3(.75,.585,.92), Vector3(-.4,.25,-.6)], ["jar", Vector3(-2.3,.27,-.56), Vector3(-1.6,.2,-.62)], ["washroom", Vector3(-1.74,.144,.10), Vector3(-2.2,.15,.4)]]:
			pl.global_position = c.to_global(v[1]) - Vector3(0,.144,0); look(c.to_global(v[1]), c.to_global(v[2])); var r: Array = await one(""); print("%s, club, %s: %.2f ms, slowest %.2f, gpu %.2f" % [["High","Max Beauty"][q], v[0], r[0], r[2], r[1]])
	# perf74 <name of a video>: the same with a song on, and leaning in at the DJ's screen (needs the internet)
	if OS.get_cmdline_user_args().is_empty(): quit(); return
	pl.set_physics_process(true); pl.set_process(true); c._queue.add(OS.get_cmdline_user_args()[0], "Song"); var until := Time.get_ticks_msec() + 60000
	while not c._queue.sounding and Time.get_ticks_msec() < until: await process_frame
	for i in 300: await process_frame
	print("a song is on: ", c._queue.sounding, ", still ", not c._song.over)
	for q in [1, 0]:
		quality(q); pl.set_physics_process(false); pl.set_process(false); pl.global_position = c.to_global(Vector3(0,0,.35)); look(c.to_global(Vector3(0,.144,.35)), c.to_global(Vector3(0,.25,-1.0))); for i in 90: await process_frame
		var r: Array = await one(""); print("%s, song, dance floor: %.2f ms, slowest %.2f, gpu %.2f" % [["High","Max Beauty"][q], r[0], r[2], r[1]])
		pl.set_physics_process(true); pl.set_process(true); c._booth.get_node("Use").interact(); until = Time.get_ticks_msec() + 12000
		while Time.get_ticks_msec() < until: await process_frame
		r = await one(""); print("%s, song, at the screen: %.2f ms, slowest %.2f, gpu %.2f, page %s" % [["High","Max Beauty"][q], r[0], r[2], r[1], c._booth._page.ready_to_show]); c._booth._lean.leave(); for i in 200: await process_frame
	quit()

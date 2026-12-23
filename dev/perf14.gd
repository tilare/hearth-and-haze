extends "perf3.gd"
# The magic lantern with a real video (needs the internet), against the same view without it.
func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0
	vp = root.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true); var S = root.get_node("Settings"); var pl = main.get_node("Player"); pl.set_physics_process(false); var C = root.get_node("Climate"); C.speed = 0
	for i in 200: await process_frame
	C.clock = C.find_time("night").center; var l = main.find_child("MagicLantern", true, false); var p = l.get_node("Picture"); p.address = "https://www.youtube.com/watch?v=WhWc3b3KhnY"
	pl.global_position = Vector3(-1.8,.05,.6); pl.get_node("Head").look_at(Vector3(2.6,1.7,-.4))
	for q in [0,1]: set_q(S, q); await m("lantern off q%d" % q)
	l._toggle(); var t := Time.get_ticks_msec()
	while not p.playing and Time.get_ticks_msec() - t < 15000: await process_frame
	print("playing ", p.playing)
	for q in [0,1]: set_q(S, q); await m("lantern on q%d" % q)
	C.set_weather(C.find_weather(&"meteor_shower")) if C.has_method("set_weather") else null
	quit()
func set_q(S, q: int) -> void: S._loading = true; S.quality = q; S._loading = false; S.quality_changed.emit()

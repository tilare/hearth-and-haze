extends "perf78.gd"
# Star Tincture against none, whole frames, from the room, balcony and terrace: bash dev/run.sh perf92
func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0; var T = root.get_node("Trips")
	vp = root.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true); pl = main.get_node("Player"); root.get_node("Climate").speed = 0; h = pl.get_node("Head"); for i in 200: await process_frame
	var trip = T.all.filter(func(x): return x.id == &"star_tincture")[0]
	pl.set_physics_process(false); pl.set_process(false)
	for q in [1, 0]:
		quality(q)
		for v in [["across the room", Vector3(1.5,1.7,.5), Vector3(-5,1.6,.3)], ["to the arch", Vector3(0,1.65,3), Vector3(0,1.6,-6)], ["balcony", Vector3(0,1.65,-8.3), Vector3(-46,-60,-187)], ["terrace, back", Vector3(-6.4,1.7,-6), Vector3(-30,-20,40)]]:
			var out: Array = []; pl.global_position = Vector3(0,.02,0) if v[1].z > -5 else Vector3(0,.02,-7)
			for k in 3:
				if k == 1: T.begin(trip); T.skip_stage(); T._process(.01); T._elapsed = .02*trip.peak_seconds
				if k == 2: T._elapsed = .5*trip.peak_seconds
				look(v[1], v[2]); await wait78(90); var r: Array = await one(""); out.append("%.2f" % r[0])
			T._finish(); await wait78(60); print("%s, %s: none, peak, islands %s ms" % [["High","Max Beauty"][q], v[0], out])
	quit()

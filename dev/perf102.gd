extends "perf78.gd"
# Wisecaps against none, whole frames: bash dev/run.sh perf102
func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0; var T = root.get_node("Trips")
	vp = root.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true); pl = main.get_node("Player"); root.get_node("Climate").speed = 0; h = pl.get_node("Head"); for i in 200: await process_frame
	var trip = T.all.filter(func(x): return x.id == &"wisecaps")[0]
	pl.set_physics_process(false); pl.set_process(false)
	for q in [1, 0]:
		quality(q)
		for v in [["across the room", Vector3(1.5,1.7,.5), Vector3(-5,1.6,.3)], ["to the arch", Vector3(0,1.65,3), Vector3(0,1.6,-6)], ["to the hearth", Vector3(-1.6,1.6,1.2), Vector3(4.6,1.2,-.2)], ["balcony", Vector3(0,1.65,-8.3), Vector3(-46,-60,-187)]]:
			var out: Array = []; pl.global_position = Vector3(0,.02,0) if v[1].z > -5 else Vector3(0,.02,-7)
			for k in 3:
				if k == 1: T.begin(trip); T.skip_stage(); T._process(.01); T._elapsed = .2*trip.peak_seconds; T.strength = 1.0
				if k == 2: main.find_child("GreatTree", true, false)._begins = .5 - .5*52/trip.peak_seconds; T._elapsed = .5*trip.peak_seconds
				look(v[1], v[2]); await wait78(90); var r: Array = await one(""); out.append(" ".join(r.map(func(x): return "%.2f" % x)))
			T._finish(); await wait78(60); print("%s, %s: none, peak, with the tree %s ms" % [["High","Max Beauty"][q], v[0], out])
	quit()

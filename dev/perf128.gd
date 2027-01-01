extends "perf78.gd"
# What mirrored lights cost (climate/heaven.gdshaderinc, evening.gdshaderinc): whole frames without and with them, in turn: bash dev/run.sh perf128
func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0
	vp = root.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true); pl = main.get_node("Player"); var C = root.get_node("Climate"); C.speed = 0; h = pl.get_node("Head"); for i in 200: await process_frame
	pl.set_physics_process(false); pl.set_process(false); var R = main.get_node("RoomEnvironment"); quality(1); var t0 := Time.get_ticks_usec(); load("res://room/skyline.gd").new(R.get_node("LandShadow").range_tops); print("skyline once: %.1f ms" % ((Time.get_ticks_usec() - t0) / 1000.0))
	for v in [["room at sunset", .525, Vector3(0,.02,-2), Vector3(2.5,1.2,3.5)], ["moon on the lake", .72, Vector3(0,.02,-7.2), Vector3(95,-68,-170)], ["tub", .72, Vector3(-4.6,.5,-6.2), Vector3(-5.2,.8,-7.6)]]:
		C.clock = v[1]; var out: Array = []; pl.global_position = v[2]
		for t in 8:
			R.set_process(true); await wait78(3); R.set_process(false)
			if t % 2 == 0: for n in [&"evening_light", &"sun_shine", &"moon_shine"]: RenderingServer.global_shader_parameter_set(n, Vector4.ZERO)
			look(v[2] + Vector3(0,1.65,0), v[3]); await wait78(90); out.append("%.2f" % (await one(""))[0])
		print("Max Beauty, %s: without, with, ... %s" % [v[0], out])
	quit()

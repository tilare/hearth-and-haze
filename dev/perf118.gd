extends "perf78.gd"
# What each weather costs on the balcony, milliseconds of a whole frame, in turn: SIZE=2560x1440 bash dev/run.sh perf118
func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0
	vp = root.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true); pl = main.get_node("Player"); var C = root.get_node("Climate"); C.speed = 0; h = pl.get_node("Head"); for i in 200: await process_frame
	pl.set_physics_process(false); pl.set_process(false); C.clock = .32; quality(0); pl.global_position = Vector3(0,.02,-7); var out := {}
	for round in 2:
		for id in ["clear","rain","thunderstorm","snowfall","blizzard","autumn_wind","mist"]:
			C.set_weather(C.find_weather(StringName(id))); await create_timer(8.0).timeout; root.get_node("Events").slow_changes_skipped.emit(); await create_timer(2.0).timeout
			look(Vector3(0,1.65,-8.3), Vector3(-46,-60,-187)); await wait78(90); if not out.has(id): out[id] = []
			out[id].append("%.2f" % (await one(""))[0])
	for id in out: print("High, balcony, %s: %s" % [id, out[id]])
	quit()

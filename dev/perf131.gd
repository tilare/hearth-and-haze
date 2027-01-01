extends "perf78.gd"
# What the northern lights cost (10): whole frames with the old ones (dev/isolated/old_sky.txt, from before 2027-01-01), and with today's, in turn: bash dev/run.sh perf131
func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0
	vp = root.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true); pl = main.get_node("Player"); var C = root.get_node("Climate"); C.speed = 0; h = pl.get_node("Head"); for i in 200: await process_frame
	pl.set_physics_process(false); pl.set_process(false); var R = main.get_node("RoomEnvironment"); var sky: ShaderMaterial = R.sky; var now: Shader = sky.shader; var old := Shader.new(); old.code = FileAccess.get_file_as_string("res://dev/isolated/old_sky.txt"); quality(1); C.clock = .8; C.set_weather(C.find_weather(&"aurora")); for i in 1500: await process_frame
	for v in [["quiet", .06, Vector3(0,22,-60)], ["wild", 1.0, Vector3(0,22,-60)], ["wild, the valley", 1.0, Vector3(40,-50,-180)]]:
		var out: Array = []; R.aurora.held = v[1]; pl.global_position = Vector3(0,.02,-7.2)
		for t in 8:
			sky.shader = now if t % 2 == 1 else old; sky.set_shader_parameter("aurora", 1.0 if t % 2 == 0 else null); look(Vector3(0,1.65,-8.6), v[2]); await wait78(90); out.append("%.2f" % (await one(""))[0])
		print("Max Beauty, %s: before, now, ... %s" % [v[0], out])
	quit()

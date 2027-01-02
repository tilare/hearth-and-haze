extends "perf78.gd"
# What the sky of a thunderstorm costs (56): whole frames in turn without and with it, at four moments: bash dev/run.sh perf133
func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0
	vp = root.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true); pl = main.get_node("Player"); var C = root.get_node("Climate"); C.speed = 0; h = pl.get_node("Head"); for i in 200: await process_frame
	pl.set_physics_process(false); pl.set_process(false); quality(1); C.clock = .32; C.set_weather(C.find_weather(&"thunderstorm")); for i in 1500: await process_frame
	for age in [44.0, 62.0, 200.0, 455.0]:
		var out: Array = []; C.storm.age = age; await wait78(60); C.set_process(false); var full: Vector4 = C.storm.shown(); pl.global_position = Vector3(0,.02,-7.2)
		for t in 8: RenderingServer.global_shader_parameter_set(&"storm_sky", full if t % 2 == 1 else Vector4.ZERO); look(Vector3(0,1.65,-8.6), Vector3(0,22,-60)); await wait78(90); out.append("%.2f" % (await one(""))[0])
		C.set_process(true); print("Max Beauty, at %d: without, with, ... %s" % [age, out])
	quit()

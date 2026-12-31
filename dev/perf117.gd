extends "perf78.gd"
# What the crops cost: whole frames without and with them, in turn: bash dev/run.sh perf117
func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0
	vp = root.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true); pl = main.get_node("Player"); var C = root.get_node("Climate"); C.speed = 0; h = pl.get_node("Head"); for i in 200: await process_frame
	pl.set_physics_process(false); pl.set_process(false); C.clock = .32; var F = main.get_node("ValleyLife/Crops"); quality(0)
	for v in [["balcony", Vector3(-46,-60,-187), 75.0], ["lens on the wheat", Vector3(-21,-64,-81), 9.0], ["lens on the lavender", Vector3(5,-63,-139), 5.0]]:
		var out: Array = []; pl.global_position = Vector3(0,.02,-7)
		for t in 6: F.visible = t % 2 == 1; h.get_node("Camera").fov = v[2]; look(Vector3(0,1.65,-8.3), v[1]); await wait78(90); out.append("%.2f" % (await one(""))[0])
		print("High, %s: without, with, ... %s" % [v[0], out])
	quit()

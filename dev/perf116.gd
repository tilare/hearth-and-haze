extends "perf78.gd"
# What mountains, falls and the clouds at the peaks cost: whole frames without and with them, in turn: bash dev/run.sh perf116
func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0
	vp = root.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true); pl = main.get_node("Player"); var C = root.get_node("Climate"); C.speed = 0; h = pl.get_node("Head"); for i in 200: await process_frame
	pl.set_physics_process(false); pl.set_process(false); C.clock = .32; var F = ["Range","Falls","PeakClouds"].map(func(n): return main.get_node("ValleyLife/"+n))
	for q in ([0] if "high" in OS.get_cmdline_user_args() or OS.has_environment("HIGH") else [1, 0]):
		quality(q)
		for v in [["balcony", Vector3(0,1.65,-8.3), Vector3(-46,-60,-187)], ["balcony, lake", Vector3(0,1.65,-8.3), Vector3(120,-60,-200)], ["straight down", Vector3(0,1.9,-9.2), Vector3(-10,-60,-60)], ["terrace, back", Vector3(-6.4,1.7,-6), Vector3(-30,-20,40)], ["falls, close", Vector3(0,1.65,-8.3), Vector3(334,0,-476)], ["telescope on the Mountain", Vector3(0,1.65,-8.3), Vector3(-60,135,-740), 4.5], ["to the arch", Vector3(0,1.65,3), Vector3(0,1.6,-6)]]:
			var out: Array = []; pl.global_position = Vector3(0,.02,0) if v[1].z > -5 else Vector3(0,.02,-7)
			for t in 6:
				for f in F: f.visible = t % 2 == 1
				h.get_node("Camera").fov = v[3] if v.size() > 3 else 75.0; look(v[1], v[2]); await wait78(60); var r: Array = await one(""); out.append("%.2f" % r[0]); if t == 5: out.append("%.2f million triangles, %d calls" % [RenderingServer.viewport_get_render_info(vp, 0, 1)/1e6, RenderingServer.viewport_get_render_info(vp, 0, 2)])
			print("%s, %s: without, with, ... %s" % [["High","Max Beauty"][q], v[0], out])
	quit()

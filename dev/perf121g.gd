extends "perf121f.gd"
# Every other picture that is drawn besides the main one (orb, mirror, ...), and what it costs, facing each way
func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0
	vp = root.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true); pl = main.get_node("Player"); h = pl.get_node("Head"); var C = root.get_node("Climate"); C.speed = 0; await process_frame; C.clock = C.find_time("sunset").center
	pl.set_physics_process(false); pl.set_process(false); h.set_process(false); var S := root.find_children("*","SubViewport",true,false); for s in S: RenderingServer.viewport_set_measure_render_time(s.get_viewport_rid(), true)
	V["kitchen"] = [Vector3(1.0,1.6,.6),Vector3(-5,1.2,.7)]
	for v in ["wide","back","mirror","kitchen"]:
		look(V[v][0], V[v][1]); for i in 250: await process_frame
		var f := await frame(100); print("SAVES at %s: frame %.2f, main picture gpu %.2f" % [v, f, RenderingServer.viewport_get_measured_render_time_gpu(vp)])
		for s in S:
			if not is_instance_valid(s): continue
			var g := RenderingServer.viewport_get_measured_render_time_gpu(s.get_viewport_rid()); var c := RenderingServer.viewport_get_measured_render_time_cpu(s.get_viewport_rid())
			if s.render_target_update_mode != SubViewport.UPDATE_DISABLED: print("SAVES   %s mode %d size %s gpu %.2f cpu %.2f world %s seen %s" % [main.get_path_to(s), s.render_target_update_mode, s.size, g, c, s.own_world_3d, s.get_parent().is_visible_in_tree() if s.get_parent() is Node3D else "-"])
	quit()

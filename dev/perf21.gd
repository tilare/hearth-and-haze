extends "perf3.gd"
# The ward: from inside the room and filling the view, in the rain, against no ward.
func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0
	vp = root.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true); var S = root.get_node("Settings"); var pl = main.get_node("Player"); pl.set_physics_process(false); pl.set_process(false); var C = root.get_node("Climate"); C.speed = 0;
	await process_frame; await process_frame; C.clock = C.find_time("day").center; C.set_weather(C.find_weather("rain"))
	for i in 300: await process_frame
	var w = main.get_node("TowerRoom/Props/ArchWard"); var h = pl.get_node("Head")
	for q in [0,1]:
		S._loading = true; S.quality = q; S._loading = false; S.quality_changed.emit()
		for d in [[Vector3(0,1.6,-2.5),"room"],[Vector3(0,1.6,-5.2),"close"]]:
			h.global_position = d[0]; h.look_at(Vector3(0,1.6,-9))
			for on in [false,true]: w.up = on; w._settle(); await m("%s ward %s q%d" % [d[1], on, q])
	quit()

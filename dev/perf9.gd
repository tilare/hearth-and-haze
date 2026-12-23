extends "perf3.gd"
func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0
	vp = root.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true); var S = root.get_node("Settings"); var pl = main.get_node("Player"); pl.set_physics_process(false); var C = root.get_node("Climate"); C.speed = 0; var arch = main.get_node("TowerRoom/Furnishings/Daylight/Arch")
	print(root.size); for i in 200: await process_frame
	for q in [0,1]:
		S._loading = true; S.quality = q; S._loading = false; S.quality_changed.emit()
		for t in ["day","night"]:
			C.clock = C.find_time(t).center; pl.global_position = Vector3(1.9,.05,2.6); pl.get_node("Head").global_rotation = Vector3(0,.6,0); await m("%s room n q%d" % [t,q]); pl.global_position = Vector3(-1.6,.05,-2.6); pl.get_node("Head").global_rotation = Vector3(0,3.75,0); await m("%s room s q%d" % [t,q]); pl.global_position = Vector3(-.4,.05,-7.2); pl.get_node("Head").global_rotation = Vector3(-.3,-.1,0); await m("%s valley q%d" % [t,q])
		arch.shadow_enabled = false; C.clock = C.find_time("day").center; pl.global_position = Vector3(1.9,.05,2.6); pl.get_node("Head").global_rotation = Vector3(0,.6,0); await m("no arch shadow q%d" % q); arch.shadow_enabled = true
	quit()

extends "perf3.gd"
# The volumetric fire: from the armchair's distance and filling the view, against no flames.
func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0
	vp = root.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true); var S = root.get_node("Settings"); var pl = main.get_node("Player"); pl.set_physics_process(false); pl.set_process(false); var C = root.get_node("Climate"); C.speed = 0
	for i in 200: await process_frame
	var f = main.get_node("TowerRoom/Props/Fireplace"); var h = pl.get_node("Head")
	for q in [0,1]:
		S._loading = true; S.quality = q; S._loading = false; S.quality_changed.emit()
		for d in [[Vector3(0,1.2,2.8),"chair"],[Vector3(0,.8,.55),"close"]]:
			h.global_position = f.to_global(d[0]); h.look_at(f.to_global(Vector3(0,.6,-.4)))
			for on in [false,true]: f._flames.layers = 1 if on else 0; await m("%s fire %s q%d" % [d[1], on, q])
	quit()

extends "perf3.gd"
# The mirror filling the view, against the same view with the picture switched off; the full aquarium up close; the line out.
func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0
	vp = root.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true); var S = root.get_node("Settings"); var pl = main.get_node("Player"); pl.set_physics_process(false); pl.set_process(false); var C = root.get_node("Climate"); C.speed = 0; var P = main.get_node("TowerRoom/Props"); var M = P.get_node("Mirror"); var g = P.get_node("Aquarium"); var h = pl.get_node("Head")
	await process_frame; await process_frame; C.clock = C.find_time("day").center
	for d in load("res://fishing/catch_library.gd").of_kind(2): for n in d.most: g._add(d, Vector3(0,.1,0))
	for i in 250: await process_frame
	var look := func(from: Vector3, to: Vector3) -> void: pl.global_position = Vector3(from.x,0,from.z); h.global_position = from; h.look_at(to)
	for q in [0,1]:
		S._loading = true; S.quality = q; S._loading = false; S.quality_changed.emit()
		look.call(M.to_global(Vector3(0,1.6,1.5)), M.to_global(Vector3(0,1.3,0))); await m("mirror q%d" % q); look.call(M.to_global(Vector3(0,1.5,.45)), M.to_global(Vector3(0,1.3,0))); await m("mirror close q%d" % q)
		M.set_process(false); M._view.render_target_update_mode = 0; await m("close, picture off q%d" % q); M.set_process(true)
		look.call(g.to_global(Vector3(0,1.25,.9)), g.to_global(Vector3(0,1.1,0))); await m("globe q%d" % q); g.hide(); await m("no globe q%d" % q); g.show()
		look.call(Vector3(-.6,1.6,-3.4), Vector3(-1.8,1.0,4.4)); await m("across the room q%d" % q); M.set_process(false); M._view.render_target_update_mode = 0; await m("across, off q%d" % q); M.set_process(true)
	quit()

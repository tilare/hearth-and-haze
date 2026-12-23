extends "perf3.gd"
# The jar filling the view at each level, the egg glowing, the dragon in the sky; each against the same view without it.
func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0
	vp = root.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true); var S = root.get_node("Settings"); var pl = main.get_node("Player"); pl.set_physics_process(false); pl.set_process(false); var C = root.get_node("Climate"); C.speed = 0; var P = main.get_node("TowerRoom/Props"); var j = P.get_node("JarUniverse"); var e = P.get_node("MysteriousEgg"); var h = pl.get_node("Head"); var p = main.get_node("PassersBy")
	print("window ", root.size); await process_frame; await process_frame; C.clock = C.find_time("day").center; j.stars = 24
	for i in 250: await process_frame
	var look := func(from: Vector3, to: Vector3) -> void: pl.global_position = Vector3(from.x,0,from.z); h.global_position = from; h.look_at(to)
	for q in [0,1]:
		S._loading = true; S.quality = q; S._loading = false; S.quality_changed.emit()
		look.call(j.to_global(Vector3(0,1.05,.42)), j.to_global(Vector3(0,.99,0)))
		for l in 3: j.level = l; j._depth = l; await m("jar level %d q%d" % [l,q])
		j.hide(); await m("no jar q%d" % q); j.show(); look.call(Vector3(0,1.6,-7.6), Vector3(0,12,-150)); await m("valley q%d" % q); p.send(&"dragon"); p._along = .45; await m("dragon q%d" % q); p._arrive()
	quit()

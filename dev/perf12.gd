extends "perf3.gd"
# Worst cases of stage 9 part 2: smoke filling the view, and the kitchen.
func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0
	vp = root.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true); var S = root.get_node("Settings"); var pl = main.get_node("Player"); pl.set_physics_process(false); var C = root.get_node("Climate"); C.speed = 0;
	var mo = pl.get_node("Head/Camera/Mouth"); print(root.size); for i in 200: await process_frame
	C.clock = C.find_time("day").center
	for q in [0,1]:
		S._loading = true; S.quality = q; S._loading = false; S.quality_changed.emit()
		pl.global_position = Vector3(1.9,.05,2.6); pl.get_node("Head").global_rotation = Vector3(0,.6,0); await m("no smoke q%d" % q)
		for id in ["puff","ring","jellyfish","dragon"]:
			var held := []; var n := 3 if id == "puff" else 1
			for k in n: held.append(mo.blow(mo.puff if id == "puff" else mo.library.find(id), 1.0, Color.WHITE, mo.global_transform))
			for i in 30: await process_frame
			for s in held: s.set_process(false); s._material.set_shader_parameter("form", 1.0); s._material.set_shader_parameter("dissolve", .1); s.global_position = mo.global_position - mo.global_basis.z * .45; s.scale = Vector3.ONE * 1.6
			await m("%s in the face q%d" % [id, q]); for s in held: s.queue_free()
		pl.global_position = Vector3(-2.6,.05,.4); pl.get_node("Head").global_rotation = Vector3(0,1.8,0); await m("kitchen q%d" % q)
	quit()

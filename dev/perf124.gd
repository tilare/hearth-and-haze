extends "perf121f.gd"
# Pictures of a saving against the state before, with time standing still: dev/isolated/v_<view>_<before|before2|after>.png; "before2" shows what differs by itself
func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0
	vp = root.get_viewport_rid(); pl = main.get_node("Player"); h = pl.get_node("Head"); var C = root.get_node("Climate"); C.speed = 0; await process_frame; C.clock = C.find_time("sunset").center
	pl.set_physics_process(false); pl.set_process(false); h.set_process(false); main.get_node("Hud").hide(); var M = main.get_node("TowerRoom/Props/Mirror")
	var S := {"wide": V.wide, "back": V.back, "mirror": V.mirror, "shelf": [Vector3(-1,1.7,-1), Vector3(-4.8,2.3,2)], "table": [Vector3(1.9,1.6,1.9),Vector3(3.5,.8,3.6)], "balcony": V.balcony, "valley": [Vector3(0,1.6,-7.8), Vector3(-20,-30,-90)], "glass": [Vector3(-1.9,1.6,3.4),Vector3(-2.3,1.2,4.9)]}
	for v in S:
		Engine.time_scale = 1; look(S[v][0], S[v][1]); for i in 250: await process_frame
		Engine.time_scale = 0
		for k in [["before", 1.0, 1.0, -1], ["before2", 1.0, 1.0, -1], ["after", 2.0, 2.0, 0]]:
			root.mesh_lod_threshold = k[1]; M._view.mesh_lod_threshold = k[2]; var at: int = M._view.positional_shadow_atlas_size
			if k[3] == 0 and M.SIZES[M._size] < .3: M._view.positional_shadow_atlas_size = 0
			for i in 90: await process_frame
			root.get_texture().get_image().save_png("res://dev/isolated/v_%s_%s.png" % [v, k[0]]); M._view.positional_shadow_atlas_size = at
		print("SAVES ", v, " mirror watched ", M.watched, " ", M._view.size)
	quit()

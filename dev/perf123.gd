extends "perf121f.gd"
# Shadows: how large the map of each lamp is, what finer ones cost, and pictures of both. perf123 [pictures]
func q(a: int, b: int, c: int, d: int, size := 4096) -> void:
	root.positional_shadow_atlas_size = size; root.positional_shadow_atlas_quad_0 = a; root.positional_shadow_atlas_quad_1 = b; root.positional_shadow_atlas_quad_2 = c; root.positional_shadow_atlas_quad_3 = d
func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0
	vp = root.get_viewport_rid(); pl = main.get_node("Player"); h = pl.get_node("Head"); var C = root.get_node("Climate"); C.speed = 0; await process_frame; C.clock = C.find_time("sunset").center
	pl.set_physics_process(false); pl.set_process(false); h.set_process(false); main.get_node("Hud").hide()
	print("SAVES quads now ", root.positional_shadow_atlas_quad_0, root.positional_shadow_atlas_quad_1, root.positional_shadow_atlas_quad_2, root.positional_shadow_atlas_quad_3, " size ", root.positional_shadow_atlas_size)
	for l in main.find_children("*","Light3D",true,false): if l.is_visible_in_tree() and l.shadow_enabled: print("SAVES shadow light ", main.get_path_to(l), " ", l.get_class())
	var S := {"floor": [Vector3(.6,1.5,.2), Vector3(3.2,.0,2.4)], "hearth": V.hearth, "back": V.back, "arch": [Vector3(-.5,1.6,1.8), Vector3(.3,.2,-4.2)]}
	for v in S:
		look(S[v][0], S[v][1]); for i in 250: await process_frame
		for k in [["now", func(): q(2,2,3,4)], ["fine", func(): q(1,1,2,4)]]:
			k[1].call(); for i in 120: await process_frame
			root.get_texture().get_image().save_png("res://dev/isolated/sh_%s_%s.png" % [v, k[0]])
		q(2,2,3,4); for i in 60: await process_frame
		await pair("one large map per lamp, %s" % v, func(): q(1,1,2,4), func(): q(2,2,3,4))
	quit()

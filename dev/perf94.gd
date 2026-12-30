extends "perf38b.gd"
# What the furniture of 2026-12-29 (kitchen, mirror, hammock, bottles, rod, ivy, boxes) costs, switched off and on in turn, and its shadows alone: perf94
func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; main = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0
	vp = root.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true); pl = main.get_node("Player"); pl.set_physics_process(false); pl.set_process(false); h = pl.get_node("Head"); h.set_process(false); h.set_physics_process(false); var C = root.get_node("Climate"); C.speed = 0; await process_frame; C.clock = C.find_time("sunset").center
	var S = root.get_node("Settings"); S._loading = true; S.quality = 1; S._loading = false; S.quality_changed.emit()
	var L := main.find_children("*","MeshInstance3D",true,false).filter(func(m): return m.mesh and ["kitchen_","mirror_frame","hammock_s","_cords","wine_b","small_b","potion_f","fishing_rod","rod_holder","ivy_out","window_box","perch"].any(func(n): return n in m.mesh.resource_path)); print(L.size(), " meshes, casting: ", L.filter(func(m): return m.cast_shadow > 0).size())
	var cast := {}; for m in L: cast[m] = m.cast_shadow
	for v in ["hearth","wide","kitchen","mirror","balcony","side"]: look(v); await secs94(); await ab(v+" all of it", func(): for m in L: m.layers = m.layers << 20, func(): for m in L: m.layers = m.layers >> 20); await ab(v+" its shadows", func(): for m in L: m.cast_shadow = 0, func(): for m in L: m.cast_shadow = cast[m])
	quit()
func secs94() -> void: for i in 200: await process_frame

extends "perf121e.gd"
# What single savings would give, whole frames, with the settings of the save folder. perf121f [names of views]
func pair(n: String, off: Callable, on: Callable) -> void:
	var d := 0.0; var b := 0.0; var lo := 99.0; var hi := -99.0
	for k in 5: var x := await frame(40); off.call(); var y := await frame(40); on.call(); d += x-y; b += x; lo = minf(lo, x-y); hi = maxf(hi, x-y)
	print("SAVES %-34s %5.2f of %5.2f ms  (%.2f to %.2f)" % [n, d/5, b/5, lo, hi])
func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0
	vp = root.get_viewport_rid(); pl = main.get_node("Player"); h = pl.get_node("Head"); var C = root.get_node("Climate"); C.speed = 0; await process_frame; C.clock = C.find_time("sunset").center
	pl.set_physics_process(false); pl.set_process(false); h.set_process(false); var L := main.find_children("*","AreaLight3D",true,false).filter(func(l): return l.is_visible_in_tree()); var arch = L.filter(func(l): return l.shadow_enabled)[0]; var ms := L.map(func(l): return l.light_cull_mask); var mirror = main.get_node("TowerRoom/Props/Mirror"); var shelf = main.get_node("TowerRoom/Furnishings/HighShelf")
	for v in ["wide","back","mirror","hearth"]:
		look(V[v][0], V[v][1]); for i in 200: await process_frame
		print("SAVES at ", v, ", mode ", root.scaling_3d_mode, " scale ", root.scaling_3d_scale)
		var arch_off := func(): arch.shadow_enabled = false
		var arch_on := func(): arch.shadow_enabled = true
		await pair("nothing (noise)", func(): pass, func(): pass)
		await pair("coarser models from afar (2 px)", func(): root.mesh_lod_threshold = 2, func(): root.mesh_lod_threshold = 1)
		await pair("arch light without shadow", arch_off, arch_on)
		await pair("no daylight area lights", func(): for l in L: l.light_cull_mask = 0, func(): for i in L.size(): L[i].light_cull_mask = ms[i])
		await pair("no mirror", func(): mirror.hide(), func(): mirror.show())
		await pair("no high shelf", func(): shelf.hide(), func(): shelf.show())
		await pair("all four together", func(): root.mesh_lod_threshold = 2; mirror.hide(); shelf.hide(); for l in L: l.light_cull_mask = 0, func(): root.mesh_lod_threshold = 1; mirror.show(); shelf.show(); for i in L.size(): L[i].light_cull_mask = ms[i])
	quit()

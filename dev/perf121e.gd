extends "perf121c.gd"
# perf121e daylight | cpu | real : the lights of arch and windows one by one; what the processor needs; whole frames with the player awake
func frame(n: int) -> float:
	for i in 20: await process_frame
	var t := Time.get_ticks_usec()
	for i in n: await process_frame
	return (Time.get_ticks_usec()-t)/1e3/n
func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; var a := OS.get_cmdline_user_args(); var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0
	vp = root.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true); pl = main.get_node("Player"); h = pl.get_node("Head"); var C = root.get_node("Climate"); C.speed = 0; await process_frame; C.clock = C.find_time("sunset").center
	if a[0] == "daylight":
		quality(1); pl.set_physics_process(false); pl.set_process(false); h.set_process(false); look(V.wide[0], V.wide[1]); for i in 400: await process_frame
		var L := main.find_children("*","AreaLight3D",true,false).filter(func(l): return l.is_visible_in_tree())
		for l in L: print("  ", l.name, " shadow ", l.shadow_enabled, " size ", l.get("area_size"), " range ", l.get("area_range"), " at ", l.global_position, " energy ", l.light_energy)
		for l in L: var m: int = l.light_cull_mask; await ab("light "+l.name, func(): l.light_cull_mask = 0, func(): l.light_cull_mask = m); if l.shadow_enabled: await ab("  only its shadow", func(): l.shadow_enabled = false, func(): l.shadow_enabled = true); var b: float = l.shadow_blur; await ab("  shadow with hard edge", func(): l.shadow_blur = 0.0; l.light_size = 0, func(): l.shadow_blur = b; l.light_size = .5)
		var ms := L.map(func(l): return l.light_cull_mask); await ab("all of them", func(): for l in L: l.light_cull_mask = 0, func(): for i in L.size(): L[i].light_cull_mask = ms[i])
		await ab("all, high shadow filter > medium", func(): RenderingServer.positional_soft_shadow_filter_set_quality(3), func(): RenderingServer.positional_soft_shadow_filter_set_quality(4))
	elif a[0] == "cpu":
		quality(2); root.scaling_3d_scale = .1; for i in 400: await process_frame
		print("whole frame %.2f ms, gpu %.2f, render-cpu %.2f, objects %d, nodes %d, physics %.2f ms" % [await frame(200), RenderingServer.viewport_get_measured_render_time_gpu(vp), RenderingServer.viewport_get_measured_render_time_cpu(vp), Performance.get_monitor(Performance.OBJECT_COUNT), Performance.get_monitor(Performance.OBJECT_NODE_COUNT), Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)*1e3])
		var res: Array = []; var P: Array = main.get_children() + main.get_node("TowerRoom").get_children() + main.get_node("TowerRoom/Props").get_children() + main.get_node("ValleyLife").get_children().slice(0, 400)
		main.process_mode = Node.PROCESS_MODE_DISABLED; print("everything asleep %.2f ms" % await frame(200)); main.process_mode = Node.PROCESS_MODE_INHERIT
		for n in P:
			if not n.can_process(): continue
			var was: int = n.process_mode; var x := await frame(40); n.process_mode = Node.PROCESS_MODE_DISABLED; var y := await frame(40); n.process_mode = was; var z := await frame(40); res.append([(x+z)/2-y, str(main.get_path_to(n))])
		res.sort_custom(func(p, q): return p[0] > q[0]); for r in res.slice(0, 22): print("CPU %-40s %5.2f ms" % [r[1], r[0]])
	else:
		print("quality ", root.get_node("Settings").quality, " upscaler ", root.get_node("Settings").upscaler, " mode ", root.scaling_3d_mode, " scale ", root.scaling_3d_scale); for i in 400: await process_frame
		pl.set_physics_process(false); pl.set_process(false); h.set_process(false); for v in V: look(V[v][0], V[v][1]); var f := await frame(200); print("REAL %-8s %.2f ms = %d fps, gpu %.2f, cpu %.2f" % [v, f, 1000/f, RenderingServer.viewport_get_measured_render_time_gpu(vp), RenderingServer.viewport_get_measured_render_time_cpu(vp)])
	quit()

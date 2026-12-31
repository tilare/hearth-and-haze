extends "perf33.gd"
# What the drawing of solid surfaces costs, one thing off and on again in turn. bash dev/run.sh perf121c <view> [quality]; upscalers only through the settings of the save folder, see perf121e real
var V := {"hearth":[Vector3(-1.8,1.6,1.2),Vector3(5,1.2,0)],"wide":[Vector3(1.9,1.6,2.6),Vector3(-2.4,1.1,-3.6)],"back":[Vector3(-.4,1.6,-3.2),Vector3(.5,1.2,5)],"mirror":[Vector3(-1.2,1.6,2.2),Vector3(-2.3,1.2,4.9)],"balcony":[Vector3(0,1.6,-7.6),Vector3(2,-1,-30)]}
func gpu(n: int) -> float:
	for i in 14: await process_frame
	var g := 0.0
	for i in n: await process_frame; g += RenderingServer.viewport_get_measured_render_time_gpu(vp)
	return g/n
func ab(n: String, off: Callable, on: Callable) -> void:
	var d := 0.0; var b := 0.0; var worst := -99.0; var least := 99.0
	for k in 5: var x: float = await gpu(30); off.call(); var y: float = await gpu(30); on.call(); d += x-y; b += x; worst = maxf(worst, x-y); least = minf(least, x-y)
	print("COST %-34s %6.2f ms of %5.2f   (%.2f to %.2f)" % [n, d/5, b/5, least, worst])
func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; var a := OS.get_cmdline_user_args(); var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0
	vp = root.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true); pl = main.get_node("Player"); pl.set_physics_process(false); pl.set_process(false); h = pl.get_node("Head"); h.set_process(false); var C = root.get_node("Climate"); C.speed = 0; await process_frame; C.clock = C.find_time("sunset").center
	var S = root.get_node("Settings"); quality(int(a[1]) if a.size() > 1 else 1); if a.size() > 2: S._loading = true; S.upscaler = int(a[2]); S.upscale_quality = 1; S._loading = false; S.quality_changed.emit(); S.changed.emit(&"upscaler")
	look(V[a[0]][0], V[a[0]][1]); for i in 400: await process_frame
	print("VIEW ", a[0], " msaa ", root.msaa_3d, " scale ", root.scaling_3d_scale, " mode ", root.scaling_3d_mode, " prims ", RenderingServer.viewport_get_render_info(vp, 0, 1))
	var RS := RenderingServer; var ms := root.msaa_3d; var sc := root.scaling_3d_scale
	await ab("nothing changed (noise)", func(): pass, func(): pass)
	await ab("half the pixels each way", func(): root.scaling_3d_scale = sc*.5, func(): root.scaling_3d_scale = sc)
	await ab("msaa off", func(): root.msaa_3d = 0, func(): root.msaa_3d = ms)
	await ab("msaa 2x", func(): root.msaa_3d = 1, func(): root.msaa_3d = ms)
	for t in [2.0, 4.0, 8.0]: await ab("lod threshold %d" % t, func(): root.mesh_lod_threshold = t, func(): root.mesh_lod_threshold = 1.0)
	print("prims at 1: ", RS.viewport_get_render_info(vp, 0, 1)); root.mesh_lod_threshold = 4; for i in 5: await process_frame
	print("prims at 4: ", RS.viewport_get_render_info(vp, 0, 1)); root.mesh_lod_threshold = 1
	for n in ["RoomEnvironment/Landscape","ValleyLife","TowerRoom/Props","TowerRoom/Furnishings","TowerRoom/Structure","TowerRoom/Decor","TowerRoom/Balcony","Player"]: var o = main.get_node(n); await ab("hidden: "+n, func(): o.hide(), func(): o.show())
	await ab("unshaded", func(): root.debug_draw = 1, func(): root.debug_draw = 0)
	var all := main.find_children("*","Light3D",true,false).filter(func(l): return l.is_visible_in_tree() and l.light_energy > 0)
	for l in all: if l.shadow_enabled or l is DirectionalLight3D: print("  light %-16s %s size %.2f angle %.2f blur %.2f energy %.2f range %s" % [l.name, l.get_class(), l.light_size, l.light_angular_distance, l.shadow_blur, l.light_energy, l.get("omni_range")])
	var small := all.filter(func(l): return l is OmniLight3D and not l.shadow_enabled); print("  %d small lamps" % small.size())
	var set_mask := func(L, on): for l in L: l.visible = on
	await ab("all lights", func(): set_mask.call(all, false), func(): set_mask.call(all, true))
	await ab("small lamps", func(): set_mask.call(small, false), func(): set_mask.call(small, true))
	var area := all.filter(func(l): return l.get_class() == "AreaLight3D"); await ab("%d area lights" % area.size(), func(): set_mask.call(area, false), func(): set_mask.call(area, true))
	var sh := all.filter(func(l): return l.shadow_enabled); await ab("all shadows of %d" % sh.size(), func(): for l in sh: l.shadow_enabled = false, func(): for l in sh: l.shadow_enabled = true)
	for l in sh: await ab("shadow "+l.name, func(): l.shadow_enabled = false, func(): l.shadow_enabled = true)
	await ab("shadow filter hard", func(): RS.directional_soft_shadow_filter_set_quality(0); RS.positional_soft_shadow_filter_set_quality(0), func(): RS.directional_soft_shadow_filter_set_quality(4); RS.positional_soft_shadow_filter_set_quality(4))
	var env: Environment = main.get_node("RoomEnvironment/WorldEnvironment").environment
	for f in ["sdfgi_enabled","ssao_enabled","ssil_enabled","ssr_enabled","volumetric_fog_enabled","glow_enabled"]: if env.get(f): await ab("off: "+f, func(): env.set(f,false), func(): env.set(f,true))
	quit()

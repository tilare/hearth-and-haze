extends "perf3.gd"
# What the mirror costs, in every situation, on both presets. Arguments: "parts" switches single effects off.
var M: Node; var pl: Node; var h: Node3D; var mv: RID
func mm(n: String) -> void:
	for i in 60: await process_frame
	var g := 0.0; var c := 0.0; var g2 := 0.0; var c2 := 0.0; var t := Time.get_ticks_usec(); var N := 120; var pr := 0.0
	for i in N:
		await process_frame
		g += RenderingServer.viewport_get_measured_render_time_gpu(vp); c += RenderingServer.viewport_get_measured_render_time_cpu(vp); pr += Performance.get_monitor(Performance.TIME_PROCESS)*1000.0
		if M and M.watched: g2 += RenderingServer.viewport_get_measured_render_time_gpu(mv); c2 += RenderingServer.viewport_get_measured_render_time_cpu(mv)
	print("%-28s frame %.2f ms | room gpu %.2f cpu %.2f | mirror gpu %.2f cpu %.2f | scripts %.2f | %s" % [n, (Time.get_ticks_usec()-t)/1e3/N, g/N, c/N, g2/N, c2/N, pr/N, str(M._view.size) if M else "-"])
func look(from: Vector3, to: Vector3) -> void: pl.global_position = Vector3(from.x,0,from.z); h.global_position = from; h.look_at(to)
func quality(q: int) -> void:
	var S = root.get_node("Settings"); S._loading = true; S.quality = q; S._loading = false; S.quality_changed.emit()
func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0
	vp = root.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true); pl = main.get_node("Player"); pl.set_physics_process(false); pl.set_process(false); var C = root.get_node("Climate"); C.speed = 0; var P = main.get_node("TowerRoom/Props"); M = P.get_node("Mirror"); h = pl.get_node("Head")
	await process_frame
	mv = M._view.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(mv, true)
	await process_frame; await process_frame; C.clock = C.find_time("day").center
	print("window ", root.size)
	for i in 250: await process_frame
	var a := OS.get_cmdline_user_args()
	for q in [1, 0]:
		quality(q); for i in 60: await process_frame
		var close := func() -> void: look(M.to_global(Vector3(0,1.55,.8)), M.to_global(Vector3(0,1.3,0)))
		var far := func() -> void: look(Vector3(-.6,1.6,-3.4), Vector3(-1.8,1.0,4.4))
		if "parts" in a:
			close.call(); await mm("q%d close" % q); var e: Environment = M._air
			if q == 0: break
			var v: SubViewport = M._view; var sun = main.get_node("RoomEnvironment/Sun")
			e.ssao_enabled = false; await mm("  no ssao"); e.ssao_enabled = true
			e.sdfgi_enabled = false; await mm("  no sdfgi"); e.sdfgi_enabled = true
			v.msaa_3d = 0; await mm("  no msaa"); v.screen_space_aa = 1; await mm("  fxaa instead"); v.msaa_3d = 1; v.screen_space_aa = 0
			v.positional_shadow_atlas_size = 1024; await mm("  lamp shadows 1024"); v.positional_shadow_atlas_size = 0; await mm("  no lamp shadows"); v.positional_shadow_atlas_size = 2048
			for sc in [.6,.5]: v.scaling_3d_scale = sc; await mm("  scale %.1f" % sc)
			v.scaling_3d_scale = .7
			pl.get_node("Reflection").hide(); await mm("  no wizard"); pl.get_node("Reflection").show()
			for n in ["ValleyLife","WeatherEffects","TowerRoom/Balcony","TowerRoom/Furnishings","TowerRoom/Props","TowerRoom/FloatingCandles","TowerRoom/Decor"]:
				if n == "TowerRoom/Props": continue
				var o = main.get_node(n); o.hide(); await mm("  no "+n); o.show()
			for o in [P.get_node("Aquarium"), P.get_node("Fireplace")]: o.hide(); await mm("  no "+o.name); o.show()
			RenderingServer.environment_set_sdfgi_ray_count(RenderingServer.ENV_SDFGI_RAY_COUNT_16); await mm("  16 rays (both)")
			RenderingServer.positional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM); RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM); await mm("  medium shadows (both)")
			sun.shadow_enabled = false; await mm("  no sun shadow (both)")
		else:
			close.call(); await mm("q%d close" % q)
			look(M.to_global(Vector3(0,1.6,1.6)), M.to_global(Vector3(0,1.3,0))); await mm("q%d at 1.6 m" % q)
			look(M.to_global(Vector3(.3,1.6,4)), M.to_global(Vector3(0,1.3,0))); await mm("q%d at 4 m" % q)
			far.call(); await mm("q%d across the room" % q)
			var wall := StaticBody3D.new(); var sh := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = Vector3(2,2.6,.05); sh.shape = bx; wall.add_child(sh); wall.name = "Shell"; main.add_child(wall); wall.global_transform = M.global_transform.translated_local(Vector3(0,1.2,.6)); await mm("q%d across, blocked" % q); wall.free()
			look(Vector3(-.6,1.6,-3.4), Vector3(-1.8,1.0,-9)); await mm("q%d looking away" % q)
	if not "parts" in a:
		for q in [0, 1]:
			quality(q); var R = M; if q == 0: M = null; R.queue_free(); pl.get_node("Reflection").queue_free()
			look(Vector3(-.6,1.6,-3.4), Vector3(-1.8,1.0,4.4)); await mm("q%d across, no mirror" % q); look(Vector3(-.6,1.6,-3.4), Vector3(-1.8,1.0,-9)); await mm("q%d away, no mirror" % q)
	quit()

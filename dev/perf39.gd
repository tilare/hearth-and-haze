extends "perf3.gd"
# Frame times from the places where people stand. perf38 [quality 0 or 1] [parts <view>]: "parts" switches one thing off at a time.
var main: Node; var pl: Node; var h: Node3D; var base := 0.0
var VIEWS := {"tub":[Vector3(-5.14,1.3,-6.89),Vector3(-9,1.0,-12.0)],"terrace":[Vector3(-2.2,1.6,-6.4),Vector3(-5.6,.6,-7.4)],"cast":[Vector3(1.0,1.6,-7.4),Vector3(.7,1.3,-12)],"hearth":[Vector3(-1.8,1.6,1.2),Vector3(5,1.2,0)],"table":[Vector3(1.2,1.6,1.4),Vector3(3.5,.8,3.6)],"wide":[Vector3(1.9,1.6,2.6),Vector3(-2.4,1.1,-3.6)],"back":[Vector3(-.4,1.6,-3.2),Vector3(.5,1.2,5)],"kitchen":[Vector3(1.0,1.6,.6),Vector3(-5,1.2,.7)],"mirror":[Vector3(-1.2,1.6,2.2),Vector3(-2.3,1.2,4.9)],"balcony":[Vector3(0,1.6,-7.6),Vector3(2,-1,-30)],"side":[Vector3(1.8,1.6,-7.4),Vector3(20,-3,-2)]}
func t(n: String, frames := 90) -> float:
	for i in 45: await process_frame
	var g := 0.0; var c := 0.0; var s := 0.0; var a := Time.get_ticks_usec()
	for i in frames:
		await process_frame
		g += RenderingServer.viewport_get_measured_render_time_gpu(vp); c += RenderingServer.viewport_get_measured_render_time_cpu(vp); s += Performance.get_monitor(Performance.TIME_PROCESS)*1000
	var f := (Time.get_ticks_usec()-a)/1e3/frames
	var I := func(k, w): return RenderingServer.viewport_get_render_info(vp, k, w)
	print("%-26s frame %6.2f (%+.2f) gpu %6.2f cpu %5.2f scripts %5.2f | seen %7d tris %5d draws | shadow %8d tris %5d draws" % [n, f, f-base, g/frames, c/frames, s/frames, I.call(0,1), I.call(0,2), I.call(1,1), I.call(1,2)]); return f
func look(v: String) -> void: var q = VIEWS[v]; pl.global_position = Vector3(q[0].x,0,q[0].z); h.global_position = q[0]; h.look_at(q[1])
func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; main = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0
	vp = root.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true); pl = main.get_node("Player"); pl.set_physics_process(false); pl.set_process(false); h = pl.get_node("Head"); h.set_process(false); h.set_physics_process(false); var C = root.get_node("Climate"); C.speed = 0; await process_frame; C.clock = C.find_time("sunset").center
	var a := OS.get_cmdline_user_args(); var q := int(a[0]) if a else 1; var S = root.get_node("Settings"); S._loading = true; S.quality = q; S._loading = false; S.quality_changed.emit(); print("window ", root.size, " quality ", q); if OS.get_environment("WX") != "": C.set_weather(C.find_weather(StringName(OS.get_environment("WX")))); C._air_mix = .999
	look("hearth"); for i in 300: await process_frame
	if a.size() < 2:
		for v in VIEWS:
			look(v); await t(v)
			if v == "cast":
				var P9 = main.get_node("TowerRoom/Props/FishingSpot/Portal"); P9.open(VIEWS[v][0], Vector3(-.06,0,-1)); for i in 200: await process_frame
				await t("cast with portal"); P9.close(); for i in 300: await process_frame
		quit(); return
	look(a[2]); for i in 100: await process_frame
	base = await t(a[2]); var env: Environment = main.get_node("RoomEnvironment/WorldEnvironment").environment; var P = main.get_node("TowerRoom/Props")
	if a.size() > 3:   # single props
		for n in P.get_children(): if n is Node3D and n.visible: n.hide(); await t("- "+n.name, 40); n.show()
		quit(); return
	for n in ["RoomEnvironment/Landscape","ValleyLife","WeatherEffects","TowerRoom/Balcony","TowerRoom/Furnishings","TowerRoom/Decor","TowerRoom/Structure","TowerRoom/Props","TowerRoom/FloatingCandles","StarDome","Player/Reflection"]: var o = main.get_node(n); o.hide(); await t("- "+n); o.show()
	for f in ["sdfgi_enabled","ssao_enabled","ssil_enabled","ssr_enabled","volumetric_fog_enabled","glow_enabled"]: if env.get(f): env.set(f,false); await t("- "+f); env.set(f,true); for i in 60: await process_frame
	for m in [0,1]: root.msaa_3d = m; await t("msaa %d" % m)
	root.msaa_3d = 2 if q else 1; root.scaling_3d_scale = .77; await t("scale .77"); root.scaling_3d_scale = 1.0
	var L = main.find_children("*","Light3D",true,false).filter(func(l): return l.is_visible_in_tree() and l.shadow_enabled)
	for l in L: l.shadow_enabled = false; await t("- shadow "+l.name); l.shadow_enabled = true
	for l in L: l.shadow_enabled = false
	await t("- all shadows"); for l in L: l.shadow_enabled = true
	RenderingServer.directional_soft_shadow_filter_set_quality(3); RenderingServer.positional_soft_shadow_filter_set_quality(3); await t("shadow filter medium"); RenderingServer.directional_soft_shadow_filter_set_quality(5); RenderingServer.positional_soft_shadow_filter_set_quality(5)
	RenderingServer.environment_set_sdfgi_ray_count(RenderingServer.ENV_SDFGI_RAY_COUNT_16); await t("16 rays"); RenderingServer.gi_set_use_half_resolution(true); await t("+ half gi"); quit()

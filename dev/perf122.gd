extends "perf121f.gd"
# What makes the picture in the mirror expensive, whole frames, FSR 2 as in cold121: perf122
func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0
	vp = root.get_viewport_rid(); pl = main.get_node("Player"); h = pl.get_node("Head"); var C = root.get_node("Climate"); C.speed = 0; await process_frame; C.clock = C.find_time("sunset").center
	pl.set_physics_process(false); pl.set_process(false); h.set_process(false); V["kitchen"] = [Vector3(1.0,1.6,.6),Vector3(-5,1.2,.7)]
	var M = main.get_node("TowerRoom/Props/Mirror"); var v: SubViewport = M._view; var eye: Camera3D = M._eye; var RS := RenderingServer; RS.viewport_set_measure_render_time(v.get_viewport_rid(), true)
	for w in ["back","mirror","kitchen"]:
		look(V[w][0], V[w][1]); for i in 300: await process_frame
		print("SAVES at %s, size %s, gpu %.2f cpu %.2f, seen %d tris %d draws, shadows %d tris %d draws" % [w, v.size, RS.viewport_get_measured_render_time_gpu(v.get_viewport_rid()), RS.viewport_get_measured_render_time_cpu(v.get_viewport_rid()), RS.viewport_get_render_info(v.get_viewport_rid(),0,1), RS.viewport_get_render_info(v.get_viewport_rid(),0,2), RS.viewport_get_render_info(v.get_viewport_rid(),1,1), RS.viewport_get_render_info(v.get_viewport_rid(),1,2)])
		var air: Environment = M._air; var at: int = v.positional_shadow_atlas_size; var lod: float = v.mesh_lod_threshold
		await pair("as built, against before 2026-12-31", func(): v.positional_shadow_atlas_size = at; v.mesh_lod_threshold = lod, func(): v.positional_shadow_atlas_size = maxi(at, 512); v.mesh_lod_threshold = 1); v.positional_shadow_atlas_size = at; v.mesh_lod_threshold = lod
		if OS.has_environment("SHORT"): continue
		await pair("no mirror at all", func(): M.set_process(false); v.render_target_update_mode = 0, func(): M.set_process(true))
		await pair("no lamp shadows", func(): v.positional_shadow_atlas_size = 0, func(): v.positional_shadow_atlas_size = at)
		await pair("far end 14 m", func(): eye.far = 14, func(): eye.far = 1600)
		await pair("coarser 3 px", func(): v.mesh_lod_threshold = 3, func(): v.mesh_lod_threshold = 1)
		await pair("no msaa", func(): v.msaa_3d = 0, func(): v.msaa_3d = 1)
		M.COPIED; await pair("no ssao", func(): M.set_process(false); air.ssao_enabled = false, func(): M.set_process(true))
		await pair("no sdfgi", func(): M.set_process(false); air.sdfgi_enabled = false, func(): M.set_process(true))
		await pair("sky and sun only from 0", func(): main.get_node("RoomEnvironment/Sun").shadow_enabled = false, func(): main.get_node("RoomEnvironment/Sun").shadow_enabled = true)
		await pair("valley away in both", func(): main.get_node("ValleyLife").hide(), func(): main.get_node("ValleyLife").show())
	quit()

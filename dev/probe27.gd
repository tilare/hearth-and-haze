extends "perf3.gd"
# What a mirror costs: the room drawn a second time, in several ways.
func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0
	vp = root.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true); var S = root.get_node("Settings"); var pl = main.get_node("Player"); pl.set_physics_process(false); pl.set_process(false); var C = root.get_node("Climate"); C.speed = 0
	await process_frame; await process_frame; C.clock = C.find_time("day").center
	var g := deg_to_rad(202.5); var at := Vector3(sin(g)*4.9, 1.05, -cos(g)*4.9); var n := Vector3(-sin(g),0,cos(g))
	var env: Environment = main.get_node("RoomEnvironment/WorldEnvironment").environment
	var lean: Environment = env.duplicate(); lean.sdfgi_enabled = false; lean.volumetric_fog_enabled = false
	var h = pl.get_node("Head"); var eye := at + n*1.4 + Vector3(0,.55,0); h.global_position = eye; h.look_at(at)
	var sv := SubViewport.new(); sv.size = Vector2i(900,1700); sv.msaa_3d = 1; sv.positional_shadow_atlas_size = 2048; root.add_child(sv)
	var cam := Camera3D.new(); sv.add_child(cam); cam.current = true
	var d := (eye-at).dot(n); var b := Basis.looking_at(n); cam.global_transform = Transform3D(b, eye - n*2*d); var off := b.inverse()*(at-cam.global_position)
	cam.keep_aspect = Camera3D.KEEP_HEIGHT; cam.set_frustum(1.7, Vector2(off.x,off.y), d, 1600)
	for i in 200: await process_frame
	for q in [0,1]:
		S._loading = true; S.quality = q; S._loading = false; S.quality_changed.emit()
		sv.render_target_update_mode = 0; await m("off q%d" % q)
		sv.render_target_update_mode = 4; cam.environment = null; await m("full q%d" % q)
		if q == 0: sv.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://dev/s27_full.png"))
		cam.environment = lean; await m("no gi/fog q%d" % q)
		if q == 0: sv.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://dev/s27_lean.png"))
		cam.environment = null; sv.scaling_3d_scale = .66; await m("full .66 q%d" % q); sv.positional_shadow_atlas_size = 0; await m("full .66 noshadow q%d" % q); sv.positional_shadow_atlas_size = 2048; cam.environment = lean; await m("lean .66 q%d" % q); sv.scaling_3d_scale = 1.0
	quit()

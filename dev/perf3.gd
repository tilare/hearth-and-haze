extends SceneTree
var vp: RID
func _initialize() -> void: run()
func m(n: String) -> void:
	for i in 50: await process_frame
	var g := 0.0; var c := 0.0; var t := Time.get_ticks_usec()
	for i in 60:
		await process_frame
		g += RenderingServer.viewport_get_measured_render_time_gpu(vp); c += RenderingServer.viewport_get_measured_render_time_cpu(vp)
	print("%-22s frame %.2f ms  gpu %.2f  cpu %.2f  draws %d" % [n, (Time.get_ticks_usec()-t)/60e3, g/60, c/60, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	vp = root.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true)
	main.get_node("Player").set_process_unhandled_input(false)
	var S := root.get_node("Settings"); S._loading = true; S.quality = 0; S._loading = false; S.quality_changed.emit()
	var e: Environment = main.get_node("RoomEnvironment/WorldEnvironment").environment
	for i in 200: await process_frame
	await m("base")
	var mo = main.get_node("Player/Head/Camera/Mouth"); main.get_node("Player").set_physics_process(false); main.get_node("Player").position = Vector3(-.3,0,-1.6); main.get_node("Player/Head").global_rotation = Vector3(0,PI,0)
	for i in 8: mo.blow(mo.library.shapes[i%5], .8, Color.WHITE, mo.global_transform.translated(Vector3(i*.2-.8,0,0)))
	await m("8 shapes on screen")
	for i in 14: root.get_node("Events").buzz_added.emit(&"beer" if i%2 else &"joint", .15)
	for i in 300: await process_frame
	await m("shapes + full buzz")
	S._loading = true; S.quality = 1; S._loading = false; S.quality_changed.emit(); for i in 60: await process_frame
	await m("MAX BEAUTY"); quit()

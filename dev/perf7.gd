extends "perf3.gd"
func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0
	vp = root.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true); var S = root.get_node("Settings"); var pl = main.get_node("Player"); AudioServer.set_bus_mute(0, true); var P := "TowerRoom/Props/"
	print(root.size); for i in 200: await process_frame
	var r = main.get_node(P+"RavenPerch"); var pt = main.get_node(P+"MoodyPlant"); pt.growth = 1.0; pt.water = .6
	for q in [0,1]:
		S._loading = true; S.quality = q; S._loading = false; S.quality_changed.emit(); pl.global_position = Vector3(1.5,.05,-1.5); pl.get_node("Head").global_rotation = Vector3(0,2.2,0); await m("room q%d" % q)
		pl.global_position = Vector3(2.4,.05,.6); pl.get_node("Head").global_rotation = Vector3(-.5,-1.6,0); await m("cat q%d" % q)
		pl.global_position = Vector3(-1.2,.05,3.0); pl.get_node("Head").global_rotation = Vector3(-.2,-2.6,0); await m("toad side q%d" % q)
		r.crumbs = 1.0; r.call_raven(); pl.global_position = Vector3(-.6,.05,-5.9); pl.get_node("Head").global_rotation = Vector3(0,.5,0); await m("raven q%d" % q)
	print("end size ", root.size, " scale ", root.scaling_3d_scale); quit()

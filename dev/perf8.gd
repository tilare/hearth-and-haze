extends "perf3.gd"
func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0
	vp = root.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true); var S = root.get_node("Settings"); var pl = main.get_node("Player"); AudioServer.set_bus_mute(0, true); var P := "TowerRoom/Props/"; var C = root.get_node("Climate"); C.clock = .8; C.speed = 0
	print(root.size); main.get_node("StarDome").reveal_all(); for i in 200: await process_frame
	var t = main.get_node(P+"Telescope")
	for q in [0,1]:
		S._loading = true; S.quality = q; S._loading = false; S.quality_changed.emit(); pl.global_position = Vector3(1.5,.05,-1.5); pl.get_node("Head").global_rotation = Vector3(0,2.2,0); await m("room at night q%d" % q)
		pl.global_position = Vector3(-.4,.05,-6.6); pl.get_node("Head").global_rotation = Vector3(.7,0,0); await m("night sky q%d" % q)
		t.get_node("Interactable").interact(); for i in 200: await process_frame
		t._turn_to(Vector2(.2,.8)); await m("eyepiece stars q%d" % q); t._turn_to(Vector2(.09,-.25)); await m("eyepiece valley q%d" % q)
		root.get_node("Events").put_away_requested.emit(); var e := InputEventAction.new(); e.action = "put_away"; e.pressed = true; root.push_input(e); for i in 300: await process_frame
	var f = InputEventAction.new(); main.get_node(P+"Lute/Interactable").interact(); for i in 200: await process_frame
	pl.global_position = Vector3(1.5,.05,-1.5); pl.get_node("Head").global_rotation = Vector3(0,2.2,0)
	var l = pl.get_node("Head/Camera/Hands").home.item; for i in 24: l.play(i % 8); await process_frame
	root.get_node("Events").melody_played.emit(load("res://lute/melodies/toads_waltz.tres")); await m("lute and waltz q1"); print("end size ", root.size, " scale ", root.scaling_3d_scale, " state ", pl.state); quit()

extends "perf3.gd"
func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0
	vp = root.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true); var S = root.get_node("Settings"); var T = root.get_node("Trips"); var pl = main.get_node("Player"); AudioServer.set_bus_mute(0, true)
	print(root.size); for i in 200: await process_frame
	var o = main.get_node("TowerRoom/Props/OrbAlcove"); main.get_node("TowerRoom/Props/RecordPlayer/Interactable").interact()
	for q in [0,1]:
		S._loading = true; S.quality = q; S._loading = false; S.quality_changed.emit(); pl.global_position = Vector3(1.5,.05,-1.5); pl.get_node("Head").global_rotation = Vector3(0,2.2,0); await m("sober q%d" % q)
		for t in T.all: T.begin(t); T._elapsed = 49.5; await create_timer(1.2).timeout; T._elapsed = 45.0; await m("%s q%d" % [t.id, q]); T._finish(); await create_timer(.8).timeout
		o.get_node("Interactable").interact(); await create_timer(1.2).timeout
		for v in o.visions: if str(v.id) in ["empty_room","tankard_parade"]: o._tween.kill(); o._show_vision(v); o._set_clarity(1.0); await m("orb %s q%d" % [v.id, q])
		pl.stop_leaning(); await create_timer(1.2).timeout
	print("end size ", root.size, " scale ", root.scaling_3d_scale); quit()

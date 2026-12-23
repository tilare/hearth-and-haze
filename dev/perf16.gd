extends "perf3.gd"
# Every place of the breakthrough, and the moments when the room is still there.
func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0
	vp = root.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true); var S = root.get_node("Settings"); var T = root.get_node("Trips"); root.get_node("Climate").speed = 0; for i in 200: await process_frame
	var trip = T.all.filter(func(t): return t.id == &"toad_venom")[0]
	for q in [0,1]:
		S._loading = true; S.quality = q; S._loading = false; S.quality_changed.emit(); T.begin(trip)
		T._elapsed = 15.5; T.set_process(false); T._elapsed = 15.5; T._process(0.0); await m("opening q%d" % q); T.set_process(true); T._elapsed = 29.95; await create_timer(.4).timeout
		var b = main.get_node("Player").get_node("%Breakthrough")
		for r in [[&"passage",&"court",&"net"],[&"deep",&"procession",&"garden"]]:
			var mid: Array[TripPlace] = []; for id in r: mid.append(b.find(id))
			b.set_route(mid)
			for v in [["flower",4.0],[r[0],32.0],["both",47.2],[r[1],62.0],["both",78.3],[r[2],94.0],["light",130.0]]: T.set_process(false); T._elapsed = v[1]; T._process(0.0); await m("%s q%d" % [v[0], q]); T.set_process(true)
		T._finish(); await create_timer(.3).timeout
	quit()

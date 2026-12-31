extends "perf74.gd"
# What the soda fountain and its mouse cost in the club: whole frames without and with, in turn.
func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0
	vp = root.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true); pl = main.get_node("Player"); h = pl.get_node("Head"); var c = main.get_node("TowerRoom/Props/MouseClub")
	for i in 200: await process_frame
	c.bring(pl); for i in 400: await process_frame
	pl.set_physics_process(false); pl.set_process(false)
	for q in [1, 0]:
		quality(q); for i in 90: await process_frame
		for v in [["at the bar", Vector3(1.17,.144,.17), Vector3(1.33,.13,.212)], ["dance floor", Vector3(.3,.144,.1), Vector3(1.3,.12,.1)]]:
			pl.global_position = c.to_global(v[1]) - Vector3(0,.144,0); look(c.to_global(v[1]), c.to_global(v[2])); var s := [0.0, 0.0]
			for turn in 4: for on in [0, 1]:
				c._bar._fizzer.visible = on == 1; var r: Array = await one(""); s[on] += r[0]/4
			print("%s, %s: %.2f ms without, %.2f with" % [["High","Max Beauty"][q], v[0], s[0], s[1]])
	quit()

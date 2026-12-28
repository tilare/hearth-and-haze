extends "perf74.gd"
# What fog and paper cost in the club: whole frames without and with, in turn.
func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0
	vp = root.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true); pl = main.get_node("Player"); h = pl.get_node("Head"); var c = main.get_node("TowerRoom/Props/MouseClub")
	for i in 200: await process_frame
	c.bring(pl); for i in 400: await process_frame
	pl.set_physics_process(false); pl.set_process(false)
	for q in [1, 0]:
		quality(q); for i in 90: await process_frame
		for v in [["door", Vector3(-1.5,.144,.97), Vector3(.4,.1,-.3)], ["dance floor", Vector3(0,.144,.45), Vector3(0,.12,-1.1)], ["corner", Vector3(1.1,.144,-.62), Vector3(-1.0,.1,1.0)], ["crouching", Vector3(-.2,.07,.45), Vector3(.2,.07,-1.1)], ["gallery", Vector3(-1.35,.585,.95), Vector3(.5,.0,-.5)]]:
			pl.global_position = c.to_global(v[1]) - Vector3(0,.144,0); look(c.to_global(v[1]), c.to_global(v[2])); var s := [0.0, 0.0]
			for turn in 3: for on in [0, 1]:
				c._fog._pressed_at = root.get_node("Party").shared_seconds() - 9.0 if on else -INF; c._fog.amount = 1.0 if on else 0.0; c._fog._reach = 9.0
				for x in c._popper.SHOTS: c._popper._born[x] = root.get_node("Party").shared_seconds() - 3.0 if on else -INF
				var r: Array = await one(""); s[on] += r[0]/3
			print("%s, %s: %.2f ms without, %.2f with fog and paper" % [["High","Max Beauty"][q], v[0], s[0], s[1]])
	quit()

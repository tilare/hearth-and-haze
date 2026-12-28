extends "perf74.gd"
# What Bliss Bombs cost: the same place without and in a full wave, in turn. In the club and across the room, with a mug in hand.
func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0
	vp = root.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true); pl = main.get_node("Player"); root.get_node("Climate").speed = 0; h = pl.get_node("Head"); var c = main.get_node("TowerRoom/Props/MouseClub"); var T = root.get_node("Trips")
	for i in 200: await process_frame
	var B = T.all.filter(func(x): return str(x.id) == "bliss_bombs")[0]
	for place in ["room", "club"]:
		if place == "club": T.start_over(); c.bring(pl); for i in 400: await process_frame
		root.get_node("Events").item_requested.emit(main.find_children("*", "ItemHome", true, false).filter(func(x): return str(x.get_path()).contains("Mug" if place == "club" else "Tankard"))[0]); for i in 300: await process_frame
		pl.set_physics_process(false); pl.set_process(false)
		for q in [1, 0]:
			quality(q)
			if place == "room": pl.global_position = Vector3(0,.02,0); look(Vector3(1.5,1.7,.5), Vector3(-5,1.6,.3))
			else: pl.global_position = c.to_global(Vector3(0,0,.35)); look(c.to_global(Vector3(0,.144,.35)), c.to_global(Vector3(0,.25,-1.0)))
			for i in 90: await process_frame
			var s := [0.0, 0.0]
			for turn in 5: for on in [0, 1]:
				if on: T.begin(B); T.set_process(false); T.stage = 2; T.strength = 1.0; T.wave = 1.0
				else: T.start_over(); T.set_process(true); T.keep_small = place == "club"
				for i in 60: await process_frame
				var r: Array = await one(""); s[on] += r[0]/5
			print("%s, %s: %.2f without, %.2f in a wave" % [["High","Max Beauty"][q], place, s[0], s[1]])
		T.start_over(); T.set_process(true); pl.set_physics_process(true); pl.set_process(true); await create_timer(1).timeout
	quit()

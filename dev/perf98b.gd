extends "perf78.gd"
# What single parts of the walls cost: bash dev/run.sh perf98b
func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0
	vp = root.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true); pl = main.get_node("Player"); root.get_node("Climate").speed = 0; h = pl.get_node("Head"); for i in 200: await process_frame
	pl.set_physics_process(false); pl.set_process(false); var B: Node = main.get_node("TowerRoom"); quality(1)
	var parts := {"plaster and shell": ["Plaster","Shell"], "shell": ["Shell"], "plaster": ["Plaster"], "wall stones": ["WallStones"], "arch": ["Structure/ArchStone"], "none": []}
	var plaster: Material = load("res://materials/plaster.tres")
	for v in [["toward the arch", Vector3(0,1.65,2.5), Vector3(0,1.6,-5)]]:
		pl.global_position = Vector3(0,.02,0); look(v[1], v[2])
		for p in parts:
			var d := 0.0
			for k in 6:
				for n in parts[p]: B.get_node(n).visible = k&1 == 0
				await wait78(50); var r: Array = await one(""); d += r[0]*(1.0 if k&1 == 0 else -1.0)/3.0
			for n in parts[p]: B.get_node(n).visible = true
			print("%s: %s %.2f ms" % [v[0], p, d])
		var e := 0.0
		for k in 6: plaster.set_shader_parameter("stuff", 2 if k&1 == 0 else 0); await wait78(50); var r: Array = await one(""); e += r[0]*(1.0 if k&1 == 0 else -1.0)/3.0
		plaster.set_shader_parameter("stuff", 2); print("%s: grain of the plaster %.2f ms" % [v[0], e])
	quit()

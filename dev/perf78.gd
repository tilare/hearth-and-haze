extends "perf74.gd"
# The small house: whole frames in it, and what it costs across the room with its door open
func wait78(n: int) -> void: for i in n: await process_frame
func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0
	vp = root.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true); pl = main.get_node("Player"); root.get_node("Climate").speed = 0; h = pl.get_node("Head"); var d = main.get_node("TowerRoom/Props/SmallDoor")
	for i in 200: await process_frame
	pl.set_physics_process(false); pl.set_process(false); d.set("_is_open", true)
	for q in [1, 0]:
		quality(q); for v in [["across the room", Vector3(1.5,1.7,.5), Vector3(-5,1.6,.3)]]: pl.global_position = Vector3(0,.02,0); look(v[1], v[2]); await wait78(90); var r: Array = await one(""); print("%s, %s: %.2f ms" % [["High","Max Beauty"][q], v[0], r[0]])
		for v in [["door", Vector3(-.4,1.6,.9), Vector3(.1,1.2,-4)], ["stairs", Vector3(1.2,1.6,-3.8), Vector3(-1.6,1.0,-.6)], ["kitchen", Vector3(-1,1.7,-4.2), Vector3(1.8,1,-3.4)]]:
			var at: Vector3 = d.to_global(v[1]*.09); pl.global_position = at - Vector3(0,.144,0); look(at, d.to_global(v[2]*.09)); d._alone_for = -999.0; d._is_open = true; d._door.rotation.y = -1.9; await wait78(90)
			var r: Array = await one(""); print("%s, house, %s: %.2f ms, slowest %.2f, gpu %.2f, shown %s" % [["High","Max Beauty"][q], v[0], r[0], r[2], r[1], d._home.visible])
	quit()

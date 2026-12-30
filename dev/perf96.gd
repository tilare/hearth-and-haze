extends "perf78.gd"
# The old roof of the balcony against the new one, in turn: bash dev/run.sh perf96
func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0
	vp = root.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true); pl = main.get_node("Player"); root.get_node("Climate").speed = 0; h = pl.get_node("Head"); for i in 200: await process_frame
	pl.set_physics_process(false); pl.set_process(false); var roof: MeshInstance3D = main.get_node("TowerRoom/Balcony/Cover/Roof"); var made := [load("res://assets/models/rounded/room__balcony/001.res"), roof.mesh]
	for q in [1, 0]:
		quality(q)
		for v in [["up at the roof", Vector3(0,1.65,-6.6), Vector3(1.5,3.4,-9)], ["back to the arch", Vector3(0,1.65,-8.7), Vector3(0,2.4,-5)], ["from the tub", Vector3(-6.4,1.7,-7.5), Vector3(0,2.2,-7)], ["across the room", Vector3(1.5,1.7,.5), Vector3(-5,1.6,.3)]]:
			pl.global_position = Vector3(0,.02,0) if v[1].z > -5 else Vector3(0,.02,-7); var out: Array = []
			for k in 4: roof.mesh = made[k%2]; look(v[1], v[2]); await wait78(60); var r: Array = await one(""); out.append("%.2f" % r[0])
			print("%s, %s: old, new, old, new %s ms" % [["High","Max Beauty"][q], v[0], out])
	quit()

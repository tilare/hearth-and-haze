extends "perf33.gd"
# Stands in one place for the engine's own list of what the card does: see technical/18
var V := {"hearth":[Vector3(-1.8,1.6,1.2),Vector3(5,1.2,0)],"wide":[Vector3(1.9,1.6,2.6),Vector3(-2.4,1.1,-3.6)],"back":[Vector3(-.4,1.6,-3.2),Vector3(.5,1.2,5)],"mirror":[Vector3(-1.2,1.6,2.2),Vector3(-2.3,1.2,4.9)],"balcony":[Vector3(0,1.6,-7.6),Vector3(2,-1,-30)]}
func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0
	pl = main.get_node("Player"); pl.set_physics_process(false); pl.set_process(false); h = pl.get_node("Head"); h.set_process(false); var C = root.get_node("Climate"); C.speed = 0; await process_frame; C.clock = C.find_time("sunset").center
	var a := OS.get_cmdline_user_args(); if a[1] != "own": quality(int(a[1]))
	look(V[a[0]][0], V[a[0]][1]); for i in 700: await process_frame
	print("ENOUGH ", root.msaa_3d, " ", root.scaling_3d_scale); quit()

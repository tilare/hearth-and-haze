extends "perf78.gd"
# What the sun costs: whole frames with another sky and with today's, in turn. Put the other one into
# dev/isolated/old_sky.txt first (git show <version>:climate/sky.gdshader): bash dev/run.sh perf127
func run() -> void:
	if not FileAccess.file_exists("res://dev/isolated/old_sky.txt"): print("FAIL there is no old_sky.txt to compare with"); quit(); return
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0
	vp = root.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true); pl = main.get_node("Player"); var C = root.get_node("Climate"); C.speed = 0; h = pl.get_node("Head"); for i in 200: await process_frame
	pl.set_physics_process(false); pl.set_process(false); var sky: ShaderMaterial = main.get_node("RoomEnvironment").sky; var now: Shader = sky.shader; var old := Shader.new(); old.code = FileAccess.get_file_as_string("res://dev/isolated/old_sky.txt"); quality(1)
	for v in [["sunset", .55, Vector3(-46,40,-120)], ["day", .32, Vector3(5,60,-60)], ["dusk", .62, Vector3(-46,40,-120)]]:
		C.clock = v[1]; var out: Array = []; pl.global_position = Vector3(0,.02,-7.2)
		for t in 8: sky.shader = now if t % 2 == 1 else old; look(Vector3(0,1.65,-8.6), v[2]); await wait78(90); out.append("%.2f" % (await one(""))[0])
		print("Max Beauty, %s: before, now, ... %s" % [v[0], out])
	quit()

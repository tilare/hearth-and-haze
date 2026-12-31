extends "perf78.gd"
# The modeled rug against the flat one before it, in turn: bash dev/run.sh perf120. The old one lies in dev/isolated/old_rug/ (git show, git lfs smudge)
func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0
	vp = root.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true); pl = main.get_node("Player"); root.get_node("Climate").speed = 0; h = pl.get_node("Head"); for i in 200: await process_frame
	pl.set_physics_process(false); pl.set_process(false); var R: MeshInstance3D = main.get_node("TowerRoom/Decor/Rug"); var sh := Shader.new(); sh.code = FileAccess.get_file_as_string("res://dev/isolated/old_rug/rug.gdshader"); var m := ShaderMaterial.new(); m.shader = sh
	var made := [[ResourceLoader.load("res://dev/isolated/old_rug/rug.res"), m], [R.mesh, R.material_override]]
	for q in [1, 0]:
		quality(q)
		for v in [["across the room", Vector3(-1.9,1.65,2.6), Vector3(.5,0,-.2)], ["down onto it", Vector3(.3,1.65,.9), Vector3(.3,0,.1)], ["close", Vector3(.6,.5,1.6), Vector3(.5,0,.9)]]:
			pl.global_position = Vector3(0,.02,0); var out: Array = []
			for k in 8:
				R.mesh = made[k&1][0]; R.material_override = made[k&1][1]; look(v[1], v[2]); await wait78(60); var r: Array = await one(""); out.append("%.2f" % r[0])
			print("%s, %s: old, new, four times %s ms" % [["High","Max Beauty"][q], v[0], out])
	quit()

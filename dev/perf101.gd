extends "perf78.gd"
# The armchair against the one before it, in turn: bash dev/run.sh perf101. The old models lie in dev/isolated/old101/ (git show, git lfs smudge)
const SWAP := {"Frame": "001", "Comforts": "002", "Cords": "armchair_cords", "Cushion/Model": "000", "Cushion/Cords": "cushion_cords"}
func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0
	vp = root.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true); pl = main.get_node("Player"); root.get_node("Climate").speed = 0; h = pl.get_node("Head"); for i in 200: await process_frame
	pl.set_physics_process(false); pl.set_process(false); var B: Node = main.get_node("TowerRoom/Props/Armchair/Visual"); var made := {}
	for n in SWAP: made[n] = [ResourceLoader.load("res://dev/isolated/old101/%s.res" % SWAP[n]), B.get_node(n).mesh]
	for q in [1, 0]:
		quality(q)
		for v in [["across the room", Vector3(-2.5,1.7,-2.5), Vector3(1.9,.8,1.5)], ["before it", Vector3(.9,1.5,.2), Vector3(1.9,.7,1.5)]]:
			pl.global_position = Vector3(0,.02,0); var out: Array = []
			for k in 6:
				for n in SWAP: B.get_node(n).mesh = made[n][k&1]
				look(v[1], v[2]); await wait78(60); var r: Array = await one(""); out.append("%.2f" % r[0])
			print("%s, %s: old, new, three times %s ms" % [["High","Max Beauty"][q], v[0], out])
	quit()

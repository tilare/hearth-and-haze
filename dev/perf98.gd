extends "perf78.gd"
# The walls of stage 3 against the old ones, in turn: bash dev/run.sh perf98. The old models lie in dev/isolated/old98/ (git show, git lfs smudge)
const SWAP := {"WallStones/S1": "wall_stones_1", "WallStones/S2": "wall_stones_2", "Outside/Far/WallN": "tower_wall_n", "Outside/Far/WallE": "tower_wall_e", "Outside/Far/WallS": "tower_wall_s", "Outside/Far/WallW": "tower_wall_w", "Outside/Frames": "tower_frames", "Props/Fireplace/Visual/Part": "hearth"}
func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0
	vp = root.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true); pl = main.get_node("Player"); root.get_node("Climate").speed = 0; h = pl.get_node("Head"); for i in 200: await process_frame
	pl.set_physics_process(false); pl.set_process(false); var B: Node = main.get_node("TowerRoom"); var made := {}
	for n in SWAP: made[n] = [ResourceLoader.load("res://dev/isolated/old98/%s.res" % SWAP[n]), B.get_node(n).mesh]
	for q in [1, 0]:
		quality(q)
		for v in [["across the room", Vector3(1.5,1.7,.5), Vector3(-5,1.6,.3)], ["hearth", Vector3(1,1.65,0), Vector3(5.4,1.5,0)], ["toward the arch", Vector3(0,1.65,2.5), Vector3(0,1.6,-5)], ["close to a wall", Vector3(-3.3,1.65,-2), Vector3(-5,1.8,-2.5)], ["back to the arch", Vector3(0,1.65,-8.7), Vector3(0,1.6,-5)], ["terrace", Vector3(-5.8,1.7,-8), Vector3(-3.5,2,-4.5)]]:
			pl.global_position = Vector3(0,.02,0) if v[1].z > -5 else Vector3(0,.02,-7); var out: Array = []
			for k in 6:
				for n in SWAP: B.get_node(n).mesh = made[n][k&1]
				for n in ["Plaster","WallStones/S3","WallStones/S4","WallStones/S5","WallStones/S6","WallStones/S7","WallStones/S8","WindowStones","Structure/ArchStone"]: B.get_node(n).visible = k&1 == 1
				look(v[1], v[2]); await wait78(60); var r: Array = await one(""); out.append("%.2f" % r[0])
			print("%s, %s: old, new, three times %s ms" % [["High","Max Beauty"][q], v[0], out])
	quit()

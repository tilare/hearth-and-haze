extends "perf78.gd"
# New stone against old, in turn: bash dev/run.sh perf97. The old models lie in dev/isolated/old97/ (git show, git lfs smudge)
const SWAP := {"Railing": "balcony_rail", "TerraceRailing": "terrace_rail", "TerraceFloor": "terrace_floor", "BalconyUnder": "balcony_under", "TerraceUnder": "terrace_under", "Cover/Roof": "balcony_cover"}
func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0
	vp = root.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true); pl = main.get_node("Player"); root.get_node("Climate").speed = 0; h = pl.get_node("Head"); for i in 200: await process_frame
	pl.set_physics_process(false); pl.set_process(false); var B: Node = main.get_node("TowerRoom/Balcony"); var made := {}; var stones: Array = ["stone", "stone_light", "stone_dark"].map(func(n): return load("res://materials/%s.tres" % n))
	for n in SWAP: made[n] = [ResourceLoader.load("res://dev/isolated/old97/%s.res" % SWAP[n]), B.get_node(n).mesh]
	for q in [1, 0]:
		quality(q)
		for v in [["balcony floor", Vector3(0,1.65,-6.3), Vector3(-.4,0,-8.4)], ["over the railing", Vector3(0,1.65,-8), Vector3(1,.6,-10)], ["terrace", Vector3(-2,1.7,-7), Vector3(-5,.3,-7.2)], ["back to the arch", Vector3(0,1.65,-8.7), Vector3(0,1.6,-5)], ["hearth", Vector3(1,1.65,0), Vector3(5.4,1.5,0)], ["across the room", Vector3(1.5,1.7,.5), Vector3(-5,1.6,.3)]]:
			pl.global_position = Vector3(0,.02,0) if v[1].z > -5 else Vector3(0,.02,-7); var out: Array = []
			for k in 8:
				for n in SWAP: B.get_node(n).mesh = made[n][(k>>1)&1]
				B.get_node("BalconyFloorStones").visible = (k>>1)&1 == 1; B.get_node("BalconyFloor").layers = ((k>>1)&1) ^ 1
				for m in stones: m.set_shader_parameter("stuff", 11 if k%2 else 2)
				look(v[1], v[2]); await wait78(60); var r: Array = await one(""); out.append("%.2f" % r[0])
			print("%s, %s: all old, new surface, new models, both; twice %s ms" % [["High","Max Beauty"][q], v[0], out])
	quit()

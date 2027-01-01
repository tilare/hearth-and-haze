extends "perf121f.gd"
# The room without what lies behind its walls (BehindWalls): what that saves and costs, and whether anything is ever missing, from many places, with time standing still
func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0
	vp = root.get_viewport_rid(); pl = main.get_node("Player"); h = pl.get_node("Head"); var C = root.get_node("Climate"); C.speed = 0; await process_frame; C.clock = C.find_time("day").center
	pl.set_physics_process(false); pl.set_process(false); h.set_process(false); main.get_node("Hud").hide(); var B = main.get_node("BehindWalls"); V["kitchen"] = [Vector3(1.0,1.6,.6),Vector3(-5,1.2,.7)]; V["arch"] = [Vector3(0,1.6,2.5),Vector3(0,1.2,-6)]
	var all := func(): B.set_process(false); for g in B._groups: for t in g: t.visible = true; B._eyes = PackedVector3Array([Vector3.ONE*999])
	for v in V:
		look(V[v][0], V[v][1]); for i in 250: await process_frame
		await pair("%s: %s groups drawn" % [v, B.shown_groups()], func(): B.set_process(true), all); B.set_process(true)
	var t := Time.get_ticks_usec(); for i in 200: B._eyes = PackedVector3Array([Vector3.ONE*999]); B._process(0)
	print("SAVES one look takes %.3f ms" % ((Time.get_ticks_usec()-t)/200e3))
	# whole pictures with everything, with what BehindWalls leaves, and without any tree at all
	root.scaling_3d_mode = 0; root.scaling_3d_scale = 1; root.msaa_3d = 0; root.size = Vector2i(960,540); Engine.time_scale = 0; seed(5); var bad := 0; var seen := 0; var n := 0; var glass := 0; var under := 0; var env: Environment = main.get_node("RoomEnvironment/WorldEnvironment").environment; env.sdfgi_enabled = false; env.ssil_enabled = false; env.ssao_enabled = false; env.volumetric_fog_enabled = false
	var shoot := func() -> Image:
		for i in 4: await process_frame
		return root.get_texture().get_image()
	var differ := func(p: Image, q: Image) -> int:
		var c := 0; var d := p.get_data(); var e := q.get_data(); var step := 4 if p.get_format() == Image.FORMAT_RGBA8 else 3
		for i in range(0, d.size(), step*3): c += int(absi(d[i]-e[i]) > 10 or absi(d[i+1]-e[i+1]) > 10)
		return c
	var M = main.get_node("TowerRoom/Props/Mirror")
	for k in 400:
		var a := randf()*TAU; var r := sqrt(randf())*4.9; var at := Vector3(sin(a)*r, randf_range(.1, 3.4), -cos(a)*r); var to: Vector3 = [Vector3(randf_range(-1.1,1.1),randf_range(.8,2.5),-6), Vector3(4.1,randf_range(1.2,2.6),-4.1), Vector3(-4.1,randf_range(1.2,2.6),-4.1), Vector3(-2.3,1.2,4.9)][k%4]
		look(at, to); B.set_process(true); for i in 6: await process_frame
		var some: Image = await shoot.call(); var g: Vector2i = B.shown_groups(); all.call(); var full: Image = await shoot.call(); var again: Image = await shoot.call()
		for w in B._groups: for t2 in w: t2.visible = false
		var none: Image = await shoot.call(); var own: int = differ.call(full, again); var gone: int = differ.call(full, some); var trees: int = differ.call(full, none) - own; n += 1; seen += int(trees > 20); under += int(g.x < g.y); glass += int(trees > 20 and k%4 == 3)
		if gone > own + 12: bad += 1; print("SAVES MISSING at %s to %s: %d, by itself %d, trees %d, %s mirror %s" % [at, to, gone, own, trees, g, M.watched])
	print("SAVES %d looks, trees in %d of them (%d of those toward the mirror), something left out in %d, something missing in %d" % [n, seen, glass, under, bad]); quit()

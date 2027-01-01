extends "perf121f.gd"
# What lies behind the walls and is drawn all the same, whole frames from inside
func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0
	vp = root.get_viewport_rid(); pl = main.get_node("Player"); h = pl.get_node("Head"); var C = root.get_node("Climate"); C.speed = 0; await process_frame; C.clock = C.find_time("sunset").center
	pl.set_physics_process(false); pl.set_process(false); h.set_process(false); V["kitchen"] = [Vector3(1.0,1.6,.6),Vector3(-5,1.2,.7)]; V.erase("balcony")
	for n in ["ValleyLife","RoomEnvironment/Landscape"]:
		for c in main.get_node(n).get_children():
			var g := c.find_children("*","GeometryInstance3D",true,false); if c is GeometryInstance3D: g.append(c)
			if g.is_empty(): continue
			var b := AABB(); for x in g: var y: AABB = x.global_transform * x.get_aabb(); b = y if not b.has_volume() else b.merge(y)
			print("PART %s/%s things %d, gi %s, shadow %s, box %s %s" % [n, c.name, g.size(), g.map(func(x): return x.gi_mode).reduce(func(p, q): return p if q in p else p + [q], []), g.any(func(x): return x.cast_shadow != 0), b.position.round(), b.size.round()])
	for w in V:
		look(V[w][0], V[w][1]); for i in 300: await process_frame
		for n in ["ValleyLife","RoomEnvironment/Landscape","TowerRoom/Outside","TowerRoom/Balcony"]: var o = main.get_node(n); await pair("%s: %s" % [w, n], func(): o.hide(), func(): o.show())
	quit()

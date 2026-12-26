extends "perf50.gd"
# What the high shelf and the dome cost, switched on and off in turn. bash dev/run.sh perf53
func turns(name: String, set_it: Callable) -> void:
	var sum := {true: [0.0,0.0,0.0,0.0], false: [0.0,0.0,0.0,0.0]}
	for turn in 4:
		for on in [false, true]:
			set_it.call(on); var r: Array = await one("")
			for i in 4: sum[on][i] += r[i] / 4.0
	print("%s: frame %.2f -> %.2f ms (+%.2f) | gpu +%.2f | drawing cpu +%.2f" % [name, sum[false][0], sum[true][0], sum[true][0]-sum[false][0], sum[true][1]-sum[false][1], sum[true][2]-sum[false][2]])
func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0
	vp = root.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true); pl = main.get_node("Player"); pl.set_physics_process(false); pl.set_process(false); var C = root.get_node("Climate"); C.speed = 0; h = pl.get_node("Head")
	for i in 3: await process_frame
	C.clock = C.find_time("day").center; for i in 250: await process_frame
	var shelf = main.find_child("HighShelf", true, false); var tub = main.get_node("TowerRoom/Props/HotTub"); var dome = tub.get_node("Dome"); print("window ", root.size)
	for q in [1, 0]:
		quality(q); for i in 90: await process_frame
		var n: String = ["High","Max Beauty"][q]
		for place in [["shelf across the room", Vector3(2.5,1.7,-.5), Vector3(-4.6,2.4,1.2)], ["shelf from the ladder", Vector3(-3.6,3.0,.6), Vector3(-5.2,3.05,1.8)]]:
			look(place[1], place[2]); await turns(n+", "+place[0], func(on): shelf.visible = on)
		look(tub.to_global(Vector3(-.5,1.5,.6)), tub.to_global(Vector3(.8,1.35,-1.0))); dome.up = true; dome._spread = 1.0; dome.haze = 1.0; dome.haze_color = Color(.56,.9,.86); dome._settle(); for i in 60: await process_frame
		await turns(n+", in the full dome", func(on): dome.visible = on)
		dome.perform(&"set", [false], false); dome._cloud.set_process(true)
		while dome._cloud._time < 5.0: await process_frame
		dome._cloud.set_process(false); await turns(n+", the cloud", func(on): dome.visible = on); dome._cloud.set_process(true)
	quit()

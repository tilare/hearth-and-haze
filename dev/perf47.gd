extends "perf33.gd"
# What three more wizards cost, on High and Max Beauty, switched on and off in turn: without, before one's eyes, behind one's back.
var stood: Array = []
func _process(_d: float) -> bool:
	for one in stood: one[0].receive(Time.get_ticks_msec(), one[1])
	return false
func add(called: String, feet: Vector3, yaw: float, more := {}) -> void:
	var g = load("res://net/guest.tscn").instantiate(); pl.owner.add_child(g); g.introduce(called, {}); var all = root.get_node("Party")._guests; g.id = 100 + all.size(); all[g.id] = g
	var s = load("res://player/wizard/wizard_state.gd").new(); s.feet = feet; s.yaw = yaw; s.eyes = feet + Vector3.UP * 1.6; for k in more: s.set(k, more[k])
	stood.append([g, s])
func there(on: bool) -> void:
	for one in stood: one[0].process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED; one[0].visible = on
func one(_n: String) -> Array:
	for i in 40: await process_frame
	var g := 0.0; var c := 0.0; var all: Array = []; var N := 150; var t := Time.get_ticks_usec()
	for i in N: await process_frame; var now := Time.get_ticks_usec(); all.append((now-t)/1e3); t = now; g += RenderingServer.viewport_get_measured_render_time_gpu(vp); c += RenderingServer.viewport_get_measured_render_time_cpu(vp)
	all.sort(); return [all[N/2], g/N, c/N, all[-1]]
func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0
	vp = root.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true); pl = main.get_node("Player"); pl.set_physics_process(false); pl.set_process(false); var C = root.get_node("Climate"); C.speed = 0; var P = main.get_node("TowerRoom/Props"); h = pl.get_node("Head")
	for i in 3: await process_frame
	C.clock = C.find_time("day").center; for i in 250: await process_frame
	var pipe = P.get_node("PipeStand").find_children("*", "", true, false).filter(func(x): return x.has_method("is_away"))[0]; var mug = P.get_node("ApothecaryTable").find_children("*", "", true, false).filter(func(x): return x.has_method("is_away") and x.item.get_script().resource_path.ends_with("tankard.gd"))[0]
	add("Vera", Vector3(.7,0,-.6), 2.6, {"held": pipe}); add("Vito", Vector3(-.7,0,-.2), -2.6, {"held": mug, "amount": .7}); add("Vic", Vector3(1.6,0,.6), 1.2, {"velocity": Vector3(-1.0,0,.2)})
	for q in [1, 0]:
		quality(q); for i in 90: await process_frame
		for place in [["across the room", Vector3(-.6,1.6,-3.4), Vector3(.2,1.1,0)], ["behind one's back", Vector3(-.6,1.6,-3.4), Vector3(-.6,1.6,-20)]]:
			look(place[1], place[2]); var sum := {true: [0.0,0.0,0.0,0.0], false: [0.0,0.0,0.0,0.0]}
			for turn in 4: for on in [false, true]: there(on); var r: Array = await one(""); for i in 4: sum[on][i] += r[i] / 4.0
			print("%s, %s: frame %.2f -> %.2f ms (+%.2f) | gpu +%.2f | drawing cpu +%.2f | longest frame %.1f -> %.1f" % [["High","Max Beauty"][q], place[0], sum[false][0], sum[true][0], sum[true][0]-sum[false][0], sum[true][1]-sum[false][1], sum[true][2]-sum[false][2], sum[false][3], sum[true][3]])
	quit()

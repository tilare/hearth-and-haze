extends "perf33.gd"
# What the curiosities on the shelves cost, on High and Max Beauty, switched on and off in turn, from three places.
var all_of_it: Array = []
func there(on: bool) -> void:
	for x in all_of_it: x.process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED; x.visible = on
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
	for n in ["Crystals","BottleShip","LittleLand","Specimens","BottledStorm"]: all_of_it.append(P.get_node(n))
	var l: Node3D = P.get_node("LittleLand/LeanIn"); var t := l.global_transform
	var koi: Vector3 = P.get_node("Specimens/Visual/Jars/KoiJar").global_position+Vector3(0,.07,0)
	for q in [1, 0]:
		quality(q); for i in 90: await process_frame
		for place in [["across the room", Vector3(0,1.7,0), Vector3(3.35,1.4,3.35)], ["at the table", Vector3(2.0,1.62,2.0), Vector3(3.5,1.8,3.5)], ["leaning into the land", t.origin, t.origin-t.basis.z], ["close to the koi", koi+Vector3(-.20,.03,-.20), koi]]:
			look(place[1], place[2]); var sum := {true: [0.0,0.0,0.0,0.0], false: [0.0,0.0,0.0,0.0]}
			for turn in 4: for on in [false, true]: there(on); var r: Array = await one(""); for i in 4: sum[on][i] += r[i] / 4.0
			print("%s, %s: frame %.2f -> %.2f ms (+%.2f) | gpu +%.2f | drawing cpu +%.2f" % [["High","Max Beauty"][q], place[0], sum[false][0], sum[true][0], sum[true][0]-sum[false][0], sum[true][1]-sum[false][1], sum[true][2]-sum[false][2]])
	quit()

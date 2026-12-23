extends "perf38.gd"
# Frame times of the presets and upscalers, taken in turn. perf43 [rounds] [presets|scalers]
var SETS := {"low":[2,0,1],"medium":[3,0,1],"high":[0,0,1],"beauty":[1,0,1],"high fsr quality":[0,1,1],"beauty fsr quality":[1,1,1],"beauty fsr perf":[1,1,3],"high dlss quality":[0,2,1],"beauty dlss native":[1,2,0],"beauty dlss quality":[1,2,1],"beauty dlss balanced":[1,2,2],"beauty dlss perf":[1,2,3]}
func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; main = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0
	vp = root.get_viewport_rid(); pl = main.get_node("Player"); pl.set_physics_process(false); pl.set_process(false); h = pl.get_node("Head"); h.set_process(false); h.set_physics_process(false); var C = root.get_node("Climate"); C.speed = 0; await process_frame; C.clock = C.find_time("sunset").center
	var a := OS.get_cmdline_user_args(); var rounds := int(a[0]) if a else 2; var what: String = a[1] if a.size() > 1 else ""; var S = root.get_node("Settings"); S._loading = true; var G = load("res://autoload/graphics.gd"); print("window ", root.size, " dlss ", G.has_dlss()); look("wide"); for i in 240: await process_frame
	var sums := {}
	for r in rounds:
		for n in SETS:
			var k = SETS[n]; if (what == "presets" and k[1] > 0) or (what == "scalers" and k[1] == 0 and k[0] > 1) or (k[1] == 2 and not G.has_dlss()): continue
			S._loading = true; S.quality = k[0]; S.put(&"upscaler", k[1]); S.put(&"upscale_quality", k[2]); for i in 60: await process_frame
			for v in ["hearth","wide","back","mirror","balcony"]:
				look(v); for i in 40: await process_frame
				var t0 := Time.get_ticks_usec(); for i in 90: await process_frame
				var f := (Time.get_ticks_usec()-t0)/90e3; if not sums.has(n): sums[n] = {}
				sums[n][v] = sums[n].get(v, 0.0) + f / rounds
	for n in sums: print("%-22s " % n, "  ".join(sums[n].keys().map(func(v): return "%s %5.2f" % [v, sums[n][v]])))
	quit()

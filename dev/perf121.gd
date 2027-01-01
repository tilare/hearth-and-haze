extends SceneTree
# A walk through the first minutes, every frame looked at: which are slow, what was happening, and how many
# pipelines were compiled meanwhile. bash dev/run.sh perf121 [quality 1, or own] [0] [boot,pictures,trips,warm,names of trips]
# For a cold start delete dev/isolated/run_perf121 first (the driver keeps a cache of its own).
var vp: RID; var main: Node; var pl: Node; var h: Node3D; var last := 0; var frames: Array = []; var mode := -1; var phase := "load"; var t0 := 0; var counts := [0,0,0,0,0]; var total := {}
var NAMES := ["canvas","mesh","surface","draw","special"]
func _initialize() -> void: run()
func tick(note := "") -> void:
	await process_frame
	if root.scaling_3d_mode != mode: mode = root.scaling_3d_mode; print("  MODE now %d scale %.2f msaa %d, main %s, %s" % [mode, root.scaling_3d_scale, root.msaa_3d, main != null, note])
	var now := Time.get_ticks_usec(); var ms := (now-last)/1e3; last = now
	var c: Array = []; var made: Array[String] = []
	for i in 5:
		var v := int(Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_CANVAS + i)); c.append(v)
		if v > counts[i]: made.append("%s+%d" % [NAMES[i], v-counts[i]]); total[phase+" "+NAMES[i]] = total.get(phase+" "+NAMES[i], 0) + v - counts[i]
	counts = c; frames.append(ms)
	if ms > 28.0: print("  SPIKE %-14s at %6.2f s  %7.1f ms  gpu %5.1f render-cpu %5.1f  %s %s" % [phase, (now-t0)/1e6, ms, RenderingServer.viewport_get_measured_render_time_gpu(vp), RenderingServer.viewport_get_measured_render_time_cpu(vp), " ".join(made), note])
func start(n: String) -> void: finish(); phase = n; frames = []
func finish() -> void:
	if frames.is_empty(): return
	var s := frames.duplicate(); s.sort(); var N := s.size(); var parts: Array[String] = []
	for k in total: if k.begins_with(phase+" "): parts.append("%s %d" % [k.substr(phase.length()+1), total[k]])
	print("PHASE %-16s %4d frames, median %6.2f, 99%% %6.2f, worst %7.1f, over 28 ms: %d | compiled: %s" % [phase, N, s[N/2], s[int(N*.99)], s[-1], s.filter(func(x): return x > 28.0).size(), ", ".join(parts)])
func secs(s: float) -> void: var e := Time.get_ticks_usec() + int(s*1e6); while Time.get_ticks_usec() < e: await tick()
func stand(at: Vector3, yaw := 0.0) -> void: pl.global_position = Vector3(at.x,.02,at.z); h.global_position = at; h.global_rotation = Vector3(-.12, yaw, 0)
func turn(at: Vector3, seconds: float, turns := 1.0) -> void:
	var a := Time.get_ticks_usec(); var k := 0.0
	while k < 1.0: k = minf((Time.get_ticks_usec()-a)/1e6/seconds, 1.0); stand(at, k*TAU*turns); await tick("%d deg" % int(fmod(k*360*turns, 360)))
# Trial: everything the trips give the room to wear, worn once by hidden copies, so that it is compiled beforehand.
func prepare() -> void:
	var sets: Array = [load("res://trips/open_sky.gd").OPENING, load("res://trips/open_sky.gd").CUTTING, load("res://trips/living_room.gd").ALIVE]; var seen := {}; var holder := Node3D.new(); holder.name = "Prepared"; holder.visible = false; main.add_child(holder)
	for n in main.find_children("*", "GeometryInstance3D", true, false):
		var many: bool = n is MultiMeshInstance3D; var mesh: Mesh = (n.multimesh.mesh if n.multimesh else null) if many else (n.mesh if n is MeshInstance3D else null)
		if not mesh: continue
		for i in mesh.get_surface_count():
			var m: Material = n.material_override if n.material_override else (mesh.surface_get_material(i) if many else n.get_active_material(i))
			if not m is ShaderMaterial or not m.shader: continue
			for one in sets:
				if not one.has(m.shader): continue
				var key := "%s %s %d %s" % [one[m.shader].resource_path, mesh.surface_get_format(i) if mesh is ArrayMesh else mesh.get_class(), n.cast_shadow, many]
				if seen.has(key): continue
				seen[key] = true; var wears := ShaderMaterial.new(); wears.shader = one[m.shader]; var g: GeometryInstance3D
				if many: g = MultiMeshInstance3D.new(); g.multimesh = MultiMesh.new(); g.multimesh.transform_format = 1; g.multimesh.use_colors = n.multimesh.use_colors; g.multimesh.use_custom_data = n.multimesh.use_custom_data; g.multimesh.mesh = mesh; g.multimesh.instance_count = 1
				else: g = MeshInstance3D.new(); g.mesh = mesh
				g.material_override = wears; g.cast_shadow = n.cast_shadow; holder.add_child(g)
	print("prepared ", seen.size(), " kinds")
func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; var a := OS.get_cmdline_user_args(); var S = root.get_node("Settings")
	if not a or a[0] != "own": S._loading = true; S.quality = int(a[0]) if a else 1; S._loading = false; S.quality_changed.emit()
	var P: Array = a[2].split(",") if a.size() > 2 else ["trips"]
	vp = root.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true); t0 = Time.get_ticks_usec(); last = t0
	if "boot" in P:
		var w: Node = load("res://ui/warm_up.tscn").instantiate(); root.add_child(w); current_scene = w; start("warm-up"); var shot := 0
		while is_instance_valid(w):
			await tick("bar %.2f 3d %s" % [w._share, not root.disable_3d] if is_instance_valid(w) else ""); main = current_scene
			if "pictures" in P and is_instance_valid(w) and w._waited > shot*4.0+.5: root.get_texture().get_image().save_png("res://dev/isolated/warm%d.png" % shot); shot += 1; last = Time.get_ticks_usec()
		start("title"); main = current_scene; await secs(4); if "pictures" in P: root.get_texture().get_image().save_png("res://dev/isolated/title.png"); last = Time.get_ticks_usec()
		main.get_node("Opening")._finish(); Input.mouse_mode = 0; P.erase("boot"); P.erase("pictures")
	else: var res = load("res://main.tscn"); main = res.instantiate(); root.add_child(main); Input.mouse_mode = 0
	pl = main.get_node("Player"); h = pl.get_node("Head"); pl.set_physics_process(false); pl.set_process(false); h.set_process(false); h.set_physics_process(false); root.get_node("Climate").speed = 0; await tick(); stand(Vector3(0,1.65,0)); print("upscaler ", S.upscaler, " really ", load("res://autoload/graphics.gd").upscaler())
	start("first 3 s"); await secs(3); print("mode %d scale %.2f msaa %d" % [root.scaling_3d_mode, root.scaling_3d_scale, root.msaa_3d])
	if "warm" in P: start("warming"); prepare(); await secs(25)
	P.erase("warm"); start("slow turn 1"); await turn(Vector3(0,1.65,.4), 10); start("slow turn 2"); await turn(Vector3(0,1.65,.4), 10); start("fast turns"); await turn(Vector3(0,1.65,.4), 6, 8)
	start("standing"); await secs(8)
	start("balcony"); await turn(Vector3(0,1.65,-7.6), 6); start("balcony again"); await turn(Vector3(0,1.65,-7.6), 6)
	start("back inside"); await turn(Vector3(0,1.65,.4), 6)
	if "trips" in P:
		var T = root.get_node("Trips")
		for n in ["star_tincture","star_tincture","prism_tabs","wisecaps","bliss_bombs","toad_venom"] if P.size() < 2 else P.slice(1):
			stand(Vector3(1.9,1.65,2.6), .7); await secs(1); var data = load("res://trips/data/%s.tres" % n); start(n+" build"); T.begin(data); await secs(6); start(n+" peak"); T.skip_stage(); await secs(12); start(n+" fade"); T.skip_stage(); await secs(3); T._finish(); start(n+" end"); await secs(3)
	finish(); quit()

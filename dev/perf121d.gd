extends "perf121c.gd"
# The same for lamps, materials and single things. bash dev/run.sh perf121d <view> <lights|shader|Node/Path>
func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; var a := OS.get_cmdline_user_args(); var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0
	vp = root.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true); pl = main.get_node("Player"); pl.set_physics_process(false); pl.set_process(false); h = pl.get_node("Head"); h.set_process(false); var C = root.get_node("Climate"); C.speed = 0; await process_frame; C.clock = C.find_time("sunset").center
	quality(1); look(V[a[0]][0], V[a[0]][1]); for i in 400: await process_frame
	print("VIEW ", a[0], " ", a[1])
	if a[1] == "lights":
		var all := main.find_children("*","Light3D",true,false).filter(func(l): return l.is_visible_in_tree() and l.light_energy > 0); var was := {}
		for l in all: was[l] = l.light_cull_mask
		var off := func(L): for l in L: l.light_cull_mask = 0
		var on := func(L): for l in L: l.light_cull_mask = was[l]
		var small := all.filter(func(l): return l is OmniLight3D and not l.shadow_enabled); var area := all.filter(func(l): return l.get_class() == "AreaLight3D"); var sh := all.filter(func(l): return l.shadow_enabled)
		await ab("all %d lights" % all.size(), func(): off.call(all), func(): on.call(all)); await ab("%d small lamps" % small.size(), func(): off.call(small), func(): on.call(small)); await ab("%d area lights" % area.size(), func(): off.call(area), func(): on.call(area)); await ab("shadowed lights", func(): off.call(sh), func(): on.call(sh))
		await ab("sun without soft edge", func(): for l in sh: if l is DirectionalLight3D: l.light_angular_distance = 0.0, func(): for l in sh: if l is DirectionalLight3D: l.light_angular_distance = 0.6)
		await ab("fire without soft edge", func(): for l in sh: if l is OmniLight3D: l.light_size = 0.0, func(): for l in sh: if l is OmniLight3D: l.light_size = 0.08)
		await ab("decals", func(): for d in main.find_children("*","Decal",true,false): d.cull_mask = 0, func(): for d in main.find_children("*","Decal",true,false): d.cull_mask = 0xFFFFF)
	elif a[1] == "shader":
		var T: Shader = load("res://materials/tinted.gdshader"); var M: Shader = load("res://materials/smooth.gdshader"); var t: String = T.code; var m: String = M.code
		var plain := "shader_type spatial;\nuniform vec3 albedo : source_color = vec3(0.5);\nuniform float roughness = 0.9;\nuniform float metallic = 0.0;\nuniform vec3 emission : source_color = vec3(0.0);\nuniform float emission_energy = 0.0;\nvoid fragment() { ALBEDO = albedo * %s; ROUGHNESS = roughness; METALLIC = metallic; EMISSION = emission * emission_energy; }"
		for q in 3:
			var x := await gpu(120); T.code = plain % "(COLOR.a < 0.9 ? COLOR.rgb * 2.0 : vec3(1.0))"; M.code = plain % "pow(max(COLOR.rgb, vec3(0.0)), vec3(2.2))"; for i in 500: await process_frame
			var y := await gpu(120); T.code = t; M.code = m; for i in 500: await process_frame
			print("SHADERS now %.2f, bare ones %.2f, now %.2f" % [x, y, await gpu(120)])
	else:
		var res: Array = []
		for n in main.get_node(a[1]).get_children():
			if not n is Node3D or not n.is_visible_in_tree(): continue
			var x := await gpu(20); n.hide(); var y := await gpu(20); n.show(); var z := await gpu(20); res.append([(x+z)/2-y, n.name])
		res.sort_custom(func(p, q): return p[0] > q[0]); for r in res.slice(0, 16): print("THING %-26s %5.2f ms" % [r[1], r[0]])
	quit()

extends "perf38.gd"
# What single things cost, switched off and on again four times each, since frame times drift. perf38b <view>
func gpu(n: int) -> float:
	for i in 12: await process_frame
	var g := 0.0
	for i in n: await process_frame; g += RenderingServer.viewport_get_measured_render_time_gpu(vp)
	return g/n
func ab(n: String, off: Callable, on: Callable) -> void:
	var d := 0.0; var b := 0.0
	for k in 4: var x: float = await gpu(30); off.call(); var y: float = await gpu(30); on.call(); d += x-y; b += x
	print("COST %-24s %5.2f ms of %5.2f" % [n, d/4, b/4])
func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; main = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0
	vp = root.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true); pl = main.get_node("Player"); pl.set_physics_process(false); pl.set_process(false); h = pl.get_node("Head"); h.set_process(false); h.set_physics_process(false); var C = root.get_node("Climate"); C.speed = 0; await process_frame; C.clock = C.find_time("sunset").center
	var S = root.get_node("Settings"); S._loading = true; S.quality = 1; S._loading = false; S.quality_changed.emit(); look(OS.get_cmdline_user_args()[0]); for i in 300: await process_frame
	var env: Environment = main.get_node("RoomEnvironment/WorldEnvironment").environment; var RS := RenderingServer
	if OS.get_cmdline_user_args().size() > 1:
		var F = main.get_node("TowerRoom/Props/Fireplace/Visual/FireLight"); var Su = main.get_node("RoomEnvironment/Sun"); var all: int = 0xFFFFFFFF
		await ab("walls hide things", func(): root.use_occlusion_culling = false, func(): root.use_occlusion_culling = true)
		await ab("fire: only large", func(): F.shadow_caster_mask = 1 << 10, func(): F.shadow_caster_mask = all); await ab("fire: nothing casts", func(): F.shadow_caster_mask = 0, func(): F.shadow_caster_mask = all); await ab("fire: dual paraboloid", func(): F.omni_shadow_mode = 0, func(): F.omni_shadow_mode = 1)
		await ab("sun: nothing casts", func(): Su.shadow_caster_mask = 0, func(): Su.shadow_caster_mask = 1 << 10 | 4); await ab("sun atlas 4096", func(): RS.directional_shadow_atlas_set_size(4096,true), func(): RS.directional_shadow_atlas_set_size(8192,true)); await ab("lamp atlas 4096", func(): root.positional_shadow_atlas_size = 4096, func(): root.positional_shadow_atlas_size = 8192)
		for l in main.find_children("*","Light3D",true,false): if l.is_visible_in_tree() and l.shadow_enabled: await ab("shadow "+l.name, func(): l.shadow_enabled = false, func(): l.shadow_enabled = true)
		quit(); return
	for f in ["sdfgi_enabled","ssao_enabled","ssil_enabled","ssr_enabled","volumetric_fog_enabled","glow_enabled"]: if env.get(f): await ab(f, func(): env.set(f,false), func(): env.set(f,true))
	for l in main.find_children("*","Light3D",true,false): if l.is_visible_in_tree() and l.shadow_enabled: await ab("shadow "+l.name, func(): l.shadow_enabled = false, func(): l.shadow_enabled = true)
	for l in main.find_children("*","AreaLight3D",true,false): if l.is_visible_in_tree(): await ab("area light "+l.name, func(): l.light_cull_mask = 0; l.shadow_enabled = false, func(): l.light_cull_mask = 0xFFFFF; l.shadow_enabled = l.name == "Arch")
	var L = main.find_children("*","OmniLight3D",true,false).filter(func(l): return l.is_visible_in_tree() and not l.shadow_enabled); await ab("%d small lamps" % L.size(), func(): for l in L: l.light_cull_mask = 0, func(): for l in L: l.light_cull_mask = 0xFFFFF)
	await ab("sun filter ultra>high", func(): RS.directional_soft_shadow_filter_set_quality(4), func(): RS.directional_soft_shadow_filter_set_quality(5)); await ab("lamp filter ultra>high", func(): RS.positional_soft_shadow_filter_set_quality(4), func(): RS.positional_soft_shadow_filter_set_quality(5)); await ab("lamp filter ultra>medium", func(): RS.positional_soft_shadow_filter_set_quality(3), func(): RS.positional_soft_shadow_filter_set_quality(5))
	await ab("msaa 4>2", func(): root.msaa_3d = 1, func(): root.msaa_3d = 2); await ab("half gi", func(): RS.gi_set_use_half_resolution(true), func(): RS.gi_set_use_half_resolution(false))
	await ab("shadow atlas 8192>4096", func(): root.positional_shadow_atlas_size = 4096, func(): root.positional_shadow_atlas_size = 8192)
	var T: Shader = load("res://materials/tinted.gdshader"); var inc: String = load("res://materials/surface.gdshaderinc").code; var plain: String = inc.replace("if (stuff > 0 &&", "if (false && stuff > 0 &&"); var was: String = T.code
	T.code = was.replace('#include "res://materials/surface.gdshaderinc"', plain); for i in 200: await process_frame
	T.code = was; for i in 200: await process_frame
	var x := 0.0; var y := 0.0
	for k in 3: x += await gpu(40); T.code = was.replace('#include "res://materials/surface.gdshaderinc"', plain); for i in 60: await process_frame
	T.code = was; for i in 60: await process_frame
	await ab("grain (noisy)", func(): T.code = was.replace('#include "res://materials/surface.gdshaderinc"', plain), func(): T.code = was)
	quit()

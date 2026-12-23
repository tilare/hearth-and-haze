extends "shot43.gd"
# up44 <off|fsr2|dlss> <quality 0-3>: the same places with an upscaler, still and in motion. film44: a film on the magic lantern with it
func lu() -> Object: return Engine.get_singleton("LatencyUpscaling") if Engine.has_singleton("LatencyUpscaling") else null
func upscale(how: String, q: int) -> void:
	var L = lu(); var vp: Viewport = root
	if L: L.set("dlss_enabled", how == "dlss"); L.set("dlss_quality", 1+q)
	if how != "off": vp.msaa_3d = 0
	if how == "fsr2": vp.scaling_3d_mode = 2; vp.scaling_3d_scale = [1.0,.667,.59,.5][q]
	await secs(.6); if L: print("STATUS ", L.get_dlss_status(), " render ", L.get_render_size(), " window ", root.size)
func up44(a) -> void:
	await calm("sunset","clear"); await upscale(a[0], int(a[1])); var n: String = "_%s%s" % [a[0],a[1]]; root.get_node("Settings").quality = 1; if a[0] != "off": root.msaa_3d = 0
	await cam33(V(-1.0,1.7,-4.6),V(.9,1.2,2.2),74,"u_room"+n); await cam33(V(3.0,1.0,.3),V(4.8,.6,0),50,"u_fire"+n); await cam33(V(-.6,1.65,-5.0),V(.2,1.35,-10),72,"u_porch"+n)
	pl.get_node("Head/Camera").make_current() if false else null; var c: Camera3D = root.get_camera_3d(); var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec()-t0 < 1200: c.rotate_y(-.012); await process_frame
	await snap("u_turn"+n)
func film44(a) -> void:
	await upscale(a[0], 1); await show([]); if lu(): print("STATUS ", lu().get_dlss_status())
# tab44 <tab or Pause or Keys> [key=value ...] [ask]: one page of the menu; "ask" the question after changing the window; the picture is t_<tab><number of arguments>
func tab44(a) -> void:
	var S = root.get_node("Settings"); var m = main.get_node("PauseMenu"); var p = m._settings_page
	for one in a.slice(1): if "=" in one: S.put(StringName(one.get_slice("=", 0)), str_to_var(one.get_slice("=", 1)))
	m.set_open(true)
	if a[0] == "Keys": m._show_page(m._controls_page, m._controls_page.back)
	elif a[0] != "Pause": m._show_page(p, p.back); p.open_tab(StringName(a[0]))
	if "ask" in a: p._risked = &"monitor"; p._before = -1; p._keep_left = 9.0; p._panel.hide(); p._keep.show()
	if "list" in a: p.control(&"quality").show_popup()
	if "license" in a: load("res://autoload/graphics.gd").is_installed = false; p._open_installer(); await secs(4.0); if "done" in a: p.get_children()[-1].finished.emit(true, ""); await secs(.3); print("DIALOGS LEFT ", p.find_children("*","ConfirmationDialog",true,false).size())
	await secs(.5); await snap("t_%s%d" % [a[0], a.size()])
# text44 <time> <weather> [key=value ...]: prompt, hint, remark and the skull's words
func text44(a) -> void:
	await calm(a[0], a[1]); var S = root.get_node("Settings"); var H = main.get_node("Hud"); H.show(); var E = root.get_node("Events")
	for one in a.slice(2): S.put(StringName(one.get_slice("=", 0)), str_to_var(one.get_slice("=", 1)))
	var k = N("Skull"); await cam33(k.to_global(V(.3,.5,2.0)),k.to_global(V(0,.35,0)),70); pl.global_position = k.global_position + V(0,-1,0)
	k._talker.say("Nobody asks the skull. The skull has noticed. It has been noticing for years."); await secs(1.0)
	H._prompt.text = "[E]  Light the fire"; E.hinted.emit("[{use_item}]  Hold to draw, let go to exhale        [Wheel]  Smoke shape        [{put_away}]  Put away"); E.remarked.emit("The fire considers this, and agrees.\nEverybody else has gone to bed.")
	await secs(2.4); await process_frame; root.get_texture().get_image().save_png(out+"x_%s%d.png" % [a[1], a.size()])
# look44 <quality 0-4> <time> [key=value ...]: the room with a preset; pictures l_<place>_<quality>
func look44(a) -> void:
	var S = root.get_node("Settings"); S.quality = int(a[0]); for one in a.slice(2): S.put(StringName(one.get_slice("=", 0)), str_to_var(one.get_slice("=", 1)))
	await calm(a[1], "clear"); var n := "_%s%d" % [a[0], a.size()]; await cam33(V(-1.0,1.7,-4.6),V(.9,1.2,2.2),74,"l_room"+n); await cam33(V(3.0,1.0,.3),V(4.8,.6,0),50,"l_fire"+n); await cam33(V(-.6,1.65,-5.0),V(.2,1.35,-10),72,"l_porch"+n)
# move44 <0 off, 1 FSR 2, 2 DLSS> <snow|smoke|star_tincture|prism_tabs|toad_venom|moon_caps|venomdeep>: pictures taken while the view turns
func move44(a) -> void:
	print("WINDOW ", root.size, root.mode, " ", root.position); 	var S = root.get_node("Settings"); S.quality = 1; S.put(&"upscaler", int(a[0])); var T = root.get_node("Trips"); var what: String = a[1]
	await calm("day" if what == "snow" else "sunset", "blizzard" if what == "snow" else "clear"); var c := Camera3D.new(); root.add_child(c); c.cull_mask = pl.get_node("Head/Camera").cull_mask; c.fov = 70; c.make_current()
	c.global_position = V(.4,1.6,-7.2) if what == "snow" else V(-1.6,1.6,2.6); c.look_at(V(-1.5,1.2,-20) if what == "snow" else V(2.4,1.2,-1.0))
	if what == "smoke":
		for n in ["ring","puff","ship"]:
			var f := "res://smoke/shapes/%s.tscn" % n; if ResourceLoader.exists(f): var s = load(f).instantiate(); root.add_child(s); s.global_position = c.global_position - c.global_basis.z * 1.8 + c.global_basis.x * randf_range(-.6,.6)
		await secs(1.4)
	elif what != "snow":
		if what == "venomdeep": pl.get_node("Head/Camera").make_current()
		var id := "toad_venom" if what == "venomdeep" else what; T.begin(T.all.filter(func(t): return str(t.id) == id)[0]); await secs(.3); T._elapsed = 29.0 if what in ["toad_venom"] else 60.0; await secs(4.0 if what != "toad_venom" else .4)
	var t0 := Time.get_ticks_msec(); var cam: Camera3D = root.get_camera_3d()
	while Time.get_ticks_msec()-t0 < 900: cam.rotate_y(.35 * root.get_process_delta_time()); await process_frame
	main.get_node("Hud").hide(); root.get_texture().get_image().save_png(out+"m_%s%s.png" % [what,a[0]]); var L = lu(); if L: print("STATUS ", L.get_dlss_status(), " ", root.size)
# switch44: everything that changes the picture's size, back and forth, with a film running
func switch44(_a) -> void:
	var S = root.get_node("Settings"); S.quality = 1; await show([]); var L = lu(); var n := 0
	for round in 6:
		for u in [2,1,0,2]:
			S.put(&"upscaler", u); S.put(&"upscale_quality", (n * 3) % 4); await secs(.25); root.size = [Vector2i(1280,720),Vector2i(1920,1080),Vector2i(1601,901)][n % 3]; await secs(.25); S.quality = [1,2,0,3][n % 4]; await secs(.2); n += 1
			if u == 2 and not L.is_dlss_active(): print("NOT ACTIVE ", L.get_dlss_status())
	S.put(&"window_mode", 2); await secs(.6); S.put(&"window_mode", 0); await secs(1.2); print("FULL ", root.size, " ", L.get_dlss_status()); S.put(&"window_mode", 1); await secs(1.2); print("EXCL ", root.size, " ", L.get_dlss_status()); S.put(&"window_mode", 2); await secs(1.0); print("SWITCHED ", n, " ", L.get_dlss_status()); await snap("sw")
# start44: a start as in the game with DLSS on, a film, and out again
func start44(_a) -> void:
	var S = root.get_node("Settings"); S.quality = 1; S.put(&"upscaler", 2); await sky("night","clear"); N("MagicLantern").get_node("Picture").address = FILM; N("MagicLantern").get_node("CordUse").interact(); await secs(3.0); for i in 40: if not N("MagicLantern").get_node("Picture").playing: await secs(.25)
	await secs(1.5); print("RUN ", lu().get_dlss_status(), " film ", N("MagicLantern").get_node("Picture").playing); quit()
# gen44 <text|hold Class|snow|smoke|trip id> <name>: turns the head while Windows' own view of the window is grabbed (grab46.ps1)
func gen44(a) -> void:
	var S = root.get_node("Settings"); S.quality = 1; var L = lu(); var what: String = a[0]; var T = root.get_node("Trips"); var E = root.get_node("Events")
	await calm("day" if what == "snow" else "sunset", "blizzard" if what == "snow" else "clear"); at(V(.4,.02,-7.0) if what == "snow" else V(-1.6,.02,2.2), 10 if what == "snow" else 60, -4)
	main.get_node("Hud").show(); pl.get_node("Head/Camera/Hands").show(); var mark := CanvasLayer.new(); root.add_child(mark); var bar := ColorRect.new(); mark.add_child(bar); bar.size = Vector2(60,60); bar.position.y = 8
	if what == "hold": E.item_requested.emit(hold(a[2])); await secs(1.9)
	if what == "smoke":
		for n in ["ring","puff","ship"]: var s = load("res://smoke/shapes/%s.tscn" % n).instantiate(); root.add_child(s); var c = pl.get_node("Head/Camera"); s.global_position = c.global_position - c.global_basis.z * 1.8 + c.global_basis.x * randf_range(-.6,.6)
	if not what in ["text","hold","snow","smoke"]: T.begin(T.all.filter(func(t): return str(t.id) == what)[0]); await secs(.3); T._elapsed = 60.0; await secs(3)
	E.remarked.emit("The kettle sings of somewhere warmer."); E.hinted.emit("Hold [{use}] to draw, let go to blow"); await secs(1.2); var f = L.get_frame_generation_status()
	var h := DisplayServer.window_get_native_handle(DisplayServer.WINDOW_HANDLE); var p := OS.create_process("pwsh", ["-NoProfile","-File",ProjectSettings.globalize_path("res://dev/grab46.ps1"),str(h),ProjectSettings.globalize_path("res://dev/")+"g_"+a[1]+"_","14"])
	var t0 := Time.get_ticks_msec(); var y0: float = pl.rotation.y
	while OS.is_process_running(p) and Time.get_ticks_msec()-t0 < 15000: pl.rotation.y = y0 + 1.05 * sin((Time.get_ticks_msec()-t0) * .003); bar.position.x = 700 + 300 * (Engine.get_process_frames() % 2); await process_frame
	print("GEN ", f, " rec ", L.is_frame_generation_recomposing()); quit()
# These start with Frame Generation as saved (fg46.sh). start46: a film, then out again
func film46() -> void:
	N("MagicLantern").get_node("Picture").address = FILM; N("MagicLantern").get_node("CordUse").interact(); await secs(3.0); for i in 40: if not N("MagicLantern").get_node("Picture").playing: await secs(.25)
func start46(_a) -> void:
	await sky("night","clear"); await film46(); await secs(1.5); print("RUN ", lu().get_frame_generation_status(), " film ", N("MagicLantern").get_node("Picture").playing); quit()
# pace46: frame limits, Reflex, latency, with Frame Generation on and off
func pace46(_a) -> void:
	var S = root.get_node("Settings"); var L = lu(); await calm("sunset","clear"); L.set("reflex_auto_stats", true)
	for f in [true, false]:
		S.put(&"frame_generation", f)
		for r in [0,1,2]:
			S.put(&"reflex", r)
			for l in [0,60]:
				S.put(&"fps_limit", l); await secs(3.2); var t = L.get_latency_stats(); print("PACE gen %s reflex %d limit %d | drawn %d | sim to gpu end %.1f ms | mode %s max_fps %d vsync %d | %s" % [f, r, l, Engine.get_frames_per_second(), t.get("sim_start_to_gpu_end_ms",-1.0), L.reflex_mode, Engine.max_fps, DisplayServer.window_get_vsync_mode(), L.get_frame_generation_status()])
	quit()
# live46: everything switched while a film runs
func live46(_a) -> void:
	var S = root.get_node("Settings"); var L = lu(); await sky("sunset","clear"); await film46(); var n := 0; var bad := 0
	for round in 8:
		for u in [2,1,0,2]:
			S.put(&"upscaler", u); S.put(&"frame_generation", n % 3 != 2); S.put(&"reflex", n % 3); S.put(&"upscale_quality", (n * 3) % 4); await secs(.3); root.size = [Vector2i(1280,720),Vector2i(1920,1080),Vector2i(1601,901)][n % 3]; await secs(.3); S.quality = [1,2,0,3][n % 4]; await secs(.9); n += 1
			var want: bool = S.frame_generation and u == 2; if want != L.is_frame_generation_active(): bad += 1; print("ODD ", want, " ", L.get_frame_generation_status())
	S.put(&"upscaler", 2); S.put(&"frame_generation", true)
	for m in [2,0,1,2]: S.put(&"window_mode", m); await secs(1.6); print("MODE ", m, " ", root.size, " ", L.get_frame_generation_status())
	paused = true; await secs(1); paused = false; print("SWITCHED ", n, " odd ", bad, " film ", N("MagicLantern").get_node("Picture").playing); quit()
# tip46 <tab> <setting> [key=value]: a tooltip. caps46 <text size>: prompt, hints and note with their keys, then a close-up's panel
func tip46(a) -> void:
	var S = root.get_node("Settings"); var m = main.get_node("PauseMenu"); var p = m._settings_page; for one in a.slice(2): S.put(StringName(one.get_slice("=", 0)), str_to_var(one.get_slice("=", 1)))
	m.set_open(true); m._show_page(p, p.back); p.open_tab(StringName(a[0])); await secs(.4); var r: Control = p._keys.get(StringName(a[1]), p._rows.get(StringName(a[1]))); var e := InputEventMouseMotion.new(); e.position = root.get_final_transform() * (r.get_global_rect().get_center()); e.global_position = e.position; root.push_input(e); await secs(.8); print("TIP ", p._tip.visible, " ", p._tip.get_global_rect()); await snap("tip_" + a[1])
func caps46(a) -> void:
	await calm("sunset","clear"); var S = root.get_node("Settings"); S.put(&"text_size", float(a[0])); if a.size() > 1: S.put(&"text_backing", true)
	var H = main.get_node("Hud"); var E = root.get_node("Events"); var k = N("RecordPlayer"); await cam33(k.to_global(V(.3,1.5,2.0)),k.to_global(V(0,1,0)),70); H._on_focus_changed(k.find_children("*","Area3D",true,false)[0]); H._on_codex_entry_found(null); H._seat_tween = H._flash(H._seat_hint, null, 5.0); E.hinted.emit("[1] to [8]  Play        [{use_item}]  Strum        [Wheel]  Smoke shape        [{put_away}]  Put away"); H.show(); await secs(.6); await process_frame; root.get_texture().get_image().save_png(out+"caps_%s%d.png" % [a[0],a.size()])
	E.focus_changed.emit(null); var L = N("Hourglass").find_children("*","",true,false).filter(func(n): return "hint" in n and "[Wheel]" in n.hint)[0]; H._on_lean_changed(L); H._lean_text.text = "Sunset"; await secs(.4); root.get_texture().get_image().save_png(out+"lean_%s%d.png" % [a[0],a.size()])

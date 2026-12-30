extends "test5.gd"
# Stage 6: trips and orb visions.
var notes := []; var main: Node; var E; var T; var K; var Pr; var pl; var P := "TowerRoom/Props/"
func use(n: String, i := "Interactable") -> void: main.get_node(P + n + "/" + i).interact()
func by(id: String): return T.all.filter(func(t): return str(t.id) == id)[0]
func run() -> void:
	var part := OS.get_cmdline_user_args()[0]
	main = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0
	E = root.get_node("Events"); T = root.get_node("Trips"); K = root.get_node("Codex"); Pr = root.get_node("Progress"); pl = main.get_node("Player")
	E.remarked.connect(func(x): said.append(x)); E.codex_entry_found.connect(func(e): notes.append(str(e.id)))
	await secs(.5); await call("t_" + part)
	print("FAILS ", fails); quit()

func t_course() -> void:
	ok(T.all.size() == 5 and not T.is_active(), "five trips, none running")
	var known := ["alive","vivid","depth","grove","cosmos","stardust","breathing","faces","humming","geometry","trails","flow","ripples","color_shift","warp","softness","sway","echo","warble","breakthrough","halo","swell","warmth"]; var bad := []
	for t in T.all:
		for k in t.effects: if not str(k) in known: bad.append(k)
		if (t.lines.is_empty() and not t.effects.has(&"breakthrough")) or t.refusals.size() < 2 or t.sound == null or t.sound.loop_end <= t.sound.loop_begin: bad.append(t.id)
		if absf(t.seconds() - {&"toad_venom": 225, &"bliss_bombs": 360}.get(t.id, 300)) > 1: bad.append("length")
	ok(bad.is_empty(), "data complete, five minutes each %s" % str(bad))
	# the whole thing in real time, without skipping
	use("ApothecaryTable", "StarTincture"); await secs(.5); ok(not T.is_active(), "not before it is swallowed"); await secs(1.0); ok(T.is_active() and str(T.current.id) == "star_tincture", "swallowed"); ok(by("star_tincture").taken_line in said, "taken line")
	await secs(25); var mid: float = T.strength; ok(mid > .3 and mid < .7, "building at 25 s: %.2f" % mid); ok(not "star_tincture" in notes, "not written before the peak"); await secs(27); ok(T.stage == 2 and T.strength > .97 and "star_tincture" in notes, "peak, and written down")
	var low := 1.0; var high := 0.0
	for i in 60: await secs(1); low = minf(low, T.strength); high = maxf(high, T.strength)
	ok(low > .78 and low < .9 and high > .97, "waves %.2f to %.2f" % [low, high]); await secs(118); ok(T.stage == 2 or T.stage == 3, "still going"); await secs(35); ok(T.stage == 3 and T.afterglow > .6 and T.strength < .5, "afterglow %.2f over %.2f" % [T.afterglow, T.strength]); await secs(36)
	ok(not T.is_active() and by("star_tincture").end_line in said, "over"); var n := 0
	for l in by("star_tincture").lines: if l in said: n += 1
	ok(n == 5, "all five remarks said: %d" % n)

func t_doses() -> void:
	use("ApothecaryTable", "PrismTabs"); await secs(2.2); ok(T.is_active(), "tab"); var before: int = said.size()
	for n in ["PrismTabs","Wisecaps","StarTincture"]: use("ApothecaryTable", n); await secs(.1)
	await secs(1.5); ok(said.size() == before + 3 and said[-1] in by("star_tincture").refusals and str(T.current.id) == "prism_tabs", "others refused with a joke")
	T.skip_stage(); await secs(.2); ok(T.stage == 2 and T.amount(&"geometry") > .95, "skip to peak"); var ST = root.get_node("Settings"); ST._loading = true; ST.trip_intensity = .5; ok(absf(T.amount(&"geometry") - .5) < .03, "intensity halves it"); ST.trip_intensity = 1.0; ok(T.amount(&"nonsense") == 0.0, "unknown effect is nothing")
	E.buzz_added.emit(&"joint", .5); use("BrassBell"); await secs(1.0); ok(T.strength > .2 and T.strength < .8, "half sober after 1 s"); await secs(1.3); ok(not T.is_active() and T.afterglow == 0.0, "clear within 2 s, no afterglow"); ok("sobered" in notes, "clear note"); await secs(2); ok(pl.get_node("Buzz").levels[&"joint"] == 0, "buzz gone too")
	ok(not by("prism_tabs").end_line in said, "bell skips the closing line")
	# the bell during the afterglow and during the build-up
	T.begin(by("star_tincture")); T.skip_stage(); await secs(.1); T.skip_stage(); await secs(.1); T._elapsed = 35.0; await secs(.1); ok(T.afterglow > .5, "glowing"); use("BrassBell"); await secs(2.2); ok(not T.is_active(), "bell ends an afterglow")
	T.begin(by("star_tincture")); await secs(1); use("BrassBell"); await secs(2.2); ok(not T.is_active(), "bell ends a beginning")
	# two at once: both in flight
	use("ApothecaryTable", "Wisecaps"); await secs(1.6); use("ApothecaryTable", "StarTincture"); await secs(2); ok(str(T.current.id) == "wisecaps", "first one swallowed wins"); var d = main.get_node(P+"ApothecaryTable/WisecapsDose"); ok(not d.morsel.visible, "eaten cap is gone"); use("BrassBell"); await secs(9); ok(d.morsel.visible and absf(d.morsel.scale.x - 1) < .02, "and grows back")
	use("ApothecaryTable", "Wisecaps"); await secs(2.8); ok(T.is_active(), "can be eaten again")

func t_tiny() -> void:
	var cap = pl.get_node("Collider").shape; T.begin(by("wisecaps")); T.make_small(); T.skip_stage(); await secs(1.5); ok(absf(pl.get_node("Head").position.y - .144) < .02, "eyes at %.2f m" % pl.get_node("Head").position.y); ok(absf(cap.height - 1.7*pl.TINY_SIZE) < .002 and pl.is_on_floor(), "small body on the floor"); ok(main.get_node("TripRoom/Fungi").visible, "fungi")
	pl.global_position = Vector3(0,.05,0); await secs(.3); Input.action_press("jump"); await secs(.05); Input.action_release("jump"); var top := 0.0
	for i in 150: await physics_frame; top = maxf(top, pl.position.y)
	ok(top > .03 and top < .16, "a jump as small as oneself %.2f m" % top); ok(pl.is_on_floor(), "and lands")
	var walked: Vector3 = pl.global_position; Input.action_press("move_forward"); await secs(1.5); Input.action_release("move_forward"); var far: float = pl.global_position.distance_to(walked); ok(far > .12 and far < .5, "small steps %.2f m" % far)
	# growing under a low ceiling waits, then happens
	var b := StaticBody3D.new(); var cs := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = Vector3(2,.2,2); cs.shape = bx; b.add_child(cs); main.add_child(b); pl.global_position = Vector3(0,.03,0); b.position = Vector3(0,1.0,0); await secs(.3)
	E.sober_requested.emit(); await secs(3); ok(not T.is_active() and cap.height < .95 and pl.global_position.y < .2, "stays low under a ceiling (%.2f)" % cap.height); ok(pl.get_node("Head").position.y < .85, "eyes below it %.2f" % pl.get_node("Head").position.y); b.position = Vector3(50,0,0); await secs(1.5); ok(absf(cap.height - 1.7) < .001 and pl.get_node("Head").position.y > 1.55, "stands once clear"); b.queue_free()
	# reach the table from the floor when tiny
	T.begin(by("wisecaps")); T.make_small(); T.skip_stage(); await secs(1); pl.set_physics_process(false); var ray = pl.get_node("Head/Camera/Interactor"); var hit := []
	for n in ["Tray","StarTincture","PrismTabs","Keg"]:
		var tb: Node3D = main.get_node(P+"ApothecaryTable"); var t: Vector3 = tb.get_node(n+"/Shape").global_position; pl.global_position = Vector3(t.x,.03,t.z) + tb.global_basis.z*1.0; var h = pl.get_node("Head"); h.position = Vector3(0,.144,0); h.look_at(t); await physics_frame; await physics_frame; await physics_frame
		if ray.focused: hit.append(str(ray.focused.id))
	ok(hit.size() == 4, "reaches the table top: %s" % str(hit)); pl.set_physics_process(true)
	# sitting down and leaning in while tiny
	pl.global_position = Vector3(0,.05,0); use("Armchair"); await secs(1.5); ok(pl.state == 2, "sits"); E.sober_requested.emit(); await secs(2.4); pl.get_up(); await secs(2.4); ok(pl.state == 0 and pl.get_node("Head").position.y > 1.5, "grew in the chair, gets up full size")
	T.begin(by("wisecaps")); T.make_small(); T.skip_stage(); await secs(1); use("OrbAlcove"); await secs(.8); ok(pl.state == 5, "leans in"); pl.stop_leaning(); await secs(1); ok(pl.state == 0 and absf(pl.get_node("Head").position.y - .144) < .04, "back to tiny eyes %.2f" % pl.get_node("Head").position.y)

func t_edge() -> void:
	T.begin(by("wisecaps")); T.make_small(); T.skip_stage(); T.current.peak_seconds = 9999.0; await secs(1); Input.action_press("move_forward"); Input.action_press("hurry"); var worst := 0.0; var fell := false
	for d in range(-100, 101, 10):
		pl.global_position = Vector3(0,.05,-6.6); pl.velocity = Vector3.ZERO; pl.rotation.y = deg_to_rad(d); Input.action_press("jump"); await secs(4); Input.action_release("jump"); worst = maxf(worst, minf(Vector2(pl.position.x, pl.position.z+5.9).length(), Vector2(pl.position.x+4.73, pl.position.z+7.123).length()+.95) if pl.position.z < -5.9 else 0.0); fell = fell or pl.position.y < -.3
	ok(worst < 3.05 and not fell, "floating jumps stay on the balcony, %.2f" % worst)
	var out := 0.0
	for d in range(0, 360, 15):
		pl.global_position = Vector3(-.3,.05,0); pl.velocity = Vector3.ZERO; pl.rotation.y = deg_to_rad(d); Input.action_press("jump"); await secs(4); Input.action_release("jump")
		if pl.position.z > -5.0: out = maxf(out, Vector2(pl.position.x, pl.position.z).length())
		if pl.position.y < -.3: ok(false, "fell at %d" % d)
	ok(out < 5.35, "and inside the walls, %.2f" % out)

func t_orb() -> void:
	var o = main.get_node(P+"OrbAlcove"); var C = root.get_node("Climate"); C.speed = 0; ok(o.visions.size() == 14, "14 visions"); var bad := []
	for v in o.visions:
		if v.scene == null or v.text.length() < 40 or v.text.length() > 190: bad.append(v.id)
		for n in v.needs + v.any_of: if not (str(n) in ["fire_out","buzz:beer","buzz:joint","tripping","music"] or (str(n).begins_with("weather:") and C.weathers.any(func(w): return str(w.id) == str(n).get_slice(":",1))) or (str(n).begins_with("time:") and C.times.any(func(w): return str(w.id) == str(n).get_slice(":",1)))): bad.append(n)
	ok(bad.is_empty(), "scenes, texts and states valid %s" % str(bad))
	var hollow := []; var copies := 0
	for v in o.visions:
		var w: Node = v.scene.instantiate(); var sv := SubViewport.new(); sv.own_world_3d = true; sv.add_child(w); root.add_child(sv)
		for n in w.find_children("*", "Node3D", true, false):
			if n is VisionCopy: copies += 1; if n.find_children("*", "MeshInstance3D", true, false).is_empty(): hollow.append("%s/%s" % [v.id, n.name])
			if n is MeshInstance3D and n.mesh == null: hollow.append("%s/%s" % [v.id, n.name])
		await process_frame; sv.free()
	ok(copies > 8 and hollow.is_empty(), "everything borrowed from the tower is in the visions: %d %s" % [copies, hollow])
	var usual: int = o.visions.filter(func(v): return v.is_possible()).size(); ok(usual == 4, "four on an ordinary evening: %d" % usual)
	use("OrbAlcove"); await secs(3); ok(pl.state == 5 and o.current != null and not o.current.is_special() and o._clarity() == 1.0, "a vision clears"); ok("orb" in notes and not "cold_ponder" in notes, "orb entry"); var first = o.current
	await act("use_item"); await secs(2.4); ok(o.current != first, "look deeper shows another"); await act("shape_previous"); await act("shape_previous"); await secs(2.4); ok(o._own_view.get_child_count() + o._live_view.get_child_count() == 1, "one scene at a time")
	await act("put_away"); await secs(1.2); ok(pl.state == 0 and o._own_view.get_child_count() + o._live_view.get_child_count() == 0 and o._own_view.render_target_update_mode == 0 and o._live_view.render_target_update_mode == 0, "step back clears it away"); ok(main.get_node("Hud/LeanPanel").visible == false, "panel gone")
	for q in [["fire_out", func(): use("Fireplace"); await secs(3), "cold_truth"], ["beer", func(): E.buzz_added.emit(&"beer", .5), "tankard_parade"], ["snow", func(): C.set_weather(C.find_weather(&"snowfall")), "snow_globe"], ["night", func(): C.clock = C.find_time(&"night").center; await secs(.2), "idle_king"], ["trip", func(): T.begin(by("star_tincture")), "just_a_chair"]]:
		await q[1].call(); use("OrbAlcove"); await secs(1.6); ok(str(o.current.id) == q[2], "%s shows %s (%s)" % [q[0], q[2], o.current.id]); pl.stop_leaning(); await secs(1.2)
	ok("cold_ponder" in notes, "cold ponder secret"); T._finish(); use("OrbAlcove"); await secs(.2); pl.stop_leaning(); await secs(1.5); ok(o._own_view.get_child_count() + o._live_view.get_child_count() == 0, "leaving at once leaves nothing behind"); use("OrbAlcove"); await secs(.3); pl.stop_leaning(); await secs(.2); await secs(2); ok(o._clarity() == 0.0, "mist returns")
	pl.respawn(); await secs(.3); use("OrbAlcove"); await secs(1); main.get_node("PauseMenu").set_open(true); await create_timer(.1).timeout; main.get_node("PauseMenu").set_open(false); await secs(1.5); ok(pl.state == 5, "survives a pause")

func t_toad() -> void:
	var tb = main.get_node(P+"ApothecaryTable"); var i = tb.get_node("ToadVenom"); ok(not i.enabled and not tb.get_node("%VenomVial").visible, "no venom yet"); i.interact(); await secs(2); ok(not T.is_active(), "cannot be taken yet")
	use("Toad"); await secs(.3); use("Toad"); await secs(.3); ok(not i.enabled, "two questions are not enough"); use("Toad"); await secs(.5); ok(tb.get_node("%VenomVial").visible and not i.enabled, "vial drifts over"); await secs(2.2); ok(i.enabled and Pr.has("toad_venom_given"), "and stays"); var home: Vector3 = tb.get_node("%VenomVial").global_position; use("Toad"); await secs(.5); ok(tb.get_node("%VenomVial").global_position == home, "given once"); i.interact(); await secs(4.2); ok(str(T.current.id) == "toad_venom", "one drop")
	T.skip_stage(); await secs(1.5); var hums := main.find_children("TripHum", "", true, false); ok(hums.size() == 11 and hums.all(func(f): return f.playing), "%d things hum" % hums.size()); ok(main.get_node(P+"Armchair/Visual").scale != Vector3.ONE, "breathing"); T._finish(); await secs(2.6); ok(hums.all(func(f): return not f.playing), "humming over"); ok(main.get_node("TowerRoom/Props").get_children().all(func(p): return not p.has_node("Visual") or p.get_node("Visual").scale.is_equal_approx(Vector3.ONE)), "furniture holds still")
	for b in ["Music","Effects","Voices"]:
		var x := AudioServer.get_bus_index(b); for s in AudioServer.get_bus_effect_count(x): if AudioServer.get_bus_effect(x,s) is AudioEffectReverb and AudioServer.is_bus_effect_enabled(x,s): ok(false, "echo left on " + b)
	Pr.save(); ok(FileAccess.get_file_as_string("user://progress.cfg").contains("toad_venom_given"), "saved")

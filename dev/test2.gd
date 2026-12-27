extends SceneTree
var fails := 0
var log_: Array = []
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m)
	if not c: fails += 1
func secs(s: float) -> void: await create_timer(s, false).timeout
func act(a: String) -> void:
	var ev := InputEventAction.new(); ev.action = a; ev.pressed = true; root.push_input(ev); await physics_frame; await process_frame
func _initialize() -> void: run()
func run() -> void:
	var part := OS.get_cmdline_user_args()[0]
	var main: Node = load("res://main.tscn").instantiate(); root.add_child(main)
	var E := root.get_node("Events"); var pl = main.get_node("Player"); var P := "TowerRoom/Props/"
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	await secs(.5)
	if part == "fire":
		var f = main.get_node(P+"Fireplace"); var i = f.get_node("Interactable"); var fr = main.get_node("TowerRoom/Window/Frost"); var li = f.get_node("%FireLight")
		ok(f.lit and li.visible and fr.frost == 0, "starts lit, no frost")
		i.interact(); i.interact(); i.interact(); await secs(3)
		ok(not f.lit and not li.visible and not f.get_node("%Flames").visible, "snuffs once despite repeated E; light and flames off")
		ok(i.prompt == "Light the fire" and i.enabled, "prompt updates: " + i.prompt)
		ok(f.get_node("%Crackle").volume_db < -60, "crackle silent"); await secs(10); ok(fr.frost > .1 and fr.frost < .4, "frost creeping %.2f" % fr.frost)
		E.slow_changes_skipped.emit(); ok(fr.frost == 1, "F5 finishes frost")
		i.interact(); await secs(4); ok(f.lit and li.visible and absf(f.intensity-1) < .01, "relights"); await secs(20); ok(fr.frost == 0 and not fr.visible, "frost melts")
	if part == "seats":
		for n in ["Armchair","Hammock"]:
			var c = main.get_node(P+n); var s = c.get_node("Seat"); var before: Vector3 = pl.global_position
			c.get_node("Interactable").interact(); await secs(2)
			ok(pl.state == 2 and pl.get_node("Head").global_position.distance_to(s.eye.global_position) < .01, n + " seated at eye point")
			var fwd: Vector3 = -pl.get_node("Head").global_basis.z; var fire: Vector3 = (Vector3(4.6,.5,0)-s.eye.global_position).normalized(); print("  facing ", fwd, " fire dot ", fwd.dot(fire))
			ok(not c.get_node("Interactable").enabled, "seat not usable while occupied")
			pl.get_node("Head").rotation.y += PI; await process_frame; await process_frame
			ok(absf(angle_difference(s.facing_yaw(), pl.get_node("Head").global_rotation.y)) <= s.yaw_limit + .01, "look limited")
			if n == "Hammock":
				var top := 0.0
				for k in 12:
					Input.action_press("move_left" if k%2 else "move_right"); await secs(1.4); Input.action_release("move_left"); Input.action_release("move_right"); top = maxf(top, absf(c._angle))
				ok(top > .15 and top <= .42, "rocks with A/D, %.2f rad" % top)
			await act("jump"); await secs(1.5)
			ok(pl.state == 0 and pl.is_on_floor() and pl.seat == null and pl._has_room(1.7), n + " gets up, on floor, clear, at " + str(pl.global_position))
			var q: Vector3 = pl.global_position; Input.action_press("move_forward"); await secs(.6); Input.action_release("move_forward"); ok(pl.global_position.distance_to(q) > .3, "can walk afterwards")
			c.get_node("Interactable").interact(); await secs(.4); pl.respawn(); await secs(.3); ok(pl.state == 0 and not s.occupied, "F4 while sitting down is safe")
	if part == "records":
		var r = main.get_node(P+"RecordPlayer"); var mu = r.get_node("%Music"); E.record_started.connect(func(d): log_.append(d.title))
		var cr = r.get_node("%Crate"); var ci = cr.get_node("Interactable"); var n: int = cr._records.size()
		ok(not mu.playing, "silent at start"); r.get_node("Interactable").interact(); await secs(3); ci.interact(); await secs(1)
		ok(pl.state != 0 and cr._lean.active and not ci.enabled, "leans in"); ok(mu.playing and log_.size() == 1, "plays: " + str(log_))
		var s0: int = cr._selected
		for k in n: await act("shape_next")
		ok(cr._selected == s0, "wheel goes all the way round"); await act("shape_previous"); ok(cr._selected == posmod(s0+1, n), "and the other way"); await act("move_forward")
		var seen := {}
		for k in cr._styles.size(): await act("move_right"); seen[cr._styles[cr._style]] = cr._shown.size()
		ok(seen.get("Ambient") == 4 and seen.get("Medieval") == 4 and seen.All == n, "styles %s" % str(seen))
		await act("put_away"); await secs(1); ok(pl.state == 0 and not cr._lean.active and ci.enabled, "right mouse steps back")
		for k in n:
			ci.interact(); await secs(.8); await act("move_forward"); await act("move_right"); await act("move_left"); await act("move_back")
			for q in k: await act("move_right")
			var want: String = cr.selected_record().title; await act("use_item"); await secs(7); ok(mu.playing and r.current.title == want, "clicked and plays " + want)
		if OS.get_environment("DROP") != "": ok(cr._styles.has("Unsorted"), "dropped file found: " + str(cr._records.map(func(d): return d.title)))
		ok(r.get_node("%Disc").position.distance_to(r._disc_home) < .001, "disc back on deck")
		for d in cr._records: ok((d.stream.loop if d.stream is AudioStreamOggVorbis or d.stream is AudioStreamMP3 else d.stream.loop_mode == 1 and d.stream.loop_end > d.stream.loop_begin + 100000), "%s loops" % d.title)
		r.get_node("Interactable").interact(); await secs(2.5); ok(not mu.playing, "stops")
	if part == "settings":
		var S := root.get_node("Settings"); var pm = main.get_node("PauseMenu"); var b := FileAccess.get_file_as_string(S.PATH)
		print("  loaded: sens ", S.mouse_sensitivity, " head bob ", S.head_bob, " music ", S.get_volume(&"Music"))
		await act("pause"); ok(paused and pm.visible, "pause opens"); pm.get_node("%OpenSettings").pressed.emit()
		pm._settings_page.control(&"mouse_sensitivity").value = 1.7; pm._settings_page.control(&"Music").value = .4; pm._settings_page.control(&"Voices").value = 0; pm._settings_page.control(&"Master").value = .5; pm._settings_page.control(&"flashing").value = .2
		ok(absf(AudioServer.get_bus_volume_db(0) - linear_to_db(.25)) < .1 and is_equal_approx(S.flashing, .2), "master and flash sliders")
		ok(is_equal_approx(S.mouse_sensitivity, 1.7) and AudioServer.is_bus_mute(AudioServer.get_bus_index("Voices")), "sliders apply")
		await create_timer(1.0).timeout
		var c := ConfigFile.new(); c.load(S.PATH); ok(is_equal_approx(c.get_value("controls","mouse_sensitivity"),1.7) and is_equal_approx(c.get_value("audio","Music"),.4), "saved while paused")
		S._ready(); ok(is_equal_approx(S.get_volume(&"Music"), .4), "reloads")
		await act("pause"); await act("pause"); ok(not paused, "resumes")
		var h: float = pl.get_node("Head").rotation.y; Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		var m := InputEventMouseMotion.new(); m.relative = Vector2(100,0); pl._unhandled_input(m); print("  turned ", h - pl.get_node("Head").rotation.y, " (needs captured mouse; ", Input.mouse_mode, ")")
		await create_timer(1.0).timeout
		var f := FileAccess.open(S.PATH, FileAccess.WRITE); f.store_string(b); f.close()
	print("FAILS ", fails); quit()

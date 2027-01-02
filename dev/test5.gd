extends SceneTree
var fails := 0; var said := []; var phases := []
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m)
	if not c: fails += 1
func secs(s: float) -> void: await create_timer(s, false).timeout
func act(a: String) -> void:
	var ev := InputEventAction.new(); ev.action = a; ev.pressed = true; root.push_input(ev); await physics_frame; await process_frame
func f1() -> void:
	var k := InputEventKey.new(); k.keycode = KEY_F1; k.pressed = true; root.push_input(k); await process_frame; await process_frame
func _initialize() -> void: run()
func run() -> void:
	var part := OS.get_cmdline_user_args()[0]
	var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0
	var E = root.get_node("Events"); var C = root.get_node("Climate"); var pl = main.get_node("Player"); var P := "TowerRoom/Props/"; var we = main.get_node("WeatherEffects"); var re = main.get_node("RoomEnvironment")
	E.remarked.connect(func(x): said.append(x)); E.time_changed.connect(func(p): phases.append(str(p.id)))
	await secs(.4)
	if part == "clock":
		ok(C.phase.id == &"sunset" and C.weather.id == &"clear", "first launch is a clear sunset"); ok(C.times.size() == 4 and C.weathers.size() == 9, "4 times, 9 weathers")
		var a: float = C.clock; await secs(10); var walk: float = C.clock - a; main.get_node(P+"Armchair/Interactable").interact(); await secs(2); a = C.clock; await secs(10); var sit: float = C.clock - a
		ok(absf(10/walk - 3000) < 60, "a day lasts %.0f min" % (10/walk/60)); ok(absf(sit/walk - 1) < .05, "no faster seated (%.2f)" % (sit/walk)); pl.respawn(); await secs(.3)
		C.speed = 100; phases.clear(); await secs(31); ok(phases.slice(0,4) == ["night","morning","day","sunset"], "a whole day in order " + str(phases)); C.speed = 1
		C.sweep_to(C.find_time(&"night")); C.set_weather(C.find_weather(&"aurora")); await secs(7); ok(C.air.aurora > .99 and C.phase.id == &"night", "aurora up"); ok(C.weather.id == &"aurora", "aurora stays at night"); C.sweep_to(C.find_time(&"morning")); await secs(12.5); ok(C.weather.id == &"clear" and C.air.aurora < .01, "aurora ends with the night")
	if part == "weathers":
		for w in C.weathers:
			if w.night_only: continue
			C.set_weather(w); C.storm.age = 200.0; await secs(6.5)
			var bad := []
			for f in ["rain","snow","leaves","wind","fog_density","overcast"]:
				if absf(C.air.get(f) - w.get(f)) > .001: bad.append(f)
			ok(bad.is_empty() and we.get_node("%Rain").emitting == (w.rain > 0) and we.get_node("%Snow").emitting == (w.snow > 0) and we.get_node("%Leaves").emitting == (w.leaves > 0), "%s fully arrives %s" % [w.id, bad])
		C.set_weather(C.find_weather(&"blizzard")); await secs(6.5); E.slow_changes_skipped.emit(); ok(C.snow_cover == 1 and not we.has_node("SnowDrift"), "snow settles, outside only"); C.set_weather(C.weathers[0]); await secs(65); ok(C.snow_cover > 0 and C.snow_cover < .6, "melts slowly"); await secs(45); ok(C.snow_cover == 0, "and is gone")
	if part == "glass":
		var h = main.get_node(P+"Hourglass"); var i = h.get_node("Interactable"); i.interact(); await secs(1.2)
		ok(pl.get_node("Head").global_position.distance_to(h.get_node("LeanIn").global_position) < .02 or pl.get_node("Head/Camera").global_position.distance_to(h.get_node("LeanIn").global_position) < .06, "eyes at the glass"); var c0: float = C.clock; ok(main.get_node("Hud/LeanPanel").visible, "dial panel shows"); var L = main.get_node("Hud/LeanRows"); ok(L.visible and L.text_of(0) == h._time.title and L.text_of(1) == h._weather.title, "two rows, as it is now")
		await act("move_back"); await act("shape_next"); ok(L.text_of(1) == "Meteor Shower", "shown in its row"); ok(h._weather.id == &"meteor_shower" and h._time.id == &"night", "so does the meteor shower"); await act("shape_next"); ok(h._weather.id == &"aurora" and h._time.id == &"night", "aurora brings night"); await act("move_forward"); await act("move_left"); ok(h._weather.id == &"clear" and h._time.id == &"sunset", "leaving night drops the aurora"); ok(absf(C.clock - c0) < .01, "nothing changes before the flip")
		await act("move_back")
		for k in 3: await act("shape_previous")
		await act("move_forward"); await act("move_right"); await secs(.5); ok(h.get_node("%SandTop").get_child(0).material_override.get_shader_parameter("albedo").is_equal_approx(h._weather.sand_color), "sand previews snowfall"); await act("use_item"); await secs(.3); ok(not i.enabled and pl.state != 3, "locked while flipping"); await secs(8)
		ok(C.weather.id == &"snowfall" and C.phase.id == &"night" and C.air.snow > .5, "snowy night arrives"); ok(i.enabled and not h._flipping and is_equal_approx(absf(h.get_node("%Glass").rotation.x), PI) and h.get_node("%Sand").global_basis.y.y > .999, "glass settles, the other end up"); ok(pl.state == 0, "player free"); i.interact(); await secs(1); await act("use_item"); await secs(.2); ok("already" in said[-1], "no change: " + said[-1])
		await secs(3); i.interact(); await secs(.2); pl.respawn(); await secs(.5); ok(pl.state == 0 and not h.get_node("LeanIn").active, "reset during a lean-in is safe"); i.interact(); await secs(1); await act("put_away"); await secs(1); ok(pl.state == 0 and i.enabled and not main.get_node("Hud/LeanPanel").visible, "right mouse leaves"); var q: Vector3 = pl.global_position; Input.action_press("move_forward"); await secs(.5); Input.action_release("move_forward"); ok(pl.global_position.distance_to(q) > .2, "can walk")
	if part == "tap":
		var t = main.get_node(P+"ApothecaryTable"); var tap = t.get_node("%Tap"); var m = t.get_node("%TankardHome").item; t.get_node("Keg").interact(); var seen := 0; var worst := 0.0; var gap := 0.0
		for k in 330:
			await process_frame
			if tap._mug:
				seen += 1; var sp: Vector3 = tap.get_node("Spout").global_position; var s: Vector3 = m.beer_surface(); worst = maxf(worst, Vector2(sp.x-s.x, sp.z-s.z).length()); var st: Node3D = tap.get_node("%Stream"); gap = maxf(gap, absf(st.global_position.y - st.scale.y - s.y)) if seen > 1 else 0.0
		ok(seen > 60, "stream ran %d frames" % seen); ok(worst < .02, "stream centered in the mug, off by %.3f m" % worst); ok(gap < .012, "stream ends on the beer, gap %.3f m" % gap); ok(not tap.get_node("%Stream").visible, "stream stops")
	if part == "debug":
		var d = main.get_node("DebugMenu"); await f1(); ok(d.get_node("%Panel").visible, "F1 opens"); d.press("Rain"); ok(C.weather.id == &"rain", "weather button"); d.press("Aurora"); await secs(5.5); ok(C.phase.id == &"night", "aurora button brings night"); d.press("Time speed: 1x"); ok(C.speed == 20, "time speed")
		for b in ["Show fps","Unlock all shapes","Add beer buzz","Sober up","Forget all shapes","Reset position","Finish slow changes","Strike lightning","Switch quality","Switch quality"]: d.press(b)
		await secs(2); await act("pause"); ok(not d.get_node("%Panel").visible and not paused, "Esc closes only the menu"); await act("pause"); ok(paused, "Esc again pauses"); await f1(); ok(not d.get_node("%Panel").visible, "no debug menu over the pause menu")
	print("FAILS ", fails); quit()

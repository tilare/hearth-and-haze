extends "test10.gd"
# After stage 9 part 2: magic lantern (without the internet), bottled stars, chessboard, meteors.
func t_lantern() -> void:
	C = root.get_node("Climate"); C.speed = 0; var l = N("MagicLantern"); var p = l.get_node("Picture"); var K = root.get_node("Codex"); var cam = pl.get_node("Head/Camera"); await secs(.5)
	ok(not l.running and not l.get_node("%Sheet").visible and not l.get_node("SheetUse").enabled, "starts rolled up"); N("Armchair").get_node("Interactable").interact(); await secs(1.6); ok(pl.state == 2, "seated")
	var ray = cam.get_node("Interactor"); var aim := func(n: String) -> String:
		var h = pl.get_node("Head"); h.look_at(l.get_node(n+"/Shape").global_position); await physics_frame; await physics_frame; await physics_frame; return str(ray.focused.id) if ray.focused else "nothing"
	var got: String = await aim.call("CordUse"); ok(got == "sheet_cord", "the cord is in reach of the armchair: " + got); l.get_node("CordUse").interact(); await secs(3.8)
	ok(l.running and K.holds(&"lantern") and l._drop == 1.0 and l._lamp == 1.0, "sheet down, lamp lit"); ok(l.get_node("%RoomLight").visible and l.get_node("%Beam").visible, "it lights the room"); got = await aim.call("SheetUse"); ok(got == "lantern_sheet", "the sheet too: " + got)
	l.get_node("SheetUse").interact(); await secs(1.0); ok(pl.state == 5 and l.get_node("LeanIn").active, "leans in from the chair"); await act("put_away"); await secs(1.0); ok(pl.state == 2 and N("Armchair").get_node("Seat").occupied, "and is back in the chair"); ok(pl.get_node("Head").global_position.distance_to(N("Armchair").get_node("Eye").global_position) < .03, "at the right height")
	l.get_node("SheetUse").interact(); await secs(1.0); await act("pause"); await secs(1.0); ok(pl.state == 2 and not paused, "Esc only leans back"); await act("jump"); await secs(1.2); ok(pl.state == 0, "can get up")
	var r = N("RecordPlayer"); r.play(r.current); await secs(3.0); ok(r.playing, "a record plays"); p.playing_changed.emit(true); await secs(2.5); ok(not r.playing and K.holds(&"picture"), "a video lifts the needle"); p.playing_changed.emit(false)
	pl.global_position = V3(1.6,0,1.0); await secs(.4); l._cast_shadow(); ok(l._sheet_material.get_shader_parameter("heads")[0].z > 0, "whoever stands in the beam casts a shadow")
	l.get_node("SheetUse").interact(); await secs(1.0); pl.respawn(); await secs(.4); ok(pl.state == 0 and not l.get_node("LeanIn").active, "reset is safe"); l.get_node("Interactable").interact(); await secs(3.4); ok(not l.running and l._drop == 0.0 and not l.get_node("%Sheet").visible and not l.get_node("%Beam").visible and not l.get_node("SheetUse").enabled and not K.holds(&"lantern"), "rolled up again, dark")
func V3(x: float, y: float, z: float) -> Vector3: return Vector3(x,y,z)
func t_board() -> void:
	var b = N("Chessboard"); var all = b.get_node("%Pieces").get_children(); var on := {}
	for n in all: if n.get_meta("square") != "": on[n.get_meta("square")] = str(n.name)
	ok(on.size() == 23 and all.size() == 32, "%d pieces stand, %d in all" % [on.size(), all.size()]); ok(on.get("e7","").begins_with("WhiteBishop") and on.get("d8","").begins_with("BlackKing") and on.get("a1","").begins_with("BlackQueen") and on.get("e2","").begins_with("WhiteKing"), "the Immortal Game, after the last move")
	b.get_node("Interactable").interact(); await secs(.1); ok(N("ApothecaryTable").get_node("Visual/StarTincture").has_node("Flask"), "stars in the bottle")
func t_meteors() -> void:
	C = root.get_node("Climate"); C.speed = 0; await at_time("night", "meteor_shower"); await secs(4); ok(C.weather.id == &"meteor_shower" and C.air.meteors > .99, "the shower arrives"); var most := [0.0]; E.meteor_passed.connect(func(_h, _t, s): most[0] = maxf(most[0], s))
	main.get_node("WeatherEffects").send_meteor(); await secs(2.2); ok(most[0] > .9, "a large one passes"); ok(main.get_node("RoomEnvironment").sky.get_shader_parameter("fireball") < .01 and not main.get_node("WeatherEffects/%FlashLight").visible, "and leaves no light behind")
	C.sweep_to(C.find_time(&"morning")); await secs(12.5); ok(C.weather.id == &"clear" and C.air.meteors < .01, "over by morning")
func key(code: int) -> void:
	var e := InputEventKey.new(); e.physical_keycode = code; e.keycode = code; e.pressed = true; root.push_input(e); await process_frame; e = e.duplicate(); e.pressed = false; root.push_input(e); await process_frame
func t_opening() -> void:
	var o = main.get_node("Opening"); var hud = main.get_node("Hud"); ok(not o.visible and o.stage == 0, "stays away when a script built the scene"); var hints := []; E.hinted.connect(func(t): hints.append(t)); var from: Vector3 = pl.global_position
	o.begin(); await secs(1); ok(root.get_viewport().get_camera_3d() == o.get_node("Camera") and not hud.visible and not pl.can_process(), "the valley first"); ok(o._line.text == o.FIRST_LINE, "first line"); var far: float = o.get_node("Camera").global_position.z; ok(far < -10, "out over the railing")
	var m := InputEventMouseMotion.new(); m.relative = Vector2(40,0); root.push_input(m); await secs(.2); ok(o.stage == 1, "moving the mouse is not a key"); await key(KEY_ESCAPE); ok(o.stage == 2 and not paused, "any key, even Esc, starts the glide"); await secs(3); ok(o.get_node("Camera").global_position.z > far+3, "gliding"); await secs(3.4)
	ok(o.stage == 3 and not o.visible and hud.visible and pl.can_process() and root.get_viewport().get_camera_3d() == pl._camera, "in the wizard's head"); ok(pl.global_position.distance_to(from) < .1 and hints == [o.FIRST_HINT], "nobody moved, and one hint")
	await act("pause"); ok(paused, "keys belong to the game again"); await act("pause"); var c := 0
	o._curve = Curve3D.new(); o._time = 0; o._glide = 0; o._notes_played = 0; hints.clear(); o.begin(); await secs(.3); ok(o._line.text in o.LINES, "another line the next time"); await key(KEY_W); await secs(1.5); await key(KEY_W); ok(o.stage == 3 and hints.is_empty(), "a second key skips the glide, no hint again")
func t_menu() -> void:
	var m = main.get_node("PauseMenu"); var S = root.get_node("Settings"); await act("pause"); ok(paused and m._main_page.visible and not m._settings_page.visible, "first page"); ok("of %d" % root.get_node("Codex").pictures().size() in m._now.text, m._now.text.replace("\n", " / "))
	m.get_node("%OpenSettings").pressed.emit(); ok(m._settings_page.visible and not m._main_page.visible, "settings"); m._settings_page.control(&"field_of_view").value = 90; m._settings_page.control(&"mouse_sensitivity").value = 2.0; ok(S.field_of_view == 90.0, "field of view"); await act("pause"); ok(paused and m._main_page.visible, "Esc goes back one page")
	m.get_node("%OpenControls").pressed.emit(); ok(m._controls_page.visible, "controls"); var caps := []
	for l in m._controls_page.find_children("*","Label",true,false): caps.append(l.text)
	ok("E" in caps and "Shift" in caps and "Space" in caps and "Esc" in caps and "Right mouse" in caps and not "?" in caps, "real key names"); await act("pause"); await act("pause"); ok(not paused and not m.visible, "and out"); await secs(12); ok(absf(pl._camera.fov - 90) < 1, "wider view %.1f" % pl._camera.fov)
	S.reset(); ok(S.field_of_view == 75.0 and S.mouse_sensitivity == 1.0 and is_equal_approx(S.get_volume(&"Music"), .8) and is_equal_approx(S.get_loudness(&"Music"), .64), "as on the first day")
	var l = N("MagicLantern"); l.running = true; l._drop = 1.0; pl.global_position = V3(2.4,.02,-.4); await secs(1.5); var near: Vector3 = l._picture._hearing; pl.global_position = V3(-3.5,.02,2.2); await secs(1); var away: Vector3 = l._picture._hearing; pl.global_position = V3(0,.02,-7.2); await secs(1.5); var out: Vector3 = l._picture._hearing
	ok(near.x > .6 and away.x < near.x and away.x > .2 and out.z < 1500, "near %.2f, across %.2f, balcony muffled to %d Hz" % [near.x, away.x, out.z]); S.set_volume(&"Music", 0.0); await secs(.3); ok(l._picture._hearing.x == 0.0, "the slider reaches the video"); S.reset()
func t_venom() -> void:
	var T = root.get_node("Trips"); var trip = T.all.filter(func(t): return t.id == &"toad_venom")[0]; ok(trip.title == "Toad Venom" and T.all.all(func(t): return not "ectar" in t.title), "it is venom now"); var b = pl.get_node("%Breakthrough"); var cam = pl._camera; var ray = cam.get_node("Interactor"); var K = root.get_node("Codex"); var seen := []; K.moment_passed.connect(func(m): seen.append(m))
	pl.global_position = V3(-.4,.02,1.8); N("PipeStand").get_node("PipeSpot").interact(); await secs(1.5); var before: int = cam.cull_mask; T.begin(trip); await secs(5); ok(not pl.adrift and not b.visible, "the room holds at first"); T._elapsed = 29.5; await secs(4)
	ok(b.visible and b.cover == 1.0 and pl.adrift and cam.cull_mask == 0, "through"); ok(pl.get_node("Head/Camera/Hands").state == 0, "hands empty"); ok(absf(pl._head.position.y - .9) < .15, "sitting on the floor %.2f" % pl._head.position.y); ok(not pl.can_read(), "no reading"); var at: Vector3 = pl.global_position
	Input.action_press("move_forward"); await secs(1); Input.action_release("move_forward"); ok(pl.global_position.distance_to(at) < .02 and b._travel > 1, "feet stay, the rest travels"); pl._head.look_at(N("Toad").global_position); await secs(.2); ok(ray.focused == null, "nothing to use: %s" % (ray.focused.id if ray.focused else "right"))
	T._elapsed = 60.0; await secs(.2); ok(b._place.get_shader_parameter("places")[b.route[2].slot] == 1.0, "the second place on the way"); pl._head.look_at(N("BrassBell").global_position); await secs(.3); ok(ray.focused == null and main.get_node("Hud")._crosshair.modulate.a < .01, "no bell out there, and a clean view"); await act("interact"); await act("put_away"); E.sober_requested.emit(); await secs(2.4)
	ok(T.stage == 2 and b.visible and pl.adrift and not &"sobered" in seen and not &"sobered_for_nothing" in seen, "nothing ends it early"); T._finish(); await secs(.5); ok(not b.visible and not pl.adrift and cam.cull_mask == before, "home"); await secs(3.5); ok(absf(pl._head.position.y - 1.6) < .06, "on its feet %.2f" % pl._head.position.y)
	T.begin(trip); await secs(1); use("BrassBell"); await secs(2.4); ok(T.stage == 1 and said[-1] == N("BrassBell").OUTLASTED_LINE, "nor does the bell in the room"); T._finish(); T.begin(T.all.filter(func(t): return t.id == &"wisecaps")[0]); T.make_small(); await secs(1); use("BrassBell"); await secs(2.4); ok(not T.is_active() and &"sobered" in seen, "the other trips still obey it"); seen.clear()
	T.begin(trip); T._elapsed = 29.9; await secs(1); T._elapsed = 134.9; await secs(1); T._elapsed = 25.0; await secs(2); ok(not &"came_back" in seen, "nobody comments at once"); await secs(8); ok(&"came_back" in seen and not pl.adrift and not b.visible, "came back by itself"); T._elapsed = 59.9; await secs(.5); ok(not T.is_active(), "over")
	N("Armchair").get_node("Interactable").interact(); await secs(1.6); T.begin(trip); T._elapsed = 29.9; await secs(1); await act("jump"); ok(pl.state == 2 and b.cover == 1.0, "stays in the chair"); T._finish(); await secs(1); await act("jump"); await secs(1.2); ok(pl.state == 0, "gets up afterwards")
	var Pr = root.get_node("Progress"); Pr._found["toad_nectar_given"] = true; Pr._found["codex/toad_nectar"] = true; Pr._write(); Pr._found.clear(); Pr._ready(); ok(Pr.has("toad_venom_given") and Pr.has("codex/toad_venom"), "an old save keeps its vial")
	ok(root.get_node("Settings").value_of(&"window_mode") == 0, "fullscreen by default")

# Which places come, what is understood there, and that both are remembered.
func t_places() -> void:
	var T = root.get_node("Trips"); var P = root.get_node("Progress"); var b = pl.get_node("%Breakthrough"); var trip = T.all.filter(func(t): return t.id == &"toad_venom")[0]; ok(b._all.size() == 8, "eight places")
	var slots := {}; for p in b._all: slots[p.slot] = 1; ok(p.revelations.is_empty() if p.part == 0 else p.revelations.size() >= 9, "%s has enough to say, or nothing" % p.id)
	ok(slots.size() == 8, "each its own picture"); b._waiting = b._first_waiting(); var had := {}
	for n in 2: b.plan(); ok(b.route.size() == 5 and b.route[0].id == &"flower" and b.route[4].id == &"light", "starts and ends as always"); for p in b.route.slice(1,4): had[p.id] = 1
	ok(had.size() == 6, "two trips show all six"); var ok_all := true
	for n in 40:
		b.plan(); var here := {}
		for p in b.route: here[p.id] = 1
		ok_all = ok_all and here.size() == 5
	ok(ok_all, "no place twice in one trip"); var words := {}; var net = b.find(&"net"); b._unthought.clear(); for n in net.revelations.size(): words[b._next_revelation(net)] = 1
	ok(words.size() == net.revelations.size(), "no thought twice before all were had"); b._next_revelation(net); var bag = b._waiting.duplicate(); P.saving.emit(); ok(P.recall("venom_waiting", []) == bag and P.recall("venom_thoughts", {}).has("net"), "remembered")
	b._waiting = ["net","deep"]; b.plan(); ok(net in b.route and b.find(&"deep") in b.route, "whoever waited goes first")
	T.begin(trip); T._elapsed = 29.9; await secs(1); b.set_route([net, b.find(&"deep"), b.find(&"garden")] as Array[TripPlace]); var hud = main.get_node("Hud"); var was: String = hud._remark.text; T._elapsed = 17.0; await secs(3.0); ok(not b._thought.visible, "arriving is quiet"); T._elapsed = 24.0; await secs(3.0); ok(b._thought.visible and b._thought.text in net.revelations and b._thought_look.get_shader_parameter("shown") == 1.0, "a thought: %s" % b._thought.text)
	E.remarked.emit("The cat did something."); E.codex_entry_found.emit(root.get_node("Codex").entries[0] if "entries" in root.get_node("Codex") else null); await secs(.3); ok(hud._remark.text == was and hud._remark.modulate.a == 0.0 and hud._note.modulate.a == 0.0, "no other words meanwhile")
	await secs(7.5); ok(not b._thought.visible, "and it goes"); T._elapsed = 38.0; await secs(3); ok(not b._thought.visible, "one per place"); T._elapsed = 62.0; await secs(.3); ok(b._place.get_shader_parameter("places")[5] == 1.0 and absf(b._place.get_shader_parameter("stay") - .5) < .12, "halfway through the deep")
	T._finish(); await secs(.8); ok(hud._note.modulate.a > .5, "the Grimoire waited"); ok(not b._thought.visible and not b.visible, "nothing stays behind"); T.begin(trip); T._elapsed = 29.9; await secs(1); T._elapsed = 134.9; await secs(1); T._elapsed = 25.0; await secs(2); ok(trip.keepsakes.any(func(t): return t in said), "home with something"); T._finish(); await secs(1)

func t_wand() -> void:
	var f = N("Fireplace"); var w = pl.get_node("Head/Camera/Wand"); var h = pl.get_node("Head/Camera/Hands"); var fl = f.get_node("%Flames"); var m = fl.material_override; await secs(.5); ok(f.lit and fl.visible and not w._grip.visible, "burning, no wand in sight")
	use("PipeStand", "Jar3"); await secs(1.2); ok(h.state == 2, "holding something"); f.toggle(); f.toggle(); await secs(.6); ok(w._grip.visible and h._lowered > .9, "the wand is out, the item waits"); ok(f.lit and f.intensity == 1.0, "burns until the wind arrives")
	var top := 0.0; var t := 0.0
	while f._busy and t < 5.0: top = maxf(top, m.get_shader_parameter("gust")); t += root.get_process_delta_time(); await process_frame
	ok(top > .9 and m.get_shader_parameter("gust") == 0.0, "blown flat, wind gone after"); ok(not f.lit and not fl.visible and t < 2.6, "out after %.2f s" % (t + .6)); await secs(1.5); ok(not w._grip.visible and h._lowered < .05 and h.state == 2, "the item is back")
	E.put_away_requested.emit(); await secs(1.2); f.toggle(); await secs(.65); ok(w._tip_glow.visible and f.intensity == 0.0, "fire gathers at the tip"); await secs(.12); ok(w._spark.visible, "a spark flies"); await secs(2.4); ok(f.lit and absf(f.intensity - 1.0) < .01 and not w._spark.visible and not w._grip.visible, "caught, wand away")
	for i in 5: f._on_watered(.2)
	await secs(.1); ok(not w._grip.visible and f._busy, "water needs no wand"); await secs(1.5); ok(not f.lit, "water puts it out"); f.toggle(); await secs(3); ok(f.lit, "lights again")
func t_ward() -> void:
	var w = N("ArchWard"); var W = root.get_node("Wind"); var K = root.get_node("Codex"); var wand = pl.get_node("Head/Camera/Wand"); var use_it = w.get_node("Interactable"); var bus := AudioServer.get_bus_index("Outside"); var thunder := AudioServer.get_bus_index("Thunder"); C = root.get_node("Climate"); C.speed = 0; var seen := []; K.moment_passed.connect(func(m): seen.append(m)); await secs(.5)
	ok(not w.up and not w._film.visible and W.sealed == 0.0 and not AudioServer.is_bus_effect_enabled(bus, 0), "no ward at first"); ok(AudioServer.get_bus_send(bus) == &"Ambience" and AudioServer.get_bus_send(thunder) == &"Ambience", "follows the Ambience slider")
	pl.global_position = V3(0,.02,-3.4); pl.rotation = Vector3.ZERO; pl._head.rotation = Vector3.ZERO; await secs(.4); var ray = pl.get_node("Head/Camera/Interactor"); var asked := []
	for x in [-.9,-.5,0,.5,.9]: # nobody is asked on the way out, looking ahead or at the floor
		for z in [-3.4,-4.2,-5.0]:
			for tilt in [0.0,-.35]: pl.global_position = V3(x,.02,z); pl._head.rotation.x = tilt; await secs(.1); if ray.focused: asked.append("%s at %.1f %.1f" % [ray.focused.id,x,z])
	ok(asked.is_empty(), "no prompt on the way to the balcony " + str(asked)); pl._head.rotation.x = 0
	for q in [[V3(-.7,.02,-3.9),"Touchstone",use_it]]: pl.global_position = q[0]; await secs(.2); pl._head.look_at(w.get_node("%"+q[1]).global_position); await secs(.3); ok(ray.focused == q[2] and w._stone_glow > .8, q[1] + " found, and it brightens")
	pl.global_position = V3(0,.02,-3.4); pl.rotation = Vector3.ZERO; pl._head.rotation = Vector3.ZERO; await secs(.4); var inside := V3(0,1.6,-4.6); W._time = 3.0; var before: float = W.at(inside).length()
	use_it.interact(); use_it.interact(); await secs(.9); ok(wand._grip.visible and wand._ward_glow.visible and w._traced > .3 and w._traced < .8 and not w.up, "the wand draws the arch, %.2f" % w._traced); await secs(3.2)
	ok(w.up and w._spread == 1.0 and W.sealed == 1.0 and K.holds(&"ward") and &"ward_raised" in seen, "the ward stands"); ok(not wand._grip.visible and not wand._drop.visible, "wand away"); ok(root.get_node("Progress").has("codex/polite_door"), "in the Grimoire")
	W._time = 3.0; ok(W.at(inside).length() < before*.4, "the draft stops %.3f to %.3f" % [before, W.at(inside).length()]); ok(AudioServer.get_bus_volume_db(bus) < -8 and AudioServer.is_bus_effect_enabled(bus, 0) and AudioServer.get_bus_volume_db(thunder) > -5, "outdoors hushed, thunder rumbles")
	C.indoor_litter = 0.0; C.leaf_litter = 0.0; await at_time("day", "autumn_wind"); await secs(4); E.slow_changes_skipped.emit(); await secs(.2); ok(C.leaf_litter == 1.0 and C.indoor_litter == 0.0 and not main.get_node("WeatherEffects/%LeavesInside").emitting, "leaves stay on the balcony %.2f %.2f %s" % [C.leaf_litter, C.indoor_litter, main.get_node("WeatherEffects/%LeavesInside").emitting]); w._send_leaf(); await secs(.5); ok(w._leaves.get_children().any(func(l): return l.visible), "one meets the film"); await secs(8)
	await at_time("day", "clear"); await secs(1); var walked: Vector3 = pl.global_position; Input.action_press("move_forward"); await secs(2.4); Input.action_release("move_forward"); await secs(.6)
	ok(pl.global_position.z < -6.2 and &"ward_crossed" in seen, "walked through, z %.2f" % pl.global_position.z); ok(AudioServer.get_bus_volume_db(bus) > -.1 and not AudioServer.is_bus_effect_enabled(bus, 0), "the outdoors is open again")
	pl.global_position = V3(0,.02,-3.4); await secs(1); ok(AudioServer.get_bus_volume_db(bus) < -8, "hushed after coming in")
	var lib = load("res://smoke/smoke_library.tres")
	for q in [[V3(0,1.6,-4.9),Basis.IDENTITY,true],[V3(0,1.6,-6.8),Basis(Vector3.UP,PI),false]]:
		for d in lib.shapes:
			var s = d.scene.instantiate(); s.data = d; main.add_child(s); s.launch(Transform3D(q[1], q[0]), 1.0); var crossed := false; var caught := false; var t := 0.0
			while is_instance_valid(s) and t < 14:
				if (s.global_position.z > -5.75) != q[2]: crossed = true
				if s._film: caught = true
				t += root.get_process_delta_time(); await process_frame
			ok(not crossed, "%s does not pass from %s%s" % [d.id, "inside" if q[2] else "outside", ", caught" if caught else ""])
			if d.id == &"ring": ok(caught, "the ring spread on the film")
			if is_instance_valid(s): s.queue_free()
	ok(&"ward_smoke" in seen, "smoke noticed"); root.get_node("Progress").saving.emit(); ok(root.get_node("Progress").recall("ward", false) == true, "remembered")
	use_it.interact(); await secs(2.6); ok(not w.up and not w._film.visible and W.sealed == 0.0 and not K.holds(&"ward") and &"ward_popped" in seen, "popped"); ok(not AudioServer.is_bus_effect_enabled(bus, 0), "loud again")
	var f = N("Fireplace"); f.toggle(); await secs(.3); use_it.interact(); ok(not w._busy, "one spell at a time"); await secs(3); ok(not f.lit, "fire unharmed by it"); f.toggle(); await secs(.2); wand.cast(&"poke", w._aim, func(): pass); await secs(3); ok(f.lit and not f._busy, "a spell cut short still arrives")
func t_small() -> void:
	C = root.get_node("Climate"); C.speed = 0; await secs(.5); var wand = pl.get_node("Head/Camera/Wand"); var h = pl._head; var ray = pl.get_node("Head/Camera/Interactor"); var hands = pl.get_node("Head/Camera/Hands")
	var k = N("Kitchen"); pl.global_position = k.to_global(V3(.2,.02,1.3)); await secs(.3); var cold: float = k._bars.get_shader_parameter("emission_energy"); ok(cold < k._bars_energy*.4, "a cold stove only glimmers")
	use("Kitchen","Tin1"); await secs(1.75); ok(wand._grip.visible and k._leaves.emitting and k.kettle == 0, "the wand is out while the leaf falls"); await secs(.4); ok(wand._spark.visible, "a small spark"); await secs(.9); ok(k.kettle == 1 and k._stove_sound.playing and k._fire > .3, "the stove catches"); await secs(1.5)
	ok(k._fire == 1.0 and k._flare == 0.0 and k._bars.get_shader_parameter("emission_energy") > cold*3, "and burns"); ok(not wand._grip.visible, "wand away"); use("Kitchen","Tin2"); await secs(1.9); ok(not wand._grip.visible, "another leaf needs no wand"); await secs(2.2); ok(k.kettle == 1 and k.leaf.id == &"hearthroot", "swapped")
	E.slow_changes_skipped.emit(); await secs(.5); E.slow_changes_skipped.emit(); await secs(.3); ok(k.kettle == 3, "tea ready"); await secs(7); ok(absf(k._fire-.45) < .02, "a low fire keeps it warm"); E.slow_changes_skipped.emit(); await secs(5); ok(k.kettle == 0 and k._fire == 0.0, "back to embers")
	use("Kitchen","KettleUse"); await secs(1.2); use("Fireplace"); await secs(4.0); ok(k.kettle == 1 and not k._busy, "another spell in between does no harm"); await secs(1.5)
	var l = N("TableLantern"); var chair = N("RockingChair"); chair.get_node("Interactable").interact(); await secs(1.8); ok(pl.state == 2, "in the rocking chair"); h.look_at(l._flame.global_position); await secs(.3); ok(ray.focused == l._interactable, "the lantern is in reach")
	ray.focused.interact(); ray.focused.interact(); await secs(.4); ok(not l.lit and wand._grip.visible, "not yet"); await secs(1.2); ok(l.lit and l._flame.visible, "lit from the chair"); await secs(.5); ray.focused.interact(); await secs(.8); ok(not l.lit, "a flick puts it out"); await act("jump"); await secs(1.5)
	var m = N("MagicLantern"); pl.global_position = V3(.2,.02,.2); await secs(.5); m.get_node("Interactable").interact(); await secs(1.5); ok(m.running and m._ember == 1.0 and m._glow.visible and m._lamp == 0.0, "a spark waits in the lens"); await secs(2.2); ok(m._lamp == 1.0 and m._ember == 0.0, "then the lamp")
	m.get_node("CordUse").interact(); await secs(3.4); ok(not m.running and m._drop == 0.0 and not m._glow.visible, "and out again"); m.get_node("CordUse").interact(); await secs(1.5); ok(m._leap.visible, "light runs from the cord to the lens"); await secs(2.5); ok(not m._leap.visible and m._lamp == 1.0, "and lights it"); m.get_node("CordUse").interact(); await secs(3.4)

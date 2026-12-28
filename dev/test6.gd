extends "test5.gd"
var notes := []
func use(m: Node, n: String, i := "Interactable") -> void: m.get_node("TowerRoom/Props/" + n + "/" + i).interact()
func run() -> void:
	var part := OS.get_cmdline_user_args()[0]
	var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0
	var E = root.get_node("Events"); var C = root.get_node("Climate"); var K = root.get_node("Codex"); var Pr = root.get_node("Progress"); var pl = main.get_node("Player"); var g = pl.get_node("Head/Camera/Grimoire"); var P := "TowerRoom/Props/"; var tr = pl.get_node("Head/Camera/Mouth")
	E.remarked.connect(func(x): said.append(x)); E.codex_entry_found.connect(func(e): notes.append(str(e.id)))
	await secs(.5)
	if part == "codex":
		ok(K.entries.size() == 104 and K.pictures().size() == 60 and notes.is_empty(), "60 pictures and 44 notes, nothing found on a fresh start: " + str(notes))
		var ids := {}; for e in K.entries: ids[e.id] = 1
		ok(ids.size() == 104, "ids unique")
		var odd := []; for e in K.entries:
			if e.is_note():
				var o = K.entry_by_id(e.note_of); if o == null or o.is_note(): odd.append(e.id)
			elif not ResourceLoader.exists("res://grimoire/pictures/%s.png" % e.id) or e.riddle == "" or e.title == "": odd.append(e.id)
			elif K.entries.filter(func(n): return n.note_of == e.id).size() > 5: odd.append(e.id)
			if e.text == "": odd.append(e.id)
		for n in 7: if K.pictures_of(n).size() > 9 or K.pictures_of(n).is_empty(): odd.append(n)
		ok(odd.is_empty(), "every picture is drawn, every note has its picture, no chapter is too full %s" % str(odd))
		# every name an entry waits for must be one the game can send
		var known := ["puffed","dragon_puffed","record","beer_finished","joint_finished","hourglass_agreed","sobered","sobered_for_nothing","fire_out","fire_lit","seated","seated:hammock","seated:armchair","buzz:beer","buzz:joint","music","skull_impressed","plant_bloomed","plant_watered","cat_petted","cat_moved","cat_on_lap","cat_hunted","letter","trinket","shelf_full","raven_fed","raven_landed","plant_in_bloom","raven_here"]
		for s in tr.library.shapes: known += ["smoke:%s"%s.id, "full:%s"%s.id, "thread:%s"%s.id, "found:"+s.progress_id()]
		for w in C.weathers: known.append("weather:%s"%w.id)
		for t in C.times: known.append("time:%s"%t.id)
		for i in main.find_children("*","Interactable",true,false): known.append("used:%s"%i.id)
		for f in ResourceLoader.list_directory("res://pipeweed"): known.append("packed:"+f.get_basename())
		for f in ResourceLoader.list_directory("res://records"): known.append("record:"+f.get_basename())
		var later := 0; var bad := []; known = Array(known); known.append_array(["bliss_taken", "bliss_again", "hugged", "club_entered", "bouncer_passed", "club_danced", "club_song", "size_kept", "foretold", "small_door", "smaller_door", "danced", "every_dance", "swimwear_on", "train_called", "train_ridden", "portal_opened", "tub_soaked", "tub_splash", "recital", "jam", "constellation:own", "kettle_sang", "every_leaf", "picture", "ward_raised", "fish_kept", "keepsake", "keepsakes_all", "globe_full", "mirror_insult", "dressed", "every_robe", "star_made", "sky_tapped", "egg_answered", "saw:dragon", "saw:witch", "saw:fireworks", "crystal_rung", "ship_blown", "bottle_whale", "land_statue", "land_waved", "land_weather", "eye_rolled", "drain_startled", "mandrake_woken", "teeth_answered", "tuesday_again", "storm_let_go", "storm_fed", "dome_raised", "dome_popped", "dome_full", "cloud_released"])
		for d in [["constellation","res://stars/constellations"],["melody","res://lute/melodies"],["sight","res://stars/sights"],["tea","res://tea/leaves"],["caught","res://fishing/catches"]]:
			for f in ResourceLoader.list_directory(d[1]): known.append(d[0] + ":" + f.get_basename())
		for e in K.entries:
			var tg := str(e.trigger)
			if tg.get_slice(":",0) in ["vision","trip"]: later += 1
			elif tg != "" and not tg in known: bad.append(tg)
			for n in e.needs: if not str(n) in known: bad.append(n)
		ok(bad.is_empty(), "every trigger can happen %s" % str(bad)); print("  waiting for later stages: ", later)
		# play for real
		for j in 4: use(main,"PipeStand","Jar%d"%(j+1)); await secs(1.0)
		ok(["old_tidewater","mossback","emberleaf","widows_plum"].all(func(x): return x in notes), "jars")
		tr.exhale(.5, Color.WHITE); tr.selected = 1; tr.exhale(1.0, Color.WHITE); ok("plain_puff" in notes and "ring" in notes and "full_breath" in notes, "puff, ring, whole breath")
		E.put_away_requested.emit(); use(main,"BrassBell"); await secs(.3); ok("needless_bell" in notes, "sober bell"); E.buzz_added.emit(&"beer",.4); E.buzz_added.emit(&"joint",.4); use(main,"BrassBell"); ok("sobered" in notes, "clear note"); await secs(3); var n1: int = Pr.count("sobered"); use(main,"BrassBell"); ok(Pr.count("sobered") == n1, "bell knows the buzz has gone")
		for i in 5: E.beer_finished.emit(); if i == 3: ok("beer" in notes and not "fifth_beer" in notes, "first beer")
		ok("fifth_beer" in notes, "fifth beer")
		C.set_weather(C.find_weather(&"thunderstorm")); use(main,"Hammock"); await secs(1.5); C.speed = 100; await secs(22); C.speed = 1; ok("dawn_chair" in notes, "morning while seated"); pl.get_up(); await secs(1.2)
		C.set_weather(C.find_weather(&"autumn_wind")); var rp = main.get_node(P+"RecordPlayer"); rp.play(rp.records.filter(func(r): return "Being a Tree" in r.title)[0]); await secs(6); ok("tree_dream" in notes, "tree record in autumn wind")
		use(main,"Hourglass"); await secs(.8); await act("use_item"); await secs(.3); ok("polite_glass" in notes, "hourglass agrees")
		tr.unlock_all(); E.smoke_shape_unlocked.emit(tr.library.shapes[2]); ok("ship" in notes and "dragon" in notes, "learned shapes appear")
		var m := Vector3(0,1.55,1.5); var ship = tr.blow(tr.library.find(&"ship"), .5, Color.WHITE, Transform3D(Basis.IDENTITY, m)); await secs(2.5); var ring = tr.blow(tr.library.find(&"ring"), .5, Color.WHITE, Transform3D(Basis.looking_at(ship.global_position - m), m)); 
		await secs(4)
		ok("through_the_rigging" in notes, "ring over the ship, flown for real")
		# a note brings its picture; what was done before there were pictures is made up for
		for id in ["pipe", "old_tidewater", "records", "tree_dream"]: Pr.forget("codex/" + id)
		E.pipe_packed.emit(load("res://pipeweed/old_tidewater.tres")); ok(Pr.has("codex/pipe") and Pr.has("codex/old_tidewater"), "a note finds its picture too")
		Pr.discover("codex/tree_dream"); K._catch_up(); ok(Pr.has("codex/records"), "an old save gets the picture of its notes"); ok(K.latest(1)[0].id == &"records", "and the newest comes first")
		var missing := []
		for e in K.entries: if not K.is_found(e) and not str(e.trigger).get_slice(":",0) in ["vision","trip"]: missing.append(e.id)
		print("  not played here: ", missing); E.happened.emit(&"trip:moon_caps"); ok("moon_caps" in notes, "later stages can report moments")
	if part == "book":
		var pm = main.get_node("PauseMenu"); var hands = pl.get_node("Head/Camera/Hands")
		tr.exhale(.5, Color.WHITE); await secs(.3); ok(main.get_node("Hud").get_node("%Note").modulate.a > .5, "note appears"); await act("grimoire"); await secs(1.2)
		var v = g._views; ok(g.state == 2 and g.visible, "G opens"); ok(g._spread == 1 and g._chosen_in(1).id == &"plain_puff", "opens at what is new"); ok(v[1]._title.visible_ratio < 1, "being written %.2f" % v[1]._title.visible_ratio); ok(g._quill_sound.playing, "quill scratches"); await secs(6); ok(v[1]._text.visible_ratio == 1 and v[1]._plate.found == 1 and not g._quill_sound.playing, "finished writing"); ok(not K.is_new(K.entry_by_id(&"plain_puff")), "and not new any more")
		var move := func(to: Vector2) -> void: var mm := InputEventMouseMotion.new(); mm.relative = (to - g._pointer) * Vector2(1,-1) / g._meters_per_pixel(); root.push_input(mm, true); await process_frame
		var q: Vector3 = pl.global_position; var yaw: float = pl.get_node("Head").rotation.y; Input.action_press("move_forward"); await secs(.6); Input.action_release("move_forward"); ok(pl.global_position.distance_to(q) < .02, "standing still while reading")
		var cell = v[0].cells[4]; var spot := Vector2(-.18 + .18 * (cell.position.x + 150) / 1024, .125 - .25 * (cell.position.y + 150) / 1422); await move.call(spot); ok(cell.is_pointed_at, "the mouse finds a picture"); ok(is_equal_approx(yaw, pl.get_node("Head").rotation.y), "and does not turn the head"); await act("use_item"); await secs(.6)
		ok(g._chosen_in(1) == cell.entry and v[1]._entry == cell.entry and v[1]._title.text == "Not yet written" and v[1]._text.text == cell.entry.riddle and v[1]._plate.found == 0.0, "a click shows it: an outline and a riddle, " + v[1]._text.text)
		await act("move_back"); await secs(.6); ok(g._chosen_in(1) == v[0].cells[5].entry, "S goes to the next picture")
		await move.call(Vector2(.205, g._tabs[5].position.y)); await act("use_item"); await secs(1.2); ok(g._spread == 5 and g._views[0]._heading.text == "The Water", "a tab turns to its chapter: " + g._views[0]._heading.text)
		await move.call(Vector2(9, 9)); ok(g.OUTSIDE.grow(.001).has_point(g._pointer), "the quill stays on the book")
		for i in 12: await act("shape_previous")
		await secs(3); ok(g._spread == 7 and not g._turning, "scrolling down reaches the last chapter and stops"); for i in 12: await act("move_left")
		await secs(3); ok(g._spread == 0, "A ends at Lately"); ok(g._views[0].cells.filter(func(c): return c.visible).size() == K.latest(9).size(), "which has what was found")
		for n in 7: await act("move_right"); await secs(.9); ok(g._spread == n + 1 and g._views[0].cells.filter(func(c): return c.visible).size() == K.pictures_of(n).size(), "D: " + g._views[0]._heading.text)
		await act("pause"); await secs(.1); ok(not paused and not pm.visible and g.state == 3, "Esc closes the book only"); await secs(1); ok(g.state == 0 and not g.visible, "closed"); Input.action_press("move_forward"); await secs(.6); Input.action_release("move_forward"); ok(pl.global_position.distance_to(q) > .2, "can walk again")
		pl.respawn(); await secs(.2); use(main,"ApothecaryTable","Keg"); await secs(6); await act("grimoire"); await secs(1); ok(hands._lowered == 1, "mug lowered"); await act("put_away"); await secs(1); ok(hands.state == 2 and hands._lowered == 0 and g.state == 0, "right mouse closes the book, not the mug")
		await act("put_away"); await secs(1.2); use(main,"Hammock"); await secs(1.5); await act("grimoire"); await secs(1.2); ok(g.state == 2, "opens in the hammock"); await act("jump"); await secs(.3); ok(pl.state == 2, "Space does not get up while reading"); await act("grimoire"); await secs(1); ok(g.state == 0 and pl.state == 2, "G closes"); await act("jump"); await secs(1.2)
		use(main,"Hourglass"); await secs(.8); await act("grimoire"); await secs(.3); ok(g.state == 0, "not while leaning in"); await act("put_away"); await secs(1); await act("grimoire"); await act("shape_previous"); await act("shape_previous"); await secs(3); ok(g._spread > 0, "scrolling during the opening counts"); await act("put_away"); await act("grimoire"); await secs(1.5); ok(g.state == 0, "G while closing is ignored"); await act("pause"); ok(paused, "Esc pauses again"); ok(not pm.has_node("%Sober"), "no sober button")
	if part == "save1":
		ok(C.phase.id == &"sunset" and C.weather.id == &"clear" and main.get_node(P+"Fireplace").lit, "first launch defaults"); var tb = main.get_node(P+"ApothecaryTable")
		use(main,"Fireplace"); use(main,"PipeStand","Jar3"); await secs(3); E.put_away_requested.emit(); await secs(1); C.clock = .8; C.set_weather(C.find_weather(&"snowfall")); C.snow_cover = .7
		E.beer_finished.emit(); E.beer_finished.emit(); E.joint_finished.emit(); tb._tankard.fill = .6; tb._joint.left = .4; var rp = main.get_node(P+"RecordPlayer"); rp.play(rp.records[2]); await secs(6); C.speed = 0; print("  record ", rp.current.title); main.get_node("PauseMenu").set_open(true); await create_timer(.2).timeout; ok(FileAccess.file_exists("user://progress.cfg") and not FileAccess.file_exists("user://progress.tmp"), "saved on pause")
	if part == "save2" or part == "save3":
		var tb = main.get_node(P+"ApothecaryTable"); var rp = main.get_node(P+"RecordPlayer")
		ok(C.phase.id == &"night" and C.weather.id == &"snowfall" and C.air.snow > .5 and C.snow_cover > .6, "night, snow and drifts are back"); ok(not main.get_node(P+"Fireplace").lit and main.get_node(P+"Fireplace").get_node("Interactable").prompt == "Light the fire", "fire still out"); ok(main.get_node("TowerRoom/Window/Frost").frost > 0, "frost still there"); ok(main.get_node(P+"PipeStand").get_node("%PipeHome").item.weed.title == "Emberleaf", "pipe still packed")
		ok(tb._beers == 2 and tb.get_node("%BeerRings").get_child(1).visible and not tb.get_node("%BeerRings").get_child(2).visible and tb.get_node("%Ash").visible, "rings and ash"); ok(absf(tb._tankard.fill-.6) < .01 and absf(tb._joint.left-.4) < .01 and tb._joint.visible and tb.get_node("Tray").prompt == "Take the joint", "half a beer and half a joint"); ok(rp.current.title == rp.records[2].title and not rp.playing and rp.get_node("%Crate")._selected == 2, "record on the deck, silent"); ok(Pr.has("codex/beer") and Pr.count("beer_finished") == 2 and notes.is_empty(), "codex kept, nothing found twice"); print("  sun phase ok, clock %.3f" % C.clock)
	print("FAILS ", fails); quit()

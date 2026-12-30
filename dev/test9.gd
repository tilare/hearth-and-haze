extends "test8.gd"
# Stage 8: lute, melodies, stars, telescope, the small door, the watcher.
func L() -> Node: return pl.get_node("Head/Camera/Hands").home.item
func key(k: int) -> void:
	var e := InputEventKey.new(); e.physical_keycode = k; e.pressed = true; root.push_input(e); await process_frame
func play(notes: Array, gap := .2) -> void:
	for n in notes: await key(KEY_0 + n); await secs(gap)
	await secs(1.0)
func take() -> void:
	use("Lute"); await secs(.9)
func t_lute() -> void:
	C = root.get_node("Climate"); C.speed = 0; var heard := []; E.note_played.connect(func(s, _f): heard.append(s)); var mel := []; E.melody_played.connect(func(m): mel.append(str(m.id)))
	await key(KEY_1); ok(heard.is_empty(), "no notes without the lute"); await look(Vector3(0,0,0), N("Lute").global_position); await take(); var l = L(); ok(l != null and l.held, "lute in hand")
	for i in 8: await key(KEY_1 + i)
	ok(heard == [0,1,2,3,4,5,6,7], "eight strings"); await secs(1.2); ok(mel.is_empty(), "a scale up is only a scale"); heard.clear(); Input.action_press("use_item"); await secs(.4); Input.action_release("use_item"); ok(heard.size() == 4, "strum"); await secs(1); ok(mel.is_empty(), "a strum is no melody")
	var cn = main.get_node("TowerRoom/FloatingCandles").get_child(2); await secs(1); await key(KEY_3); await secs(.1); ok(cn._flare > .5, "its candle answers")
	E.reading_changed.emit(true); heard.clear(); await key(KEY_1); ok(heard.is_empty(), "quiet while reading"); E.reading_changed.emit(false); await secs(.3); await secs(4.2)
	var f = N("Fireplace"); if not f.lit: f.toggle(); await secs(4)
	await play([8,7,6,5,4]); ok(mel == ["lullaby"] and "lullaby" in notes, "lullaby"); ok(f.is_dozing(), "fire dozes"); await secs(4); ok(f.intensity < .4 and f.lit, "low but lit %.2f" % f.intensity); ok(cn._drowsy > .5, "candles nod"); use("Fireplace"); await secs(4); ok(not f.lit and f.intensity < .01, "can still be snuffed"); mel.clear(); await play([6,5,4,3,2]); ok(mel.is_empty() and "already out" in said[-1], "no lullaby for a cold hearth"); use("Fireplace"); await secs(4); ok(f.lit and absf(f.intensity-1) < .01, "relit in full")
	await play([5,4,3,2,1]); await secs(4); f._wake(); await secs(3.3); ok(absf(f.intensity-1) < .02 and not f.is_dozing(), "wakes by itself")
	mel.clear(); var c0: float = C.clock; await play([5,6,7,8,7]); ok(mel == ["unfinished_nap"], "nap"); var nap = main.get_node("Nap"); ok(nap.visible, "eyes close"); await secs(5.5); ok(not nap.visible and absf(C.clock - fposmod(c0 + .06, 1.0)) < .002, "an hour later")
	mel.clear(); var p0: Vector3 = cn.position; await play([1,5,5,1,5,5]); ok(mel == ["toads_waltz"], "waltz"); var t = N("Toad"); ok(t.get_node("%WaltzMusic").playing, "music"); await look(Vector3(1,0,0), Vector3(1,1.5,-6)); await secs(6); ok(cn.position.distance_to(p0) > 1.0, "candles dance"); ok(t._dancing > .9, "the toad dances unseen"); await look(Vector3(1,0,1.5), t._head.global_position); await secs(.5); ok(t._dancing < .05, "and never when watched"); await secs(18); ok(Vector2(cn.position.x-p0.x, cn.position.z-p0.z).length() < .05, "back where they began")
	mel.clear(); var r = N("RavenPerch"); ok(await wait_for(func(): return r.state == 0, 90.0), "raven is out"); r._visit_in = 300.0; await play([3,3,3,6]); print("DBG raven ", r.state, " called ", r._was_called, " pick ", r._talker._pick(&"melody:ravens_complaint")); ok(mel == ["ravens_complaint"], "complaint"); ok(r.state != 0, "raven comes"); ok("recital" in notes, "all four in one sitting: recital"); ok(await wait_for(func(): return r.state == 2, 12.0), "and lands"); await secs(.2); ok(r._talker.talking and ("sound like that" in r._talker._text or "grandmother" in r._talker._text), "to complain: " + r._talker._text)
	ok(await wait_for(func(): return r.state == 0, 120.0), "leaves"); r.call_raven(); await secs(.2); await play([3,3,3,6]); ok(await wait_for(func(): return r.state == 2, 12.0) and ("sound like that" in r._talker._text or "grandmother" in r._talker._text), "complains when already on its way too")
	use("RecordPlayer"); await secs(4)
	for i in 12: await key(KEY_1 + [0,2,4,2][i%4]); await secs(.1)
	ok("jam" in notes, "sitting in"); mel.clear(); await play([1,2,3,1,2,3]); ok(mel == ["toads_waltz"], "waltz another way"); await act("put_away"); await secs(1.5); ok(not l.held and N("Lute/Interactable").enabled, "back on its stand"); heard.clear(); await key(KEY_1); ok(heard.is_empty(), "silent there")

func t_phrases() -> void:
	var by := {}
	for f in ResourceLoader.list_directory("res://lute/melodies"): var m = load("res://lute/melodies/" + f); by[str(m.id)] = m
	ok(by.size() == 4, "four melodies"); var fits := func(a: Array) -> Array: return by.keys().filter(func(k): return by[k].ends(PackedInt32Array(a)))
	for q in [[[8,7,6,5,4],"lullaby"],[[1,2,3,5,4,3,2,1],"lullaby"],[[2,2,2,3],"ravens_complaint"],[[1,1,1,8],"ravens_complaint"],[[1,2,3,1,2,3],"toads_waltz"],[[2,6,8,2,6,8],"toads_waltz"],[[1,2,3,4,5,6,7,8,7],"unfinished_nap"],[[5,6,7,8,1],"unfinished_nap"]]: ok(fits.call(q[0]) == [q[1]], "%s is %s" % [q[0], q[1]])
	for q in [[],[1],[5,4,3,2],[1,2,3,4,5,6,7,8],[8,6,5,4,3],[3,3,3,3],[3,3,3,2],[5,6,7,8]]: ok(fits.call(q).is_empty(), "%s is nothing" % [q])

func dir(d, i: int) -> void:
	var v: Vector3 = d.direction_of(i); N("Telescope")._turn_to(Vector2(atan2(-v.x,-v.z), asin(v.y))); for k in 4: await process_frame
func pick(d, i: int) -> void:
	await dir(d, i); await act("use_item")
func t_stars() -> void:
	C = root.get_node("Climate"); C.speed = 0; var d = main.get_node("StarDome"); var ch = d.chart; var t = N("Telescope"); ok(ch.figures.size() == 5 and ch.stars.size() > 80, "five figures among %d stars" % ch.stars.size()); var close := 99.0; var keys := {}
	for a in ch.stars.size():
		keys[ch.stars[a].key] = 1
		for b in a: close = minf(close, ch.stars[a].place.distance_to(ch.stars[b].place))
	ok(close > 2.5 and keys.size() == ch.stars.size(), "stars at least %.1f degrees apart" % close); var bad := []
	for f in ch.figures:
		if f.sizes.size() != f.stars.size() or f.links.size() % 2 or not ResourceLoader.exists("res://codex/entries/%s.tres" % f.id): bad.append(f.id)
	ok(bad.is_empty(), "figures complete %s" % [bad])
	C.set_weather(C.weathers[0]); C.clock = .32; await secs(.5); await look(Vector3(1,0,-6.2), t.global_position + Vector3.UP); use("Telescope"); await secs(1.5); ok(pl.state == 5, "looking by day"); await act("use_item"); ok(d.chosen < 0 and d.hovered < 0, "no stars by day"); await act("put_away"); await secs(1.2); C.clock = .8; await secs(.5); use("Telescope"); await secs(1.5)
	var lost := []
	for cl in [.7, .8, .9]:
		C.clock = cl; await secs(.1)
		for i in ch.stars.size():
			if ch.stars[i].figure < 0: continue
			await dir(d, i); if d.hovered != i: lost.append([cl, ch.stars[i].key, d.hovered, rad_to_deg(d.direction_of(i).angle_to(t._looking()))])
	ok(lost.is_empty(), "every star of a figure can be aimed at all night %s" % [lost]); C.clock = .8; await secs(.1)
	for f in 5:
		var ids := []
		for i in ch.stars.size(): if ch.stars[i].figure == f: ids.append(i)
		ids.reverse()
		for i in ids: await pick(d, i)
		await secs(.2); ok(ch.is_found(f) and str(ch.figures[f].id) in notes and d.chosen < 0 and ch.links.is_empty(), "found " + ch.figures[f].title)
	var loose := []; for i in ch.stars.size(): if ch.stars[i].figure < 0 and ch.stars[i].place.length() < 35: loose.append(i)
	await pick(d, loose[0]); await pick(d, loose[1]); ok(ch.links.size() == 1, "free line"); await pick(d, loose[0]); ok(ch.links.is_empty(), "drawn twice, gone"); await pick(d, loose[0]); ok(d.chosen < 0, "same star lets go")
	for i in 5: await pick(d, loose[i])
	ok(ch.links.size() == 4 and not "own_constellation" in notes, "five strangers"); await act("jump"); ok(ch.links.is_empty() and d.chosen < 0, "wiped")
	for i in 5: await pick(d, loose[i])
	await act("put_away"); await secs(1.4); ok("own_constellation" in notes and "discovered" in said[-1], said[-1]); ok(pl.state == 0 and not t._eyepiece.visible and d.hovered < 0, "back on the balcony"); use("Telescope"); await secs(1.5)
	var w := Vector3(-16,-44.4,-179); for k in 2: var v: Vector3 = t._lean.global_position.direction_to(w); t._turn_to(Vector2(atan2(-v.x,-v.z), asin(v.y)))
	await secs(1.5); ok("watcher" in notes and main.get_node("Watcher")._waving > 0, "somebody waves back"); var fv: float = t._lean.fov; await act("shape_next"); ok(t._lean.fov < fv, "zoom"); var a0: Vector2 = t._aim; Input.mouse_mode = Input.MOUSE_MODE_CAPTURED; t._on_looked(Vector2(50,-30)); ok(t._aim.x < a0.x and t._aim.y > a0.y, "mouse turns it"); await act("put_away"); await secs(1.2)
	C.set_weather(C.find_weather(&"rain")); await secs(7); ok(not d.visible or d.star_near(Vector3.UP, .01) < 0, "rain hides the dome"); use("Telescope"); await secs(1.5); ok(d.hovered < 0 and not t._can_stargaze(), "closed for rain"); await act("put_away"); await secs(1.2)

func t_door() -> void:
	var d = N("SmallDoor"); await look(Vector3(-4.0,0,-.7), d.global_position + Vector3.UP*.15); await secs(.2); ok(pl.get_node("Head/Camera/Interactor").focused == d.get_node("Interactable"), "door in reach")
	for i in 3: use("SmallDoor"); await secs(4)
	ok("reasonable size" in said[-1] and not "small_door" in notes, "third knock tells: " + said[-1]); T.begin(by("wisecaps")); T.make_small(); T._elapsed = 49.5; await secs(4); T._elapsed = 60.0; ok(T.amount(&"shrink") > .45, "tiny"); use("SmallDoor"); await secs(3.6); ok("small_door" in notes and absf(d._door.rotation.y) > 1.5 and d._wizard.visible, "received: " + said[-1]); await secs(11); ok(absf(d._door.rotation.y) < .02 and d.get_node("Interactable").enabled, "closes again"); E.sober_requested.emit(); await secs(3)

func t_skeep1() -> void:
	var d = main.get_node("StarDome"); Pr.discover("sky/the_idle_king"); d.chart.toggle(40, 45); d.chart.toggle(45, 50); N("Telescope")._turn_to(Vector2(.5,.6)); N("SmallDoor")._visits = 2; await secs(.2); Pr.save(); ok(FileAccess.file_exists("user://progress.cfg"), "saved")
func t_skeep2() -> void:
	var d = main.get_node("StarDome"); ok(d.chart.links.size() == 2 and Vector2i(40,45) in d.chart.links, "lines kept"); ok(d.chart.figures.any(func(f): return str(f.id) == "the_idle_king" and Pr.has(f.progress_id())), "king kept"); ok(N("Telescope")._aim.distance_to(Vector2(.5,.6)) < .01 and N("SmallDoor")._visits == 2, "aim and visits kept"); d.chart.load_links(PackedStringArray(["nonsense","loose:1-loose:9999","a-b-c",""])); ok(d.chart.links.is_empty(), "nonsense ignored")


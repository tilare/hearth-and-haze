extends "test7.gd"
# Stage 7: cat, skull, toad, raven, plant, post, voices.
var C
# As in test7, but the hands do not wait for a captured mouse.
func run() -> void:
	var part := OS.get_cmdline_user_args()[0]
	if not "isolated" in OS.get_user_data_dir(): print("FAIL not isolated"); quit(); return
	main = load("res://main.tscn").instantiate()
	var sub := GDScript.new(); sub.source_code = "extends Hands\nfunc _is_using() -> bool: return Input.is_action_pressed(\"use_item\") and not _is_occupied()\n"; sub.reload()
	var hn = main.get_node("Player/Head/Camera/Hands"); hn.set_script(sub); hn.tricks = main.get_node("Player/Head/Camera/Mouth"); root.add_child(main); Input.mouse_mode = 0
	E = root.get_node("Events"); T = root.get_node("Trips"); K = root.get_node("Codex"); Pr = root.get_node("Progress"); pl = main.get_node("Player")
	E.remarked.connect(func(x): said.append(x)); E.codex_entry_found.connect(func(e): notes.append(str(e.id)))
	await secs(.5); await call("t_" + part)
	print("FAILS ", fails); quit()
func N(n: String) -> Node: return main.get_node(P + n)
func look(from: Vector3, to: Vector3) -> void:
	pl.global_position = Vector3(from.x, .05, from.z); pl.velocity = Vector3.ZERO; var d: Vector3 = to - pl.get_node("Head").global_position; pl.rotation.y = atan2(-d.x, -d.z); pl.get_node("Head").rotation.x = atan2(d.y, Vector2(d.x, d.z).length()); await physics_frame; await physics_frame; await process_frame
func wait_for(f: Callable, limit: float) -> bool:
	var t := 0.0
	while t < limit:
		if f.call(): return true
		await secs(.1); t += .1
	return f.call()
func blow(id: String, at: Vector3, charge := 1.0) -> Node:
	var tr = pl.get_node("Head/Camera/Mouth"); var i: int = 0
	tr.unlock_all()
	for s in tr.choices().size(): if str(tr.choices()[s].id) == id: i = s
	tr.selected = i; tr.exhale(charge, Color(.2,.8,.3)); await process_frame; var all := get_nodes_in_group("smoke")
	var s: Node3D = all[-1]; s.global_position = at; return s

func t_cat() -> void:
	C = root.get_node("Climate"); var c = N("Cat"); ok(get_nodes_in_group("cat_spots").size() == 8, "eight places"); await look(Vector3(1.5,0,1), c.global_position); var here: Vector3 = c.global_position
	c._move_in = 0.0; await secs(3); ok(c.global_position.is_equal_approx(here), "never moves while watched"); await look(Vector3(1.5,0,1), Vector3(-5,1.5,1)); var gone := 0; var seen := 0
	for i in 40:
		c._move_in = 0.0; var before: Vector3 = c.global_position; await process_frame; await process_frame
		if not before.is_equal_approx(c.global_position):
			gone += 1
			if not c._is_hidden(c.global_position): seen += 1
	ok(gone > 10 and seen == 0, "moves unseen: %d moves, %d seen" % [gone, seen]); c._move_in = 999.0; await look(c.global_position + Vector3(0,0,1.5) if c.global_position.z < 0 else c.global_position + Vector3(0,0,-1.5), c.global_position); await secs(.3); ok(root.get_node("Codex") != null and not c._unseen_move, "found again")
	use("Cat"); await secs(.6); ok(pl.state == 5, "leans in"); await secs(2.0); ok(c.content > .25, "first stroke"); ok(c._stroke >= 0.0 or c._withdrawn < 1.0, "the hand draws back"); await secs(.8); ok(not c._hand.visible, "and is gone"); await stroked(c)
	for i in 14:
		await act("use_item"); await secs(2.05)
		if pl.state != 5: break
	ok(c.content > .9 and c.get_node("%Purr").playing, "purrs"); ok(await wait_for(func(): return pl.state == 0, 5.0), "says when it is enough"); ok("cat_petted" in notes, "written down")
	await secs(1); use("Armchair"); await secs(1.5); c._lap_in = 0.0; c._settle_at(N("Cat")._nearest_spot()); pl.get_node("Head").rotation = Vector3(1.0,0,0); ok(await wait_for(func(): return c.on_lap, 40.0), "comes to the lap"); ok("cat_on_lap" in notes, "written down too"); await secs(.3); ok(c.get_node("LapInteractable").enabled and not c.get_node("Interactable").enabled, "only the lap one works"); await aims(c); use("Cat", "LapInteractable"); await secs(1.4); ok(c.content > .5, "stroked on the lap"); pl.get_up(); await secs(2); ok(not c.on_lap and not c._hopping and c.get_node("Interactable").enabled and c.global_position.y < 1.2, "hops off"); ok(pl.state == 0, "player free")
	var s: Node = await blow("ring", c.global_position + Vector3(0,.55,.2)); ok(await wait_for(func(): return "cat_hunted" in notes, 5.0), "swats smoke"); c.get_node("Waterable").refused.emit(); ok("met the cat" in said[-1], "refuses water")

# One stroke: the hand touches the fur from end to end, and the cat answers.
func stroked(c: Node) -> void:
	var far := 0.0; var nuzzle := 0.0; var arch := 0.0; var open := 0; c.stroke()
	while c._stroke >= 0.0:
		if c._stroke > .5 and c._along < .85:
			var at: Vector3 = c._visual.to_local(c._hand.global_position); far = maxf(far, absf(at.y - c._fur_height(at.x, at.z)))
		if c._stroke > 1.0 and c._lids > .5: open += 1
		nuzzle = maxf(nuzzle, c._nuzzle); arch = maxf(arch, c._arch); await process_frame
	ok(far < .012, "stays on the fur: %.4f" % far); ok(nuzzle > .5 and arch > .5 and open == 0, "head, back and eyes answer: %.2f %.2f %d" % [nuzzle, arch, open]); await secs(1.5); ok(c._arch < .02 and c._nuzzle < .02, "settles again")
	var n: int = c._strokes; c.stroke(); Input.action_press("use_item"); await secs(3.6); Input.action_release("use_item"); ok(c._strokes == n + 2, "goes on while held: %d" % (c._strokes - n)); await secs(2.5); ok(c._stroke < 0.0, "stops on letting go"); c._strokes = 1
# On the lap it is found wherever the look goes down, and getting up has a line of its own.
func aims(c: Node) -> void:
	var h: Node3D = pl.get_node("Head"); var it = pl.get_node("Head/Camera/Interactor"); var hud = main.get_node("Hud"); var missed := []; var was: Vector3 = h.rotation; h.rotation.y = 0.0; pl.rotation.y = N("Armchair").get_node("Seat").facing_yaw(); await secs(.2)
	for p in [-16,-25,-40,-55,-70,-85]:
		h.rotation.x = deg_to_rad(p); await secs(.1)
		if it.focused != c._lap_use: missed.append("%d %s yaw %.2f" % [p, it.focused.id if it.focused else &"none", h.rotation.y])
	ok(missed.is_empty(), "found at every angle down %s" % [missed]); await secs(.3); ok("Pet the cat" in hud._prompt.text and hud._prompt.modulate.a > .9, "asks to pet"); h.rotation.x = 0.0; await secs(.4); ok(it.focused != c._lap_use and hud._prompt.modulate.a < .1 and not "Space" in hud._prompt.text, "quiet when looking ahead"); h.rotation = was; await secs(.2)

func t_skull() -> void:
	var s = N("Skull"); ok(s.score(&"plain", 0.0) >= 1 and s.score(&"dragon", 1.0) == 9, "one to nine"); var top := 0
	for sh in pl.get_node("Head/Camera/Mouth").library.shapes:
		for ch in [0.0,.5,1.0]: top = maxi(top, s.score(sh.id, ch))
	ok(top == 9, "never ten"); await look(Vector3(1.2,0,1.2), s.global_position); await blow("ring", Vector3(1.2,1.6,1.6), .3); ok(await wait_for(func(): return s._best > 0, 4.0), "gives a score"); ok(s.get_node("Talker").talking and str(s._best) in s.get_node("%SlateText").text, "says it and chalks it: " + s.get_node("%SlateText").text.replace("\n"," ")); await secs(8)
	var b: int = s._best; await blow("dragon", Vector3(1.2,1.6,1.6), 1.0); await secs(2.2); ok(s._best > b and s._best >= 8, "a dragon does better: %d" % s._best); ok("grudging_eight" in notes, "an eight is noted"); await secs(8); s._since_verdict = 50.0; await blow("ring", Vector3(0,1.6,-7), 1.0); b = s._best; await secs(2.5); ok(s._best == b, "cannot see the balcony"); use("Skull"); await secs(.2); ok(s.get_node("Talker").talking, "chats")

func t_raven() -> void:
	C = root.get_node("Climate"); C.speed = 0; var r = N("RavenPerch"); var sh = N("TrinketShelf"); var tl = r._talker; await look(Vector3(-1.0,0,-6.4), r.global_position + Vector3.UP); ok(r.state == 0 and not r._tray.enabled, "nobody there yet"); ok(r._visit_in > 120.0, "not in a hurry"); r._visit_in = 3.0; ok(await wait_for(func(): return r.state != 0, 10.0), "first visit comes by itself"); ok(await wait_for(func(): return r.state == 2, 15.0), "lands"); use("RavenPerch"); await secs(.3); ok(r.crumbs == 1.0 and tl.talking, "fed"); ok(await wait_for(func(): return r._tray.enabled, 25.0), "eats and pays"); ok(r._parcel is LetterData, "a letter first"); use("RavenPerch","Tray"); await secs(1.2)
	r._update_prompt(); ok(r.state == 2 and r._has_paid and r._perch.prompt == "Address the raven", "it has paid"); use("RavenPerch"); await secs(.2); ok(r.crumbs == 0.0, "and takes no more crumbs")
	ok(sh._letter.held and sh._letter.raised and "ravens_post" in notes, "letter in hand"); ok(pl.get_node("Head/Camera/Interactor").focused == null, "no prompts behind it"); await act("put_away"); await secs(1.4); ok(not sh._letter.held and sh._rack.enabled and sh._letter.count() == 1, "goes to the rack")
	C.set_weather(C.find_weather(&"thunderstorm")); C.storm.skip(); ok(await wait_for(func(): return r.state == 0, 35.0), "leaves for a storm"); r._visit_in = 0.0; await secs(3); ok(r.state == 0, "stays away in one"); C.set_weather(C.weathers[0]); await secs(7)
	for i in 20:
		r._parcel = load("res://characters/raven_post.gd").next(r._gifts); r._gifts += 1; r._show_parcel(); use("RavenPerch","Tray"); await secs(.2); E.put_away_requested.emit(); await secs(1.0)
	await secs(4); ok(sh._shown.size() == 8 and sh._letter.count() == 8 and "shelf_full" in notes, "eight trinkets, eight letters (%d, %d)" % [sh._shown.size(), sh._letter.count()]); ok(sh._buttons == 5, "then buttons: %d" % sh._buttons); ok(sh._models.values().all(func(m): return not m.top_level and m.position.length() < .05), "all landed on the shelf")
	use("TrinketShelf"); await secs(1); var a: int = sh._index; await act("shape_next"); ok(sh._index != a and pl.state == 5, "browse"); await act("put_away"); await secs(1); ok(pl.state == 0, "step back")

func t_plant() -> void:
	C = root.get_node("Climate"); var p = N("MoodyPlant"); var can = p.find_child("WateringCan", true, false); var tr0: float = p.water; await look(p.to_global(Vector3(.2,0,1.0)), p.global_position + Vector3.UP*.4); use("MoodyPlant","CanUse"); await secs(1); ok(can.held, "can in hand"); Input.action_press("use_item"); await secs(2.5); ok(p.water > tr0 + .2, "watered %.2f to %.2f" % [tr0, p.water]); var f = can._flow; var w = can.get_node("%Water"); var t: float = w.lifetime; var v: Vector3 = w.global_basis * f.direction * (f.initial_velocity_min + f.initial_velocity_max) * .5; var land: Vector3 = w.global_position + v*t + f.gravity*t*t*.5; ok(land.distance_to(p.get_node("Waterable").global_position) < .05, "the water lands in the pot, off by %.3f" % land.distance_to(p.get_node("Waterable").global_position)); await secs(4); Input.action_release("use_item"); ok(p.water >= .95 and not p.is_healthy(), "can be overdone"); await secs(.4); ok(not can.is_pouring(), "stops")
	await look(Vector3(0,0,2), Vector3(0,0,3)); Input.action_press("use_item"); await secs(3); Input.action_release("use_item"); ok(said[-1] in can.FLOOR_LINES, "floor: " + said[-1]); await look(N("Fireplace").to_global(Vector3(0,0,1.5)), N("Fireplace").get_node("Waterable").global_position); await secs(.2); Input.action_press("use_item"); await secs(2.5); Input.action_release("use_item"); await secs(2.5); ok(not N("Fireplace").lit, "douses the fire"); await act("put_away"); await secs(1.2); ok(not can.held, "put back")
	p.water = .6; p.growth = .3; C.speed = 100; var days := 0.0
	for i in 40:
		await secs(1); p.water = clampf(p.water, .5, .8)
		if p.growth >= 1.0: break
	C.speed = 1; ok(p.growth >= 1.0 and "in_bloom" in notes, "blooms when treated well"); p.water = .1; var g: float = p.growth; await secs(3); ok(p._droop > .4 and p.growth == g, "droops, never dies")
	var c0: Color = p.petal_color
	for i in 3: await blow("ring", p._flower.global_position + Vector3(.2,0,.2)); await secs(1.5)
	ok(p.petal_color.g > c0.g and not p.petal_color.is_equal_approx(c0), "petals take the smoke's color")

func t_voices() -> void:
	var ts := get_nodes_in_group("talkers"); ok(ts.size() == 11, "eleven speakers, seven of them mice, found %d" % ts.size()); var bad := []; var moments := {}
	for t in ts:
		for l in t.character.lines:
			moments[str(l.topic)] = 1
			if l.text.length() > 150 or l.text.strip_edges() == "": bad.append(l.text)
		for topic in ["idle","chat"]:
			if t.character.about(topic).is_empty(): bad.append(str(t.character.title) + " lacks " + topic)
	ok(bad.is_empty(), "lines fit %s" % str(bad)); print("  topics: ", moments.keys()); var a = N("Skull/Talker"); var b = N("Toad/Talker"); await look(Vector3(1,0,1), N("Toad").global_position); a.say("One."); await secs(.1); b.say("Two."); await secs(.1); ok(b.talking and not a.talking, "one at a time"); ok(b.get_node("Label").visible, "text floats"); await secs(5); ok(not b.talking and not b.get_node("Label").visible, "and fades")
	await look(Vector3(1,0,-2), Vector3(1,1.5,-6)); b.say("Behind you."); ok("Behind you." in said[-1], "subtitle when out of view"); await secs(5); a._idle_in = 0.0; b._idle_in = 0.0
	for t in ts: t.quiet_seconds = 100.0
	ok(await wait_for(func(): return a.talking or b.talking, 3.0), "speaks unasked"); await secs(.1); ok(not (a.talking and b.talking), "but not both"); await secs(8); E.reading_changed.emit(true)
	for t in ts: t.quiet_seconds = 100.0; t._idle_in = 0.0
	await secs(3); ok(ts.all(func(t): return not t.talking), "quiet while the player reads"); E.reading_changed.emit(false)

func t_keep1() -> void:
	var p = N("MoodyPlant"); p.water = .77; p.growth = .66; p.fondness = .55; p.petal_color = Color(.1,.6,.3); N("Skull")._best = 7; N("Toad")._visits = 2; var sh = N("TrinketShelf"); var RP = load("res://characters/raven_post.gd"); E.trinket_taken.emit(RP.trinkets()[0], Vector3(0,1,-7)); E.letter_taken.emit(RP.letters()[0], Vector3(0,1,-7)); var r = N("RavenPerch"); r._gifts = 2; r.crumbs = .5; r._parcel = RP.letters()[1]; var c = N("Cat"); c._settle_at(get_nodes_in_group("cat_spots")[3]); c._move_in = 999.0; await secs(.2); Pr.save(); ok(FileAccess.file_exists("user://progress.cfg"), "saved")
func t_keep2() -> void:
	var p = N("MoodyPlant"); ok(absf(p.water-.77) < .02 and absf(p.growth-.66) < .02 and absf(p.fondness-.55) < .02 and absf(p.petal_color.g-.6) < .01, "plant kept"); ok(N("Skull")._best == 7 and "7" in N("Skull").get_node("%SlateText").text, "best score kept"); ok(N("Toad")._visits == 2, "toad remembers"); var sh = N("TrinketShelf"); ok(sh._shown.size() == 1 and sh._letter.count() == 1 and sh._rack.enabled, "shelf and rack kept"); var r = N("RavenPerch"); ok(r._gifts == 2 and absf(r.crumbs-.5) < .02 and r._parcel is LetterData and r._tray.enabled, "parcel still waits"); ok(N("Cat").global_position.distance_to(get_nodes_in_group("cat_spots")[3].global_position) < .05, "cat where it was")

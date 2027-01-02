extends "test11.gd"
# Fishing, the aquarium and the mirror.
var Lib
func rod() -> Node: return get_nodes_in_group("fishing_rod")[0]
func run() -> void:
	# a headless window cannot capture the mouse, so the button alone has to do
	if not "isolated" in OS.get_user_data_dir(): print("FAIL not isolated"); quit(); return
	main = load("res://main.tscn").instantiate(); var sub := GDScript.new(); sub.source_code = "extends Hands\nfunc _is_using() -> bool: return Input.is_action_pressed(\"use_item\") and not _leaning\n"; sub.reload(); var hn = main.get_node("Player/Head/Camera/Hands"); hn.set_script(sub); hn.tricks = main.get_node("Player/Head/Camera/Mouth"); root.add_child(main); Input.mouse_mode = 0
	Lib = load("res://fishing/catch_library.gd"); E = root.get_node("Events"); T = root.get_node("Trips"); K = root.get_node("Codex"); Pr = root.get_node("Progress"); pl = main.get_node("Player"); C = root.get_node("Climate"); C.speed = 0
	E.remarked.connect(func(x): said.append(x)); E.codex_entry_found.connect(func(e): notes.append(str(e.id)))
	await secs(.5); await call("t_" + OS.get_cmdline_user_args()[0]); print("FAILS ", fails); quit()
func face(yaw: float, pitch := -.1) -> void: pl.get_node("Head").rotation = Vector3(pitch, yaw, 0)
func hold(seconds: float) -> void: Input.action_press("use_item"); await secs(seconds); Input.action_release("use_item"); await secs(.1)
func t_rod() -> void:
	C = root.get_node("Climate"); C.speed = 0; var seen := []; K.moment_passed.connect(func(m): seen.append(str(m))); var r = rod(); var S = N("FishingSpot"); var landed := []; E.catch_landed.connect(func(d, _f): landed.append(str(d.id)))
	ok(Lib.all().size() == 39 and Lib.of_kind(2).size() == 12 and Lib.of_kind(1).size() == 7, "39 things may bite"); var ids := {}
	for d in Lib.all(): ids[d.id] = 1; if not d.scene or not d.title or not d.text: ok(false, "incomplete %s" % d.id)
	ok(ids.size() == 39, "ids are unique")
	pl.global_position = V3(0,.02,1.0); S.get_node("Interactable").interact(); await secs(2.0); ok(r.held, "in hand"); await hold(1.0); ok(r.stage == 0 and said[-1] in r.INDOOR_LINES, "no casting indoors: " + said[-1])
	pl.global_position = V3(1.0,.02,-7.4); face(PI); await secs(.4); await hold(1.0); ok(r.stage == 0 and said[-1] == r.WALL_LINE, "nor at the tower"); face(-.3); await hold(.1); ok(r.stage == 0, "a twitch is not a cast"); await hold(.9); ok(r.stage == 2 and K.holds(&"line_out"), "cast"); await secs(1.0); ok(r.out > .1, "the line runs out"); var far: Vector3 = r._hook; ok(far.z < -9.5 and r.portal.is_open, "beyond the railing %s" % far)
	await secs(4.0); ok(r.stage == 3 and r.out == 1.0 and r._hook.distance_to(r.portal.global_position) < .3 and r.portal.amount == 1.0, "in the portal"); ok(r._bite_in > 18 and r._bite_in <= 80, "a wait of %.0f s" % r._bite_in)
	await act("put_away"); await secs(1.6); ok(not r.held and r.stage == 3 and r.get_parent() == S.get_node("%RodHome"), "left in its holder, line out"); ok(S.get_node("Interactable").prompt == "Take the rod, the line is out", "the holder says so"); r._bite_in = .3; await secs(.6); ok(r.stage == 4 and K.holds(&"bite") and S.get_node("Interactable").prompt == "Something is on the line", "a bite"); await secs(20); ok(r.stage == 4 and str(r.caught.id) == "left_boot", "it waits, and the first is always the boot")
	S.get_node("Interactable").interact(); await secs(1.6); Input.action_press("use_item"); await secs(2.5); ok(r.stage == 5, "reeling"); Input.action_release("use_item"); await secs(.4); var half: float = r.out; await secs(3); ok(r.stage == 4 and r.out == half and half < .75 and r.caught != null, "letting go loses nothing %.2f" % half)
	await hold(5.0); ok(r.stage == 6 and "left boot" in said[-1] and r._model != null and "caught:left_boot" in seen and "caught_odd" in seen, "there it hangs: " + said[-1].replace("\n"," ")); await secs(.6); ok(r._model.global_position.distance_to(pl._camera.global_position) < 2.5 and pl._camera.is_position_in_frustum(r._model.global_position), "in plain view"); await secs(2); ok(r.stage == 6, "until it is dealt with"); await hold(.1); ok(r.stage == 0 and landed.is_empty() and r.caught == null, "back it goes"); await secs(3); ok(r.find_children("*","Node3D",false,false).all(func(n): return not "Boot" in str(n.name)), "and is gone")
	# walking in, sitting down
	await hold(.9); await secs(5); pl.global_position = V3(0,.02,-3.0); await secs(2); ok(not r.held and r.stage == 3 and r.LEFT_LINE in said, "going indoors leaves the rod outside"); pl.global_position = V3(1.0,.02,-7.4); S.get_node("Interactable").interact(); await secs(1.5); N("RockingChair").find_children("*","Interactable",true,false)[0].interact(); await secs(2); ok(pl.state == 2 and r.held, "sitting with it"); var t: float = r._bite_in; await secs(1.0); ok(absf(t - r._bite_in - 1.6) < .15, "the calm are luckier"); face(0); r.bite(); await hold(7.2); ok(r.stage == 6, "reeled in from the chair")
	await hold(.1); await secs(.3); await hold(.9); ok(r.stage in [2,3], "and cast from it"); r.bite(); await hold(7.2); ok(r.stage == 6, "again"); await act("put_away"); await secs(1.5); ok(r.stage == 0 and r._model == null and not r.held, "putting the rod away deals with the catch"); ok(int(Pr.recall("fishless", 0)) == r._fishless, "patience is remembered")
func t_catches() -> void:
	ok(str(Lib.next(0).id) == "left_boot", "boot first"); Pr.discover("catch/left_boot"); var kinds := [0,0,0,0]; var last := []; var close := false; var dry := 0; var worst := 0
	for n in 3000:
		var d = Lib.next(dry); kinds[d.kind] += 1; dry = 0 if d.kind == 2 else dry+1; worst = maxi(worst, dry)
		if d.kind == 0: close = close or d in last.slice(-6); last.append(d)
	ok(kinds[2] > 550 and kinds[2] < 850, "rarely fish: %d of 3000" % kinds[2]); ok(worst <= 8, "but at the latest after 8 others"); ok(not close, "odd things take turns"); ok(kinds[1] > 200 and not kinds.has(3), "keepsakes %d" % kinds[1])
	for d in Lib.of_kind(1): Pr.discover(d.progress_id())
	var again := false
	for n in 300: again = again or Lib.next(0).kind == 1
	ok(not again, "each keepsake once"); C = root.get_node("Climate"); C.speed = 0; var got := func() -> Dictionary:
		var h := {}
		for n in 400: var f := str(Lib.next_fish().id); h[f] = h.get(f,0)+1
		return h
	await at_time("day"); var h: Dictionary = got.call(); ok(h.size() == 5 and h.has("goldfish"), "an ordinary day: %s" % [h.keys()]); await at_time("night"); h = got.call(); ok(h.has("moonfish") and h.moonfish > 90, "the moon, at night"); await at_time("day","thunderstorm"); ok(got.call().has("storm_eel"), "eel in a storm"); await at_time("day","snowfall"); ok(got.call().has("frost_char"), "char in the snow"); await at_time("day","mist"); ok(got.call().has("mist_ray"), "ray in the mist"); await at_time("night","aurora"); ok(got.call().has("star_sprat"), "sprats under strange skies"); await at_time("sunset"); ok(got.call().has("ember_koi"), "koi at sunset")
	T.begin(T.all.filter(func(t): return t.id == &"prism_tabs")[0]); T._elapsed = 60.0; await secs(6); T._elapsed = 60.0; await secs(3); ok(T.amount(&"geometry") > .3 and got.call().has("impossible_fish"), "the impossible one while things have corners %.2f" % T.amount(&"geometry")); await at_time("day"); E.sober_requested.emit(); await secs(3); ok(not got.call().has("impossible_fish"), "and not after")
	for n in 3: Pr.add_to_count("fish/goldfish")
	h = got.call(); ok(not Lib.find(&"goldfish").is_wanted() and h.get("goldfish",0) < 30, "three goldfish are enough")
func t_keepsakes() -> void:
	var seen := []; root.get_node("Codex").moment_passed.connect(func(m): seen.append(str(m))); var all := get_nodes_in_group("keepsakes"); ok(all.size() == 7 and all.all(func(n): return not n.visible), "seven places, nothing there yet")
	for n in all: E.catch_landed.emit(n.data, V3(2.5,1.5,-9))
	await process_frame; ok(all.all(func(n): return n.visible and Pr.has(n.data.progress_id())), "on their way, and remembered at once"); var rests := {}; await secs(1.7); ok(all.any(func(n): return n.global_position.distance_to(V3(0,1.9,-5.6)) < 1.6), "through the arch"); await secs(2.2)
	var made = load("res://fishing/keepsakes.tscn").instantiate(); for n in all: ok(n.transform.is_equal_approx(made.get_node(str(n.name)).transform) and not n.top_level, "%s is in its place" % n.name)
	ok("keepsakes_all" in seen and seen.count("keepsake") == 7, "all seven"); for n in all: root.get_node("Progress").forget(n.data.progress_id()); n.hide()
	main.get_node("DebugMenu").press("Add all fishing collectibles"); await secs(.3); ok(all.all(func(n): return n.visible and not n.data.is_wanted() and (not n.fitting or n.fitting.visible)), "F1 adds all of them"); var many: int = seen.count("keepsake")
	E.catch_landed.emit(all[0].data, Vector3.ZERO); await secs(.3); ok(seen.count("keepsake") == many, "no second one"); var v = main.find_children("*","Weathervane",true,false)[0]; C = root.get_node("Climate"); await at_time("day","blizzard"); await secs(8); var w = root.get_node("Wind").at(v.global_position); var at: Vector3 = -v.turning.global_basis.z; ok(Vector2(at.x,at.z).normalized().dot(-Vector2(w.x,w.z).normalized()) > .5, "the vane faces the wind")
	again_visible()
func again_visible() -> void:
	var made = load("res://fishing/keepsakes.tscn").instantiate(); root.add_child(made); ok(made.get_children().filter(func(n): return n.has_method("_drift_in")).all(func(n): return n.visible), "still there on the next visit"); made.queue_free()

func t_globe() -> void:
	var g = N("Aquarium"); ok(g.fish.is_empty() and not K.holds(&"fish"), "empty at first"); var seen := []; K.moment_passed.connect(func(m): seen.append(str(m))); pl.global_position = V3(-1.6,.02,.3); g.get_node("Interactable").interact(); await secs(1.2); ok(pl.state == 5 and "Water" in g.EMPTY_TEXT, "leans in"); await act("shape_next"); await act("use_item"); ok("glass_tapped" in seen, "tapping an empty globe is allowed"); await act("put_away"); await secs(1.2)
	E.catch_landed.emit(Lib.find(&"goldfish"), V3(1.5,1.6,-9)); await process_frame; ok(Pr.count("fish/goldfish") == 1 and K.holds(&"fish"), "counted while still in the air"); await secs(4.2); ok(g.fish.size() == 1, "in it goes")
	for d in Lib.of_kind(2): for n in d.most: if d.id != &"goldfish" or n > 0: g._add(d, V3(0,.1,0)); Pr.add_to_count(d.count_key())
	var full: int = Lib.of_kind(2).reduce(func(sum, d): return sum+d.most, 0); ok(g.fish.size() == full and full == 24, "%d fish when full" % g.fish.size()); var bad := []; var inside := 0; var spread := 0.0
	for i in 240:
		await secs(.12)
		for f in g.fish:
			if f.position.length() > .47 or f.position.y > .26: bad.append([f.data.id, f.position])
			if f.position.y < f.TOWER_TOP and Vector2(f.position.x-f.TOWER.x, f.position.z-f.TOWER.z).length() < .055: inside += 1
			spread = maxf(spread, f.position.distance_to(g.fish[0].position))
	ok(bad.is_empty(), "nobody leaves the water %s" % [bad.slice(0,3)]); ok(inside < 60, "nor swims through the tower (%d of %d)" % [inside, 240*full]); ok(spread > .4, "they use the room")
	g.get_node("Interactable").interact(); await secs(1.2); var first: int = g._index; await act("shape_next"); await wait_for(func(): return g._index != first and g._chosen().position.distance_to(g._chosen().called_to) < .16, 14.0); ok(g._index != first and g._chosen().position.distance_to(g._chosen().called_to) < .16, "the chosen one comes to the glass"); await act("use_item"); await secs(.2); ok(g.fish.any(func(f): return f._velocity.length() > .2), "a tap scatters them"); await act("put_away"); await secs(1.2)
	E.note_played.emit(1, V3(-1,1,0)); await secs(3); var near := 0
	for f in g.fish: if f.called_to.is_finite(): near += 1
	ok(near == full, "the lute gathers them"); await secs(2); ok(not g.fish[0].called_to.is_finite(), "for a while")
	E.bumped.emit(g.get_node("Body"), g.global_position, V3(2,0,0)); await secs(.3); ok(g._slosh > .1, "a bump sloshes"); await secs(16); ok(g._slosh < .01, "and settles"); var again = load("res://props/aquarium.tscn").instantiate(); root.add_child(again); ok(again.fish.size() == full, "all back on the next visit"); again.queue_free()
# What each kind does differently
func t_habits() -> void:
	C = root.get_node("Climate"); C.speed = 0; var g = N("Aquarium"); await at_time("day"); var by := {}
	for d in Lib.of_kind(2):
		ok(d.walks or d.habit != null, "%s has a habit" % d.id)
		for n in d.most: g._add(d, V3(randf()*.3-.15,.05,randf()*.3-.15))
	for f in g.fish: by[str(f.data.id)] = by.get(str(f.data.id), []) + [f]
	await secs(14); var moon = by.moonfish[0]; ok(moon.glow < .2, "the moon dozes by day %.2f" % moon.glow); await at_time("night"); await secs(9); ok(moon.glow > .8, "and shines at night %.2f" % moon.glow)
	var far := 0.0; for f in by.puddle_minnow: far = maxf(far, f.position.distance_to(by.puddle_minnow[0].position))
	ok(far < .32, "a school keeps together %.2f" % far); far = 0.0; for n in range(1,5): far = maxf(far, by.star_sprat[n].position.distance_to(by.star_sprat[n]._inside(by.star_sprat[n].habit.idea())))
	ok(far < .22, "sprats keep to their figure %.2f" % far); ok(by.star_sprat.slice(1).any(func(f): return f.habit._thread.visible), "with lines between them")
	var school = by.puddle_minnow[0].habit; school._until = 0.0; await secs(.6); ok(school._hunt > 0 and school._prey.length() > by.puddle_minnow[0].length()*1.7, "they chase somebody larger"); ok(school._prey.chased > 0, "who hurries")
	K.set_state(&"fire_lit", false); await secs(4); var dim: float = by.ember_koi[0].glow; K.set_state(&"fire_lit", true); await secs(4); ok(by.ember_koi[0].glow > dim+.4, "the koi follows the hearth %.2f %.2f" % [dim, by.ember_koi[0].glow])
	var eel = by.storm_eel[0]; var rest: float = eel.glow; E.lightning_flashed.emit(V3(0,0,-1), 1.0); await secs(.4); ok(eel.glow > rest+.3, "lightning in the eel %.2f %.2f" % [rest, eel.glow]); await secs(2.5); ok(eel.glow < rest+.1, "that fades")
	var odd = by.impossible_fish[0]; var side: float = odd.habit._side; await wait_for(func(): return odd.habit._side > side, 12.0); ok(odd.habit._side > side, "another front")
	var gold = by.goldfish[0]; await wait_for(func(): return gold.haste == 0.0, 9.0); ok(gold.haste == 0.0, "the goldfish forgets"); await wait_for(func(): return gold.haste > 1, 4.0); ok(gold.haste > 1, "and sets off again")
	var puff = by.pufferfish[0]; var crab = by.hermit_crab[0]; ok(puff.puffed < .1 and not crab.is_hiding() and crab._landed, "at ease"); var place: Vector3 = crab.position
	g._on_tapped(); await secs(.8); ok(puff.puffed > .8, "a tap puffs it up %.2f" % puff.puffed); ok(crab.is_hiding(), "and nobody is home in the teacup"); await secs(16); ok(puff.puffed < .1 and not crab.is_hiding(), "it passes")
	var worst := 0.0; var walked := 0.0; var into := 0
	for i in 200:
		await secs(.1); walked += crab.position.distance_to(place); place = crab.position; worst = maxf(worst, absf(crab.position.y-crab.height(crab.position.x, crab.position.z))); if crab.position.length() > .46: into += 1
	ok(worst < .001 and into == 0, "the crab stays on the sand"); ok(walked > .03, "and walks %.2f m" % walked); var where := {}; var still := 0.0; crab.set_process(false)
	for i in 24000:
		place = crab.position; crab._process(.05); still = 0.0 if crab.position.distance_to(place) > .00005 else still+.05; worst = maxf(worst, still); where[Vector2i(int((crab.position.x+.5)*8), int((crab.position.z+.5)*8))] = 1
	ok(worst < 12.0, "never stuck for long %.1f s" % worst); ok(where.size() > 8, "it gets around: %d places" % where.size()); crab.set_process(true)
	var sand: PackedVector3Array = g.get_node("%Water/Bed").mesh.get_faces(); var off := 0.0
	for x in [-.2,-.1,.04]: for z in [.08,.20]:
		var top := -9.0
		for i in range(0, sand.size(), 3): var hit = Geometry3D.ray_intersects_triangle(V3(x,.2,z), Vector3.DOWN, sand[i], sand[i+1], sand[i+2]); if hit != null: top = maxf(top, hit.y)
		off = maxf(off, absf(top-crab.height(x,z)))
	ok(off < .006, "the script knows the sand of the model %.4f" % off)
func t_fill() -> void:
	var g = N("Aquarium"); var most := 0; Pr.add_to_count("fish/goldfish"); g._add(Lib.find(&"goldfish"), V3(0,.1,0))
	for d in Lib.of_kind(2): most += d.most
	main.get_node("DebugMenu").press("Add all fish"); await secs(1.0); ok(g.fish.size() == most, "all %d fish, those already there included" % most); ok(Lib.of_kind(2).all(func(d): return Pr.count(d.count_key()) == d.most), "and counted"); ok(K.holds(&"fish"), "the cat knows")
	main.get_node("DebugMenu").press("Add all fish"); await secs(.3); ok(g.fish.size() == most, "never more than fit")
func t_mirror() -> void:
	var m = N("Mirror"); var cam = pl._camera; var h = pl.get_node("Head"); var g = m.get_node("%Glass"); pl.set_physics_process(false); pl.set_process(false); var worst := 0.0; var frame: Transform3D = g.global_transform.orthonormalized(); var tried := 0
	for eye in [V3(0,.5,1.5),V3(.8,.4,2.5),V3(-.9,-.6,1.0),V3(.2,.5,4)]:
		h.global_position = frame * eye; h.look_at(g.global_position); await process_frame; await process_frame; ok(m.watched and m._view.render_target_update_mode == 4, "drawn when looked at from %s" % eye)
		for p in [V3(0,0,3),V3(.5,.8,2),V3(-.6,-.4,4),V3(.3,-.9,1.2)]:
			var behind := Vector3(p.x,p.y,-p.z); var t: float = eye.z/(eye.z-behind.z); var hit: Vector3 = eye.lerp(behind,t); var seen: Vector2 = m._eye.unproject_position(frame*p)/Vector2(m._view.size); var want := Vector2(.5-hit.x/m.GLASS.x, .5-hit.y/m.GLASS.y); worst = maxf(worst, seen.distance_to(want)); tried += 1
	ok(worst < .002, "everything is where a mirror would show it, %d places, off by %.5f" % [tried, worst])
	# as large as the glass appears, and nothing while it is hidden
	var sizes := []
	for away in [.8, 2.0, 4.0, 7.5]: h.global_position = frame*V3(0,.5,away); h.look_at(g.global_position); await process_frame; await process_frame; sizes.append(m._size)
	ok(sizes[0] == 5 and sizes[0] >= sizes[1] and sizes[1] > sizes[2] and sizes[2] > sizes[3] and sizes[3] == 0, "smaller from further away %s" % [sizes]); ok(m._view.size.x * 87 == m._view.size.y * 40, "in the glass's own proportions"); h.global_position = frame*V3(0,.5,2.5); h.look_at(g.global_position)
	var screen := StaticBody3D.new(); var cs := CollisionShape3D.new(); cs.shape = BoxShape3D.new(); cs.shape.size = V3(3,3,.1); screen.add_child(cs); screen.name = "Glasswork"; root.add_child(screen); screen.global_transform = frame*Transform3D(Basis(), V3(0,0,1.2)); await secs(.1); ok(m.watched, "one can look through the aquarium"); screen.name = "Shell"; await secs(.1); ok(not m.watched and m._view.render_target_update_mode == 0 and not pl.get_node("Reflection").watched, "nothing is drawn behind a wall"); screen.global_position += frame.basis*V3(1.85,0,0); await secs(.1); ok(m.watched, "a strip of it is enough"); screen.free(); await secs(.1); ok(m.watched, "back at once")
	h.global_position = frame*V3(0,.5,2); h.look_at(frame*V3(0,.5,6)); await process_frame; await process_frame; ok(not m.watched and m._view.render_target_update_mode == 0, "off behind one's back"); h.global_position = frame*V3(0,.5,-1); h.look_at(g.global_position); await process_frame; await process_frame; ok(not m.watched, "off from behind")
	h.global_position = frame*V3(0,.5,2); h.look_at(g.global_position); cam.cull_mask = 0; await process_frame; await process_frame; ok(not m.watched, "off while elsewhere"); cam.cull_mask = 1048543; ok(cam.cull_mask & 32 == 0 and cam.cull_mask & 64 != 0 and m._eye.cull_mask & 32 != 0 and m._eye.cull_mask & 64 == 0, "each eye sees its own")
	var r = pl.get_node("Reflection"); ok(r.find_children("*","MeshInstance3D",true,false).all(func(n): return n.layers == 32) and r.find_children("*","MeshInstance3D",true,false).size() > 0, "the reflection is only in the mirror"); var bare := []
	for q in [pl.get_node("Head/Camera/Wand"), pl.get_node("Head/Camera/Grimoire")] + main.find_children("*","HeldItem",true,false):
		for n in q.find_children("*","MeshInstance3D",true,false): if str(n.name) in ["Skin","Sleeve","Cuff"] and n.layers != 64: bare.append(str(n.get_path()).right(60))
	ok(bare.is_empty(), "no loose hands in the mirror %s" % [bare.slice(0,3)]); await secs(.3); ok(pl.get_node("Head/Camera/Interactor") != null and m._use.prompt == m._prompt, "a prompt at first")
	pl.set_physics_process(true); pl.set_process(true); var at: Vector3 = m.to_global(V3(0,0,1.3)); pl.global_position = Vector3(at.x,.02,at.z); await process_frame; h.look_at(g.global_position+Vector3.UP*.3); await secs(.5); ok(pl._camera.get_node("Interactor").focused == m._use, "in reach"); await secs(2.6); ok(m._use.prompt == "" and main.get_node("Hud")._prompt.modulate.a < .05, "which then clears the view"); h.rotation.y += PI; await secs(.4); ok(m._use.prompt == m._prompt, "and is back the next time")
func t_reflect() -> void:
	var m = N("Mirror"); var r = pl.get_node("Reflection"); var talk = m._talker; ok(talk.character.lines.size() >= 65, "%d lines" % talk.character.lines.size()); var rude := 0; var twice := false; var before := false; var insults := []; K.moment_passed.connect(func(x): if x == &"mirror_insult": insults.append(1)); for n in 1200: m._on_addressed(); rude += int(m._was_rude); twice = twice or (before and m._was_rude); before = m._was_rude
	ok(rude > 170 and rude < 310, "%d insults in 1200" % rude); ok(not twice and insults.size() == rude, "never two in a row, each noticed"); talk.hush(); var short := []
	for l in talk.character.lines: if l.text.length() > 110: short.append(l.text)
	ok(short.is_empty(), "nobody goes on for too long %s" % [short])
	var f = r.figure(); var mo = r.motion(); var sk: Skeleton3D = f.skeleton; 
	var where_ := func(b: String) -> Vector3: return sk.global_transform * sk.get_bone_global_pose(sk.find_bone(b)).origin
	var up := func(b: String) -> float: return where_.call(b).y - pl.global_position.y
	pl.global_position = V3(0,.02,1); face(.4); await secs(1.5); var eyes: Vector3 = pl.head_position(); ok(not f.visible, "asleep while nobody looks"); m.set_process(false); r.watched = true; await secs(1.5); ok(r._eyes_at.distance_to(eyes) < .02 and absf(angle_difference(r._yaw, pl._head.global_rotation.y)) < .02, "copies head and eyes")
	ok(absf(up.call("foot.l")-sk.get_bone_global_rest(sk.find_bone("foot.l")).origin.y) < .04 and absf(up.call("eye.l")-1.6) < .06, "stands on the floor, eye to eye %.2f %.2f" % [up.call("foot.l"), up.call("eye.l")]); ok(f.find_children("*","MeshInstance3D",true,false).filter(func(n): return n.is_visible_in_tree()).size() == 6, "dressed, in six pieces"); ok(absf(angle_difference(f.global_rotation.y, r._body_yaw)) < .02, "faces the same way")
	pl._head.rotation.y = 1.9; await secs(.12); ok(absf(angle_difference(r._yaw, pl._head.global_rotation.y)) < .05, "at once"); face(0.0); await secs(1); E.buzz_added.emit(&"beer", .9); await secs(3); pl._head.rotation.y = 1.0; await secs(.12); ok(absf(angle_difference(r._yaw, pl._head.global_rotation.y)) > .25, "late when drunk"); E.sober_requested.emit(); await secs(3); pl._head.rotation.y = 0.0; await secs(.15); ok(absf(angle_difference(r._yaw, pl._head.global_rotation.y)) < .05, "prompt when sober")
	N("PipeStand").get_node("PipeSpot").interact(); await secs(1.5); var item = pl.get_node("Head/Camera/Hands").home.item; var bowl = r._held._twins[r._held._originals.find(item.get_node("Bowl"))]; ok(where_.call("Index_Proximal.r").distance_to(bowl.global_position) < .12, "holds what is held, off by %.3f" % where_.call("Index_Proximal.r").distance_to(bowl.global_position)); ok(bowl.layers == 32 and item.get_node("Bowl").layers == 64, "the real one is only for the player")
	item.set_process(false); item.lift = 1.0; await secs(1.0); var stem = r._held._twins[r._held._originals.find(item.get_node("Stem"))]; ok(stem.global_position.distance_to(r.lips_at) < .16, "smokes with the mouth, off by %.3f" % stem.global_position.distance_to(r.lips_at)); item.set_process(true); await act("put_away"); await secs(1.5); ok(item.get_node("Bowl").layers == 1 and r._held._twins.is_empty(), "and lets go")
	var w = pl.get_node("Head/Camera/Wand"); E.spell_requested.emit(w.GUST, N("Fireplace"), func(): pass); await secs(.8); ok(mo._held_weight[1] > .9 and mo.held.is_casting() and r._casting.visible, "casts along"); await secs(3.5); ok(mo._held_weight[1] == 0.0, "and puts it away")
	pl.velocity = V3(0,0,-2); Input.action_press("move_forward"); await secs(.6); ok(mo._speed > .8 and mo._going.z > 0, "walks"); Input.action_release("move_forward"); Input.action_press("move_back"); await secs(.8); ok(mo._speed > .8 and mo._going.z < 0, "and backwards"); Input.action_release("move_back"); await secs(1.0); ok(mo._speed < .1 and mo.feet[0].way < 0 and mo.feet[1].way < 0, "and stops on both feet")
	Input.action_press("crouch"); await secs(1); ok(up.call("eye.l") < 1.35 and absf(up.call("foot.l")-sk.get_bone_global_rest(sk.find_bone("foot.l")).origin.y) < .05, "crouches with its feet on the floor %.2f %.2f" % [up.call("eye.l"), up.call("foot.l")]); Input.action_release("crouch"); await secs(1)
	N("Armchair").get_node("Interactable").interact(); await secs(2.4); ok(mo.posture == 1 and where_.call("hips").distance_to(N("Armchair").to_global(V3(0,.5,.12))) < .2, "sits %s" % N("Armchair").to_local(where_.call("hips"))); await act("jump"); await secs(1.4); ok(mo.posture == 0, "stands"); N("Hammock").get_node("Interactable").interact(); await secs(2.6); ok(mo.posture == 3 and where_.call("foot.l").y > .6 and where_.call("hips").y > .5, "lies in the hammock %.2f %.2f" % [where_.call("hips").y, where_.call("foot.l").y]); await act("jump"); await secs(1.6)
	var by := func(id: String, s: float) -> void: T.begin(T.all.filter(func(t): return str(t.id) == id)[0]); T._elapsed = s; await secs(2.0)
	await by.call("wisecaps", 60.0); T.make_small(); await secs(4.0); ok(pl.size < .1 and absf(up.call("eye.l") - pl._head.position.y) < .012, "as small as the player: %.2f, eyes at %.3f and %.3f" % [pl.size, up.call("eye.l"), pl._head.position.y]); pl._head.rotation.x = .3; await secs(.4); ok(absf(r._pitch - .3) < .05 and mo.look.y < -.2, "and looks where the player looks"); pl._head.rotation.x = 0.0
	N("Armchair").get_node("Interactable").interact(); await secs(2.8); ok(mo.posture == 2 and N("Armchair").to_local(where_.call("hips")).y > .4 and N("Armchair").to_local(where_.call("hips")).y < .62, "tiny on the cushion of the armchair %s" % N("Armchair").to_local(where_.call("hips"))); await act("jump"); await secs(1.6); E.sober_requested.emit(); await secs(4)
	await by.call("star_tincture", 80.0); ok(float(f.eyes.get_shader_parameter("glow")) > .5, "a night sky"); E.sober_requested.emit(); await secs(4)
	await by.call("toad_venom", 14.0); ok(f.third_eye > .02 and mo.cheer > .1 and f.cloth.get_shader_parameter("toad") > .1, "something else comes through"); T._finish(); await secs(1.5); ok(f.third_eye < .01 and mo.cheer < .01 and f.cloth.get_shader_parameter("toad") < .01, "and is gone"); m.set_process(true)
	await by.call("prism_tabs", 80.0); var a: Vector3 = m.to_global(V3(0,1.6,1.5)); pl.global_position = Vector3(a.x,.02,a.z); pl._head.look_at(m.to_global(V3(0,1.4,0))); await secs(.3); ok(m._material.get_shader_parameter("facets") > .3, "the glass has corners"); E.sober_requested.emit(); await secs(4); ok(m._material.get_shader_parameter("facets") < .01, "and none sober"); pl.respawn(); await secs(.3); ok(r._eyes_at.distance_to(pl.head_position()) < .1, "keeps up with a reset")

func t_arms() -> void:
	# the arms before the player's eyes are those of the wizard in the mirror, and hold what he holds
	var WF = load("res://player/wizard/wizard_figure.gd"); var arms := get_nodes_in_group("own_arms").filter(func(q): return "forearm" in q); ok(arms.size() >= 13, "%d arms" % arms.size()); var bad := []
	for a in arms: for n in a.find_children("*","MeshInstance3D",true,false): if n.layers != 64 or n.material_override != WF.own_cloth(): bad.append(a.get_path())
	ok(bad.is_empty(), "same skin, seen by the player only %s" % [bad]); var r = pl.get_node("Reflection"); ok(r.figure().cloth == WF.own_cloth(), "one change of clothes reaches both")
	# in the mirror the cup stays in the hand and at the lips, however empty
	var m = N("Mirror"); m.set_process(false); r.watched = true; pl.global_position = V3(0,.02,1); var mo = r.motion()
	var cup = N("Kitchen")._cup; cup.tea = N("Kitchen").teas[0]; cup.fill = 1.0; E.item_requested.emit(N("Kitchen").get_node("%CupHome")); await secs(2.0); cup.set_process(false)
	for f in [1.0,.6,.2,0.0]:
		cup.fill = f; cup.lift = 1.0; await secs(.8); var at: Transform3D = r._held.global_transform; var rim: float = 9.0; for k in 24: rim = minf(rim, (at * V3(.05*sin(k*TAU/24),.09,.05*cos(k*TAU/24))).distance_to(r.lips_at))
		ok(rim < .04 and mo.short[1] < .01 and rad_to_deg(mo.strain[1]) < 60, "a sip at %.1f: lips %.3f, hand %.3f, wrist %.0f" % [f, rim, mo.short[1], rad_to_deg(mo.strain[1])])
	cup.set_process(true); m.set_process(true)
	# the petting arm keeps its length, lies on what it strokes, and its shoulder only leans in
	var hand = main.find_children("*","Node3D",true,false).filter(func(n): return n.get_script() and n.get_script().get_global_name() == &"PettingHand")[0]; var cam: Transform3D = pl._camera.global_transform
	for d in [.45,.9]:
		hand.show(); hand.rest_on(cam * V3(0,-.3,-d), Vector3.UP, cam); var arm = hand.get_node("%Arm"); var b: Basis = arm.global_basis.orthonormalized(); var end: Vector3 = arm.wrist() + b * (arm.forearm.normalized() * arm.FOREARM + arm._upper * arm.UPPER_ARM) * arm.size
		var leans: float = end.distance_to(cam * (arm.SHOULDER * V3(-1,1,1))); ok(not arm.is_reaching() and leans < hand.LEANS_IN + .02, "petting at %.2f: the shoulder leans in by %.3f" % [d, leans])
	hand.hide()
func t_wardrobe() -> void:
	var w = N("Wardrobe"); var WG = load("res://player/wizard/wizard_clothing.gd"); var WF = load("res://player/wizard/wizard_figure.gd"); var seen := []; K.moment_passed.connect(func(m): seen.append(str(m))); await secs(.2)
	var dye := func(m, n: String) -> Color: return m.get_shader_parameter("colors")[WF._index_of(StringName(n))]
	ok(w._open == 0.0 and not w._nobody.visible, "shut"); var first := true
	for i in WF.DYES.size(): if not (WF.own_cloth().get_shader_parameter("colors")[i] as Color).is_equal_approx(Color(WF.DYES[i][1])): first = false; print("differs ", WF.DYES[i][0])
	ok(first and WF.worn == &"Panel", "the first of everything is the approved outfit")
	var ids := {}; for g in WG.all():
		ids[g.id] = 1; ok(g.title != "" and g.text != "" and (g.part != &"" or not g.dyes.is_empty()), "%s is something" % g.id); for d in g.dyes: ok(WF.DYES.any(func(q): return q[0] == String(d)), "%s is a dye" % d)
	ok(ids.size() == WG.all().size() and range(7).all(func(s): return WG.of_slot(s).size() >= 4), "%d pieces, ids unique" % ids.size())
	for g in WG.all(): if g.part: ok(w._nobody._parts.has({0:"Robe_%s",4:"Trinket_%s",6:"Boots_%s"}[g.slot] % g.part), "%s is there" % g.part)
	# opening, going through, wearing
	w.get_node("Interactable").interact(); await secs(1.8); ok(w._lean.active and w._open > 1.5 and w._nobody.visible, "open"); ok(w.piece == 0 and w.chosen[0] == 0, "begins with what is worn"); ok(w.PIECES.size() == WG.Slot.size() and w.PIECES.has("Pants"), "plain words")
	ok(not w._nobody._parts["Eyes"].visible and w._nobody.cloth.get_shader_parameter("nature")[20].w < 0.0 and w._nobody._head.get_shader_parameter("nature")[19].w < 0.0, "nobody in it")
	# whatever is shown keeps clear of the open doors, however it is turned
	var widest := 0.0; var tall := 0.0; var gone := [19,20,21,25,26,28]
	for robe in WG.of_slot(0):
		w._nobody.robe = robe.part; var far := 0.0
		for n in w._nobody._parts:
			var part: MeshInstance3D = w._nobody._parts[n]; if not part.visible: continue
			for i in part.mesh.get_surface_count():
				var arr: Array = part.mesh.surface_get_arrays(i); for v in arr[0].size(): if not roundi(arr[Mesh.ARRAY_COLOR][v].a*255.0/8.0) in gone or not (n == "Body" or n.begins_with("Robe")): far = maxf(far, Vector2(arr[0][v].x, arr[0][v].z).length()); tall = maxf(tall, arr[0][v].y)
		print("REACH %s %.3f" % [robe.part, far*w.SHOWN_SCALE]); widest = maxf(widest, far*w.SHOWN_SCALE)
	ok(widest > .1 and widest < .337, "a full turn touches nothing, %.3f of .337, %.2f tall" % [widest, tall*w.SHOWN_SCALE]); w._nobody.robe = &"Panel"
	var L = main.get_node("Hud/LeanRows"); ok(L.visible and L.text_of(0) == w.worn[0].title and L.text_of(6) == w.worn[6].title, "seven rows"); await act("move_right"); ok(w.looked_at().id == &"the_coat" and w._nobody.robe == &"Coat" and WF.worn == &"Panel", "looking is not wearing"); await act("use_item"); ok(WF.worn == &"Coat", "worn"); ok("dressed" in seen, "noticed")
	var arms := get_nodes_in_group("own_arms").filter(func(q): return "forearm" in q); ok(arms.size() > 8 and arms.all(func(a): return a._model.find_children("Sleeve_Coat","MeshInstance3D",true,false)[0].visible and not a._model.find_children("Sleeve_Panel","MeshInstance3D",true,false)[0].visible), "on all %d of the own arms" % arms.size())
	await act("move_back"); await act("shape_previous"); ok(w.piece == 1 and w.looked_at().id == &"midnight", "the next piece"); var blue: Color = w.looked_at().dyes[&"robe"]; await act("use_item"); ok(dye.call(WF.own_cloth(), "robe").is_equal_approx(blue) and dye.call(pl.get_node("Reflection").figure().cloth, "robe").is_equal_approx(blue), "the color on arms and mirror")
	await act("move_back"); await act("shape_next"); ok(w.chosen[2] == WG.of_slot(2).size()-1, "around the end"); await act("move_forward"); ok(w.piece == 1 and w.chosen[2] == WG.of_slot(2).size()-1 and w.worn[2] == WG.of_slot(2)[0], "tried on, and it stays on")
	await act("move_forward"); await act("move_forward"); ok(w.piece == 6, "around the pieces"); await act("move_right"); await act("use_item"); ok(w.worn[2] == WG.of_slot(2)[-1] and w.worn[6] == WG.of_slot(6)[1], "one click wears all of it"); await act("move_right")
	w._lean.leave(); await secs(2.0); ok(w.worn[6] == WG.of_slot(6)[1] and not L.visible, "what was only tried on stays behind"); w.get_node("Interactable").interact(); await secs(1.8); ok(w.chosen[6] == 1, "and begins with what is worn again")
	w._lean.leave(); await secs(2.0); ok(w._open == 0.0 and not w._nobody.visible, "shut again")
	for i in 4: w.piece = 0; w.chosen[0] = i; w._wear()
	ok("every_robe" in seen, "all four worn"); Pr.save(); var kept: Dictionary = Pr.recall("clothes", {}); ok(str(kept.get(1)) == "midnight" and str(kept.get(0)) == "night_mantle" and kept.size() == 7, "kept: %s" % str(kept))
	w.worn.clear(); w.chosen.clear(); WF.wear_own(WG.worn_from({}), self); w._recall(); ok(WF.worn == &"Night" and dye.call(WF.own_cloth(), "robe").is_equal_approx(blue), "put on again at the start"); ok(WG.worn_from({0: "midnight", 5: 3, "x": 1}).size() == 7, "nonsense becomes what one starts with")
	for data in load("res://fishing/catch_library.gd").all(): ok(data.kind < 3, "%s has a place to go" % data.id)

func moments() -> Array: var seen := []; K.moment_passed.connect(func(m): seen.append(str(m))); return seen
func t_jar() -> void:
	var seen := moments(); var j = N("JarUniverse"); var texts := []; E.lean_described.connect(func(t): texts.append(t)); ok(j.stars == 0 and j.level == 0, "a universe nobody has touched"); pl.global_position = V3(2.4,.02,2.0); await secs(.3)
	j.get_node("Interactable").interact(); await secs(1.5); ok(j._lean.active and texts[-1] == j.TEXTS[0], "leaning in"); j.tap(); ok(j.stars == 1 and "star_made" in seen and texts[-1] in j.STAR_LINES, "a tap makes a star"); await secs(.2); ok(j._glass.get_shader_parameter("born") == 1, "which can be seen")
	ok(not j._system.visible and not j._world.visible, "only a galaxy"); j._go(1); await secs(3); ok(j._system.visible and not j._world.visible and j._system.get_child_count() == j.ORBITS.size() + 2, "a sun with its planets"); ok(absf(j._depth - 1) < .02 and texts[-1] == j.TEXTS[1], "down to a sun"); j.tap(); ok(j.stars == 1 and texts[-1] == j.SUN_LINE, "planets wobble"); j._go(1); j._go(1); await secs(4); ok(j.level == 2 and absf(j._depth - 2) < .02 and j._world.visible and not j._system.visible, "and to a world, no further"); j.tap(); ok(j._window < .1 and not "sky_tapped" in seen, "the window goes dark"); await secs(2.8); ok("sky_tapped" in seen and j.REPLY_LINE in said, "somebody answers"); ok("sky_tapped" in notes and "jar_universe" in notes, "both in the Grimoire")
	E.lean_ended.emit(); await secs(3); ok(j.level == 0 and j._depth < .05, "stepping back shows the galaxy again"); for n in 40: j._add_star(true)
	ok(j.stars == j.MOST_STARS and texts[-1] == j.FULL_LINE, "it is full at %d" % j.stars); Pr.save(); ok(int(Pr.recall("jar_stars", 0)) == j.MOST_STARS, "remembered")
	var t: float = j._turn; await secs(1); var slow: float = j._turn - t; E.bumped.emit(N("ApothecaryTable"), N("ApothecaryTable").global_position, Vector3.RIGHT * 3); t = j._turn; await secs(1); ok(j._turn - t > slow * 5, "a bump against the table stirs it")
func t_egg() -> void:
	var seen := moments(); var e = N("MysteriousEgg"); var rest: Vector3 = e._egg.rotation; ok(e._fire, "it knows about the fire"); e.warmth = 1.0; e._next_sign = 500.0; await secs(1); ok(e._egg.rotation.is_equal_approx(rest) and not e._light.visible, "still and dark most of the time")
	e.wiggle(); var most := 0.0; for i in 40: await process_frame; most = maxf(most, (e._egg.rotation - rest).length())
	ok(most > .04 and most < .3 and "egg_wiggled" in seen, "it wiggles, %.2f" % most); await secs(2.2); ok(e._egg.rotation.is_equal_approx(rest), "and lies as before"); e.glow(); await secs(1.0); ok(e._light.visible and e._shell.get_shader_parameter("glow") > .8, "it glows"); await secs(6); ok(not e._light.visible, "and fades")
	var signs := 0; e._next_sign = .1; for i in 14: await secs(.4); if e._wiggle > 0 or e._glow > 0: signs += 1
	ok(signs > 0 and e._next_sign > 30, "by itself, the next in %.0f s" % e._next_sign); e._next_sign = 500.0; await secs(4)
	e.get_node("Interactable").interact(); e.get_node("Interactable").interact(); await secs(4); ok(e.FIRST_LINE in said and "egg_answered" in seen and Pr.count("egg_answers") == 1 and "egg" in notes, "a knock is answered, once"); for n in 6: e.knock(); await secs(4.5)
	ok(Pr.count("egg_answers") == 7, "every time"); E.passer_near.emit(&"witch"); await process_frame; ok(not "egg_excited" in seen, "no interest in the witch"); E.passer_near.emit(&"dragon"); await process_frame; ok("egg_excited" in seen, "but in the dragon")
	E.fire_changed.emit(false); await secs(1); ok(e.warmth < 1.0, "it cools without the fire"); E.slow_changes_skipped.emit(); ok(e.warmth == 0.0, "slowly"); said.clear(); await secs(5); e.knock(); await secs(3); ok(e.COLD_LINE in said, "and sulks"); E.fire_changed.emit(true); await secs(1); ok(e.warmth > 0.0, "warming again"); Pr.save(); ok(Pr.recall("egg_warmth", -1.0) > 0.0, "remembered")
func t_passers() -> void:
	var seen := moments(); var p = main.get_node("PassersBy"); var near := []; E.passer_near.connect(func(k): near.append(str(k))); ok(p.who == &"" and p._next > 60, "nobody at first"); C.sweep_to(C.find_time(&"day")); C.set_weather(C.find_weather(&"clear")); await secs(7); ok(p._willing() == &"dragon", "a dragon by day")
	var cases := [["night","clear","witch"],["day","mist","dragon"],["day","thunderstorm",""],["day","blizzard",""],["night","rain","witch"]]
	for c in cases: C.sweep_to(C.find_time(StringName(c[0]))); C.set_weather(C.find_weather(StringName(c[1]))); C.storm.age = 200.0; await secs(8); ok(str(p._willing()) == c[2], "%s, %s: %s" % [c[0], c[1], p._willing()])
	C.sweep_to(C.find_time(&"day")); C.set_weather(C.find_weather(&"clear")); await secs(8)
	for kind in ["dragon","witch"]:
		for round in 6:
			p._next = 999.0; p.send(StringName(kind)); var closest := 1e9; var low := 1e9; var last: Vector3 = p._flyers[p.who].global_position; var jump := 0.0; var sum := 0.0
			for i in 200:
				var at: Vector3 = p._place(i/200.0); closest = minf(closest, Vector2(at.x,at.z).length()); low = minf(low, at.y)
			ok(closest > (80 if kind == "dragon" else 20) and low > 4.5, "%s keeps away, %.0f m, %.0f up" % [kind, closest, low]); ok(K.holds(StringName("passer:" + kind)), "is announced"); p.send(&"dragon" if kind == "witch" else &"witch"); ok(p.who == StringName(kind), "not interrupted")
			if round == 0:
				# out of sight indoors, then watched from the balcony
				pl.global_position = V3(0,.02,2.0); face(PI); p._along = .3; await secs(1.5); ok(not "saw:" + kind in seen, "nobody saw it"); pl.global_position = V3(-.2,.02,-7.6); await secs(.2)
				for i in 80:
					var way: Vector3 = p._flyers[p.who].global_position - pl._camera.global_position; face(atan2(-way.x,-way.z), asin(way.normalized().y)); await process_frame
					var now: Vector3 = p._flyers[p.who].global_position
					if i > 1: jump = maxf(jump, now.distance_to(last))
					last = now
				ok("saw:" + kind in seen and "saw_" + kind in notes, "seen from the balcony"); ok(jump < .6, "it flies smoothly, %.2f m a frame" % jump); ok(p._sights[p.who].place.distance_to(p._flyers[p.who].global_position) < 1, "the telescope knows where"); var ahead: Vector3 = p._place(p._along + .01) - p._place(p._along); ok((-p._flyers[p.who].global_basis.z).normalized().dot(ahead.normalized()) > .98, "nose first")
				p._along = .46; await secs(2); ok(near.has(kind), "it comes close")
			p._along = .999; await secs(.3); ok(p.who == &"" and not K.holds(StringName("passer:" + kind)) and p._next > 190 and not p._flyers[StringName(kind)].visible, "and is gone, the next in %.0f s" % p._next)
	p._next = .1; await secs(.4); ok(p.who == &"dragon", "they come by themselves")

func t_grips() -> void:
	# where the last joints of thumb and fingers are, in the measures of what is held. Along it 52 mm, not 45 as for the older hand: these fingers are a quarter longer
	var tip := func(thing: Node3D, bone: String) -> Vector3:
		var arm = thing.find_child("Own", true, false); arm._swivel = 0.0; arm._apart = Vector3.ZERO; arm.arrange(); var S: Skeleton3D = arm._skeleton; return thing.global_transform.affine_inverse() * (S.global_transform * S.get_bone_global_pose(S.find_bone(bone)).origin)
	for q in [["wand", pl.get_node("Head/Camera/Wand/Grip")], ["joint", main.find_child("JointHome", true, false).item]]:
		var i: Vector3 = tip.call(q[1], "Index_Distal"); var t: Vector3 = tip.call(q[1], "Thumb_Distal"); var a := Vector2(i.x,i.y); var b := Vector2(t.x,t.y)
		ok(a.length() < .035 and b.length() < .035, "%s: index %.0f and thumb %.0f mm from its middle" % [q[0], a.length()*1000, b.length()*1000]); ok(rad_to_deg(absf(a.angle_to(b))) > 50 and absf(i.z-t.z) < .052, "%s: between thumb and index finger, %.0f degrees and %.0f mm apart" % [q[0], rad_to_deg(absf(a.angle_to(b))), absf(i.z-t.z)*1000])
	var mug: Node3D = main.find_child("TankardHome", true, false).item; var f: Vector3 = tip.call(mug, "Middle_Distal"); var th: Vector3 = tip.call(mug, "Thumb_Distal")
	ok(f.x > .05 and f.x < .11 and f.y > .04 and f.y < .15, "tankard: the fingers are through the handle %s" % f); ok(th.y > f.y + .02 and th.x < .14, "tankard: the thumb lies on the handle %s" % th)
	# everything held before the eyes has the whole hand, and none of its bones went astray
	var whole := 0
	for arm in get_nodes_in_group("own_arms").filter(func(q): return "forearm" in q):
		if arm.name == "Below": continue
		ok(arm.grip != null and arm.grip.closed.size() == arm.DIGITS.size()*4 and arm.grip.place.is_finite(), "%s has a whole hand" % arm.get_parent().get_parent().name); whole += 1
	ok(whole >= 13, "%d of them" % whole)
	var d = main.get_node("DebugMenu"); var P: Control = d.get_node("%Panel"); var S: ScrollContainer = d.get_node("%Scroll"); var old := root.content_scale_size
	for size in [Vector2i(1920,1080), Vector2i(1200,675), Vector2i(1000,560)]:
		root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS; root.size = size; root.content_scale_size = size; d.set_open(true); await secs(.2); var view: Rect2 = d.get_viewport().get_visible_rect()
		ok(view.encloses(P.get_global_rect()), "debug menu %s inside %s" % [P.get_global_rect().size, view.size]); var reached := true
		for b in d._columns.find_children("*","Button",true,false): S.ensure_control_visible(b); await process_frame; reached = reached and S.get_global_rect().grow(1).encloses(b.get_global_rect())
		ok(reached and d._columns.find_children("*","Button",true,false).size() > 40, "every debug button can be reached"); d.set_open(false)
	root.content_scale_size = old

# The mug, the joint and the hourglass since they were made anew.
func t_mug() -> void:
	var it = N("ApothecaryTable")._tankard; it.fill = 1.0; await secs(.1); ok(it.foam > .9 and it._beer.visible, "a fresh head"); var y: float = it.beer_surface().y - it.global_position.y; ok(y > .12 and y < .147, "below the rim: %.3f" % y); await secs(3); ok(it._slosh.lean.length() < .01, "still when nobody moves it")
	N("ApothecaryTable")._tankard_home.request(); var most := 0.0; for i in 60: await process_frame; most = maxf(most, it._slosh.lean.length())
	ok(most > .02 and most <= Slosh.MOST_LEAN + .001, "it swings on the way %.2f" % most); await secs(6); ok(it._slosh.lean.length() < .03, "and calms down"); it.fill = .5; await secs(.1); ok(it._beer.position.y < .1 and it._mark > .13 and it._sticks > .9, "lace where it was"); E.slow_changes_skipped.emit(); await process_frame; ok(it._sticks == 0.0, "until it dries"); ok(it.foam <= it.FOAM_LEFT + .01, "the head settles"); it.fill = 0.0; await secs(.1); ok(not it._beer.visible, "empty")
func t_burn() -> void:
	var T2 = N("ApothecaryTable"); T2.get_node("Tray").interact(); await secs(2.5); var j = T2._joint; ok(j.held and j._lit == 1.0 and j._ember.visible, "lit once in the hand"); var last := -INF
	for x in [1.0,.75,.5,.25,0.0]: j.left = x; var front: float = j._paper.get_shader_parameter("front"); ok(front > last and is_equal_approx(j._ember.position.z, front) and is_equal_approx(j._curl.position.z, front), "%.2f left: burnt to %.3f" % [x, front]); last = front
	ok(last < j.PAPER_FROM and last > j.PAPER_FROM - .03, "never into the filter")
func t_flip() -> void:
	var h = N("Hourglass"); var ring: Transform3D = h._all_sand.global_transform; C.speed = 0; await secs(1); var before: Transform3D = h._glass.transform
	h._on_entered(); h._flip(); await secs(3); ok(absf(h._glass.rotation.x) > 3.1 and not h._flipping, "the moon is up"); ok(h._all_sand.global_basis.y.dot(Vector3.UP) > .999, "the sand still falls down"); ok(h._top.visible or h._bottom.visible, "there is sand"); h._on_entered(); h._flip(); await secs(3); ok(h._glass.transform.is_equal_approx(before) and h._all_sand.global_transform.is_equal_approx(ring), "twice is back to the start")
	for r in [0.0,.3,.7,1.0]: h._run = r; h._pour_sand(); ok(h._bottom_sand.get_instance_shader_parameter("level") + h._bottom_sand.get_instance_shader_parameter("peak") < h.HALF and h._top_sand.get_instance_shader_parameter("level") < h.HALF, "inside the glass at %.1f" % r)

## The art style: smooth, rounded, painted. Every model that uses a shared material has to come from Blender
## (or from the converter), which leaves painted colors in its points. Bare boxes and cylinders have none.
const BARE_ALLOWED := []
func t_style() -> void:
	var files := []; var dirs := ["props","items","room","climate","fishing","trinkets","trips","visions","characters","player","grimoire","stars","lute"]
	while dirs:
		var d: String = dirs.pop_back()
		for x in DirAccess.get_directories_at("res://"+d): dirs.append(d+"/"+x)
		for x in DirAccess.get_files_at("res://"+d):
			if x.ends_with(".tscn") and not d+"/"+x in BARE_ALLOWED: files.append(d+"/"+x)
	var bare := {}; var stock := {}; var count := 0
	for f in files:
		var r: Node = load("res://"+f).instantiate(PackedScene.GEN_EDIT_STATE_MAIN)
		for n in [r]+r.find_children("*","MeshInstance3D",true,false):
			if n.scene_file_path.contains("quaternius") or n.scene_file_path.contains("kaykit"): stock[f+" "+str(n.name)] = 1
			if not n is MeshInstance3D or not n.mesh or n.owner != r and n != r: continue
			for i in n.mesh.get_surface_count():
				var m = n.get_active_material(i)
				if not m is ShaderMaterial or not m.shader or not m.shader.resource_path.get_file() in ["tinted.gdshader","smooth.gdshader"]: continue
				count += 1
				if n.mesh is PrimitiveMesh or not n.mesh.surface_get_format(i) & Mesh.ARRAY_FORMAT_COLOR: bare[f+" "+str(r.get_path_to(n))] = 1
		r.free()
	ok(count > 1500, "%d surfaces in %d scenes" % [count, files.size()]); ok(bare.is_empty(), "all of them painted; bare: %s" % str(bare.keys().slice(0,40))); ok(stock.is_empty(), "no stock models: %s" % str(stock.keys()))

# How doses are taken, that pipeweed is weed, tea that moves, leaves that hang over the pot
func t_taking() -> void:
	var tb = N("ApothecaryTable"); var tin = tb.find_children("*","TabDose",true,false)[0]; var kinds = func(id): return T.all.filter(func(t): return str(t.id) == id)[0]
	var tabs = func() -> int: return tin.tabs.get_children().filter(func(t): return t.visible).size()
	pl.global_position = tb.to_global(V3(.4,.02,.9)); await secs(.3); ok(tabs.call() == 18, "a full tin"); tb.get_node("PrismTabs").interact(); await secs(.3); ok(tabs.call() == 17, "one leaves its place"); await secs(2.0); ok(T.is_active() and tabs.call() == 17, "and is gone"); Pr.saving.emit(); ok(Pr.recall("prism_tabs", 0) == 17, "remembered")
	T._finish(); await secs(2); ok(tabs.call() == 17, "still 17 after the trip"); tin.left = 1; tb.get_node("PrismTabs").interact(); await secs(2.4); ok(tabs.call() == 0 and T.is_active(), "the last one"); T._finish(); await secs(.5); ok(tabs.call() == 18, "full again")
	await secs(2); tb._show_venom(true); var v = tb.find_children("*","VenomDose",true,false)[0]; await secs(.3); var home: Transform3D = v.flask.transform; var top: Transform3D = v.stopper.transform; tb.get_node("ToadVenom").interact(); await secs(1.0); ok(v.flask.transform.origin.distance_to(home.origin) > .1, "the flask comes along"); await secs(.6); ok(v.stopper.position.y > top.origin.y + .05 and v.morsel.visible, "the toad climbs out"); await secs(2.4); ok(T.is_active() and str(T.current.id) == "toad_venom", "swallowed")
	await secs(1.5); ok(v.flask.transform.is_equal_approx(home) and v.stopper.transform.is_equal_approx(top) and not v.thread.visible, "everything back in its place"); T._finish(); await secs(1)
func t_weed() -> void:
	var got := []; E.buzz_added.connect(func(k, x): got.append([str(k), x])); N("PipeStand").find_child("LongPipe",true,false).get_parent().request(); await secs(2); var pipe = pl.get_node("Head/Camera/Hands").home.item; ok("weed" in pipe, "pipe in hand"); await hold(2.0); await secs(1.0); ok(got.size() == 1 and got[0][0] == "joint" and got[0][1] > .03, "a puff counts as one from a joint %s" % [got]); ok(K.holds(&"buzz:joint"), "and is felt")
	var cup = N("Kitchen")._cup; ok(cup._slosh != null, "tea can swing");
	var p = N("MoodyPlant"); p.water = 0.0; p.growth = 1.0; p._droop = 1.0; await secs(.3); var leaf = p.get_node("%Leaves").get_child(0); ok(leaf.get_node("Blade/Surface").get_instance_shader_parameter("wilt") > .9, "dry leaves hang"); ok(leaf.get_node("Blade").rotation.x < 1.35, "bent by the shader, not pushed into the pot")

# What Wisecaps bring, hidden until somebody eats them
func _of_forest(m) -> bool: return ["Fungi","Vines","Grove","OddCap","GreatTree"].any(func(q): return "TripRoom/%s/" % q in str(m.get_path()))

# What was made cheaper, the cat's single lid, eyes that show the weed
func t_slim() -> void:
	var sun: Light3D = main.get_node("RoomEnvironment/Sun"); ok(sun.shadow_caster_mask & 1 == 0 and sun.shadow_caster_mask & (1<<10) != 0, "the sun only asks for large things")
	var table = N("Armchair").find_children("*","MeshInstance3D",true,false).filter(func(m): return m.layers & (1<<10) != 0); ok(not table.is_empty(), "the armchair counts for the sun")
	for w in ["Window","Window2"]: ok(main.get_node("TowerRoom/"+w).find_children("*","MeshInstance3D",true,false).any(func(m): return m.cast_shadow == 1 and m.layers & (1<<10) != 0), "%s still throws its cross" % w)
	var small = main.find_children("*","MeshInstance3D",true,false).filter(func(m): return m.is_visible_in_tree() and m.mesh and m.cast_shadow == 1 and (m.get_aabb().size*m.global_basis.get_scale()).length() < .15 and not m.layers & (1<<5)); ok(small.size() < 40, "%d small things throw shadows" % small.size())
	# clothes that are not worn are never drawn
	# the arms before the eyes are drawn one or two at a time, whatever is held, so they are measured one by one
	var own := {}
	for arm in get_nodes_in_group("own_arms").filter(func(q): return "forearm" in q):
		var n := 0
		for m in arm.find_children("*","MeshInstance3D",true,false):
			own[m] = true
			if m.visible: for i in m.mesh.get_surface_count(): n += m.mesh.surface_get_array_index_len(i)/3
		if arm.grip: ok(n < 22000, "%d triangles in the arm of %s" % [n, arm.get_parent().name])
	var in_closet := func(m) -> bool: return own.has(m) or not m.visible and ["Robe_","Legs_","Boots_","Trinket_","Sleeve_"].any(func(q): return str(m.name).begins_with(q))
	var tris := 0; for m in main.find_children("*","MeshInstance3D",true,false):
		# hidden, and measured apart, until somebody small goes there: the club and what leads to it; or until Star Tincture, or somebody looks into the jar
		if m.mesh and not "Jar/Things" in str(m.get_path()) and not "StarWhale" in str(m.get_path()) and not "/Islands" in str(m.get_path()) and not _of_forest(m) and not "Railway/Below" in str(m.get_path()) and not "MouseClub" in str(m.get_path()) and not "SmallDoor" in str(m.get_path()) and not in_closet.call(m): for i in m.mesh.get_surface_count(): tris += (m.mesh.surface_get_array_index_len(i) if m.mesh is ArrayMesh else 0)/3
	# 1 million more since the village: that is all there is, not what is drawn (2 to 4 million at a time, perf114)
	ok(tris < 12300000, "%.2f million triangles" % (tris/1e6))
	var forest := 0; var shown := 0
	for m in main.find_children("*","MeshInstance3D",true,false):
		if m.mesh is ArrayMesh and _of_forest(m):
			shown += int(m.is_visible_in_tree()); for i in m.mesh.get_surface_count(): forest += m.mesh.surface_get_array_index_len(i)/3
	ok(forest > 0 and forest < 1900000, "%.2f million triangles in the forest of Wisecaps" % (forest/1e6)); ok(shown == 0, "none of it is drawn without them")
	var club := 0; for m in main.get_node("TowerRoom/Props/MouseClub").find_children("*","MeshInstance3D",true,false) + main.get_node("TowerRoom/Props/SmallDoor").find_children("*","MeshInstance3D",true,false):
		if m.mesh is ArrayMesh and not in_closet.call(m): for i in m.mesh.get_surface_count(): club += m.mesh.surface_get_array_index_len(i)/3
	ok(club < 4800000, "%.2f million triangles in club and small house" % (club/1e6)); ok(not main.get_node("TowerRoom/Props/MouseClub/Hall").is_visible_in_tree(), "the hall is not drawn from the room")
	ok(main.find_children("Sector*","",true,false).size() > 12 and main.get_node("ValleyLife/Forest").get_child_count() > 100, "the valley is cut into slices")
	var c = N("Cat"); ok(not c.has_node("Visual/Head/ShutEyes"), "only one lid"); c._blink_in = -.01; await secs(.2); var least := 1.0
	c._blink_in = 0.0
	for i in 30: least = minf(least, c._eyelids[0].get_instance_shader_parameter("open")); await process_frame
	ok(least < .1, "it closes (%.2f)" % least)
	var b = pl.get_node("Buzz"); E.sober_requested.emit(); await secs(3); ok(b.redness() < .01, "clear eyes"); E.buzz_added.emit(&"joint", .12); await process_frame; ok(b.redness() > .5, "one hit shows (%.2f)" % b.redness())
	b._process(240.0); ok(b.redness() > .25, "still after 4 minutes (%.2f)" % b.redness()); b._process(200.0); ok(b.redness() < .01, "gone after 7"); E.buzz_added.emit(&"joint", .5); await secs(.2); E.sober_requested.emit(); await secs(2.4); ok(b.redness() < .01, "the bell clears them")
	ok("Pants" in N("Wardrobe").PIECES, "pants")

# The hot tub on the terrace, the portal the line goes into, and mushrooms that touch nothing
func t_tub() -> void:
	var t = N("HotTub"); var seen := []; K.moment_passed.connect(func(m): seen.append(str(m))); C = root.get_node("Climate"); C.speed = 0; var loc := func() -> Vector3: return t.to_local(pl.global_position)
	var yaw: float = t.global_rotation.y; await secs(.5)
	ok(t.lit and t.heat == 1.0 and K.holds(&"tub_warm"), "warm from the start"); ok(t.get_node("%Ember").material_override != null and t.get_node("%Steam").emitting, "ember and steam"); ok(not t.has_node("%Feet"), "no feet")
	var p: Vector3 = t.to_global(V3(0,.02,2.6)); pl.global_position = p; await secs(.4); ok(pl.is_on_floor(), "floor under the terrace %.2f" % pl.global_position.y)
	# up the steps and over the edge, without a jump
	face(yaw); Input.action_press("move_forward"); var top := 0.0; var bumped := []; var note := func(b, _a, _c): bumped.append(b.name)
	E.bumped.connect(note); var landed := []
	var lands := func(_a, _b): landed.append(1)
	E.landed.connect(lands)
	for i in 70:
		await secs(.05); top = maxf(top, loc.call().y)
		if loc.call().z < .3: break
	Input.action_release("move_forward"); await secs(.8); ok(top > .9, "up the steps to %.2f" % top); ok(pl.is_wading() and loc.call().y < .25 and pl.state == 0, "standing in the water %s" % loc.call()); ok(landed.is_empty(), "no thumps"); ok(said[-1] in t.WARM_LINES or said[-1] in t.ROBE_LINES or said[-1] in t.COLD_NIGHT_LINES, said[-1])
	ok(pl._camera.global_position.y > t.get_node("%Water").global_position.y + .5, "eyes above it")
	# around in there
	var far := 0.0; var out := false; Input.action_press("move_forward")
	for i in 40: face(yaw + PI + TAU*i/14.0 + PI*.5); await secs(.12); far = maxf(far, Vector2(loc.call().x,loc.call().z).length()); out = out or not pl.is_wading()
	Input.action_release("move_forward"); ok(far > .6 and not out, "free to walk around, %.2f from the middle" % far); await secs(t.SOAK_SECONDS); ok("tub_soaked" in seen, "soaked")
	# leaning on the far side does not climb out, the side with the steps does
	pl.global_position = t.to_global(V3(0,.2,0)); face(yaw); Input.action_press("move_forward"); await secs(2.0); ok(pl.is_wading(), "the far edge holds"); pl.global_position = t.to_global(V3(0,.2,.1)); face(yaw+PI)
	for i in 80:
		await secs(.05)
		if loc.call().z > 1.95: break
	Input.action_release("move_forward"); await secs(.5); ok(not pl.is_wading() and loc.call().z > 1.2, "out by the steps %s" % loc.call()); ok(pl.global_position.y < .1, "and down again")
	pl.global_position = t.to_global(V3(.3,.2,-.3)); await secs(.5); face(yaw+PI*.8); Input.action_press("move_forward"); await secs(2.0); Input.action_press("jump"); var high := 0.0
	for i in 30: await secs(.05); high = maxf(high, loc.call().y)
	Input.action_release("jump"); Input.action_release("move_forward"); ok(high > .9 and not pl.is_wading(), "a jump gets out anywhere %.2f" % high)
	# a jump from above
	pl.global_position = t.to_global(V3(0,2.2,.1)); await secs(1.4); ok(pl.is_wading() and "tub_splash" in seen, "jumped in")
	# places to sit
	for q in ["WaterSeats/Seat1","WaterSeats/Seat2","WaterSeats/Seat3","EdgeSeat","BenchSeat"]:
		var s = t.get_node(q); s.interactable.interact(); await secs(1.5); var others := 0
		for o in t._all_seats(): others += int(o.interactable.enabled)
		var wet: bool = t._in_water; await act("jump"); await secs(1.3); ok(pl.state == 0 and others == 0 and wet == q.begins_with("Water"), "%s, and up again" % q); ok(pl.is_wading() == (q != "BenchSeat"), "in the right place after")
	t.get_node("DuckUse").interact(); ok("duck_squeezed" in seen and said[-1] in t.DUCK_LINES, "the duck"); var worst := 0.0; pl.global_position = t.to_global(V3(.2,.2,.1))
	for i in 40: t._duck_speed += Vector2(randf()-.5, randf()-.5)*2.0; await secs(.05); worst = maxf(worst, t._duck_at.length())
	ok(worst < 1.0, "it stays in the tub %.2f" % worst)
	# tiny in deep water
	T.begin(T.all.filter(func(x): return x.id == &"wisecaps")[0]); T.make_small(); T._elapsed = 60.0; await secs(5.0); ok(pl.size < .5 and pl._camera.global_position.y > t.get_node("%Water").global_position.y, "the small ones float, eyes at %.2f" % pl._camera.global_position.y); E.sober_requested.emit(); await secs(4.0); ok(pl.is_wading() and pl.size > .95, "and stand again")
	pl.global_position = p; t.get_node("StoveUse").interact(); await secs(2.5); ok(not t.lit, "stove out"); E.slow_changes_skipped.emit(); await secs(2.0); ok(t.heat == 0.0 and not K.holds(&"tub_warm") and not t.get_node("%Steam").emitting, "cold"); pl.global_position = t.to_global(V3(0,.2,0)); await secs(.6); ok(said[-1] in t.COOL_LINES, said[-1]); pl.global_position = p; await secs(.3)
	Pr.saving.emit(); ok(Pr.recall("tub_lit", true) == false, "remembered"); t.get_node("StoveUse").interact(); await secs(3.0); ok(t.lit and t.heat > 0.0, "and lit again")
	# all along the railing
	var gone := 0; var M := Vector2(-4.73,-7.123)
	for i in 24:
		var a := TAU*i/24; var d := Vector2(sin(a),-cos(a)); var q := M + d*1.55
		if Vector2(t.global_position.x,t.global_position.z).distance_to(q) < 1.55: continue
		pl.global_position = V3(q.x,.1,q.y); face(-a); Input.action_press("move_forward"); Input.action_press("jump"); await secs(1.2); Input.action_release("jump"); Input.action_release("move_forward"); await secs(.3)
		var h := Vector2(pl.global_position.x,pl.global_position.z)
		if pl.global_position.y < -.2 or minf(h.distance_to(M)+.95, h.distance_to(Vector2(0,-5.9))) > 3.08: gone += 1; print("OUT ", rad_to_deg(a), pl.global_position)
	ok(gone == 0, "nobody falls off the terrace"); pl.global_position = V3(-1.9,.05,-6.4); face(1.32); Input.action_press("move_forward"); await secs(1.2); Input.action_release("move_forward"); ok(pl.global_position.x < -3.1, "the way over is open %s" % pl.global_position)
func t_around() -> void:
	# rain and snow on every side
	var W = main.get_node("WeatherEffects")
	for n in ["Rain","Snow","SnowFar"]: var m: ShaderMaterial = W.get_node(n).draw_pass_1.material; var a: Vector3 = m.get_shader_parameter("around"); ok(a.x == a.z and a.y > 5 and W.get_node(n).process_material.emission_box_extents.is_equal_approx(a*.5), "%s fills its box" % n)
	for n in ["Leaves","LeavesOak","LeavesBeech","LeavesBirch"]: ok(W.get_node(n).material_override.get_shader_parameter("around").x > 20, "%s too" % n)
	for n in ["Fireflies"]: ok(W.get_node(n).draw_pass_1.material.get_shader_parameter("around").x > 20, "%s too" % n)
	ok(W.get_node("Drips").draw_pass_1.material.get_shader_parameter("from_roof") == 1.0, "drips stay at the roof")
func t_portal() -> void:
	var r = rod(); var S = N("FishingSpot"); var P = r.portal; ok(P != null and not P.visible, "nothing there yet"); var bad := 0; var no := 0
	for m in [Vector2(0,-5.9), Vector2(-4.73,-7.123)]:
		for i in 72:
			var a := TAU*i/72; var from := V3(m.x+sin(a)*1.6,1.62,m.y-cos(a)*1.6); var q: Vector3 = P._free_place(from, V3(sin(a),0,-cos(a))); var f := Vector2(q.x,q.z)
			if not P.has_room(from, V3(sin(a),0,-cos(a))): no += 1; continue
			if f.length() > 7.4 and f.distance_to(Vector2(0,-5.9)) > 4.4 and f.distance_to(Vector2(-4.73,-7.123)) > 3.4: continue
			bad += 1; print("STONE ", from, " ", rad_to_deg(a), " ", q)
	ok(bad == 0 and no > 30 and no < 75, "never in stone (%d), and %d of 144 ways are the tower" % [bad, no])
	# from the hot tub too
	S.get_node("Interactable").interact(); await secs(1.6); N("HotTub").get_node("WaterSeats/Seat1").interactable.interact(); await secs(2.0); ok(r.held and pl.state == 2, "rod in the tub"); await hold(.9); await secs(3.0); ok(P.is_open and P.visible and P.amount == 1.0, "open"); ok(P.get_node("%Surface").layers == 4, "not before the telescope")
	r.bite(); await secs(.8); ok(P._bite > .4, "it boils"); await hold(7.5); ok(r.stage == 6, "caught"); await hold(.1); await secs(2.6); ok(not P.is_open and not P.visible, "sent back, and shut"); await secs(.5); await hold(.9); await secs(4.6); ok(P.is_open, "again"); await hold(7.0); ok(r.stage in [0,1] and not P.is_open, "shut after an empty reel, stage %d" % r.stage)
	await act("jump"); await secs(1.5)
func t_fungi() -> void:
	var R = main.get_node("TripRoom"); var fs = R.get_node("%Fungi").get_children(); ok(fs.size() >= 78, "%d mushrooms" % fs.size()); var space: PhysicsDirectSpaceState3D = pl.get_world_3d().direct_space_state; var hit := 0; var before := 0; var mirror := 0; var door = N("SmallDoor"); var mir = N("Mirror")
	for f in fs:
		if f.is_in_group("grove_fern"): continue
		var g = f.get_child(0); var h: float = g.scale.x; var q := PhysicsShapeQueryParameters3D.new(); var s := SphereShape3D.new(); s.radius = h*.17; q.shape = s; q.transform.origin = f.global_position + V3(0,h*.88+.03,0); q.collision_mask = 1
		for o in space.intersect_shape(q): if not "Floor" in str(o.collider.get_path()) and not "ApothecaryTable" in str(o.collider.get_path()) and not "Lute" in str(o.collider.get_path()): hit += 1; print("HIT ", f.global_position, o.collider.get_path())
		var l: Vector3 = door.to_local(f.global_position); if f.global_position.y < 1 and l.z > -.2 and l.z < 2.5 and absf(l.x) < .5+.35*maxf(l.z,0): before += 1
		l = mir.to_local(f.global_position); if f.global_position.y < 1 and l.z > 0 and l.z < 1.8 and absf(l.x) < .6: mirror += 1
	ok(hit == 0, "in nothing (%d)" % hit); ok(before == 0, "none before the small door"); ok(mirror == 0, "none before the mirror")
	T.begin(T.all.filter(func(t): return t.id == &"wisecaps")[0]); T._elapsed = 60.0; await secs(6.0); ok(fs.all(func(f): return f.visible and f.scale.x > .9), "all grown"); var m = R.get_node("%Grove").plant_materials; var used := {}; ok(pl.size > .98, "and nobody shrinks")
	for f in fs + R.get_node("%Vines").get_children(): used[f.get_child(0).material_override] = 1
	ok(m.all(func(x): return x in used), "in all their colors"); T._finish(); await secs(2.0); ok(not R.get_node("%Fungi").visible, "gone")
func t_chess() -> void:
	var B = N("Chessboard"); var space: PhysicsDirectSpaceState3D = pl.get_world_3d().direct_space_state
	for s in [["White","Black","CushionA"],["Black","White","CushionB"]]:
		var seat = B.get_node(s[0]+"Seat"); var other = B.get_node(s[1]+"Seat"); var cushion: Node3D = B.get_node("Visual/"+s[2]); pl.global_position = V3(-1.0,.02,-1.0); await secs(.2); said.clear()
		seat.interactable.interact(); await secs(2.2); ok(pl.state == 2 and pl.seat == seat, s[0]+": seated"); ok(said.size() == 1 and s[0] in said[0], "a remark for "+s[0]); ok(cushion.scale.y < .7, "the cushion gives"); ok(not other.interactable.enabled, "the other side has to wait"); ok(K.holds("seated:chessboard"), "state")
		var eye: Camera3D = pl.get_viewport().get_camera_3d(); ok(eye.global_position.y > .7 and eye.global_position.y < 1.1 and (B.to_global(V3(0,.35,0))-eye.global_position).normalized().dot(-eye.global_basis.z) > .8, "eyes on the board")
		await act("jump"); await secs(1.8); ok(pl.state == 0 and pl.is_on_floor() and pl.global_position.y < .06, "up again, on the floor"); ok(other.interactable.enabled and seat.interactable.enabled, "both free"); await secs(1.2); ok(cushion.scale.is_equal_approx(Vector3.ONE), "and round again")
		var q := PhysicsShapeQueryParameters3D.new(); var c := CapsuleShape3D.new(); c.radius = .26; c.height = 1.5; q.shape = c; q.collision_mask = 1; q.transform.origin = seat.exit.global_position + V3(0,.85,0); ok(space.intersect_shape(q).is_empty(), "nothing stands where one gets up")
func t_notes() -> void:
	var M = main.get_node("TripRoom/MusicNotes"); var R = N("RecordPlayer"); var beats := [0]; M.beat.connect(func(): beats[0] += 1); R._deck.interact(); await secs(3.0); ok(M.count() == 0 and not M.visible, "sober: none")
	T.begin(T.all.filter(func(t): return t.id == &"prism_tabs")[0]); T._elapsed = 60.0; await secs(6.0); ok(M.count() > 5 and M.count() <= 72, "%d notes in the air" % M.count())
	var far := 0.0; var out := 0; var mouth: Vector3 = R.horn_mouth.global_position
	for n in M.get_children(): if n.visible: far = maxf(far, n.global_position.distance_to(mouth)); out += int(Vector2(n.global_position.x,n.global_position.z).length() > 4.75 or n.global_position.y > 3.35 or n.global_position.y < 0)
	ok(far > 1.0 and far < 9.0, "they float off, %.1f m" % far); ok(out == 0, "and stay in the room"); var first = M.get_children().filter(func(n): return n.visible)[0]; ok(first.get_instance_shader_parameter("hue") != null, "colored"); print("BEATS ", beats[0])
	# no rings from the record any more, but still from strings and steps
	var W = main.get_node("TripRoom/Ripples"); await secs(1.5); ok(W._age > 1.3, "no rings from the music"); E.note_played.emit(2, V3(1,1,1)); await secs(.1); ok(W._age < .5, "but from the lute"); W._age = 9.0; E.stepped.emit(V3(0,0,1)); await secs(.1); ok(W._age < .5, "and from steps")
	R._deck.interact(); await secs(18.0); ok(M.count() == 0, "silence: the last one is gone, %d" % M.count()); T._finish(); await secs(1.0); ok(not M.visible, "over")
func t_tower() -> void:
	# plaster and stones leave every opening free, reach no further into the room than what hangs there, and the runes lie on the arch
	var room = main.get_node("TowerRoom"); var walls: Array = room.get_node("Plaster").get_children() + room.get_node("WallStones").get_children(); ok(walls.size() == 16, "walls in eighths"); walls += [room.get_node("WindowStones"), room.get_node("Structure/ArchStone")]
	var least := 9.0; for w in walls.slice(0, 8): for i in w.mesh.get_surface_count(): for v in w.mesh.surface_get_arrays(i)[0]: least = minf(least, Vector2(v.x, v.z).length())
	ok(least > 5.385, "the wall reaches in to %.3f" % least)
	# stones only at its foot, with something solid behind them, and plaster without a hole everywhere above
	var top := 0.0; var nose := 9.0; for w in walls.slice(8, 16): for i in w.mesh.get_surface_count(): for v in w.mesh.surface_get_arrays(i)[0]: top = maxf(top, v.y); nose = minf(nose, Vector2(v.x, v.z).length())
	ok(top < .50 and nose > 5.35, "the foot is %.2f high and reaches in to %.3f" % [top, nose])
	var solid := walls.map(func(w): return w.mesh.generate_triangle_mesh())
	var free := func(a: Vector3, b: Vector3) -> bool: return solid.all(func(m): return m.intersect_segment(a, b).is_empty())
	var at := func(deg: float, r: float, y: float) -> Vector3: return V3(sin(deg_to_rad(deg))*r, y, -cos(deg_to_rad(deg))*r)
	for q in [[0.0,.1],[0.0,3.3],[9.0,1.5],[-9.0,1.5],[45.0,1.2],[45.0,2.7],[39.0,2.0],[315.0,.6],[315.0,2.7],[187.5,1.5],[277.5,.1],[90.0,.7],[273.83,.1],[281.17,.1],[207.8,3.02],[302.2,3.02],[77.21,1.68],[102.79,1.68]]: ok(free.call(at.call(q[0],5.0,q[1]), at.call(q[0],5.49,q[1])), "nothing in the opening at %s" % [q])
	var open_ := []; var soft := []; var space = main.get_world_3d().direct_space_state
	for i in 120:
		var d: float = i*3 + .37
		for y in [.7, 1.0, 1.9, 2.95, 3.3, 3.93]:
			var in_hole: bool = absf(wrapf(d, -180, 180)) < 21 or absf(d-315) < 11 or absf(d-45) < 11 or absf(d-187.5) < 9 or absf(d-90) < 14 or absf(d-207.8) < 4 or absf(d-302.2) < 4
			if not in_hole and free.call(at.call(d,5.2,y), at.call(d,5.51,y)): open_.append([d, y])
		if absf(wrapf(d, -180, 180)) > 17 and not free.call(at.call(d,5.2,.3), at.call(d,5.42,.3)):
			var h = space.intersect_ray(PhysicsRayQueryParameters3D.create(at.call(d,5.2,.3), at.call(d,5.44,.3), 1)); if h.is_empty() or Vector2(h.position.x, h.position.z).length() > 5.41: soft.append(d)
	ok(open_.is_empty(), "whole plaster %s" % [open_]); ok(soft.is_empty(), "the foot is solid %s" % [soft])
	var stone = solid[17]; var ward = main.find_child("ArchWard",true,false); var off := 0
	for r in ward.get_node("Runes").get_children(): var p: Vector3 = r.global_position; var h = stone.intersect_segment(p+V3(0,0,.1), p-V3(0,0,.1)); off += int(h.is_empty() or h.position.z > p.z-.004 or h.position.z < p.z-.05)
	ok(off == 0, "every rune lies on its stone (%d do not)" % off)
	var O = main.get_node("TowerRoom/Outside"); var seen := []
	for p in [V3(0,.02,0), V3(0,.02,-7.4), V3(-4.7,.02,-5.6)]: pl.global_position = p; await secs(.3); seen.append(O.far.visible)
	ok(seen == [false,true,true], "the outside is drawn only outside: %s" % [seen])
	var tris := 0; for m in O.find_children("*","MeshInstance3D",true,false): for s in m.mesh.get_surface_count(): tris += m.mesh.surface_get_array_index_len(s)/3
	print("TRIANGLES outside ", tris); ok(O.find_children("*","MeshInstance3D",true,false).all(func(m): return m.cast_shadow == 0), "and throws no shadows")
# the stone niche behind the orb: it reaches into the wall, nothing of the wall stands in it, the orb is before it
func t_niche() -> void:
	var o = N("OrbAlcove"); var q = main.get_node("TowerRoom/Structure/OrbNiche"); ok(q.get_node("Sky").mesh and q.get_node("Stone").mesh, "niche and sky"); ok(main.get_node_or_null("TowerRoom/Shell/NicheCut2") != null, "a real hole"); ok(o.find_child("Drape", true, false) == null, "no curtain any more")
	var out: Vector3 = Vector3(q.global_position.x, 0, q.global_position.z).normalized(); var far := 0.0
	for v in q.get_node("Sky").mesh.surface_get_arrays(0)[0]: var w: Vector3 = q.get_node("Sky").global_transform * v; far = maxf(far, Vector3(w.x, 0, w.z).dot(out))
	ok(far > 5.5 and far < 6.1, "deep in the wall, and not through it (%.2f)" % far); var orb: Vector3 = o.global_position; ok(Vector2(orb.x, orb.z).normalized().dot(Vector2(out.x, out.z)) > .9995, "the orb stands before its middle"); ok(q.get_children().filter(func(c): return c is OmniLight3D).size() == 2, "candlelight")

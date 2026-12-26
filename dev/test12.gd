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
	ok(Lib.all().size() == 38 and Lib.of_kind(2).size() == 10 and Lib.of_kind(1).size() == 8, "38 things may bite"); var ids := {}
	for d in Lib.all(): ids[d.id] = 1; if not d.scene or not d.title or not d.text: ok(false, "incomplete %s" % d.id)
	ok(ids.size() == 38, "ids are unique")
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
	ok(kinds[2] > 550 and kinds[2] < 850, "rarely fish: %d of 3000" % kinds[2]); ok(worst <= 8, "but at the latest after 8 others"); ok(not close, "odd things take turns"); ok(kinds[1] > 200 and kinds[3] > 80, "keepsakes %d, clothes %d" % [kinds[1], kinds[3]])
	for d in Lib.of_kind(1)+Lib.of_kind(3): Pr.discover(d.progress_id())
	var again := false
	for n in 300: again = again or Lib.next(0).kind == 1
	ok(not again, "each keepsake once"); C = root.get_node("Climate"); C.speed = 0; var got := func() -> Dictionary:
		var h := {}
		for n in 400: var f := str(Lib.next_fish().id); h[f] = h.get(f,0)+1
		return h
	await at_time("day"); var h: Dictionary = got.call(); ok(h.size() == 3 and h.has("goldfish"), "an ordinary day: %s" % [h.keys()]); await at_time("night"); h = got.call(); ok(h.has("moonfish") and h.moonfish > 90, "the moon, at night"); await at_time("day","thunderstorm"); ok(got.call().has("storm_eel"), "eel in a storm"); await at_time("day","snowfall"); ok(got.call().has("frost_char"), "char in the snow"); await at_time("day","mist"); ok(got.call().has("mist_ray"), "ray in the mist"); await at_time("night","aurora"); ok(got.call().has("star_sprat"), "sprats under strange skies"); await at_time("sunset"); ok(got.call().has("ember_koi"), "koi at sunset")
	T.begin(T.all.filter(func(t): return t.id == &"prism_tabs")[0]); T._elapsed = 60.0; await secs(6); T._elapsed = 60.0; await secs(3); ok(T.amount(&"geometry") > .3 and got.call().has("impossible_fish"), "the impossible one while things have corners %.2f" % T.amount(&"geometry")); await at_time("day"); E.sober_requested.emit(); await secs(3); ok(not got.call().has("impossible_fish"), "and not after")
	for n in 3: Pr.add_to_count("fish/goldfish")
	h = got.call(); ok(not Lib.find(&"goldfish").is_wanted() and h.get("goldfish",0) < 30, "three goldfish are enough")
func t_keepsakes() -> void:
	var seen := []; root.get_node("Codex").moment_passed.connect(func(m): seen.append(str(m))); var all := get_nodes_in_group("keepsakes"); ok(all.size() == 8 and all.all(func(n): return not n.visible), "eight places, nothing there yet")
	for n in all: E.catch_landed.emit(n.data, V3(2.5,1.5,-9))
	await process_frame; ok(all.all(func(n): return n.visible and Pr.has(n.data.progress_id())), "on their way, and remembered at once"); var rests := {}; await secs(1.7); ok(all.any(func(n): return n.global_position.distance_to(V3(0,1.9,-5.6)) < 1.6), "through the arch"); await secs(2.2)
	var made = load("res://fishing/keepsakes.tscn").instantiate(); for n in all: ok(n.transform.is_equal_approx(made.get_node(str(n.name)).transform) and not n.top_level, "%s is in its place" % n.name)
	ok("keepsakes_all" in seen and seen.count("keepsake") == 8, "all eight"); E.catch_landed.emit(all[0].data, Vector3.ZERO); await secs(.3); ok(seen.count("keepsake") == 8, "no second one"); var v = main.find_children("*","Weathervane",true,false)[0]; C = root.get_node("Climate"); await at_time("day","blizzard"); await secs(8); var w = root.get_node("Wind").at(v.global_position); var at: Vector3 = -v.turning.global_basis.z; ok(Vector2(at.x,at.z).normalized().dot(-Vector2(w.x,w.z).normalized()) > .5, "the vane faces the wind")
	again_visible()
func again_visible() -> void:
	var made = load("res://fishing/keepsakes.tscn").instantiate(); root.add_child(made); ok(made.get_children().filter(func(n): return n.has_method("_drift_in")).all(func(n): return n.visible), "still there on the next visit"); made.queue_free()

func t_globe() -> void:
	var g = N("Aquarium"); ok(g.fish.is_empty() and not K.holds(&"fish"), "empty at first"); var seen := []; K.moment_passed.connect(func(m): seen.append(str(m))); pl.global_position = V3(-1.6,.02,.3); g.get_node("Interactable").interact(); await secs(1.2); ok(pl.state == 5 and "Water" in g.EMPTY_TEXT, "leans in"); await act("shape_next"); await act("use_item"); ok("glass_tapped" in seen, "tapping an empty globe is allowed"); await act("put_away"); await secs(1.2)
	E.catch_landed.emit(Lib.find(&"goldfish"), V3(1.5,1.6,-9)); await process_frame; ok(Pr.count("fish/goldfish") == 1 and K.holds(&"fish"), "counted while still in the air"); await secs(4.2); ok(g.fish.size() == 1, "in it goes")
	for d in Lib.of_kind(2): for n in d.most: if d.id != &"goldfish" or n > 0: g._add(d, V3(0,.1,0)); Pr.add_to_count(d.count_key())
	ok(g.fish.size() == 18, "%d fish when full" % g.fish.size()); var bad := []; var inside := 0; var spread := 0.0
	for i in 240:
		await secs(.12)
		for f in g.fish:
			if f.position.length() > .47 or f.position.y > .26: bad.append([f.data.id, f.position])
			if f.position.y < f.TOWER_TOP and Vector2(f.position.x-f.TOWER.x, f.position.z-f.TOWER.z).length() < .055: inside += 1
			spread = maxf(spread, f.position.distance_to(g.fish[0].position))
	ok(bad.is_empty(), "nobody leaves the water %s" % [bad.slice(0,3)]); ok(inside < 60, "nor swims through the tower (%d of 4320)" % inside); ok(spread > .4, "they use the room")
	g.get_node("Interactable").interact(); await secs(1.2); var first: int = g._index; await act("shape_next"); await wait_for(func(): return g._index != first and g._chosen().position.distance_to(g._chosen().called_to) < .16, 14.0); ok(g._index != first and g._chosen().position.distance_to(g._chosen().called_to) < .16, "the chosen one comes to the glass"); await act("use_item"); await secs(.2); ok(g.fish.any(func(f): return f._velocity.length() > .2), "a tap scatters them"); await act("put_away"); await secs(1.2)
	E.note_played.emit(1, V3(-1,1,0)); await secs(3); var near := 0
	for f in g.fish: if f.called_to.is_finite(): near += 1
	ok(near == 18, "the lute gathers them"); await secs(2); ok(not g.fish[0].called_to.is_finite(), "for a while")
	E.bumped.emit(g.get_node("Body"), g.global_position, V3(2,0,0)); await secs(.3); ok(g._slosh > .1, "a bump sloshes"); await secs(16); ok(g._slosh < .01, "and settles"); var again = load("res://props/aquarium.tscn").instantiate(); root.add_child(again); ok(again.fish.size() == 18, "all back on the next visit"); again.queue_free()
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
	pl.global_position = V3(0,.02,1); face(.4); await secs(1.5); var eyes: Vector3 = pl.head_position(); ok(not r._body.awake and not r._body.visible, "asleep while nobody looks"); m.set_process(false); r.watched = true; await secs(1.5); ok(r._eyes_at.distance_to(eyes) < .02 and absf(angle_difference(r._yaw, pl._head.global_rotation.y)) < .02, "copies head and eyes"); var B = r._body; var sk = B._skeleton; var seen := {}; sk.skeleton_updated.connect(func(): for q in sk.get_bone_count(): seen[sk.get_bone_name(q)] = sk.global_transform * sk.get_bone_global_pose(q).origin)
	await secs(.2); var up := func(b: String) -> float: return seen.get(b).y - pl.global_position.y
	ok(absf(up.call("foot.l")-.17) < .05 and absf(up.call("foot.r")-.17) < .05 and absf(up.call("eye.l")-1.6) < .09, "stands on the floor, eye to eye %.2f %.2f" % [up.call("foot.l"), up.call("eye.l")]); ok(range(B._mesh.mesh.get_surface_count()).all(func(i): return B._mesh.get_surface_override_material(i) != null), "dressed")
	var chest: Vector3 = seen.get("chest"); var out: Vector3 = -B.global_basis.z.normalized(); ok(range(4).all(func(i): return (seen.get("beard_%d" % i)-chest).dot(out) > .22), "the beard hangs before the robe")
	pl._head.rotation.y = 1.9; await secs(.12); ok(absf(angle_difference(r._yaw, pl._head.global_rotation.y)) < .05, "at once"); face(0.0); await secs(1); E.buzz_added.emit(&"beer", .9); await secs(3); pl._head.rotation.y = 1.0; await secs(.12); ok(absf(angle_difference(r._yaw, pl._head.global_rotation.y)) > .25, "late when drunk"); E.sober_requested.emit(); await secs(3); pl._head.rotation.y = 0.0; await secs(.15); ok(absf(angle_difference(r._yaw, pl._head.global_rotation.y)) < .05, "prompt when sober")
	N("PipeStand").get_node("PipeSpot").interact(); await secs(1.5); var item = pl.get_node("Head/Camera/Hands").home.item; var bowl = r._held._twins[r._held._originals.find(item.get_node("Bowl"))]; ok(seen.get("fingers.r").distance_to(bowl.global_position) < .12, "holds what is held, off by %.3f" % seen.get("fingers.r").distance_to(bowl.global_position)); ok(bowl.layers == 32 and item.get_node("Bowl").layers == 64, "the real one is only for the player"); item.set_process(false); item.lift = 1.0; await secs(1.0); var stem = r._held._twins[r._held._originals.find(item.get_node("Stem"))]; ok(stem.global_position.distance_to(seen.get("mouth")) < .14, "smokes with the mouth, off by %.3f" % stem.global_position.distance_to(seen.get("mouth"))); item.set_process(true); await act("put_away"); await secs(1.5); ok(item.get_node("Bowl").layers == 1 and r._held._twins.is_empty(), "and lets go"); var w = pl.get_node("Head/Camera/Wand"); E.spell_requested.emit(w.GUST, N("Fireplace"), func(): pass); await secs(.8); ok(r._pose.reach[1] > .9 and r._casting.visible, "casts along"); await secs(3); ok(r._pose.reach[1] == 0.0, "and puts it away")
	pl.velocity = V3(0,0,-2); Input.action_press("move_forward"); await secs(.5); ok(B.playing() == &"Walking_A" and B._clips.speed_scale > 0, "walks"); Input.action_release("move_forward"); Input.action_press("move_back"); await secs(.6); ok(B.playing() == &"Walking_A" and B._clips.speed_scale < 0, "and backwards"); Input.action_release("move_back"); await secs(.6); ok(B.playing() == &"Idle", "and stops")
	Input.action_press("crouch"); await secs(1); ok(up.call("eye.l") < 1.32 and up.call("foot.l") > .1 and up.call("foot.l") < .24, "crouches with its feet on the floor %.2f %.2f" % [up.call("eye.l"), up.call("foot.l")]); Input.action_release("crouch"); await secs(1)
	N("Armchair").get_node("Interactable").interact(); await secs(2.4); ok(B.playing() == &"Sit_Chair_Idle" and seen.get("hips").distance_to(N("Armchair").to_global(V3(0,.46,.15))) < .16, "sits %s" % N("Armchair").to_local(seen.get("hips"))); await act("jump"); await secs(1.4); ok(B.playing() == &"Idle", "stands"); N("Hammock").get_node("Interactable").interact(); await secs(2.6); ok(r._lying == 1.0 and seen.get("foot.l").y > .65 and seen.get("hips").y > .55, "lies in the hammock %.2f %.2f" % [seen.get("hips").y, seen.get("foot.l").y]); await act("jump"); await secs(1.6)
	var by := func(id: String, s: float) -> void: T.begin(T.all.filter(func(t): return str(t.id) == id)[0]); T._elapsed = s; await secs(2.0)
	await by.call("moon_caps", 60.0); await secs(4.0); ok(pl.size < .1 and absf(up.call("eye.l") - pl._head.position.y) < .012, "as small as the player: %.2f, eyes at %.3f and %.3f" % [pl.size, up.call("eye.l"), pl._head.position.y]); ok(maxf(r._pose.reach[0], r._pose.reach[1]) == 0.0, "arms at its sides"); pl._head.rotation.x = .3; await secs(.4); ok(absf(r._pitch - .3) < .05 and r._pose.head.x > .2, "and looks where the player looks"); pl._head.rotation.x = 0.0
	N("Armchair").get_node("Interactable").interact(); await secs(2.8); var cushion: float = N("Armchair").get_node("Seat").eye.global_position.y - r.SEAT_BELOW_EYES if N("Armchair").has_node("Seat") else .5; ok(B.playing() == &"Sit_Floor_Idle" and absf(seen.get("hips").y - cushion) < .06, "tiny on the cushion of the armchair %.2f %.2f" % [seen.get("hips").y, cushion]); await act("jump"); await secs(1.6); E.sober_requested.emit(); await secs(4)
	await by.call("toad_venom", 14.0); ok(r._pose.third_eye > .02 and r._pose.grin > .1 and WizardClothes.material(&"skin").get_shader_parameter("toad") > .1, "something else comes through"); T._finish(); await secs(1.5); ok(r._pose.third_eye < .01 and r._pose.grin < .01 and WizardClothes.material(&"skin").get_shader_parameter("toad") < .01, "and is gone"); m.set_process(true)
	await by.call("prism_tabs", 80.0); var a: Vector3 = m.to_global(V3(0,1.6,1.5)); pl.global_position = Vector3(a.x,.02,a.z); pl._head.look_at(m.to_global(V3(0,1.4,0))); await secs(.3); ok(m._material.get_shader_parameter("facets") > .3, "the glass has corners"); E.sober_requested.emit(); await secs(4); ok(m._material.get_shader_parameter("facets") < .01, "and none sober"); pl.respawn(); await secs(.3); ok(r._eyes_at.distance_to(pl.head_position()) < .1, "keeps up with a reset")

func t_arms() -> void:
	# the arms before the player's eyes are those of the reflection, and hold what they hold
	var arms := main.find_children("*","Node3D",true,false).filter(func(n): return n.get_script() and n.get_script().get_global_name() == &"WizardArm"); ok(arms.size() >= 12, "%d arms" % arms.size())
	ok(main.find_children("Cuff","MeshInstance3D",true,false).filter(func(n): return n.layers == 64).is_empty(), "none of the old ones left"); var skin = WizardClothes.material(&"skin"); var bad := []
	for a in arms:
		var m: MeshInstance3D = a.find_children("*","MeshInstance3D",true,false)[0]
		if m.layers != 64 or range(m.mesh.get_surface_count()).all(func(i): return m.get_surface_override_material(i) != skin): bad.append(a.get_path())
	ok(bad.is_empty(), "same skin, seen by the player only %s" % [bad]); var worn = WizardClothes.worn; var other = worn.duplicate(); other.robe = Color.RED; WizardClothes.wear(other); ok(WizardClothes.material(&"robe").get_shader_parameter("albedo") == Color.RED, "one change of clothes reaches everybody"); WizardClothes.wear(worn)
	# fingers close around the handle: at least one finger tip on the far side of it, none far away
	for q in [["Kitchen/%CupHome",.092],["ApothecaryTable/%TankardHome",.085]]:
		var home = N(q[0].get_slice("/",0)).get_node_or_null(q[0].get_slice("/",1)); if home == null: home = main.find_children("*","Node3D",true,false).filter(func(n): return n.get_script() and n.get_script().get_global_name() == &"ItemHome" and n.item and n.item.get_script().get_global_name() == &"Tankard")[0]
		var a = home.item.get_node("Hand/Arm"); var sk: Skeleton3D = a._skeleton; for b in ["fingers.r","tips.r","thumb.r"]: var d: float = (sk.global_transform * sk.get_bone_global_pose(sk.find_bone(b)).origin).distance_to(home.item.get_node("Hand").global_position); ok(d < q[1], "%s at the handle of the %s, %.3f" % [b, home.item.name, d])
	# in the mirror the cup stays in the hand and at the lips, however empty
	var m = N("Mirror"); var r = pl.get_node("Reflection"); m.set_process(false); r.watched = true; pl.global_position = V3(0,.02,1); var B = r._body; var sk = B._skeleton; var seen := {}; sk.skeleton_updated.connect(func(): for b in ["fingers.r","mouth"]: seen[b] = sk.global_transform * sk.get_bone_global_pose(sk.find_bone(b)).origin)
	var cup = N("Kitchen")._cup; cup.tea = N("Kitchen").teas[0]; cup.fill = 1.0; E.item_requested.emit(N("Kitchen").get_node("%CupHome")); await secs(2.0); cup.set_process(false)
	var mine = cup.get_node("Hand/Arm"); var ms: Skeleton3D = mine._skeleton; var own: float = (ms.global_transform * ms.get_bone_global_pose(ms.find_bone("fingers.r")).origin).distance_to(mine.global_position) / mine.global_basis.get_scale().x * r.SCALE
	for f in [1.0,.6,.2,0.0]: cup.fill = f; cup.lift = 1.0; await secs(.6); var at: Transform3D = r._held.global_transform; var rim: Vector3 = at * V3(0,.09,.05); var grip: Vector3 = r._pose.grip_at[1].origin; ok(rim.distance_to(seen.mouth) < .12 and absf(grip.distance_to(seen["fingers.r"]) - own) < .012, "a sip at %.1f: lips %.3f, hand %.3f of %.3f" % [f, rim.distance_to(seen.mouth), grip.distance_to(seen["fingers.r"]), own])
	cup.set_process(true); m.set_process(true)
	# the petting arm always reaches back to the shoulder
	var hand = main.find_children("*","Node3D",true,false).filter(func(n): return n.get_script() and n.get_script().get_global_name() == &"PettingHand")[0]; var cam: Transform3D = pl._camera.global_transform
	for d in [.45,.9]: hand.show(); hand.rest_on(cam * V3(0,-.3,-d), Vector3.UP, cam); var arm = hand.get_node("%Arm"); var end: Vector3 = arm.wrist() + arm.global_basis.orthonormalized() * arm.forearm.normalized() * (arm.stretch + .36); ok(end.distance_to(cam * hand.SHOULDER) < .16, "the sleeve ends at the shoulder, off by %.3f" % end.distance_to(cam * hand.SHOULDER))
	hand.hide()
func t_wardrobe() -> void:
	var w = N("Wardrobe"); var WG = load("res://player/wizard/wizard_garment.gd"); var WC = load("res://player/wizard/wizard_clothes.gd"); var RP = load("res://characters/raven_post.gd"); var seen := []; K.moment_passed.connect(func(m): seen.append(str(m)))
	var plum = load("res://player/wizard/outfits/plum.tres"); var same := true
	for q in plum.get_property_list(): if q.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and q.name != "title" and not (plum.get(q.name).is_equal_approx(WC.worn.get(q.name)) if q.type == TYPE_COLOR else plum.get(q.name) == WC.worn.get(q.name)): same = false; print("differs ", q.name)
	ok(same, "the first of everything is the old outfit"); ok(w._open == 0.0 and not w._nobody.visible and not w._nobody.awake, "shut, and nothing at work inside")
	var ids := {}; var keys := []; for g in WG.all():
		ids[g.id] = 1; if g.found_by: keys.append(g.found_by); ok(g.riddle != "", "a riddle for %s" % g.id)
	ok(ids.size() == WG.all().size(), "ids unique")
	for key in keys:
		var id: String = key.get_slice("/",1); var known: bool = ResourceLoader.exists("res://%s/%s.tres" % [{"catch":"fishing/catches","trinket":"trinkets/parcels","codex":"codex/entries"}[key.get_slice("/",0)], id]); ok(known, "%s exists" % key)
	for f in 4: pass
	for d in load("res://fishing/catch_library.gd").of_kind(3): ok(keys.has(d.progress_id()), "%s brings something" % d.id)
	for d in RP.parcels(): ok(keys.has(d.progress_id()), "%s brings something" % d.id)
	# opening, going through, wearing
	w.get_node("Interactable").interact(); await secs(1.8); ok(w._lean.active and w._open > 1.5 and w._nobody.visible, "open"); ok(w.piece == 0 and w.chosen[0] == 0, "begins with what is worn")
	ok(w.PIECES.has("Robe trim") and w.PIECES.has("Hat trim") and not str(w.PIECES).contains("Its"), "plain words"); var widest := 0.0; var inv: Transform3D = w.global_transform.affine_inverse()
	# a headless window cannot bend the mesh itself, so it is done here
	var nm: MeshInstance3D = w._nobody._mesh; var sk: Skeleton3D = w._nobody._skeleton; var cloth := []; var grown := []
	for i in nm.mesh.get_surface_count():
		var mat = nm.get_surface_override_material(i); if mat is ShaderMaterial and mat.shader == w._nobody.NOBODY: continue
		var arr: Array = nm.mesh.surface_get_arrays(i); cloth.append([arr[0], arr[Mesh.ARRAY_BONES], arr[Mesh.ARRAY_WEIGHTS], arr[Mesh.ARRAY_BONES].size()/arr[0].size()])
	var bend := func() -> void:
		grown.clear()
		for i in nm.skin.get_bind_count(): var b: int = nm.skin.get_bind_bone(i); if b < 0: b = sk.find_bone(nm.skin.get_bind_name(i)); grown.append(sk.get_bone_global_pose(b) * nm.skin.get_bind_pose(i))
	sk.skeleton_updated.connect(bend)
	for t in 8:
		w._turn_goal = t*TAU/8; w._turned = w._turn_goal; await secs(.2); await sk.skeleton_updated
		for part in cloth:
			for i in part[0].size():
				var at := Vector3.ZERO; for k in part[3]: at += (grown[part[1][i*part[3]+k]] * part[0][i]) * part[2][i*part[3]+k]
				widest = maxf(widest, absf((inv*(sk.global_transform*at)).x))
	ok(widest > .2 and widest < .337, "a full turn touches nothing, %.3f of .337, %d parts" % [widest, cloth.size()]); w._turn_goal = 0.0; w._turned = 0.0; sk.skeleton_updated.disconnect(bend)
	await act("shape_next"); ok(w.looked_at().id == &"midnight" and WC.worn.robe == plum.robe, "looking is not wearing"); await act("use_item"); ok(WC.worn.robe == Color("26386f") and WC.material(&"robe").get_shader_parameter("albedo") == Color("26386f"), "worn everywhere"); ok("dressed" in seen, "noticed")
	w.chosen[0] = 4; w._show_choice(); await act("use_item"); ok(WC.worn.robe == Color("26386f"), "what is not found cannot be worn")
	await act("move_right"); ok(w.piece == 1 and w.chosen[0] == 1, "the next piece, the last goes back"); await act("shape_previous"); ok(w.chosen[1] == WG.of_slot(1).size()-1, "around the end"); await act("move_left"); await act("move_left"); ok(w.piece == 5, "around the pieces")
	w._lean.leave(); await secs(2.0); ok(w._open == 0.0 and not w._nobody.visible, "shut again")
	# what arrives
	E.catch_landed.emit(load("res://fishing/catches/river_robe.tres"), V3(2,1.5,-9)); await secs(5.5); ok(Pr.has("catch/river_robe") and w._open > .1 and w._open < .3, "caught, and the door stays ajar"); var left := w.get_children().size()
	var shelf: int = N("TrinketShelf")._shown.size(); E.trinket_taken.emit(RP.parcels()[0], V3(-1.3,1.2,-7.3)); await secs(5.5); ok(Pr.has("trinket/black_parcel") and N("TrinketShelf")._shown.size() == shelf, "a parcel, but not for the shelf"); ok(w.get_children().size() == left, "nothing left in the air")
	w.get_node("Interactable").interact(); await secs(1.5); ok(w.looked_at().found_by != "" , "new things first"); for i in 3: w._lean.leave(); await secs(1.4); w.get_node("Interactable").interact(); await secs(1.4)
	w._lean.leave(); await secs(1.6); ok(w._open == 0.0, "all looked at: shut")
	# order of the post
	var got := []; for i in 40:
		var g = RP.next(i); if g == RP.BUTTON: break
		got.append(g); Pr.discover(g.progress_id())
	ok(got.filter(func(g): return "wearable" in g and g.wearable).size() == 2 and got[3].get("wearable") == true, "two more parcels, the first as fourth gift"); ok(got.size() == RP.letters().size()+RP.trinkets().size()+2, "everything is delivered")
	w.find_all(); w.piece = 3; w.chosen[3] = 5; w._wear(); ok("wardrobe_full" in seen, "full"); Pr.save(); var kept: Dictionary = Pr.recall("wearing", {}); ok(str(kept.get(0)) == "midnight" and kept.size() == 6, "kept: %s" % str(kept))
	w.worn.clear(); w.chosen.clear(); WC.wear(plum); w._recall(); ok(WC.worn.robe == Color("26386f") and WC.worn.hat_pattern == 6, "put on again at the start")

func moments() -> Array: var seen := []; K.moment_passed.connect(func(m): seen.append(str(m))); return seen
func t_jar() -> void:
	var seen := moments(); var j = N("JarUniverse"); var texts := []; E.lean_described.connect(func(t): texts.append(t)); ok(j.stars == 0 and j.level == 0, "a universe nobody has touched"); pl.global_position = V3(1.6,.02,-3.8); await secs(.3)
	j.get_node("Interactable").interact(); await secs(1.5); ok(j._lean.active and texts[-1] == j.TEXTS[0], "leaning in"); j.tap(); ok(j.stars == 1 and "star_made" in seen and texts[-1] in j.STAR_LINES, "a tap makes a star"); await secs(.2); ok(j._glass.get_shader_parameter("born") == 1, "which can be seen")
	j._go(1); await secs(3); ok(absf(j._depth - 1) < .02 and texts[-1] == j.TEXTS[1], "down to a sun"); j.tap(); ok(j.stars == 1 and texts[-1] == j.SUN_LINE, "planets wobble"); j._go(1); j._go(1); await secs(4); ok(j.level == 2 and absf(j._depth - 2) < .02, "and to a world, no further"); j.tap(); ok(j._window < .1 and not "sky_tapped" in seen, "the window goes dark"); await secs(2.8); ok("sky_tapped" in seen and j.REPLY_LINE in said, "somebody answers"); ok("sky_tapped" in notes and "jar_universe" in notes, "both in the Grimoire")
	E.lean_ended.emit(); await secs(3); ok(j.level == 0 and j._depth < .05, "stepping back shows the galaxy again"); for n in 40: j._add_star(true)
	ok(j.stars == j.MOST_STARS and texts[-1] == j.FULL_LINE, "it is full at %d" % j.stars); Pr.save(); ok(int(Pr.recall("jar_stars", 0)) == j.MOST_STARS, "remembered")
	var t: float = j._turn; await secs(1); var slow: float = j._turn - t; j.get_node("Bump").bumped.emit(Vector3.RIGHT, 1.0); t = j._turn; await secs(1); ok(j._turn - t > slow * 5, "a bump stirs it")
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
	var cases := [["night","clear","witch"],["day","mist",""],["day","thunderstorm",""],["day","blizzard",""],["night","rain","witch"]]
	for c in cases: C.sweep_to(C.find_time(StringName(c[0]))); C.set_weather(C.find_weather(StringName(c[1]))); await secs(8); ok(str(p._willing()) == c[2], "%s, %s: %s" % [c[0], c[1], p._willing()])
	C.sweep_to(C.find_time(&"day")); C.set_weather(C.find_weather(&"clear")); await secs(8)
	for kind in ["dragon","witch"]:
		for round in 6:
			p._next = 999.0; p.send(StringName(kind)); var closest := 1e9; var low := 1e9; var last: Vector3 = p._flyers[p.who].global_position; var jump := 0.0; var sum := 0.0
			for i in 200:
				var at: Vector3 = p._place(i/200.0); closest = minf(closest, Vector2(at.x,at.z).length()); low = minf(low, at.y)
			ok(closest > (80 if kind == "dragon" else 20) and low > 5, "%s keeps away, %.0f m, %.0f up" % [kind, closest, low]); ok(K.holds(StringName("passer:" + kind)), "is announced"); p.send(&"dragon" if kind == "witch" else &"witch"); ok(p.who == StringName(kind), "not interrupted")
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

# The places of the pads come from the hand's model (left hand: along the fingers, out of the back, to the thumb).
func pad(arm: Node, bone: String, at: Vector3) -> Vector3:
	var S: Skeleton3D = arm._skeleton; var b := S.find_bone(bone+".r"); var h: float = S.get_bone_global_rest(S.find_bone("wrist.r")).origin.y
	return S.global_transform * S.get_bone_global_pose(b) * S.get_bone_global_rest(b).affine_inverse() * Vector3(-at.x, at.y+h, at.z)
func t_grips() -> void:
	var I := Vector3(.926,-.012,.045); var T_ := Vector3(.872,-.018,.082); var F := Vector3(.932,-.012,-.005)
	for q in [["wand", pl.get_node("Head/Camera/Wand/Grip")], ["joint", main.find_child("JointHome", true, false).item]]:
		var arm: Node3D = q[1].find_child("Arm", true, false); arm._swivel = 0.0; arm.arrange(); var back: Transform3D = q[1].global_transform.affine_inverse(); var i: Vector3 = back*pad(arm,"index_tip",I); var t: Vector3 = back*pad(arm,"thumb_tip",T_)
		var a := Vector2(i.x,i.y); var b := Vector2(t.x,t.y); ok(a.length() < .028 and b.length() < .028, "%s: index %.0f and thumb %.0f mm from its middle" % [q[0], a.length()*1000, b.length()*1000]); ok(rad_to_deg(absf(a.angle_to(b))) > 60 and absf(i.z-t.z) < .035, "%s: between thumb and index finger, %.0f degrees apart" % [q[0], rad_to_deg(absf(a.angle_to(b)))])
	var mug: Node3D = main.find_child("TankardHome", true, false).item; var arm2: Node3D = mug.find_child("Arm", true, false); arm2._swivel = 0.0; arm2.arrange(); var into := mug.global_transform.affine_inverse(); var f: Vector3 = into*pad(arm2,"tips",F); var th: Vector3 = into*pad(arm2,"thumb_tip",T_)
	ok(f.x > .06 and f.x < .095 and f.z > -.016 and f.y > .05 and f.y < .145, "tankard: the fingers are through the handle %s" % f); ok(th.y > .14 and th.x < .125, "tankard: the thumb lies on the handle %s" % th)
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

# What was made cheaper, the cat's single lid, eyes that show the weed
func t_slim() -> void:
	var sun: Light3D = main.get_node("RoomEnvironment/Sun"); ok(sun.shadow_caster_mask & 1 == 0 and sun.shadow_caster_mask & (1<<10) != 0, "the sun only asks for large things")
	var table = N("Armchair").find_children("*","MeshInstance3D",true,false).filter(func(m): return m.layers & (1<<10) != 0); ok(not table.is_empty(), "the armchair counts for the sun")
	for w in ["Window","Window2"]: ok(main.get_node("TowerRoom/"+w).find_children("*","MeshInstance3D",true,false).any(func(m): return m.cast_shadow == 1 and m.layers & (1<<10) != 0), "%s still throws its cross" % w)
	var small = main.find_children("*","MeshInstance3D",true,false).filter(func(m): return m.is_visible_in_tree() and m.mesh and m.cast_shadow == 1 and (m.get_aabb().size*m.global_basis.get_scale()).length() < .15 and not m.layers & (1<<5)); ok(small.size() < 40, "%d small things throw shadows" % small.size())
	# the first-person hands of the old wizard are hidden and go in stage 5 of the slim one; until then every hand is there twice
	var hidden_old := func(m) -> bool: return str(m.get_path()).contains("/Arm/") and not m.is_visible_in_tree()
	var tris := 0; for m in main.find_children("*","MeshInstance3D",true,false):
		if m.mesh and not "Railway/Below" in str(m.get_path()) and not hidden_old.call(m): for i in m.mesh.get_surface_count(): tris += (m.mesh.surface_get_array_index_len(i) if m.mesh is ArrayMesh else 0)/3
	ok(tris < 7500000, "%.1f million triangles" % (tris/1e6))
	ok(main.find_children("Sector*","",true,false).size() > 40, "the valley is cut into slices")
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
	Input.action_release("move_forward"); await secs(.8); ok(top > .9, "up the steps to %.2f" % top); ok(pl.is_wading() and loc.call().y < .25 and pl.state == 0, "standing in the water %s" % loc.call()); ok(landed.is_empty(), "no thumps"); ok(said[-1] in t.WARM_LINES or said[-1] in t.COLD_NIGHT_LINES, said[-1])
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
	T.begin(T.all.filter(func(x): return x.id == &"moon_caps")[0]); T._elapsed = 60.0; await secs(5.0); ok(pl.size < .5 and pl._camera.global_position.y > t.get_node("%Water").global_position.y, "the small ones float, eyes at %.2f" % pl._camera.global_position.y); E.sober_requested.emit(); await secs(4.0); ok(pl.is_wading() and pl.size > .95, "and stand again")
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
	for n in ["Leaves","Fireflies"]: ok(W.get_node(n).draw_pass_1.material.get_shader_parameter("around").x > 20, "%s too" % n)
	ok(W.get_node("Drips").draw_pass_1.material is StandardMaterial3D, "drips stay at the roof")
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
		var g = f.get_child(0); var h: float = g.scale.x; var q := PhysicsShapeQueryParameters3D.new(); var s := SphereShape3D.new(); s.radius = h*.17; q.shape = s; q.transform.origin = f.global_position + V3(0,h*.88+.03,0); q.collision_mask = 1
		for o in space.intersect_shape(q): if not "Floor" in str(o.collider.get_path()) and not "ApothecaryTable" in str(o.collider.get_path()) and not "Lute" in str(o.collider.get_path()): hit += 1; print("HIT ", f.global_position, o.collider.get_path())
		var l: Vector3 = door.to_local(f.global_position); if f.global_position.y < 1 and l.z > -.2 and l.z < 2.5 and absf(l.x) < .5+.35*maxf(l.z,0): before += 1
		l = mir.to_local(f.global_position); if f.global_position.y < 1 and l.z > 0 and l.z < 1.8 and absf(l.x) < .6: mirror += 1
	ok(hit == 0, "in nothing (%d)" % hit); ok(before == 0, "none before the small door"); ok(mirror == 0, "none before the mirror")
	T.begin(T.all.filter(func(t): return t.id == &"moon_caps")[0]); T._elapsed = 60.0; await secs(6.0); ok(fs.all(func(f): return f.visible and f.scale.x > .9), "all grown"); var m = R.fungus_materials; ok(m.size() == 3 and fs[0].get_child(0).mesh.get_surface_count() >= 3, "colors"); var used := {}
	for f in fs: for i in f.get_child(0).mesh.get_surface_count(): used[f.get_child(0).mesh.surface_get_material(i)] = 1
	ok(m.all(func(x): return x in used), "they glow with the trip"); T._finish(); await secs(2.0); ok(not R.get_node("%Fungi").visible, "gone")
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
	# every stone on the inside wall lies flat on its side of the wall and reaches into it
	var stones := 0; var bad := 0; var data = JSON.parse_string(FileAccess.get_file_as_string(ProjectSettings.globalize_path("res://dev/props36/in_walls.json")))
	for key in data:
		for i in range(0, data[key].size(), 12):
			var r = data[key].slice(i, i+12); var o := V3(r[3],r[7],r[11]); var z := V3(r[2],r[6],r[10]); var side := floorf(atan2(o.x,-o.z)/deg_to_rad(15)); var g := (side+.5)*deg_to_rad(15); var n := V3(sin(g),0,-cos(g)); stones += 1
			if absf(z.normalized().dot(n)) < .9995 or o.dot(n)+z.length()*.575 < 5.5*cos(deg_to_rad(7.5)): bad += 1; print("LOOSE ", key, " ", o)
	ok(stones > 200 and bad == 0, "%d stones, %d loose" % [stones, bad])
	var O = main.get_node("TowerRoom/Outside"); var seen := []
	for p in [V3(0,.02,0), V3(0,.02,-7.4), V3(-4.7,.02,-5.6)]: pl.global_position = p; await secs(.3); seen.append(O.far.visible)
	ok(seen == [false,true,true], "the outside is drawn only outside: %s" % [seen])
	var tris := 0; for m in O.find_children("*","MeshInstance3D",true,false): for s in m.mesh.get_surface_count(): tris += m.mesh.surface_get_array_index_len(s)/3
	print("TRIANGLES outside ", tris); ok(O.find_children("*","MeshInstance3D",true,false).all(func(m): return m.cast_shadow == 0), "and throws no shadows")

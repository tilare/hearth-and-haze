extends "test15.gd"
# The club of the mice: into the small house, up the stairs, past the bouncer, through the passage, and back.
func H() -> Node3D: return N("SmallDoor")
func Club() -> Node3D: return N("MouseClub")
func by74(id: String): return T.all.filter(func(x): return str(x.id) == id)[0]
# The small are slow by now, and tests have no time: the same ways at the pace of a tall one's child
func brisk() -> void: pl.get_node("%TeaMood").set_process(false) if pl.has_node("%TeaMood") else main.find_child("TeaMood", true, false).set_process(false); pl.haste = 3.3
func small74() -> void: T.begin(by74("moon_caps")); T.skip_stage(); await secs(2.4)
func turn74(goal: Vector3) -> void:
	var h = pl.get_node("Head"); var d: Vector3 = goal - h.global_position; h.rotation.y = atan2(-d.x,-d.z) - pl.global_rotation.y; h.rotation.x = 0
# walks to a place given in the frame of a node; false if it did not get there
func walk74(frame: Node3D, to: Vector3, most := 6.0, near := .022) -> bool:
	var goal: Vector3 = frame.to_global(to); var t := 0.0; Input.action_press("move_forward")
	while t < most:
		turn74(goal); await physics_frame; t += 1.0/60
		if Vector2(pl.global_position.x-goal.x, pl.global_position.z-goal.z).length() < near and absf(pl.global_position.y-goal.y) < .06: Input.action_release("move_forward"); return true
		if absf(pl.global_position.y-goal.y) > 5: Input.action_release("move_forward"); return true
	Input.action_release("move_forward"); print("STUCK at ", frame.to_local(pl.global_position), " on the way to ", to); return false
const UP74 := [Vector3(-.04,.01,.05), Vector3(-.04,.01,-.10), Vector3(.02,.01,-.38), Vector3(-.13,.01,-.40), Vector3(-.205,.01,-.45), Vector3(-.205,.01,-.51), Vector3(.17,.262,-.51), Vector3(.185,.262,-.40), Vector3(.08,.262,-.30), Vector3(-.03,.262,-.17)]
func in74() -> bool:
	pl.global_position = H().to_global(Vector3(-.04,.02,.26)); pl.reset_physics_interpolation(); await secs(.2); H()._interactable.interact(); await secs(2.6)
	for p in UP74: if not await walk74(H(), p): return false
	return true
func past74() -> bool:
	H()._bouncer._interactable.interact(); await secs(2.4)
	return await walk74(H(), Vector3(-.10,.262,-.095)) and await walk74(H(), Vector3(-.18,.262,-.100), 4) and await walk74(H(), Vector3(-.18,.262,-.36), 6)
func t_clubway() -> void:
	brisk()
	var seen := []; K.moment_passed.connect(func(m): seen.append(str(m))); var h = H(); var c = Club()
	pl.global_position = h.to_global(Vector3(-.04,.02,.6)); await secs(.3); h._interactable.interact(); await secs(3.2); ok(not h._is_open and said[-1] in h.TALL_LINES, "nobody large is let in")
	await small74(); ok(pl.size < .1, "small"); ok(await in74(), "in, and up the stairs"); ok(T.keep_small and pl.slim and h.is_upstairs(pl.global_position), "on the landing"); ok("small_door" in seen, "greeted")
	ok(not await walk74(h, Vector3(-.16,.262,-.095), 2.0), "the rope holds"); await walk74(h, Vector3(-.03,.262,-.17)); ok(await past74(), "past the bouncer"); ok(c.is_below(pl.global_position) and K.holds("in_club") and "club_entered" in seen and "bouncer_passed" in seen, "down in the club")
	ok(await walk74(c, Vector3(-1.37,0,.62)) and await walk74(c, Vector3(-1.2,0,.62)) and await walk74(c, Vector3(-.9,0,.5)) and await walk74(c, Vector3(0,0,-.1), 14), "on the dance floor"); await secs(.3); ok(pl.is_on_floor() and absf(c.to_local(pl.global_position).y) < .02, "standing on it")
	T.skip_stage(); T.skip_stage(); await secs(.5); while T.is_active(): T.skip_stage(); await secs(.1)
	await secs(1.5); ok(pl.size < .1 and T.KEPT_LINE in said, "the caps are done, the size stays")
	ok(await walk74(c, Vector3(-.9,0,.5), 14) and await walk74(c, Vector3(-1.2,0,.62)) and await walk74(c, Vector3(-1.36,0,.62)) and await walk74(c, Vector3(-1.37,0,.86), 5), "back out"); ok(not K.holds("in_club") and h.is_upstairs(pl.global_position), "upstairs again")
	ok(await walk74(h, Vector3(-.18,.262,-.100)) and await walk74(h, Vector3(-.10,.262,-.095)), "past the rope"); var down := UP74.duplicate(); down.reverse()
	var all := true
	for p in down: all = all and await walk74(h, p)
	ok(all, "down the stairs"); ok(await walk74(h, Vector3(-.04,.01,.22), 4) and await walk74(h, Vector3(-.04,.01,.45), 5), "out of the door"); await secs(3.0); ok(pl.size > .98 and not T.keep_small and by74("moon_caps").end_line in said, "and grown (%.2f)" % pl.size); await secs(8.0); ok(not h._is_open and h._door.rotation.y > -.01, "the door closes")
func below74() -> Node3D: var c = Club(); c.bring(pl); await until74(func(): return K.holds("in_club"), 6); await secs(.4); return c
func until74(test: Callable, most: float) -> bool:
	var t := 0.0
	while t < most and not test.call(): await secs(.1); t += .1
	return test.call()
# Beer, joint and pipe without bringing anything, and none of it leaves.
func t_clubbar() -> void:
	brisk()
	var c = await below74(); ok(K.holds("in_club") and pl.size < .1, "F1 makes one small and brings them"); var b = c._bar; var hn = pl.get_node("Head/Camera/Hands"); var buzz := []; E.buzz_added.connect(func(k, _a): buzz.append(str(k))); pl.global_position = c.to_global(V3(.80,.004,.05)); await secs(.3)
	var tb = N("ApothecaryTable"); var beers: int = tb._beers; b._barrel.interact(); ok(await until74(func(): return b._mug.held, 7), "a mug, filled"); ok(b._mug.fill > .9, "to the brim (%.2f)" % b._mug.fill)
	b._barrel.interact(); await secs(.4); ok(b._mug.held, "a full one is not filled again"); Input.action_press("use_item"); await secs(2.0); Input.action_release("use_item"); ok(b._mug.fill < .9 and "beer" in buzz, "it is beer (%.2f)" % b._mug.fill); await secs(1.0)
	b._cap.interact(); ok(await until74(func(): return b._joint.held, 4) and not b._mug.held, "a joint, the mug goes back"); ok(b._joint.left > .99, "whole"); await secs(1.2); Input.action_press("use_item"); await secs(2.0); Input.action_release("use_item"); await secs(1.2); ok(b._joint.left < .99 and "joint" in buzz, "and it is one (%.2f)" % b._joint.left)
	await act("put_away"); await secs(1.6); ok(not b._joint.held and b._joint.left == 1.0 and b._joint.visible, "the next one lies ready"); b._pipe_home.request(); ok(await until74(func(): return b._pipe.held if "_pipe" in b else b._pipe_home.item.held, 3), "the pipe"); await secs(1.0); Input.action_press("use_item"); await secs(1.2); Input.action_release("use_item"); await secs(.5); ok(buzz.size() >= 3, "smokes")
	ok(tb._beers == beers, "no rings on the table upstairs"); pl.global_position = c.to_global(V3(-1.37,.004,.62)); await secs(.2); ok(await walk74(c, V3(-1.37,0,.86), 5), "out"); await secs(1.5); ok(hn.state == 0 and not b._pipe_home.is_away(), "the pipe stays at the bar")
	# what one brings along works too, and is at its place upstairs again at once
	E.item_requested.emit(N("PipeStand").get_node("%PipeHome")); await secs(2.0); ok(hn.home != null and hn.state == 2, "their own pipe"); await below74(); await secs(.3); ok(hn.state == 2, "comes along"); await act("put_away"); await secs(.3); ok(hn.state == 0 and not N("PipeStand").get_node("%PipeHome").is_away(), "and is upstairs")
func t_clubseats() -> void:
	brisk()
	var c = await below74()
	for i in 6:
		var s = c.get_node("Seat%d/Seat" % (i+1)); s.interactable.interact(); await secs(1.8); ok(s.is_busy() and pl.state == 2, "seat %d" % (i+1)); var e: Vector3 = c.to_local(pl.get_viewport_camera().global_position); ok(e.y > .08 and e.y < .16, "eyes at %.3f" % e.y); await act("jump"); await secs(1.6); var q: Vector3 = c.to_local(pl.global_position); ok(pl.state == 0 and pl.is_on_floor() and absf(q.y) < .02, "up again at %v" % q)
		ok((i > 3 or await walk74(c, V3(-.15,0,.855), 8)) and await walk74(c, V3(-.72,0,.62), 14), "and away")
# Nobody gets through a wall, wherever they push, walking or jumping, in the club, the passages or the house.
func t_clubwalls() -> void:
	brisk(); pl.spring = 2.5
	var c = await below74(); var h = H(); T.current.peak_seconds = 9999.0; h._is_open = true; var out := []
	for place in [V3(0,.004,.2), V3(-1.2,.004,.62), V3(1.12,.004,.7), V3(1.13,.004,-.2), V3(0,.09,-.95), V3(-1.1,.004,-.9), V3(-1.37,.004,.65), V3(-1.1,.004,.95), V3(1.1,.004,-.95)]:
		for d in 12:
			pl.global_position = c.to_global(place); pl.velocity = V3(0,0,0); pl.reset_physics_interpolation(); pl.get_node("Head").rotation.y = d*TAU/12; Input.action_press("move_forward"); Input.action_press("hurry"); if d % 2: Input.action_press("jump")
			await secs(2.6); for k in ["move_forward","hurry","jump"]: Input.action_release(k)
			var p: Vector3 = c.to_local(pl.global_position); if h.holds(pl.global_position): continue
			if absf(p.x) > 1.45 or absf(p.z) > 1.1 or p.y < -.02 or p.y > .7: out.append([place, d, p])
	ok(out.is_empty(), "nobody leaves the club through a wall %s" % str(out.slice(0,4))); out.clear()
	for place in [V3(-.04,.012,-.1), V3(.05,.012,-.42), V3(-.2,.012,-.4), V3(.185,.266,-.35), V3(-.02,.266,-.2), V3(0,.266,-.42)]:
		for d in 12:
			pl.global_position = h.to_global(place); pl.velocity = V3(0,0,0); pl.reset_physics_interpolation(); pl.get_node("Head").rotation.y = d*TAU/12 + .1; Input.action_press("move_forward"); if d % 2: Input.action_press("jump")
			await secs(2.4); for k in ["move_forward","jump"]: Input.action_release(k)
			var p: Vector3 = h.to_local(pl.global_position); if p.y < -.03 or p.z < -.6 or absf(p.x) > .25 and p.z < .1: out.append([place, d, p])
	ok(out.is_empty(), "nor the house %s" % str(out.slice(0,4)))
# Every piece plays, they follow one another, and nothing of them is heard far away.
func t_clubmusic() -> void:
	var c = Club(); var b = c._beat; ok(b._tracks.size() == 4, "four pieces"); for t in b._tracks: ok(t.seconds() > 88 and t.seconds() < 125 and t.energy.size() > 30 and t.colors.size() % 2 == 0, "%s, %.0f s" % [t.title, t.seconds()])
	await secs(.5); ok(b.nearness == 0.0 and not b._decks[0].playing and not b._decks[1].playing, "silent up here"); pl.global_position = H().to_global(V3(0,.02,.5)); await secs(1.5); ok(b.nearness < .01, "nor for whoever stands before it"); pl.set_physics_process(false); pl.global_position.y = -1.35; await secs(1.5); ok(b.nearness > .02 and b.nearness < .17 and b.cutoff < 130, "a thump at the wall (%.2f)" % b.nearness)
	pl.global_position.y = .02; pl.set_physics_process(true); await below74(); pl.global_position = c.to_global(V3(-.9,.004,.5)); await secs(1.5); ok(b.nearness > .95 and b.cutoff > 15000, "all of it in there"); var last: String = b.track.title
	for i in 4: c.ask_for_next(); await secs(.6); ok(b.track.title != last, "next: " + b.track.title); last = b.track.title
	await secs(3.0); var before: float = b.beats; await secs(2.0); ok(b.beats > before, "the beat goes on (%.2f)" % (b.beats - before)); ok(b._decks.any(func(d): return d.playing), "and something plays"); var bus = AudioServer.get_bus_index("Outside"); ok(AudioServer.get_bus_volume_db(bus) < -40, "no weather down here")
	pl.respawn(); await secs(4.0); ok(not K.holds("in_club") and pl.size < .1 and AudioServer.get_bus_volume_db(bus) > -1 and b.nearness < .001, "nothing of it is left behind")
# Everything in house and club can be looked at and used by somebody of that size.
func t_clubreach() -> void:
	var c = await below74(); T.current.peak_seconds = 9999.0; var X = pl.get_node("Head/Camera/Interactor"); var from := {"club_dj": [c,V3(.09,.09,-.95)], "club_booth": [c,V3(.352,.09,-.95)], "club_barkeep": [c,V3(.89,.004,-.02)], "club_barrel": [c,V3(.89,.004,.12)], "club_mug": [c,V3(.89,.004,.0)], "club_joints": [c,V3(.89,.004,-.20)], "club_pipe": [c,V3(.89,.004,.37)], "small_neighbor": [H(),V3(.0,.012,-.1)], "club_bouncer": [H(),V3(-.0,.266,-.19)]}
	for i in 6: from["club_seat_%d" % (i+1)] = [c, c.to_local(c.get_node("Seat%d/Exit" % (i+1)).global_position)+V3(0,.004,0)]
	H().perform(&"open", [], false)
	for id in from:
		var a = main.find_children("*","Area3D",true,false).filter(func(q): return "prompt" in q and str(q.id) == id)[0]; pl.global_position = from[id][0].to_global(from[id][1]); pl.velocity = V3(0,0,0); await secs(2.5 if id == "small_neighbor" else .5)
		var h = pl.get_node("Head"); var d: Vector3 = a.get_node("Shape").global_position - h.global_position; h.rotation.y = atan2(-d.x,-d.z) - pl.global_rotation.y; h.rotation.x = atan2(d.y, Vector2(d.x,d.z).length()); await secs(.2); ok(X.focused == a, "%s from there (%s)" % [id, X.focused.id if X.focused else "nothing"])
# As small as they are, so small are their steps and jumps; and nothing of the tower is heard down here.
func t_clubsmall() -> void:
	var tall := [0.0, 0.0]; var tiny := [0.0, 0.0]
	for got in [tall, tiny]:
		if is_same(got, tiny): await below74(); pl.global_position = Club().to_global(V3(-.5,.004,.3)); await secs(.5)
		else: pl.global_position = V3(-1.0,.02,2.6); await secs(.4)
		var y0: float = pl.global_position.y; Input.action_press("jump"); await secs(.1); Input.action_release("jump")
		for i in 60: await physics_frame; got[0] = maxf(got[0], pl.global_position.y - y0)
		pl.get_node("Head").global_rotation.y = PI/2; Input.action_press("move_forward"); await secs(.8); got[1] = Vector2(pl.velocity.x, pl.velocity.z).length(); Input.action_release("move_forward"); await secs(.4)
	ok(absf(tiny[0]/tall[0] - .09) < .02, "jumps %.3f m, tall ones %.2f" % [tiny[0], tall[0]]); ok(absf(tiny[1]/tall[1] - .09) < .01, "walks %.3f m a second, tall ones %.2f" % [tiny[1], tall[1]])
	var up := []; var here := []
	for v in main.find_children("*","AudioStreamPlayer3D",true,false): (here if Club().is_below(v.global_position) else up).append(v)
	await secs(.3); ok(up.size() > 100 and up.all(func(v): return v.bus == "Elsewhere"), "%d sounds of the tower are silent %s" % [up.size(), up.filter(func(v): return v.bus != "Elsewhere").map(func(v): return v.name)]); ok(here.size() > 5 and here.all(func(v): return v.bus != "Elsewhere"), "%d down here are not" % here.size()); ok(AudioServer.is_bus_mute(AudioServer.get_bus_index("Elsewhere")), "that bus is mute")
	var late := AudioStreamPlayer3D.new(); late.bus = "Effects"; main.add_child(late); late.global_position = V3(0,2,0); await secs(.1); ok(late.bus == "Elsewhere", "whatever begins later as well")
	pl.respawn(); await secs(1.0); ok(up.all(func(v): return v.bus != "Elsewhere") and late.bus == "Effects", "all of it is back upstairs")
# Songs from outside, with a page that only pretends: the list, the clock, advertisements, the end of a song, and the way back to the DJ's own music.
func pretend(p, film: String, at: float, plays := true, ad := false, long := 200.0) -> void: p.film = film; p.film_at = at; p.playing = plays; p.in_ad = ad; p.length = 0.0 if ad else long; p.over = false
func t_clubsongs() -> void:
	var P = root.get_node("Party"); var c = await below74(); T.current.peak_seconds = 9999.0; var q = c._queue; var p = c._song; var B = c._beat; var seen := []; K.moment_passed.connect(func(m): seen.append(str(m)))
	var A := "aaaaaaaaaa1"; var Z := "zzzzzzzzz_-"; q.add("not a film", "x"); q.add("../../../et", "x"); q.add("abc'def\"ghi", "x"); ok(q.songs.is_empty(), "only names of videos get in"); ok(p.fit_title("  One\n two\u202e  three ") == "One two three" and p.fit_title("x".repeat(300)).length() <= 70 and p.fit_title("") != "", "titles are plain and short")
	c._on_picked(A, "First"); c._on_picked(Z, "Second"); await secs(.2); ok(q.songs.size() == 2 and q.current().title == "First" and not q.begun, "two on the list, the first coming up"); ok(not q.sounding and q.share == 0 and c._dj_talker.talking, "the DJ's own music until it plays, and he says something")
	pretend(p, A, 3.0, true, true); await secs(1.5); ok(not q.sounding and not q.begun, "nobody hears an advertisement"); for i in 40: pretend(p, A, i*.1); await secs(.1)
	ok(q.sounding and q.length == 200.0 and absf(q.elapsed() - 4.0) < 1.7, "it plays (%.1f)" % q.elapsed()); ok(q.share == 1.0 and B._decks.all(func(d): return not d.playing) and B.song_share == 1.0, "in place of his own"); ok("club_song" in seen and K.holds("club_song"), "noticed")
	p.bpm = 128.0; p.sure = 1.0; p._phase = .25; p._phase_told = p._now(); p.level = .9; var b0: float = B.beats; await secs(4.0); ok(absf(B._song_bpm - 128.0) < .5 and B.energy > .8, "the mice find the beat (%.1f, %.2f)" % [B._song_bpm, B.energy]); ok(B.beats > b0, "beats go on")
	pretend(p, A, 90.0); await secs(1.5); ok(absf(q.elapsed() - 90.0) < 3.0, "alone, the clock follows the song (%.1f)" % q.elapsed()); ok(not c._tiles.get_shader_parameter("film_share") < 1.0, "the wall is the film's")
	var d = c._booth._view; d.queue_redraw(); await process_frame; await process_frame; c._booth.get_node("Use").interact(); await secs(1.2); ok(pl.state == 5 and c._booth._lean.active, "leaning in"); d.point_at(Vector2(2200, 500)); await process_frame; await process_frame
	var x: Array = d._spots.map(func(s): return s.at.get_center()) if d._spots else []; if x.is_empty(): d._spots = [{"at": Rect2(0,0,1,1), "go": q.remove.bind(q.songs[1])}]; d.click(Vector2(.5,.5)); print("  (nothing is drawn without a screen)")
	else: d.click(x[1])
	await secs(.2); ok(q.songs.size() == 1, "one taken back"); var e := InputEventMouseButton.new(); e.button_index = 2; e.pressed = true; root.push_input(e); await secs(1.2); ok(pl.state == 0, "and back out")
	c._on_picked(Z, "Second"); p.over = true; await secs(1.5); ok(q.current().film == Z and not q.begun and not q.sounding, "the next one after the end"); c.ask_for_next(); await secs(2.5); ok(q.songs.is_empty() and q.share == 0 and B._decks.any(func(k): return k.playing), "skipped, and his own music is back"); ok(not K.holds("club_song"), "no song any more")
	for i in 15: q.add(A, "Song %d" % i)
	ok(q.songs.size() == 12 and q.is_full(), "twelve at most"); pretend(p, A, 0.0); await secs(1.5); pl.respawn(); await secs(.3); ok(not q.sounding, "silent upstairs"); q.started = P.shared_seconds() - 210.0; await secs(1.5); ok(q.songs.size() == 11 and not q.begun, "the list goes on without anybody"); var state = q.shared_state(); q.songs.clear(); q.take_state(state); ok(q.songs.size() == 11 and q.current().title == "Song 1", "whoever comes later gets the list")
	ok(q.can_remove(q.current(), 1) and not q.can_remove(q._make(99, A, "x", 7), 8) and not q.may(&"add", [A, "x", 7], 8) and not q.may(&"skip", [12345], 1), "nobody takes away what is not theirs")

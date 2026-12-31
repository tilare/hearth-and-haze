extends "test15.gd"
# The club of the mice: into the small house, up the stairs, past the bouncer, through the passage, and back.
func H() -> Node3D: return N("SmallDoor")
func Club() -> Node3D: return N("MouseClub")
func by74(id: String): return T.all.filter(func(x): return str(x.id) == id)[0]
# The small are slow by now, and tests have no time: the same ways at the pace of a tall one's child
func brisk() -> void: pl.get_node("%TeaMood").set_process(false) if pl.has_node("%TeaMood") else main.find_child("TeaMood", true, false).set_process(false); pl.haste = 3.3
func small74() -> void: T.begin(by74("wisecaps")); T.make_small(); T.skip_stage(); await secs(2.4)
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
const UP74 := [Vector3(-.04,.01,.05), Vector3(-.04,.01,-.10), Vector3(-.05,.01,-.28), Vector3(-.177,.01,-.355), Vector3(-.177,.062,-.51), Vector3(.17,.262,-.51), Vector3(.185,.262,-.40), Vector3(.08,.262,-.30), Vector3(-.03,.262,-.17)]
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
	ok(await walk74(c, Vector3(-1.67,0,.97)) and await walk74(c, Vector3(-1.5,0,.97)) and await walk74(c, Vector3(-.95,0,.62)) and await walk74(c, Vector3(0,0,-.1), 14), "on the dance floor"); await secs(.3); ok(pl.is_on_floor() and absf(c.to_local(pl.global_position).y) < .02, "standing on it")
	T.skip_stage(); T.skip_stage(); await secs(.5); while T.is_active(): T.skip_stage(); await secs(.1)
	await secs(1.5); ok(pl.size < .1 and T.KEPT_LINE in said, "the caps are done, the size stays")
	ok(await walk74(c, Vector3(-.95,0,.62), 14) and await walk74(c, Vector3(-1.5,0,.97)) and await walk74(c, Vector3(-1.66,0,.97)) and await walk74(c, Vector3(-1.67,0,1.21), 5), "back out"); ok(not K.holds("in_club") and h.is_upstairs(pl.global_position), "upstairs again")
	ok(await walk74(h, Vector3(-.18,.262,-.100)) and await walk74(h, Vector3(-.10,.262,-.095)), "past the rope"); var down := UP74.duplicate(); down.reverse()
	var all := true
	for p in down: all = all and await walk74(h, p)
	ok(all, "down the stairs"); ok(await walk74(h, Vector3(-.04,.01,.22), 4) and await walk74(h, Vector3(-.04,.01,.45), 5), "out of the door"); await secs(3.0); ok(pl.size > .98 and not T.keep_small and by74("wisecaps").end_line in said, "and grown (%.2f)" % pl.size); await secs(8.0); ok(not h._is_open and h._door.rotation.y > -.01, "the door closes")
func below74() -> Node3D: var c = Club(); c.bring(pl); await until74(func(): return K.holds("in_club"), 6); await secs(.4); return c
func until74(test: Callable, most: float) -> bool:
	var t := 0.0
	while t < most and not test.call(): await secs(.1); t += .1
	return test.call()
# Beer, joint and pipe without bringing anything, and none of it leaves.
func t_clubbar() -> void:
	brisk()
	var c = await below74(); ok(K.holds("in_club") and pl.size < .1, "F1 makes one small and brings them"); var b = c._bar; var hn = pl.get_node("Head/Camera/Hands"); var buzz := []; E.buzz_added.connect(func(k, _a): buzz.append(str(k))); pl.global_position = c.to_global(V3(1.08,.004,.05)); await secs(.3)
	var tb = N("ApothecaryTable"); var ash: float = tb._ash; b._barrel.interact(); ok(await until74(func(): return b._mug.held, 7), "a mug, filled"); ok(b._mug.fill > .9, "to the brim (%.2f)" % b._mug.fill)
	b._barrel.interact(); await secs(.4); ok(b._mug.held, "a full one is not filled again"); Input.action_press("use_item"); await secs(2.0); Input.action_release("use_item"); ok(b._mug.fill < .9 and "beer" in buzz, "it is beer (%.2f)" % b._mug.fill); await secs(1.0)
	var many: int = b._roller.count(); b._cap.interact(); ok(await until74(func(): return b._joint.held, 4) and not b._mug.held, "a joint, the mug goes back"); ok(b._joint.left > .99 and b._joint.visible and b._roller.count() == many - 1, "whole, and gone from the tray"); await secs(1.2); Input.action_press("use_item"); await secs(2.0); Input.action_release("use_item"); await secs(1.2); ok(b._joint.left < .99 and "joint" in buzz, "and it is one (%.2f)" % b._joint.left)
	await act("put_away"); await secs(1.6); ok(not b._joint.held and b._joint.left == 1.0 and not b._joint.visible, "what is left goes into the ashes"); b._roller._share = .88; many = b._roller.count(); ok(await until74(func(): return b._roller.count() == many + 1, 6), "the next one is rolled"); b._roller._ready_ones = 0; b._cap.interact(); await secs(1.0); ok(not b._joint.held, "none from an empty tray"); b._roller._ready_ones = 8; b._roller._share = .88; await secs(3.0); ok(b._roller.count() == 8, "and never more than fit"); b._pipe_home.request(); ok(await until74(func(): return b._pipe.held if "_pipe" in b else b._pipe_home.item.held, 3), "the pipe"); await secs(1.0); Input.action_press("use_item"); await secs(1.2); Input.action_release("use_item"); await secs(.5); ok(buzz.size() >= 3, "smokes")
	ok(tb._ash == ash, "no ash on the table upstairs"); pl.global_position = c.to_global(V3(-1.67,.004,.97)); await secs(.2); ok(await walk74(c, V3(-1.67,0,1.21), 5), "out"); await secs(1.5); ok(hn.state == 0 and not b._pipe_home.is_away(), "the pipe stays at the bar")
	# what one brings along works too, and is at its place upstairs again at once
	E.item_requested.emit(N("PipeStand").get_node("%PipeHome")); await secs(2.0); ok(hn.home != null and hn.state == 2, "their own pipe"); await below74(); await secs(.3); ok(hn.state == 2, "comes along"); await act("put_away"); await secs(.3); ok(hn.state == 0 and not N("PipeStand").get_node("%PipeHome").is_away(), "and is upstairs")
func t_clubseats() -> void:
	brisk()
	var c = await below74()
	for one in range(1,14).map(func(i): return "Seat%d" % i) + range(1,6).map(func(i): return "Stool%d" % i):
		var s = c.get_node(one + "/Seat"); s.interactable.interact(); await secs(1.8); ok(s.is_busy() and pl.state == 2, one); var e: Vector3 = c.to_local(pl.get_viewport_camera().global_position); var fl: float = c.to_local(s.exit.global_position).y; ok(e.y - fl > .08 and e.y - fl < .16, "eyes at %.3f" % (e.y - fl))
		await act("jump"); await secs(1.6); var q: Vector3 = c.to_local(pl.global_position); ok(pl.state == 0 and pl.is_on_floor() and absf(q.y - fl) < .02, "up again at %v" % q)
		var to: Array = [V3(q.x,0,.95), V3(-.85,0,.80)] if one in ["Seat1","Seat2","Seat3","Seat4"] else [V3(-1.21,.44,-.02)] if one in ["Seat7","Seat8","Seat9","Seat10"] else [V3(q.x-.04,.44,1.15), V3(.60,.44,1.10)] if one in ["Seat5","Seat6"] else [V3(-2.02,.115,-.53), V3(-1.75,.115,-.62), V3(-1.30,0,-.62)] if one.begins_with("Seat") else [V3(.95,0,0)]
		var got := true
		for t in to: got = got and await walk74(c, t, 9)
		ok(got, "and away")
# One gets everywhere in the hall on foot: up on the gallery and all around it, behind the DJ, into the jar and the washroom.
func t_clubtour() -> void:
	brisk(); var c = await below74(); T.current.peak_seconds = 9999.0
	for way in [["the bar", V3(-1.45,0,.97), V3(-.9,0,.72), V3(.9,0,.62), V3(1.08,0,.03)], ["the gallery", V3(1.05,0,.80), V3(1.50,0,1.11), V3(1.10,.22,1.11), V3(.70,.44,1.11), V3(.30,.44,1.15), V3(-.86,.44,1.15), V3(-1.18,.44,.95), V3(-1.19,.44,.0), V3(-1.25,.44,-.62)],
		["and down again", V3(-1.19,.44,.0), V3(-1.18,.44,.95), V3(-.86,.44,1.15), V3(.30,.44,1.15), V3(.70,.44,1.11), V3(1.10,.22,1.11), V3(1.52,0,1.11)], ["the DJ", V3(1.53,0,.90), V3(1.05,0,.72), V3(.60,0,-.62), V3(.60,.09,-.9), V3(.62,.09,-1.155), V3(.36,.15,-1.15), V3(.13,.15,-1.18)], ["the jar", V3(.36,.15,-1.15), V3(.62,.09,-1.155), V3(.60,.09,-.9), V3(.60,0,-.64), V3(-1.20,0,-.62), V3(-1.74,.115,-.62), V3(-2.0,.115,-.70)], ["the washroom", V3(-1.74,.115,-.62), V3(-1.25,0,-.62), V3(-1.25,0,.10), V3(-1.45,0,.10), V3(-1.75,0,.10), V3(-1.85,0,.45), V3(-1.75,0,.43), V3(-1.40,0,.43)], ["the cloakroom", V3(-1.14,0,1.0)]]:
		var got := true
		for p in way.slice(1): got = got and await walk74(c, p, 12)
		ok(got, "to " + way[0])
# Nobody gets through a wall, wherever they push, walking or jumping, in the club, the passages or the house.
func t_clubwalls() -> void:
	brisk(); pl.spring = 2.5
	var c = await below74(); var h = H(); T.current.peak_seconds = 9999.0; h._is_open = true; var out := []
	for place in [V3(0,.004,.2), V3(-1.45,.004,.9), V3(1.40,.004,.95), V3(1.41,.004,-.2), V3(0,.154,-1.2), V3(-1.45,.004,-1.0), V3(-1.67,.004,1.0), V3(-1.4,.004,1.25), V3(1.45,.004,-1.2), V3(-1.9,.13,-.62), V3(-1.9,.004,.3), V3(-1.4,.45,0.1), V3(.6,.45,1.2), V3(-1.4,.45,-.65), V3(1.0,.35,1.11)]:
		for d in 8:
			pl.global_position = c.to_global(place); pl.velocity = V3(0,0,0); pl.reset_physics_interpolation(); pl.get_node("Head").rotation.y = d*TAU/8; Input.action_press("move_forward"); Input.action_press("hurry"); if (d / 2) % 2: Input.action_press("jump")
			await secs(2.6); for k in ["move_forward","hurry","jump"]: Input.action_release(k)
			var p: Vector3 = c.to_local(pl.global_position); if h.holds(pl.global_position): continue
			if p.x > 1.62 or p.x < (-1.62 if p.z < -.96 or p.z > .64 and p.z < .85 else -2.45) or absf(p.z) > 1.36 or p.y < -.02 or p.y > .95: out.append([place, d, p])
	ok(out.is_empty(), "nobody leaves the club through a wall %s" % str(out.slice(0,4)))
func t_housewalls() -> void:
	brisk(); pl.spring = 2.5
	await below74(); var h = H(); T.current.peak_seconds = 9999.0; h._is_open = true; var out := []
	for place in [V3(-.04,.012,-.1), V3(.05,.012,-.42), V3(-.18,.012,-.355), V3(-.18,.066,-.51), V3(.13,.012,-.40), V3(.185,.266,-.35), V3(-.02,.266,-.2), V3(0,.266,-.42)]:
		for d in 12:
			pl.global_position = h.to_global(place); pl.velocity = V3(0,0,0); pl.reset_physics_interpolation(); pl.get_node("Head").rotation.y = d*TAU/12 + .1; Input.action_press("move_forward"); if d % 2: Input.action_press("jump")
			await secs(2.4); for k in ["move_forward","jump"]: Input.action_release(k)
			var p: Vector3 = h.to_local(pl.global_position); if p.y < -.03 or p.z < -.6 or absf(p.x) > .25 and p.z < .1: out.append([place, d, p])
	ok(out.is_empty(), "nor the house %s" % str(out.slice(0,4)))
# Every piece plays, they follow one another, and nothing of them is heard far away.
func t_clubmusic() -> void:
	var c = Club(); var b = c._beat; ok(b._tracks.size() == 10, "ten pieces"); for t in b._tracks: ok(t.seconds() > 88 and t.seconds() < 125 and t.energy.size() > 30 and t.colors.size() % 2 == 0, "%s, %.0f s" % [t.title, t.seconds()])
	await secs(.5); ok(b.nearness == 0.0 and not b._decks[0].playing and not b._decks[1].playing, "silent up here"); pl.global_position = H().to_global(V3(0,.02,.5)); await secs(1.5); ok(b.nearness < .01, "nor for whoever stands before it"); pl.set_physics_process(false); pl.global_position.y = -1.35; await secs(1.5); ok(b.nearness > .02 and b.nearness < .17 and b.cutoff < 130, "a thump at the wall (%.2f)" % b.nearness)
	pl.global_position.y = .02; pl.set_physics_process(true); await below74(); pl.global_position = c.to_global(V3(-.9,.004,.5)); await secs(1.5); ok(b.nearness > .95 and b.cutoff > 15000, "all of it in there"); var last: String = b.track.title
	for i in 10: c.ask_for_next(); await secs(.6); ok(b.track.title != last, "next: " + b.track.title); last = b.track.title
	await secs(3.0); var before: float = b.beats; await secs(2.0); ok(b.beats > before, "the beat goes on (%.2f)" % (b.beats - before)); ok(b._decks.any(func(d): return d.playing), "and something plays"); var bus = AudioServer.get_bus_index("Outside"); ok(AudioServer.get_bus_volume_db(bus) < -40, "no weather down here")
	pl.respawn(); await secs(4.0); ok(not K.holds("in_club") and pl.size < .1 and AudioServer.get_bus_volume_db(bus) > -1 and b.nearness < .001, "nothing of it is left behind")
# Everything in house and club can be looked at and used by somebody of that size.
func t_clubreach() -> void:
	var c = await below74(); T.current.peak_seconds = 9999.0; var X = pl.get_node("Head/Camera/Interactor"); var from := {"club_dj": [c,V3(.10,.154,-1.20)], "club_booth": [c,V3(.352,.154,-1.13)], "club_barkeep": [c,V3(1.19,.004,-.02)], "club_barrel": [c,V3(1.19,.004,.12)], "club_mug": [c,V3(1.19,.004,.0)], "club_joints": [c,V3(1.19,.004,-.215)], "club_pipe": [c,V3(1.19,.004,.37)], "club_roller": [c,V3(1.19,.004,-.17)], "small_neighbor": [H(),V3(.0,.012,-.1)], "smaller_door": [H(),V3(.045,.012,-.36)], "club_bouncer": [H(),V3(-.0,.266,-.19)]}
	from["club_bliss"] = [c,V3(1.19,.004,.17)]; from["club_fizzer"] = [c,V3(1.19,.004,.17)]; from["club_cloak"] = [c,V3(-1.14,.004,.99)]; from["club_stall"] = [c,V3(-1.92,.004,.31)]; from["club_fog"] = [c,V3(-.98,.004,-.60)]; from["club_popper"] = [c,V3(.93,.004,-.60)]
	for i in 13: from["club_seat_%d" % (i+1)] = [c, c.to_local(c.get_node("Seat%d/Exit" % (i+1)).global_position)+V3(0,.004,0)]
	for i in 5: from["club_stool_%d" % (i+1)] = [c, c.to_local(c.get_node("Stool%d/Exit" % (i+1)).global_position)+V3(0,.004,0)]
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
# Bliss Bombs: it takes over from Wisecaps, comes in waves, and may be taken again once it wears off
func bliss() -> Object: return by74("bliss_bombs")
func t_blisstrip() -> void:
	var ended := []; E.trip_ended.connect(func(t): ended.append(str(t.id))); var begun := []; E.trip_started.connect(func(t): begun.append(str(t.id)))
	var B = bliss(); T.begin(by74("star_tincture")); await secs(.3); ok(not T.offer(B), "refused on another trip"); T.start_over(); await secs(.2)
	await below74(); ok(T.offer(B), "but not on Wisecaps"); T.begin(B); ok(ended == ["wisecaps"] and str(T.current.id) == "bliss_bombs" and K.holds("tripping"), "it takes over"); await secs(1); ok(pl.size < .1, "still small")
	pl.global_position = V3(0,.1,1.5); await secs(3); ok(pl.size > .98 and T.is_active() and by74("wisecaps").end_line in said, "grown outside, the trip goes on")
	ok(not T.offer(B), "no second one while it comes up"); T.skip_stage(); await secs(.2); ok(T.stage == 2 and T.strength > .97, "opens in one swell (%.2f)" % T.strength); ok(not T.offer(B), "nor during the high")
	T._elapsed = 24.0; await secs(.2); ok(absf(T.strength - .55) < .01, "then rests (%.2f)" % T.strength); var low := 9.0; var starts := []; var was := 0.0; var t0: float = T._elapsed
	T.hurry_wave(); ok(T._wave_due - T._wave_to > 29.9, "never sooner than 30 s after the last"); Engine.time_scale = 8.0; var f := 0
	while T.stage == 2 and f < 60*40:
		await process_frame; f += 1
		if T.wave > 0 and was <= 0: starts.append(T._elapsed)
		was = T.wave; low = minf(low, T.strength)
	Engine.time_scale = 1.0; ok(starts.size() >= 3 and starts.size() <= 4 and low > .54, "waves at %s, never below %.2f" % [str(starts), low]); var gaps := true
	for i in starts.size()-1: gaps = gaps and starts[i+1]-starts[i] > 49
	ok(gaps, "well apart"); ok(T.stage == 3, "wears off"); T._elapsed = 20.0; await secs(.2); var s0: float = T.strength; ok(T.offer(B), "now another is welcome"); T.begin(B); await secs(.1); ok(T.stage == 1 and T.strength > s0 - .03, "from where one is (%.2f, %.2f)" % [s0, T.strength]); await secs(15.2); ok(T.stage == 2 and T.strength > .9, "back up within 15 s")
	ok(ended == ["wisecaps"], "without an end in between"); T.skip_stage(); await secs(.2); T._elapsed = 58.0; await secs(.1); T.begin(B); await secs(15.3); ok(T.stage == 2, "as often as one likes")
	T._elapsed = 60.0; T._wave_to = 0.0; T._wave_due = 999.0; T.hurry_wave(); await secs(.3); ok(T._wave_from > 59, "something nice brings the next at once"); var env: Environment = main.get_node("RoomEnvironment")._environment; ok(env.glow_intensity > 1.0, "lights bloom (%.2f)" % env.glow_intensity)
	var mu := AudioServer.get_bus_index("Music"); var on: Callable = func(kind): return range(AudioServer.get_bus_effect_count(mu)).any(func(i): return is_instance_of(AudioServer.get_bus_effect(mu, i), kind) and AudioServer.is_bus_effect_enabled(mu, i))
	ok(on.call(AudioEffectLowShelfFilter), "deeper bass")
	E.sober_requested.emit(); await secs(2.4); ok(not T.is_active() and absf(env.glow_intensity - .7) < .001 and absf(env.glow_hdr_threshold - 1.1) < .001 and env.get_glow_level(6) == Environment.new().get_glow_level(6), "the bell ends it, and lights are as before"); ok(not on.call(AudioEffectLowShelfFilter) and not on.call(AudioEffectLowPassFilter), "the bass, too")
	var se = root.get_node("Settings"); T.begin(B); T.skip_stage(); await secs(.4); var full: float = env.glow_intensity; se.trip_intensity = .2; await secs(.3); ok(env.glow_intensity < .7 + (full - .7) * .5, "weaker at a low intensity (%.2f, %.2f)" % [full, env.glow_intensity]); se.trip_intensity = 1.0
	pl.get_node("Emotes").perform(&"sway"); T._elapsed = 60.0; T._wave_to = 0.0; T._wave_due = 999.0; await secs(3.0); ok(T._wave_from < 59, "not at once"); await secs(1.6); ok(T._wave_from > 59, "dancing brings the next")

# The soda fountain: Fizzwick drops a tablet into the glass and fills it up, and the trip begins with the last gulp.
func t_blissbar() -> void:
	brisk(); var moments := []; K.moment_passed.connect(func(m): moments.append(str(m)))
	var c = await below74(); var d = c._bar._bliss; var g = d._glass; var hn = pl.get_node("Head/Camera/Hands"); pl.global_position = c.to_global(V3(1.17,.004,.15)); await secs(.3)
	ok(d.interactable.prompt == d.ASK and absf(g.fill - g.WAITING) < .01 and not g.shape and not g._straw.visible, "a little water"); c._bar._bliss_home.request(); await secs(1.2); ok(g.held, "one may hold the water"); g.use(); g.stop_using(); ok(absf(g.fill - g.WAITING) < .01 and g.WATER_LINE in said, "and be told"); await act("put_away"); await secs(1.5)
	var z = c._bar._fizzer; z._use.interact(); await secs(.3); ok(z.is_busy() and not d.interactable.enabled and z._mouse._next == ClubMouse.Dance.FIZZ, "she takes one out"); z._use.interact(); await secs(.2); ok(z.is_busy(), "asking twice changes nothing"); ok(await until74(func(): return d.morsel.visible, 4), "it falls"); ok(await until74(func(): return z._stream.visible, 3) and z._lever.rotation.z < -.3, "soda"); ok(await until74(func(): return g.held, 7) and g.shape and g.mixed > .99 and g.fill > .99 and g._straw.visible, "mixed, full, and in the hand (%s, %.2f)" % [g.shape, g.fill]); ok(not z.is_busy() and not z._stream.visible and absf(z._lever.rotation.z) < .01 and z._mouse._next == ClubMouse.Dance.POLISH, "she polishes again"); ok(d._home.basis.get_scale().y > .9 and not d.morsel.visible, "the tablet is gone"); await secs(1.0)
	Input.action_press("use_item"); await secs(1.7); Input.action_release("use_item"); ok(g.fill < .8 and g.fill > .2 and str(T.current.id) == "wisecaps", "some of it does nothing (%.2f)" % g.fill); await act("put_away"); await secs(1.6)
	ok(d.interactable.enabled and d.interactable.prompt == d.TAKE and not g.held, "it waits"); var left: float = g.fill; d.interactable.interact(); ok(await until74(func(): return g.held, 4) and absf(g.fill - left) < .01, "and is taken up again"); await secs(1.0)
	Input.action_press("use_item"); await secs(5.0); Input.action_release("use_item"); ok(str(T.current.id) == "bliss_bombs" and "bliss_taken" in moments, "the last gulp begins it"); ok(await until74(func(): return absf(g.fill - g.WAITING) < .01 and not g.held and d.interactable.enabled, 6) and d.interactable.prompt == d.ASK and not g.shape and not g._straw.visible, "fresh water")
	await secs(.4); d.interactable.interact(); await secs(.5); ok(not d.morsel.visible and not g.shape and T.stage == 1, "no second one yet"); T.skip_stage(); await secs(.2); T.skip_stage(); await secs(.4); ok(T.stage == 3, "wearing off")
	d.interactable.interact(); ok(await until74(func(): return g.held, 9), "another one"); await secs(1.0); Input.action_press("use_item"); await secs(4.5); Input.action_release("use_item"); ok(T.stage == 1 and "bliss_again" in moments, "taken again")
	ok(await until74(func(): return d.interactable.enabled and absf(g.fill - g.WAITING) < .01, 6), "ready"); T.skip_stage(); await secs(.1); T.skip_stage(); await secs(.2); d.interactable.interact(); await secs(.5); pl.respawn(); await secs(7.0); ok(not g.held and d.interactable.enabled and T.is_active(), "it does not follow anybody upstairs"); await secs(2); ok(pl.size > .98, "grown")
	# what is in the hand glows, only as long as it should
	E.item_requested.emit(N("PipeStand").get_node("%PipeHome")); await secs(2.0); var w = main.find_children("*", "", true, false).filter(func(x): return x.get_script() and x.get_script().get_global_name() == &"Warmth")[0]; ok(w._lit.size() > 1, "warm hands (%d)" % w._lit.size()); var lit: Array = w._lit.duplicate()
	E.sober_requested.emit(); await secs(2.5); ok(w._lit.is_empty() and lit.all(func(m): return m.material_overlay == null), "and as before")

# The jar keeps its smoke, doors open for whoever comes, speakers thump, and the hum of the caps gives way to the music.
func t_clubrooms() -> void:
	brisk(); var c = await below74(); T.current.peak_seconds = 9999.0; var j = c._jar; var tricks = pl.get_node("Head/Camera/Mouth"); var hum = main.find_children("*", "", true, false).filter(func(x): return x.get_script() and str(x.get_script().resource_path).ends_with("trip_sound.gd"))[0]
	await secs(1.5); ok(hum._drone.volume_db < -50 or not hum._drone.playing, "no hum down here (%.0f)" % hum._drone.volume_db)
	pl.global_position = c.to_global(V3(-1.95,.119,-.62)); await secs(1.2); ok(j.keeps(pl.get_viewport_camera().global_position) and c._ears.get_script() != null, "in the jar"); ok(c._beat.cutoff < 400 if "cutoff" in c._beat else true, "the music is a heartbeat (%.0f Hz)" % c._beat.cutoff)
	var out := []; var eye := Transform3D(Basis.looking_at(c.global_basis*V3(1,.05,0)), c.to_global(V3(-1.90,.26,-.62)))
	for i in 6:
		tricks.blow(tricks.puff, 1.0, Color(.77,.54,.84), eye)
		for k in 30:
			await secs(.1)
			for s in get_nodes_in_group(&"smoke"): if c.to_local(s.global_position).x > -1.58: out.append(c.to_local(s.global_position))
		if i == 0: ok(j.haze > .03 and j.haze < .3, "one breath is %.3f" % j.haze)
	ok(out.is_empty(), "none of it gets out %s" % str(out.slice(0,2))); ok(j.haze > .3 and j._haze.visible, "it hangs in there (%.2f)" % j.haze); ok(j.haze_color.b > j.haze_color.g, "in its color")
	var door = c._doors[0]; ok(absf(door._leaf.rotation.y) < .05, "shut"); pl.global_position = c.to_global(V3(-1.50,.004,.10)); await secs(1.2); ok(door._leaf.rotation.y < -1.4, "opens for whoever comes"); pl.global_position = c.to_global(V3(-.5,.004,.3)); await secs(2.0); ok(absf(door._leaf.rotation.y) < .05, "and shuts behind them")
	ok(c._beat.cutoff > 10000, "all of the music again"); var sp = c._speakers[0]; var far := [9.0, -9.0]; var hop := 0.0; c._beat.skipped += 60.0
	for i in 240: await process_frame; far = [minf(far[0], sp._cones[0].position.z), maxf(far[1], sp._cones[0].position.z)]; hop = maxf(hop, sp._height.max())
	ok(far[1]-far[0] > .012, "the cones move %.0f mm" % ((far[1]-far[0])*1000)); ok(hop > .002 and hop < .03, "things hop %.0f mm" % (hop*1000))
	var m = c._bar._mug; m._play(m._gulp_sound, m.GULP_DB, m.GULP_DB_BELOW); ok(m._gulp_sound.max_db < -10, "a small gulp"); var b = c._beat; ok(b.playing().style != "" and b.seconds_in() > 0 and b.coming() != b.playing(), "the screen knows %s, %s" % [b.playing().title, b.playing().style])
	c._chatters[0]._use.interact(); await secs(.4); ok(c._chatters[0]._talker.talking, "coats")
# Nobody looks like anybody else, everybody has something to do, and nobody goes through the furniture on the way there.
func t_clubcrowd() -> void:
	brisk(); var c = await below74(); T.current.peak_seconds = 9999.0; var k = c._crowd; pl.global_position = c.to_global(V3(-1.45,.004,.97)); await secs(.3); c.set_process(false)
	var looks := {}; var twice := []
	for m in c.find_children("*", "MeshInstance3D", true, false) + [H()._bouncer.find_children("*", "MeshInstance3D", true, false).filter(func(x): return x is ClubMouse)[0]]:
		if m is ClubMouse: if looks.has(m.mesh): twice.append(m.mesh.resource_path) 
		if m is ClubMouse: looks[m.mesh] = true
	ok(twice.is_empty() and looks.size() == 42, "forty-two mice, no two alike (%d) %s" % [looks.size(), twice])
	var space: PhysicsDirectSpaceState3D = c.get_world_3d().direct_space_state; var ball := SphereShape3D.new(); ball.radius = .008; var q := PhysicsShapeQueryParameters3D.new(); q.shape = ball; q.collision_mask = 1
	var bad := {}; var served := {}; var sat := {}; var seen := {}; var jumps := 0.0; var last := {}; var idle := 0
	var go := func(seconds: float):
		var t := 0.0
		while t < seconds:
			k.time_ahead += .05; k.live(.05); t += .05; idle += 1
			for w in k._by_name:
				var m = k._by_name[w]; if w == "sleeper": continue
				var p: Vector3 = m.position; if last.has(w): jumps = maxf(jumps, p.distance_to(last[w])); 
				last[w] = p; seen[m.dance] = true
				if m._cup and m._cup.visible: served[w] = true
				if m.dance == ClubMouse.Dance.SIT and not m.is_walking(): sat[w] = true
				if idle % 4 == 0 and m._next != ClubMouse.Dance.SURF and m._next != ClubMouse.Dance.SIT and p.y < .3 and absf(p.y) < .001:
					q.transform = Transform3D(Basis(), k.to_global(p + Vector3(0,.030,0))); if not space.intersect_shape(q, 1).is_empty(): bad[w + str((p*20).round()/20.0)] = str(space.intersect_shape(q,1)[0].collider.name)
			if idle % 200 == 0: await physics_frame
	await go.call(400.0); ok(bad.is_empty(), "nobody walks through anything %s" % bad); ok(served.size() == 7, "the thirsty have drinks (%d)" % served.size()); ok(sat.size() >= 4, "some sit down (%s)" % [sat.keys()]); ok(jumps < .03, "nobody jumps (%.3f)" % jumps)
	jumps = 0; bad.clear(); k.call_up(1); await go.call(30.0); var line = k.CONGA_LINE.map(func(w): return k._by_name[w]); ok(line.all(func(m): return m.dance == ClubMouse.Dance.CONGA) and range(9).all(func(i): return line[i].position.distance_to(line[i+1].position) < .16), "a conga line"); await go.call(30.0); ok(line.all(func(m): return m.dance != ClubMouse.Dance.CONGA) , "which ends")
	k.call_up(2); await go.call(5.0); var up = k._by_name.values().filter(func(m): return m._next == ClubMouse.Dance.CHEER).size(); ok(up > 0 and up < 20, "a wave (%d)" % up); await go.call(20.0)
	k.call_up(3); await go.call(16.0); var fewest := 99
	for i in 10: await go.call(.6); fewest = mini(fewest, k._lane.filter(func(w): return k._by_name[w]._grasp.z > .6).size())
	ok(fewest >= 2, "at every moment at least two mice hold whoever is carried (%d)" % fewest); var star = k.mouse_called(k._star()); var hands = k._lane.filter(func(w): return k._by_name[w].dance == ClubMouse.Dance.CARRY and k._by_name[w].position.distance_to(star.position) < .25).size(); ok(star.dance == ClubMouse.Dance.SURF and star.position.y > .10 and hands >= 2, "somebody on many hands (%.2f, %d)" % [star.position.y, hands]); await go.call(25.0); ok(star.position.y < .01 and star.dance != ClubMouse.Dance.SURF and star.basis.y.normalized().y > .99, "and on their feet again")
	ok(bad.is_empty(), "all without walking through anything %s" % bad); ok(jumps < .03, "and without jumping (%.3f)" % jumps)
	for d in [9,10,11,12,13,14]: ok(seen.has(d), "seen: %d" % d)
	# the sofa: whoever wants to sit there does
	k.time_ahead += k.CHAT_SECONDS - fposmod(k._time(), k.CHAT_SECONDS) + 30; await go.call(3.0); var there = k._by_name.values().filter(func(m): return m._next == ClubMouse.Dance.SIT); await go.call(25.0); there = k._by_name.values().filter(func(m): return m.dance == ClubMouse.Dance.SIT); ok(there.size() == 2, "two in a tin (%d)" % there.size())
	for i in 4: k.sofas[i].interactable.taken = true
	await go.call(8.0); ok(not k._by_name.values().any(func(m): return m.dance == ClubMouse.Dance.SIT), "they make room")
	for i in 4: k.sofas[i].interactable.taken = false
# The circle is rare: never at once, never for two, not without room, and it breaks up when one stops.
func t_clubcircle() -> void:
	brisk(); var c = await below74(); T.current.peak_seconds = 9999.0; var k = c._crowd; c.set_process(false); pl.global_position = c.to_global(V3(0,.004,.05)); await secs(.3); K.set_state("dancing", true)
	var run := func(seconds: float) -> int:
		var n := 0; var t := 0.0
		while t < seconds: k._consider_circle(k._time() , .5); k.time_ahead += .5; t += .5; n += 1 if k._called == 4 else 0; if k._called == 4: return n
		return n
	ok(await run.call(230.0) == 0, "nothing in the first minutes"); var got := 0
	seed(5)
	for i in 60: k._called = 0; k._called_at = -INF; k._circle_rest = 0.0; k._danced_for = 0.0; got += 1 if await run.call(60.0) > 0 else 0
	ok(got >= 1 and got <= 20, "seldom afterwards (%d of 60)" % got); k._called = 0; k._circle_rest = 0.0; got = 0; pl.global_position = c.to_global(V3(-1.0,.004,.75)); await secs(.2)
	for i in 40: k._called = 0; k._circle_rest = 0; k._danced_for = 0.0; got += await run.call(30.0)
	ok(got == 0, "never where there is no room"); pl.global_position = c.to_global(V3(0,.004,.05)); await secs(.2); k.call_up(4)
	for i in 160: k.time_ahead += .05; k.live(.05)
	var ring = k._ring.map(func(w): return k._by_name[w]); var me: Vector3 = k.to_local(pl.global_position); var off := 0.0
	for m in ring: off = maxf(off, absf(Vector2(m.position.x-me.x, m.position.z-me.z).length() - k.CIRCLE_RADIUS))
	ok(ring.size() == k.CIRCLE_COUNT and off < .03, "a circle (%d, off by %.3f)" % [ring.size(), off]); K.set_state("dancing", false)
	for i in 80: k.time_ahead += .05; k.live(.05)
	ok(k.going_on() != 4, "it ends with the dancing")
# What there is to play with: a wheel one can climb and be turned by, fog that comes and goes, paper that comes down.
func t_clubtoys() -> void:
	brisk(); var c = await below74(); T.current.peak_seconds = 9999.0; var seen := []; K.moment_passed.connect(func(m): seen.append(str(m))); var pod = c._podium; var k = c._crowd
	pl.haste = 1.0; pl.global_position = c.to_global(V3(.10,.004,-.10)); await secs(.3); ok(await walk74(c, V3(.40,.048,.0), 8), "up on the wheel without a jump"); await secs(1.0); ok(absf(c.to_local(pl.global_position).y - .048) < .008 and pl.is_on_floor(), "standing on it (%.3f)" % c.to_local(pl.global_position).y); ok(pod.carries(pl.head_position()) and not pod.is_free(), "it knows")
	var h = pl.get_node("Head"); var a0: float = h.rotation.y; var p0: Vector3 = pod.to_local(pl.global_position); await secs(3.0); var p1: Vector3 = pod.to_local(pl.global_position); ok(absf(angle_difference(a0, h.rotation.y) - 3.0*pod.TURNING) < .08, "the view turns along (%.2f)" % angle_difference(a0, h.rotation.y)); ok(absf(p1.length() - p0.length()) < .01 and p0.distance_to(p1) > p0.length()*.3, "and so do the feet (%.3f)" % p0.distance_to(p1))
	var S = root.get_node("Settings"); S.head_bob = false; a0 = h.rotation.y; await secs(1.0); ok(absf(angle_difference(a0, h.rotation.y)) < .001, "or stays steady, if wanted"); S.head_bob = true
	pl.emotes().perform(&"sway"); await secs(4.5); ok(K.holds("dancing") and pod.has_dancer and "club_podium" in seen, "dancing up there counts"); ok(pod.bright > .9, "in the light (%.2f)" % pod.bright); ok(not k.has_room(c.to_local(pl.global_position)) and not k.has_room(V3(.2,0,.05)) and k.has_room(V3(-.1,.004,.05)), "and nobody forms a circle there"); var look = k.FLOOR.keys().filter(func(w): var m = k.mouse_called(w); var d: Vector3 = pod.position - m.home(); return Vector2(d.x,d.z).length() < k.ADMIRES_WITHIN and not m.is_walking() and absf(angle_difference(m.yaw, atan2(d.x,d.z))) < .1).size(); ok(look >= 4, "some look up (%d)" % look)
	pl.emotes().stop(); ok(await walk74(c, V3(.10,0,-.10), 8), "and down again")
	# a mouse takes its place, and leaves it to whoever comes
	pl.global_position = c.to_global(V3(-1.25,.004,.95)); await secs(.3); c.set_process(false); var up := [false]; var clip := {}; var go := func(n: int):
		for i in n:
			pod.live(.05, c._beat, 0.0); k.time_ahead += .05; k.live(.05); up[0] = up[0] or pod.has_mouse
			for w in k._by_name: var m = k._by_name[w]; if w != "sleeper" and absf(m.home().y) < .003 and Vector2(m.position.x-.46, m.position.z-.02).length() < .185: clip[w] = m.position
	k.call_up(0); await go.call(3600); ok(up[0], "the mice take turns on it"); ok(clip.is_empty(), "and everybody else walks around it %s" % clip)
	var t := 0
	while not pod.has_mouse or pod.bright < .4: go.call(1); t += 1; if t > 4000: break
	pl.global_position = c.to_global(V3(.245,.004,.02)); await secs(.1); go.call(300); ok(not pod.has_mouse and k._by_name.values().all(func(m): return Vector2(m.position.x-.46, m.position.z-.02).length() > .18 or m.name == "sleeper"), "they come down for a wizard"); c.set_process(true)
	# fog
	var f = c._fog; f._use.interact(); await secs(.2); ok("club_fog" in seen and not f._use.enabled, "the button is pressed"); await secs(9.0); ok(f.amount > .95 and f._fog.visible and c._air.fog_enabled and c._lights.fog > .9, "fog (%.2f)" % f.amount); ok(f._ready_share == 0.0 and f._pressure(9.0) > f.NEEDLE_READY and is_equal_approx(f._pressure(20.0), f.NEEDLE_READY), "sign and gauge say it has to rest"); f._pressed_at -= f.RESTS; await secs(.1); ok(f._use.enabled, "and may be pressed again")
	f._pressed_at -= f.LIES; await secs(2.0); ok(f.amount < .97 and f.amount > .7, "it sinks slowly"); f.amount = .02; await secs(1.0); ok(f.amount == 0.0 and not f._fog.visible and not c._air.fog_enabled, "and is gone")
	f.take_state({"since": 20.0}); await secs(.1); ok(f.amount == 1.0, "whoever comes late finds it there"); f.take_state({"since": NAN}); f._pressed_at = -INF; f.amount = 0.0; ok(f.shared_state().since == -1.0, "or not")
	# paper
	var g = c._popper; g._use.interact(); await secs(.1); g._fired_at -= .4; g._born[0] -= .4; await secs(.1); ok("club_confetti" in seen and not g._use.enabled and g._clouds[0].visible and g._ribbons[0].visible and not g._paper.visible, "bang"); var at: float = g._fired_at; g.perform(&"fire", [3], false); ok(g._fired_at == at, "once at a time"); ok(k._cheer_for > 1.5, "they like it")
	var w: Vector3 = c._hall.global_basis.inverse() * g._muzzle.global_basis.z; ok(w.x < -.3 and w.y > .5 and w.z > .3, "over the crowd %s" % w); g._fired_at -= 8.0; await secs(.1); ok(g._use.enabled and g._paper.visible and g._paper.scale.x > .99, "loaded again"); g._born[0] -= 70.0; await secs(.1); ok(not g._clouds[0].visible, "swept away in the end")

extends "shot70.gd"
# The club of the mice. SHOT=shot74 bash dev/snap.sh
func c74(at: Vector3, to: Vector3, fov: float, name_: String, frame := "MouseClub") -> void:
	var f = main.get_node("TowerRoom/Props/" + frame); var a: Vector3 = f.to_global(at); var b: Vector3 = f.to_global(to)
	var c = pl.get_viewport_camera(); var cam := Camera3D.new(); main.add_child(cam); cam.near = .004; cam.far = 8 if frame == "MouseClub" else 60; cam.fov = fov; cam.look_at_from_position(a, b, Vector3.UP); cam.cull_mask = c.cull_mask & ~64
	if frame == "MouseClub": cam.environment = f._air
	cam.make_current(); await secs(.5); await snap(name_); c.make_current(); cam.queue_free()
func in74(time: String) -> void:
	await calm(time, "clear"); main.get_node("Hud").hide(); await shrunk(); main.get_node("TowerRoom/Props/MouseClub").bring(pl); pl.velocity = V(0,0,0); await secs(1.5)
func skip74(song: int, bar: float) -> void:
	var b = main.get_node("TowerRoom/Props/MouseClub")._beat; var t := 0.0
	for i in song: t += b._tracks[i].seconds() - b.MIX_SECONDS
	b.skipped = fposmod(t + bar*4*60.0/b._tracks[song].bpm - root.get_node("Party").shared_seconds(), b._length()); await secs(1.2)
func club74(a) -> void:
	await in74("night"); await skip74(int(a[0]), float(a[1])); var n := "cl_%s_" % a[0]
	await c74(V(-1.16,.13,.60), V(.2,.20,-.4), 75, n+"door"); await c74(V(0,.13,.55), V(0,.25,-1.0), 70, n+"dj"); await c74(V(.55,.14,.35), V(1.15,.16,0), 70, n+"bar"); await c74(V(.5,.14,.45), V(-.3,.06,1.0), 70, n+"sofa"); await c74(V(-.75,.16,-.1), V(-1.2,.10,-.4), 75, n+"west"); await c74(V(1.1,.6,.95), V(-.2,.05,-.3), 75, n+"high"); await c74(V(0,.165,-1.0), V(0,.10,.2), 80, n+"stage"); await c74(V(-.85,.16,.50), V(-1.3,.10,.64), 70, n+"entry"); await c74(V(.2,.09,.1), V(.0,.11,-.35), 60, n+"mice")
func house74(a) -> void:
	await calm(a[0], "clear"); main.get_node("Hud").hide(); await shrunk(); var h = main.get_node("TowerRoom/Props/SmallDoor"); pl.global_position = h.to_global(V(-.04,.01,.2)); await secs(.3); h._interactable.interact(); await secs(3.5)
	var H := "SmallDoor"; await c74(V(.10,.16,.52), V(-.02,.14,.1), 50, "ho_front", H); pl.global_position = h.to_global(V(.13,.01,-.42)); await secs(3.0)
	await c74(V(-.04,.144,.09), V(0,.09,-.4), 80, "ho_in", H); await c74(V(-.17,.15,-.05), V(.2,.06,-.32), 80, "ho_right", H); await c74(V(.14,.15,-.42), V(-.2,.06,-.1), 80, "ho_left", H); await c74(V(.0,.14,-.40), V(-.19,.10,-.51), 80, "ho_stairs", H)
	pl.global_position = h.to_global(V(.185,.265,-.38)); await secs(1.5); await c74(V(.19,.40,-.40), V(-.08,.34,-.15), 80, "ho_landing", H); await c74(V(.10,.40,-.17), V(-.1,.36,-.13), 75, "ho_bouncer", H); await c74(V(-.02,.40,-.06), V(.2,.32,-.4), 80, "ho_back", H)
	h._bouncer._interactable.interact(); await secs(3.0); await c74(V(-.05,.40,-.095), V(-.18,.37,-.11), 75, "ho_open", H); await c74(V(-.18,.40,-.09), V(-.18,.38,-.4), 80, "ho_pass", H)
	await c74(V(-.18,.40,-.25), V(-.18,.38,-.45), 80, "ho_mid", H); pl.global_position = main.get_node("TowerRoom/Props/MouseClub").to_global(V(-1.37,.01,.66)); await secs(1.5); await c74(V(-1.37,.138,.775), V(-1.37,.118,.575), 80, "ho_mid2")
	await c74(V(-1.38,.138,.64), V(-1.1,.12,.60), 80, "ho_mouth")
func home74(n: String) -> Node: return main.get_node("TowerRoom/Props/MouseClub").get_node("Bar/" + n)
# things of the bar in the player's own hands: bar74
func bar74(_a) -> void:
	await in74("night"); await skip74(0, 20); var f = main.get_node("TowerRoom/Props/MouseClub")
	await c74(V(.80,.19,.03), V(1.02,.13,.06), 60, "ba_acorn"); await c74(V(.86,.17,-.18), V(.985,.105,-.18), 60, "ba_joints"); await c74(V(.86,.17,.33), V(.985,.105,.33), 60, "ba_pipe")
	await eyes52(f.to_global(V(.88,.01,.05)), f.to_global(V(1.1,.14,.04)), "ba_own"); f._bar._pour(); await secs(1.6); await c74(V(.85,.18,.02), V(.98,.12,.075), 45, "ba_pour"); await secs(3.0); await eyes52(f.to_global(V(.80,.01,.05)), f.to_global(V(0,.12,-.6)), "ba_beer")
	E.put_away_requested.emit(); await secs(2.0); f._bar._take_joint(); await secs(2.0); await eyes52(f.to_global(V(.80,.01,.05)), f.to_global(V(0,.12,-.6)), "ba_joint"); E.put_away_requested.emit(); await secs(2.0)
	E.item_requested.emit(home74("PipeHome")); await secs(2.0); await eyes52(f.to_global(V(.80,.01,.05)), f.to_global(V(0,.12,-.6)), "ba_pipehand"); E.put_away_requested.emit(); await secs(2.0)
	await c74(V(.80,.19,.03), V(1.02,.13,.06), 60, "ba_after")
# the player's own eyes at the places one comes by: own74 <song> <bar>
func own74(a) -> void:
	await in74("night"); await skip74(int(a[0]), float(a[1])); var f = main.get_node("TowerRoom/Props/MouseClub"); var n := 0
	for p in [[V(-1.2,0,.62), V(0,.15,-.5)], [V(-.7,0,.5), V(0,.2,-1.0)], [V(0,0,.05), V(0,.2,-1.0)], [V(0,0,-.55), V(0,.15,-.9)], [V(.45,0,-.6), V(-.5,.2,.6)], [V(.4,.086,-.88), V(-.2,.12,.3)]]: await eyes52(f.to_global(p[0]+V(0,.004,0)), f.to_global(p[1]), "ow_%d" % n); n += 1
	for i in [1,4,5]: E.seat_requested.emit(f.get_node("Seat%d/Seat" % i)); await secs(2.5); pl.get_viewport_camera().make_current(); await snap("ow_seat%d" % i); pl.get_up(); await secs(2.0)
	f._crowd._energy_before = -1.0; await secs(1.6); await eyes52(f.to_global(V(-.7,.004,.5)), f.to_global(V(0,.2,-.8)), "ow_drop", .3)
func sign74(_a) -> void:
	await in74("night"); await skip74(3, 40); await c74(V(0,.60,-.55), V(0,.68,-1.05), 75, "sg_near"); await c74(V(.3,.45,-.6), V(.42,.70,-1.05), 50, "sg_right"); await c74(V(.88,.18,.40), V(.985,.11,.33), 50, "sg_pipe"); await c74(V(.95,.22,.2), V(.985,.11,.33), 50, "sg_pipe2")
	var f = main.get_node("TowerRoom/Props/MouseClub"); f._crowd._energy_before = -1.0; await secs(1.2); print("CONF ", f.get_node("%Confetti").emitting); await c74(V(-.5,.15,.5), V(0,.2,-.8), 70, "sg_conf")
# visitors on every seat, dancing, at the bar and with the bouncer: both74
func both74(_a) -> void:
	await in74("night"); await skip74(0, 30); var o := outfits(); var f = main.get_node("TowerRoom/Props/MouseClub"); var z: float = load("res://player/player.gd").TINY_SIZE; var b = f._beat; var b0: float = b.beats; var m0 := Time.get_ticks_msec(); await secs(4.0); print("BEAT ", (b.beats-b0) / ((Time.get_ticks_msec()-m0)/1000.0) * 60.0, " of ", b.track.bpm)
	for i in 6: var s = f.get_node("Seat%d/Seat" % (i+1)); guest47("V%d" % i, o[i%o.size()], s.eye.global_position-V(0,.144,0), s.facing_yaw(), {"seat": s, "walking": false, "size": z, "eyes": s.eye.global_position, "pitch": -.05})
	for i in 3: var p: Vector3 = f.to_global([V(-.2,.004,.05),V(.12,.004,.0),V(-.05,.004,-.14)][i]); guest47("D%d" % i, o[i%o.size()], p, f.global_rotation.y + PI + .4*i, {"size": z, "eyes": p+V(0,.144,0), "emote": 12+i, "emote_turn": 1})
	await secs(3.0); 
	await c74(V(-.47,.16,.60), V(-.47,.07,.97), 60, "bo_sofa1"); await c74(V(-.05,.12,.93), V(.18,.07,.965), 60, "bo_sofa2"); await c74(V(-.90,.15,.27), V(-1.15,.06,.27), 65, "bo_beans"); await c74(V(-1.12,.08,.0), V(-1.15,.06,.25), 60, "bo_beanside"); await c74(V(-.05,.16,.42), V(-.05,.10,0), 60, "bo_dance"); await c74(V(.5,.10,.3), V(-.1,.10,-.05), 55, "bo_dance2")
func _process(d: float) -> bool:
	for one in stood: one[0].receive(Time.get_ticks_msec(), one[1])
	return super(d)
# the player's own eyes just before and just after the unseen jump: jump74 <time>
func jump74(a) -> void:
	await calm(a[0], "clear"); main.get_node("Hud").hide(); await shrunk(); var h = main.get_node("TowerRoom/Props/SmallDoor"); pl.global_position = h.to_global(V(-.04,.01,.2)); await secs(.3); h._interactable.interact(); await secs(3.0)
	pl.global_position = h.to_global(V(.10,.265,-.17)); await secs(1.0); h._bouncer._interactable.interact(); await secs(3.0); var p = h.passage()
	await eyes52(p.to_global(V(0,.004,.0)), p.to_global(V(0,.12,-.6)), "ju_before"); print("JUMP before ", pl.global_position.y)
	pl.global_position = p.to_global(V(0,.004,-.03)); await secs(.8); await snap("ju_after"); print("JUMP after ", pl.global_position.y)
	var q = main.get_node("TowerRoom/Props/MouseClub")._passage
	await eyes52(q.to_global(V(0,.004,.0)), q.to_global(V(0,.12,.6)), "ju_back"); print("JUMP back ", pl.global_position.y); pl.global_position = q.to_global(V(0,.004,.03)); await secs(.8); await snap("ju_up"); print("JUMP up ", pl.global_position.y)
# the booth with real YouTube (needs the internet): song74 [film]
func C75() -> Node: return main.get_node("TowerRoom/Props/MouseClub")
func aim75(to: Vector2) -> void:
	var b = C75()._booth; var e := InputEventMouseMotion.new(); e.relative = (to - b._pointer) / 1.25 / root.get_node("Settings").mouse_sensitivity; Input.parse_input_event(e); await secs(.3)
func click75() -> void:
	for down in [true, false]:
		var e := InputEventMouseButton.new(); e.button_index = 1; e.pressed = down; Input.parse_input_event(e); await secs(.08)
func song74(a) -> void:
	await in74("night"); await skip74(0, 20); var c = C75(); var q = c._queue; var b = c._booth; var f = c
	c._song.film_changed.connect(func(): print("PAGE film=", c._song.film, " playing=", c._song.playing, " ad=", c._song.in_ad, " at=", snappedf(c._song.film_at,.1)))
	await eyes52(f.to_global(V(.352,.09,-.95)), f.to_global(V(.352,.19,-.79)), "so_eyes"); await c74(V(.30,.30,-.35), V(.33,.17,-.79), 50, "so_back"); await c74(V(.06,.30,-1.0), V(.36,.17,-.76), 60, "so_side")
	b.get_node("Use").interact(); await secs(1.2); await snap("so_wait"); var t := 0.0
	while not b._page.ready_to_show and t < 25: await secs(.5); t += .5
	await secs(5); print("CHOOSER ready ", b._page.ready_to_show, " after ", t, " state ", pl.state, " ", b._page.film)
	b._page._run("location.href='https://www.youtube.com/results?search_query=%s'" % (a[2] if a.size() > 2 else "open+source+music+house")); await secs(9); await aim75(Vector2(517, 862)); await snap("so_choose"); await click75(); await secs(1.0)
	for i in 10:
		var w := InputEventMouseButton.new(); w.button_index = 5; w.pressed = true; w.factor = 1; Input.parse_input_event(w); await secs(.05)
	await secs(1.5); await aim75(Vector2(560, 560))
	if a.size() and a[0] == "first": b._page._run("document.querySelectorAll('ytd-video-renderer a#video-title')[%s].click()" % a[1]); a = []
	else: await click75()
	await secs(1.0)
	print("PICKED ", q.songs.map(func(s): return [s.film, s.title])); await snap("so_picked")
	if a.size(): q.add(a[0], "A film named by the test"); q.add(a[0], "Another title that is far too long for the narrow list beside the page")
	await aim75(Vector2(2380, 330)); await snap("so_list"); b._lean.leave(); await secs(1.5); t = 0
	while not q.sounding and t < 45: await secs(.5); t += .5
	print("SOUNDING ", q.sounding, " after ", t, " film ", c._song.film, " long ", q.length); var B = c._beat
	for i in 8: await secs(2.5); print("BEAT bpm ", snappedf(c._song.bpm,.1), " sure ", snappedf(c._song.sure,.01), " bass ", snappedf(c._song.bass,.01), " level ", snappedf(c._song.level,.01), " energy ", snappedf(B.energy,.01), " dance ", snappedf(B._song_bpm,.1), " apart ", snappedf(wrapf(c._song.phase()-fposmod(B.beats,1.0),-.5,.5),.01), " off by ", snappedf(c._song.film_at-q.elapsed(),.01), " colors ", c._song.warm.to_html(false), c._song.cool.to_html(false))
	await c74(V(0,.13,.55), V(0,.25,-1.0), 70, "so_wall"); await c74(V(0,.36,-.35), V(0,.36,-1.0), 80, "so_near"); await secs(4); await c74(V(-.6,.16,.45), V(.1,.25,-.8), 70, "so_floor")
	if q.songs.size() > 1:
		q.skip(); t = 0; await secs(2)
		while not q.sounding and t < 45: await secs(.5); t += .5
		print("SECOND ", q.sounding, " after ", t, " ", c._song.film)
	pl.respawn(); await secs(3); print("GONE open ", c._song.is_open(), " share ", q.share, " songs ", q.songs.size()); await secs(1)

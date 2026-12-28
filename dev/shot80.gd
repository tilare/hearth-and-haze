extends "shot79.gd"
# What there is to play with in the club: fog, podium, cannon. SHOT=shot80 bash dev/snap.sh
func low80(n: String) -> void:
	await c74(V(.05,.16,.72), V(.0,.10,-.5), 72, n + "floor"); await c74(V(-.35,.17,-.30), V(-1.05,.05,-.74), 65, n + "pot"); await c74(V(-1.0,.60,.95), V(.3,.0,-.3), 75, n + "up")
# play80 <seconds after the button ...>
func fog80(a) -> void:
	await in74("night"); await skip74(0, 34); var c = club79(); pl.global_position = c.to_global(V(-1.25,.004,.95)); await secs(.6); c.play_with(&"fog"); var t0 := Time.get_ticks_msec()
	for t in a:
		while Time.get_ticks_msec() - t0 < float(t) * 1000: await process_frame
		await low80("fo%s_" % t)
	await eyes52(c.to_global(V(-.15,.004,.35)), c.to_global(V(.2,.12,-.6)), "fo_eyes"); await eyes52(c.to_global(V(-1.42,.004,.97)), c.to_global(V(0,.12,-.2)), "fo_door")
func paper80(a) -> void:
	await in74("night"); await skip74(0, 34); var c = club79(); pl.global_position = c.to_global(V(-1.25,.004,.95)); await secs(.6); await c74(V(.62,.17,-.38), V(1.02,.07,-.72), 55, "pa_near"); await c74(V(1.12,.15,-.52), V(1.02,.07,-.72), 65, "pa_side"); await c74(V(.75,.15,-.75), V(1.04,.07,-.72), 65, "pa_left")
	for t in a:
		c._popper._fired_at = -INF; c.play_with(&"paper"); var s := float(t); await secs(s); await c74(V(-.1,.17,.75), V(.3,.24,-.5), 78, "pa%s" % t, "MouseClub"); if s > 5: await c74(V(.0,.12,.0), V(-.25,.0,-.25), 70, "pa%s_near" % t); await c74(V(-1.0,.60,.95), V(.3,.0,-.3), 75, "pa%s_up" % t)
func podium80(_a) -> void:
	await in74("night"); await skip74(0, 34); var c = club79(); pl.global_position = c.to_global(V(-1.25,.004,.95)); c._crowd.time_ahead = fposmod(-root.get_node("Party").shared_seconds(), 44.0) ; await secs(.2); while not c._podium.has_mouse: await process_frame
	await secs(2.5); await c74(V(.20,.17,.45), V(.46,.09,.02), 60, "po_mouse"); await c74(V(-.35,.17,.55), V(.46,.12,-.1), 70, "po_mouse2")
	pl.global_position = c.to_global(V(.46,.06,.02)); await secs(1.5); pl.emotes().perform(&"sway"); await secs(9.0); await eyes52(c.to_global(V(.46,.052,.02)), c.to_global(V(-.3,.10,-.5)), "po_eyes")
	var o := outfits(); var z: float = load("res://player/player.gd").TINY_SIZE; pl.global_position = c.to_global(V(-1.25,.004,.95)); var p: Vector3 = c.to_global(V(.46,.049,.02)); guest47("P", o[1], p, c.global_rotation.y + PI, {"size": z, "eyes": p+V(0,.144,0), "emote": 12, "emote_turn": 1}); await secs(9.0)
	await c74(V(.20,.17,.50), V(.46,.12,.02), 62, "po_guest"); await c74(V(-.35,.17,.62), V(.46,.14,-.1), 72, "po_guest2"); await c74(V(.62,.10,.26), V(.46,.03,.02), 60, "po_close")
func pot80(_a) -> void:
	await in74("night"); await skip74(0, 34); var c = club79(); pl.global_position = c.to_global(V(-1.25,.004,.95)); await secs(8); await c74(V(-1.02,.150,-.47), V(-1.045,.10,-.735), 55, "pt_front"); await c74(V(-.80,.144,-.55), V(-1.04,.09,-.735), 55, "pt_side"); await c74(V(-1.06,.115,-.60), V(-1.05,.085,-.74), 70, "pt_close"); await c74(V(-.62,.144,-.10), V(-1.04,.12,-.735), 60, "pt_far"); await c74(V(.93,.144,.10), V(1.35,.16,-.10), 60, "pt_bar"); await c74(V(.90,.144,-.35), V(1.2,.10,-.45), 50, "pt_bar2"); await c74(V(.75,.16,-.45), V(1.02,.07,-.72), 60, "pt_gun")
	c.play_with(&"fog"); await secs(1.6); await c74(V(-.70,.15,-.35), V(-.95,.07,-.65), 65, "pt_blow"); await secs(2.0); await c74(V(-.98,.165,-.50), V(-1.04,.06,-.74), 62, "pt_blow2")
	c.play_with(&"paper"); await secs(.2); await c74(V(.55,.17,-.25), V(.98,.13,-.68), 65, "pt_bang", "MouseClub")

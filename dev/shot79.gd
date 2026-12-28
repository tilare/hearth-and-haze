extends "shot76.gd"
# What the crowd of the club does. SHOT=shot79 bash dev/snap.sh
func club79() -> Node: return main.get_node("TowerRoom/Props/MouseClub")
func view79(n: String) -> void: await c74(V(.0,.62,.95), V(0,.0,-.12), 72, n + "up"); await c74(V(.62,.20,.62), V(-.15,.05,-.25), 72, n + "low")
# crowd79 <1 conga 2 wave 3 surf 4 circle> <seconds ...>
func crowd79(a) -> void:
	await in74("night"); await skip74(0, 30); var c = club79(); c._air.ambient_light_energy = 1.5; c.get_node("%Confetti").hide(); pl.global_position = c.to_global(V(.0,.004,.1) if a[0] == "4" else V(-1.25,.004,.95)); await secs(1.0); if a[0] == "4": pl.emotes().perform(&"sway")
	c._crowd.call_up(int(a[0])); var t0 := Time.get_ticks_msec()
	for t in a.slice(1):
		while Time.get_ticks_msec() - t0 < float(t) * 1000: await process_frame
		await view79("ev%s_%s_" % [a[0], t])
		if a[0] == "4": await eyes52(c.to_global(V(0,.004,.1)), c.to_global(V(0,.12,-.4)), "ev4_%s_eyes" % t)
		if a[0] == "1": var g: Vector3 = c._crowd.mouse_called("raver").position; await c74(g + V(-g.x,.0,-g.z).normalized()*.42 + V(0,.17,0), g + V(0,.05,0), 75, "ev1_%s_near" % t)
		if a[0] == "4": await c74(V(.0,.42,.52), V(0,.02,.08), 65, "ev4_%s_near" % t)
		if a[0] == "3": var m = c._crowd.mouse_called(c._crowd._star()); var p: Vector3 = m.position; await c74(p + V(.22,.12,.25), p, 60, "ev3_%s_near" % t)
# drinks79: at the bar and with a drink; the pair in the tin; the sleeper; the DJ at work
func bits79(_a) -> void:
	await in74("night"); await skip74(0, 30); var c = club79(); pl.global_position = c.to_global(V(-1.25,.004,.95)); var k = c._crowd
	await secs(.5); while fmod(root.get_node("Party").shared_seconds(), k.ROUND_SECONDS) > 12: await process_frame
	while fmod(root.get_node("Party").shared_seconds(), k.ROUND_SECONDS) < 13: await process_frame
	await c74(V(.95,.20,.32), V(1.17,.09,-.02), 70, "bi_bar"); while fmod(root.get_node("Party").shared_seconds(), k.ROUND_SECONDS) < 22: await process_frame
	await c74(V(.80,.17,.45), V(.35,.08,-.15), 60, "bi_back"); var w = k.mouse_called("cowboy").position; await c74(w + V(.08,.15,-.22), w + V(0,.09,0), 45, "bi_cup"); var x: float = (-.42 if int(root.get_node("Party").shared_seconds() / k.CHAT_SECONDS) % 2 == 0 else .26); await c74(V(x+.10,.18,.93), V(x,.07,1.21), 62, "bi_sofa"); await c74(V(x-.28,.10,1.07), V(x,.07,1.21), 60, "bi_sofa2")
	var b = k.mouse_called("sleeper"); await c74(c.to_local(b.global_position) + V(-.10,.13,.28), c.to_local(b.global_position) + V(0,.05,0), 45, "bi_sleep")
	await c74(V(1.0,.17,.45), V(.95,.09,.69), 60, "bi_chat")
func dj79(_a) -> void:
	await in74("night"); await skip74(0, 30); var c = club79(); pl.global_position = c.to_global(V(-1.25,.004,.95)); await secs(.5)
	for d in [6,17,18,19,7]:
		c.set_process(false); c._dj.is_quick = true; c._dj.turn_to(d); again79(c)
		await c74(V(.16,.34,-.62), V(0,.29,-1.1), 45, "dj_%d" % d); c.set_process(true)
func again79(c) -> void: for i in 40: c._dj.live(c.to_global(V(0,.2,2)), .02)

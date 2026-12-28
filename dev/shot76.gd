extends "shot74.gd"
# Bliss Bombs. SHOT=shot76 bash dev/snap.sh
func bliss76(level: float, wave := 0.0, glow := 0.0) -> void:
	var T = root.get_node("Trips")
	if not T.current or str(T.current.id) != "bliss_bombs": T.begin(T.all.filter(func(x): return str(x.id) == "bliss_bombs")[0])
	T.set_process(false); T.stage = 2 if glow == 0.0 else 3; T.strength = level; T.wave = wave; T.afterglow = glow; await secs(.7)
# one place without, between waves, in a wave, and wearing off: look76 <club|bar|hearth|table|room|balcony> <time>
func look76(a) -> void:
	if a[0] in ["club", "bar"]:
		await in74(a[1]); await skip74(1, 40); var f = main.get_node("TowerRoom/Props/MouseClub")
		await eyes52(f.to_global(V(-.55,.004,.45) if a[0] == "club" else V(.95,.004,.25)), f.to_global(V(0,.22,-.9) if a[0] == "club" else V(1.45,.14,-.02)), "lo_%s_%s_0" % [a[0], a[1]])
	else:
		await calm(a[1], "clear"); main.get_node("Hud").hide(); var p: Array = {"hearth": [V(2.2,0,-.6), V(5,.9,.3)], "table": [V(1.7,0,2.2), V(4,1.0,3.6)], "room": [V(-2.5,0,2.4), V(2.5,1.6,-2)], "balcony": [V(.2,0,-7.2), V(-4,-6,-60)]}[a[0]]
		await eyes52(p[0], p[1], "lo_%s_%s_0" % [a[0], a[1]])
	var n := "lo_%s_%s_" % [a[0], a[1]]
	await bliss76(.55); await snap(n+"1"); await bliss76(1.0, 1.0); await snap(n+"2"); await bliss76(.05, 0, 1.0); await snap(n+"3")
# the bowl, a tablet falling in, the glass in the hand and at the lips, every color: glass76
func glass76(_a) -> void:
	await in74("night"); await skip74(0, 20); var f = main.get_node("TowerRoom/Props/MouseClub"); var d = f._bar._bliss; var g = d._glass
	await c74(V(1.1,.19,.21), V(1.3,.11,.215), 60, "gl_bar"); await c74(V(1.215,.135,.205), V(1.267,.104,.215), 45, "gl_near")
	await eyes52(f.to_global(V(1.18,.004,.21)), f.to_global(V(1.3,.105,.215)), "gl_own"); d._next = 0; d.take(); await secs(.35); await snap("gl_hop"); await secs(.8); await snap("gl_mix"); await secs(.9); await snap("gl_mix2"); await secs(2.2); await eyes52(f.to_global(V(1.05,.004,.21)), f.to_global(V(0,.12,-.6)), "gl_held")
	var c: Camera3D = pl.get_viewport_camera(); var n := 0
	for s in ["star","moon","heart","mushroom","toad","cat"]: g.shape = StringName(s); g.mixed = 1.0; g.fizz = .6; await secs(.25); await snap("gl_c%d" % n); n += 1
	g.raised = true; g._gulp_in = 99.0; await secs(.9); await snap("gl_lips"); g.fill = .35; await secs(.3); await snap("gl_lips2")
func close76(_a) -> void:
	await in74("night"); await skip74(0, 20); var f = main.get_node("TowerRoom/Props/MouseClub"); var g = f._bar._bliss._glass; g.shape = &"star"; g.mixed = 1.0; g.fizz = .8; await secs(.4)
	await c74(V(1.23,.114,.200), V(1.262,.107,.202), 26, "gl_z1"); g.shape = &"cat"; await c74(V(1.24,.120,.190), V(1.262,.107,.200), 26, "gl_z2")
# what is in the hand glows: warm76 <class ...>
func warm76(a) -> void:
	await calm("night", "clear"); main.get_node("Hud").hide(); pl.get_node("Head/Camera/Hands").show()
	for n in a:
		root.get_node("Trips").start_over(); await hold52(n); await secs(.6); await eyes52(V(-.4,.02,.4), V(2.6,.6,-1.5), "wa_%s_0" % n); await bliss76(.55); await snap("wa_%s_1" % n); await bliss76(1.0, 1.0); await snap("wa_%s_2" % n); root.get_node("Trips").set_process(true)
# two in each other's arms from four sides: hug76 <time> <robe 0-3> <robe 0-3>
func hug76(a) -> void:
	await calm(a[0], "clear"); main.get_node("Hud").hide(); var o := outfits(); o.append(o[0].duplicate())
	for i in 4: o[i][0] = ["moon_panel","the_coat","out_for_a_walk","night_mantle"][i]
	await secs(.1); var C = load("res://net/closeness.gd"); var d: float = C.APART * .5; var n := "hg%s%s_" % [a[1], a[2]]
	var g = guest47("", o[int(a[1])], V(0,0,.4)+C.stand(V(1,0,0)), -PI*.5, {"bliss": 1.0}); var h = guest47("", o[int(a[2])], V(0,0,.4)+C.stand(V(-1,0,0)), PI*.5, {"bliss": 1.0}); await secs(1.6)
	g.body.embrace(-PI*.5, h.body); h.body.embrace(PI*.5, g.body); load("res://net/embrace.gd").begin(main, V(0,.02,.4), 1.0); await secs(1.7); g.body.motion()._gesture_time = 1.7; h.body.motion()._gesture_time = 1.7
	for x in [[V(-.9,1.45,1.35),"n"],[V(.8,1.5,-.6),"m"],[V(0,1.35,2.2),"f"],[V(1.5,1.7,-.7),"b"],[V(-1.7,1.5,1.4),"l"],[V(.1,3.0,.9),"t"]]: await freeze76(g, h); await cam33(x[0], V(0,1.2,.4), 52, n+x[1])
func freeze76(g, h) -> void: for x in [g, h]: x.body.motion()._gesture_time = 1.9
# light between two, pupils, the ring on the floor, and what the player sees of a hug: near76 <time>
func near76(a) -> void:
	await calm(a[0], "clear"); main.get_node("Hud").hide(); var o := outfits(); var L = load("res://net/light_ribbon.gd")
	var g = guest47("", o[0], V(-.55,0,.4), -PI*.5+.5, {"bliss": 1.0}); var h = guest47("", o[1], V(.55,0,.4), PI*.5-.5, {"bliss": 1.0}); var r = L.new(); main.add_child(r); await secs(1.6)
	for i in 80: r.follow(g.body.state, h.body.state, 1.0, .05)
	await cam33(V(0,1.45,2.4), V(0,1.2,.4), 50, "nr_two"); await cam33(V(-.35,1.55,1.15), V(-.55,1.52,.4), 40, "nr_eyes")
	r.queue_free(); var e = load("res://net/embrace.gd").begin(main, V(0,.02,.4), 1.0); await secs(1.9); await cam33(V(-1.8,1.7,3.2), V(0,.4,0), 65, "nr_ring"); await secs(.6); await snap("nr_ring2")
	stood[1][1].feet = V(0,0,-20); stood[1][1].eyes = V(0,1.6,-20); pl.get_node("Head/Camera/Hands").show(); at(V(-.55+.42,.02,.4),0,0); await secs(.3); await eyes52(V(.3,.02,.4), V(-.55,1.5,.4), "nr_own0"); stood[0][1].bliss = 1.0
	var own = L.new(); main.add_child(own); var s = load("res://player/wizard/wizard_state.gd").new(); s.eyes = pl.head_position(); s.feet = pl.global_position
	for i in 80: own.follow(s, stood[0][1], 1.0, .05)
	await snap("nr_own1"); var C = load("res://net/closeness.gd"); pl.embrace(V(-.55,.02,.4)+C.stand(V(-1,0,0))-C.stand(V(1,0,0)), PI*.5); g.body.embrace(-PI*.5, h.body)
	await secs(.5); await snap("nr_own2"); await secs(1.2); await snap("nr_own3")
# two small ones in the club, close to each other and in each other's arms: friends76
func friends76(_a) -> void:
	await in74("night"); await skip74(1, 40); var f = main.get_node("TowerRoom/Props/MouseClub"); var o := outfits(); var C = load("res://net/closeness.gd"); var L = load("res://net/light_ribbon.gd"); var S: float = load("res://player/player.gd").TINY_SIZE
	var m: Vector3 = f.to_global(V(-.35,.004,.35)); var g = guest47("", o[0], m+V(-.5,0,0)*S, -PI*.5, {"bliss": 1.0, "size": S}); var h = guest47("", o[1], m+V(.5,0,0)*S, PI*.5, {"bliss": 1.0, "size": S}); var r = L.new(); main.add_child(r); await secs(1.5); await bliss76(.8, .6)
	for i in 80: r.follow(g.body.state, h.body.state, 1.0, .05)
	var at_: Vector3 = f.to_local(m); await c74(at_+V(.02,.16,.24), at_+V(0,.115,0), 55, "fr_light"); r.queue_free()
	stood[0][1].feet = m+C.stand(V(1,0,0))*S; stood[1][1].feet = m+C.stand(V(-1,0,0))*S
	for s in stood: s[1].eyes = s[1].feet+V(0,1.6,0)*S
	g.body.embrace(-PI*.5, h.body); h.body.embrace(PI*.5, g.body); load("res://net/embrace.gd").begin(main, m, S); await secs(1.9); await c74(at_+V(.06,.19,.30), at_+V(0,.10,0), 60, "fr_hug")

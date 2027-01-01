extends "test12.gd"
# Later work: the reach of the arms, ways out of every seat, the ring around a held key, chimneys, fireworks, curiosities.
func arms_in(n: Node) -> Array: return n.find_children("*","Node3D",true,false).filter(func(x): return x.has_method("is_reaching"))
# No arm is ever longer than an arm, wherever the thing it reaches for is: own view, mirror and visitors.
func t_reach() -> void:
	var hn = pl.get_node("Head/Camera/Hands"); var J = N("ApothecaryTable"); var j = J._joint; pl.global_position = V3(-1.5,.02,-1.5); await secs(.3)
	var far := Transform3D(Basis(), V3(3.2,1.4,2.6)); var longest := 0.0; var shortest := 9.0; var away := 0.0; var reached := false; ok(J.receive_joint(.7, far), "taken")
	for i in 50:
		await process_frame
		for a in arms_in(j):
			var K: Skeleton3D = a._skeleton; var l2: float = K.get_bone_global_pose(K.find_bone("forearm")).origin.distance_to(K.get_bone_global_pose(K.find_bone("upper")).origin); longest = maxf(longest, l2); shortest = minf(shortest, l2)
			reached = reached or a.is_reaching(); if i > 0: away = maxf(away, a.wrist().distance_to(pl._camera.global_position))
	# the joint comes from across the room: the hand goes out for it, on an arm that keeps its length
	ok(reached and longest-shortest < .001 and absf(longest-.265) < .001, "it reaches out and never stretches (%.3f to %.3f)" % [shortest, longest]); ok(away < 1.1, "the hand stays within reach of the eyes (%.2f)" % away); await secs(.8); ok(j.held and absf(j.left-.7) < .02, "in the hand"); var P = J.get_node("JointHome")
	j.give(); await secs(.2); ok(j.held and not j.get_node("Paper").visible, "passed on, the hand is still out"); ok(j.get_node("Hand").visible, "and empty"); await secs(2.0); ok(hn.state == 0 and not P.is_away() and not j.visible and j.get_node("Paper").visible, "nothing left behind")
	# nor does the arm of the wizard whom others see follow something across the room
	var R = pl.get_node("Reflection"); var S: Skeleton3D = R.figure().skeleton; var W = R.motion().held; N("Mirror").set_process(false); R.watched = true; E.item_requested.emit(P); await secs(2.0)
	W.way = func(_t: Transform3D) -> Transform3D: return Transform3D(Basis(), V3(4,1,4))
	await secs(.6)
	var place := func(b: String) -> Vector3: return S.get_bone_global_pose(S.find_bone(b)).origin
	var l: float = place.call("upperarm.r").distance_to(place.call("hand.r")); ok(W.thing != null and l > .1 and l < .6, "an arm of %.2f" % l)
func t_ring() -> void:
	var H = main.get_node("Hud"); var p = H.get_node("%Prompt"); var X = pl.get_node("Head/Camera/Interactor"); X.set_physics_process(false); var i = N("ApothecaryTable").find_children("*","Area3D",true,false).filter(func(x): return "held_prompt" in x)[0]; var used := []; var held := []
	i.interacted.connect(func(): used.append(1)); i.held.connect(func(): held.append(1)); i.held_prompt = ""; H._on_focus_changed(i); await secs(.2); ok(p.ringed == -1, "no ring without a second use"); var narrow: float = p.words_size().x
	i.held_prompt = "Offer"; H._on_focus_changed(i); await secs(.2); ok(p.ringed == 1 and p._pieces().filter(func(x): return x[1]).size() == 2, "around the key to hold"); ok(p.words_size().x > narrow, "with room for it")
	var seen := []; E.hold_changed.connect(func(s): seen.append(s)); X._pressed = i; X._pressed_for = 0.0; X.focused = i; Input.action_press("interact")
	for n in 8: X._wait_for_hold(.1)
	ok(seen.size() == 8 and p.ring > .8 and held.is_empty(), "it closes (%.2f)" % p.ring); X._wait_for_hold(.2); ok(held.size() == 1 and used.is_empty() and p.ring == 0.0 and p._full_for >= 0.0, "held"); await secs(.6); ok(p._full_for < 0.0, "and the ring is gone")
	X._pressed = i; X._pressed_for = 0.0; X._wait_for_hold(.3); Input.action_release("interact"); X._wait_for_hold(.1); ok(p.ring == 0.0 and held.size() == 1 and used.is_empty(), "let go early, neither one nor the other")
	Input.action_press("interact"); X._pressed = i; X._pressed_for = 0.0; X._wait_for_hold(.8); Input.action_release("interact"); X._wait_for_hold(.05); ok(used.is_empty() and held.size() == 1, "nor just before the end")
	Input.action_press("interact"); X._pressed = i; X._pressed_for = 0.0; X._wait_for_hold(.1); ok(p.ring == 0.0, "no ring yet"); Input.action_release("interact"); X._wait_for_hold(.05); ok(used.size() == 1 and held.size() == 1, "a tap is a tap"); X.set_physics_process(true)
# Nothing of the seats on the balcony goes through anything else, however far the rocking chair swings.
func t_seats() -> void:
	var cells := func(n: Node) -> Dictionary:
		var d := {}; for m in n.find_children("*","MeshInstance3D",true,false) + ([n] if n is MeshInstance3D else []):
			if not m.mesh: continue
			for s in m.mesh.get_surface_count():
				var a: Array = m.mesh.surface_get_arrays(s); var v: PackedVector3Array = a[0]; var ix = a[12] if a[12] else range(v.size())
				for i in range(0, ix.size(), 3):
					var p: Vector3 = m.global_transform*v[ix[i]]; var q: Vector3 = m.global_transform*v[ix[i+1]]; var w: Vector3 = m.global_transform*v[ix[i+2]]; if p.y < .02 or p.z > -4.8 or p.y > 2.2: continue
					var c := clampi(ceili(maxf(p.distance_to(q), maxf(q.distance_to(w), p.distance_to(w)))/.04), 1, 30); for x in c+1: for y in c+1-x: d[Vector3i(((p+(q-p)*x/c+(w-p)*y/c)/.04).floor())] = true
		return d
	var B = main.get_node("TowerRoom/Balcony"); var R = N("RockingChair"); var things := {"table": cells.call(N("TableLantern")), "chair": cells.call(N("GardenChair")), "railing": cells.call(B.get_node("Railing")), "lemon tree": cells.call(B.get_node("LemonTree")), "wall": cells.call(main.get_node("TowerRoom/Outside")), "telescope": cells.call(N("Telescope"))}; R.set_process(false); var swung := {}
	for t in [-R.MAX_BACK, -.12, 0.0, .12, R.MAX_TILT]: R._tilt = t; R._roll(); swung.merge(cells.call(R))
	things["rocking chair"] = swung; ok(swung.size() > 500 and things.wall.size() > 500, "measured")
	for one in ["rocking chair", "table", "chair"]:
		for other in things:
			if other == one: continue
			var hits := 0
			for c in things[one]:
				for d in [Vector3i.ZERO, Vector3i.LEFT, Vector3i.RIGHT, Vector3i.FORWARD, Vector3i.BACK]: if things[other].has(c + d): hits += 1
			ok(hits == 0, "%s and %s keep apart (%d)" % [one, other, hits])
# From outside the room keeps its ceiling: nothing of the outer roof hangs inside it.
func t_ceiling() -> void:
	var O = main.get_node("TowerRoom/Outside"); pl.global_position = V3(0,.02,-7.5); await secs(.2); ok(O.far.visible, "outside, all of it shows")
	for m in O.find_children("*","MeshInstance3D",true,false):
		var inside := 0; if not m.mesh: continue
		for s in m.mesh.get_surface_count():
			var a: Array = m.mesh.surface_get_arrays(s); var v: PackedVector3Array = a[0]; var ix = a[12] if a[12] else range(v.size())
			for i in range(0, ix.size(), 3):
				var mid: Vector3 = m.global_transform*((v[ix[i]]+v[ix[i+1]]+v[ix[i+2]])/3.0); if mid.y < 9.5 and Vector2(mid.x, mid.z).length() < 5.45*clampf((10.0-mid.y)/6.0, 0.0, 1.0): inside += 1
		ok(inside == 0, "%s stays outside (%d)" % [m.name, inside])
# Whoever comes in appears out of light; whoever was there before just stands there.
func t_arrival() -> void:
	var here := func() -> Array: return main.get_children().filter(func(n): return n is Node3D and n.has_method("_show") and "figure" in n)
	var guests := []
	for new in [true, false]:
		var g = load("res://net/guest.tscn").instantiate(); main.add_child(g); g.introduce("Vera", {}); g.arrives = new; var s = load("res://player/wizard/wizard_state.gd").new(); s.feet = V3(1.0 if new else -1.0,0,0); s.eyes = s.feet+V3(0,1.6,0); s.walking = true; g.receive(Time.get_ticks_msec(), s); guests.append(g)
	await process_frame; await process_frame; ok(here.call().size() == 1 and here.call()[0].position.distance_to(V3(1,0,0)) < .1, "one circle, under the one who is new"); var look: ShaderMaterial = guests[0].body.figure().cloth; ok(look.get_shader_parameter("arrived") == 0.0, "nobody in it yet"); ok(guests[1].body.figure().cloth.get_shader_parameter("arrived") == null, "the other is simply there")
	await secs(1.3); var half: float = look.get_shader_parameter("arrived"); ok(half > .1 and half < .95, "halfway (%.2f)" % half); await secs(1.0); ok(look.get_shader_parameter("arrived") == 1.0 and guests[0].body.figure().eyes.get_shader_parameter("arrived") == 1.0, "all there"); await secs(1.6); ok(here.call().is_empty(), "the light is gone")
	guests[0].arrives = true; await process_frame; await process_frame; guests[0].free(); await secs(4.0); ok(here.call().is_empty(), "nor does it mind if they leave at once")
# From wherever one gets up, one can walk to the middle of the room without jumping (but out of the tub).
func t_ways() -> void:
	var space: PhysicsDirectSpaceState3D = pl.get_world_3d().direct_space_state; var q := PhysicsShapeQueryParameters3D.new(); var s := CapsuleShape3D.new(); s.radius = .27; s.height = 1.3; q.shape = s; q.collision_mask = 1 | 8; q.exclude = [pl.get_rid()]
	const G := .1; var free := {}; var todo: Array = [Vector2i(0,0)]; free[Vector2i(0,0)] = true
	var open := func(c: Vector2i) -> bool: q.transform.origin = V3(c.x*G, 1.03, c.y*G); return space.intersect_shape(q, 1).is_empty()
	while todo:
		var c: Vector2i = todo.pop_back()
		for d in [Vector2i(1,0),Vector2i(-1,0),Vector2i(0,1),Vector2i(0,-1)]:
			var n: Vector2i = c + d; if n in free or absi(n.x) > 90 or absi(n.y) > 120: continue
			if open.call(n): free[n] = true; todo.append(n)
	print("PLACES ", free.size()); var count := 0
	for seat in main.find_children("*","",true,false).filter(func(x): return x is Node3D and (x.has_method("rest") and "exit" in x) or "yaw_limit" in x and "exit" in x):
		var at: Vector3 = seat.exit.global_position; if at.y > .15: print("HIGH ", seat.get_path()); continue
		var near := 99.0; for c in free: near = minf(near, Vector2(at.x, at.z).distance_to(Vector2(c)*G))
		count += 1; ok(near < .15, "%s lets one walk away (%.2f)" % [seat.get_parent().name, near])
	ok(count >= 9, "%d seats" % count)
	# and there is room to spare before the second chair on the balcony
	var g = N("GardenChair"); var room := 0; for c in free: if Vector2(c).distance_to(Vector2(g.get_node("Exit").global_position.x, g.get_node("Exit").global_position.z)/G) < 6: room += 1
	print("ROOM ", room); ok(room > 35, "comfortable")
# Smoke rises out of real chimney pots: each mouth has the rim of a pot around it.
func t_chimneys() -> void:
	var V = main.get_node("ValleyLife"); var S = V.get_node("ChimneySmoke"); ok(S.pots.size() == 29, "%d chimneys" % S.pots.size()); var meshes: Array = main.find_children("*","MeshInstance3D",true,false).filter(func(m): return m.mesh and ("village_houses" in m.mesh.resource_path or "valley_land" in m.mesh.resource_path or "valley_south" in m.mesh.resource_path or "tower_roof" in m.mesh.resource_path)); var points := []
	for m in meshes: for i in m.mesh.get_surface_count(): points.append([m.global_transform, m.mesh.surface_get_arrays(i)[0]])
	var T = main.get_node("TowerRoom/Outside").smoke
	for s in [S, T]:
		for p in s.pots:
			var at: Vector3 = s.global_transform*p; var rim := 0; var above := 0
			for q in points:
				var inv: Transform3D = q[0].affine_inverse(); var l: Vector3 = inv*at; var k: float = inv.basis.x.length()
				for v in q[1]: if absf(v.x-l.x) < .265*k and absf(v.z-l.z) < .265*k and absf(v.y-l.y) < .5*k: rim += 1; above += 1 if v.y > l.y+.06*k else 0
			ok(rim >= 8 and above == 0, "a pot at %s (%d, %d above)" % [at.round(), rim, above])
	pl.global_position = V3(0,.02,-7.4); ok(T.strength > .9, "the hearth smokes"); E.fire_changed.emit(false); root.get_node("Codex").set_state(&"fire_lit", false); await secs(10.0); ok(T.strength < .01 and not T.visible, "and stops with the fire")
func t_fireworks() -> void:
	var F = main.get_node("Fireworks"); var cx = root.get_node("Codex"); var seen := []; cx.moment_passed.connect(func(m): seen.append(m))
	var a: Array = F.make_plan(5); ok(str(a) == str(F.make_plan(5)) and str(a) != str(F.make_plan(6)), "one number, one show"); ok(a.size() > 30 and a.size() < 45 and a[-1].time > 50 and a[-1].time < 95, "%d of them in %d s" % [a.size(), a[-1].time])
	var kinds := {}; for x in a: kinds[x.shape] = 1; ok(x.burst.y > 15 and x.burst.y < 70 and x.burst.z < -150, "over the village") if not (x.burst.y > 15 and x.burst.y < 70) else null
	ok(kinds.size() >= 7, "%d kinds" % kinds.size()); var most := 0; for t in range(0, 90): most = maxi(most, a.filter(func(x): return t >= x.time and t < x.time+1.7+F._pool[0].NATURE[x.shape].x).size())
	ok(most <= F.POOL, "never more than there are (%d)" % most)
	for s in 9: var w: PackedVector3Array = F._pool[0].throws(s); ok(w.size() == F._pool[0].SPARKS[s] and Array(w).all(func(v): return v.is_finite() and v.length() < 1.7), "shape %d" % s)
	C.speed = 0; C.clock = .32; await secs(.2); ok(not F.is_fit(), "not by day"); C.clock = .80; await secs(.2); ok(F.is_fit(), "but at night"); F._next = .5; await secs(1.0); ok(F.elapsed >= 0 and cx.holds(&"fireworks"), "it begins by itself")
	pl.global_position = V3(-1.0,.02,-8.0); var cam = pl.get_node("Head"); pl.rotation.y = 0.0; await secs(6.0); ok(&"saw:fireworks" in seen, "seen"); ok(F._pool.any(func(o): return not o.is_free()), "something in the air")
	F.elapsed = F.plan[-1].time + 8.0; F._index = F.plan.size(); await secs(2.0); ok(F.elapsed < 0 and not cx.holds(&"fireworks") and F._next > 800, "over"); await secs(9.0); ok(F._pool.all(func(o): return o.is_free()), "and dark again")
	F.take_state([7, 30.0]); ok(F.elapsed == 30.0 and F._index > 5, "whoever comes late sees the rest")
# The curiosities on the shelves: crystals, ship, little land, specimens, lightning.
func t_curios() -> void:
	var cx = root.get_node("Codex"); var seen := []; cx.moment_passed.connect(func(m): seen.append(m)); var said := []; E.lean_described.connect(func(t): said.append(t)); var notes := []; E.note_played.connect(func(s, _f): notes.append(s)); var P = root.get_node("Party").room; pl.global_position = V3(1.5,.02,1.5)
	var c = N("Crystals"); ok(c._crystals.size() == 8 and c.TUNING.size() == 8 and c.TEXTS.size() == 8, "eight crystals"); c._lean.active = true; ok(said[-1] == c.TEXTS[0], "described"); c.choose(1); c.choose(1); c._point(Vector2(100,0)); ok(c.chosen == 3 and said[-1] == c.TEXTS[3], "chosen by wheel and mouse"); for i in 9: c.choose(1)
	ok(c.chosen == 7, "ends at the last"); c._lean.confirmed.emit(); ok(notes == [7] and &"crystal_rung" in seen and c._ringing[7] == 1.0 and c.grown > 0.0, "it rings and grows"); E.note_played.emit(2, Vector3.ZERO); ok(c._ringing[2] > .5 and c._ringing[3] == 0.0, "answers the lute"); await secs(3.0); ok(c._ringing[7] == 0.0, "and fades"); c._lean.active = false
	var s = N("BottleShip"); var shader: String = s._sea.shader.code; s._lean.active = true; await secs(.3); ok("miles" in said[-1] or "Lighthouse" in said[-1], "the log"); ok("LEVEL = 0.105" in shader and absf(s.LEVEL - .105) < .0001, "one sea level"); var m: float = s.miles; await secs(1.0); var slow: float = s.miles - m; s._lean.confirmed.emit(); m = s.miles; await secs(1.0); ok(s.miles - m > slow * 1.5 and &"ship_blown" in seen, "a breath makes it faster")
	var top := 0.0; for i in 40: await process_frame; top = maxf(top, absf(s._ship.position.y - s.LEVEL))
	ok(top > .0002 and top < .012, "it rides the waves (%.4f)" % top); s._whale_in = .1; await secs(1.0); ok(s._whale.visible and &"bottle_whale" in seen, "a whale"); await secs(6.0); ok(not s._whale.visible, "gone again")
	s.miles = s.MILES_BETWEEN_LIGHTS * 3 + 2.5; await secs(.1); ok(s._island.visible and s.light_passed() < 1.0, "a lighthouse"); s.miles += 6.0; await secs(.1); ok(not s._island.visible, "passed"); s._lean.active = false
	for x in s._ship.find_children("*","MeshInstance3D",true,false): for v in x.mesh.surface_get_arrays(0)[0]: var q: Vector3 = s.to_local(x.global_transform*v); if Vector2(q.y-.15, q.z).length() > .108: ok(false, "the ship sticks out of the bottle at %s" % q); break
	var l = N("LittleLand"); l._next_sky_in = 99.0; l.sky = 0; l.hour = .5; l._settle(); await secs(.2); ok(l.daylight() > .95 and l._sun.visible and not l._moon.visible, "noon"); l._lean.active = true; ok(l.visits == 1 and l.statue_parts() == 1, "a visit"); await secs(2.0); ok(&"land_waved" in seen, "they wave"); l._lean.wheel_turned.emit(1); ok(absf(l.hour - .5) > .03, "hurried")
	l._lean.active = false; l._lean.active = true; ok(l.visits == 1, "blinking is not a visit"); for i in 6: l._lean.active = false; l._since_visit = 99.0; l._lean.active = true
	var turned: Basis = l._sails.basis; await secs(.4); ok(not l._sails.basis.is_equal_approx(turned) and absf(l._sails.basis.get_scale().x - turned.get_scale().x) < .0001, "the mill turns"); ok(l.statue_parts() == 4 and &"land_statue" in seen and l._statue.all(func(x): return x.visible), "the statue is finished")
	var Pg = root.get_node("Progress"); ok(Pg.has("codex/little_land"), "in the Grimoire"); Pg.forget("codex/little_land"); l._lean.active = false; l._since_visit = 99.0; l._lean.active = true; ok(l.visits == 8 and Pg.has("codex/little_land"), "whoever sees the finished one gets it as well"); var told: int = seen.count(&"land_statue"); l._lean.active = false; l._since_visit = 99.0; l._lean.active = true; ok(seen.count(&"land_statue") == told, "once")
	l._lean.confirmed.emit(); l._lean.confirmed.emit(); ok(l.sky == 2 and &"land_weather" in seen, "rain"); l._settle(); await secs(.3); ok(l._drops.emitting and not l._flakes.emitting, "drops"); l.sky = 3; l._settle(); await secs(.3); ok(l._flakes.emitting and l._snow == 1.0, "snow")
	l.hour = 0.0; ok(l.daylight() < .05, "midnight"); for i in l._folk.size(): l._places[i] = l.HOMES[i]; l._spots[i] = l.path(l.HOMES[i])
	await secs(5.0); ok(l._folk.all(func(x): return not x.visible), "everybody is home"); l._lean.active = false; l.hour = .4; await secs(2.5); ok(l._folk.all(func(x): return x.visible), "and up again")
	var land: Array = l.find_child("Ground",true,false).mesh.surface_get_arrays(0)[0]; var worst := 0.0
	for i in 40:
		var p: Vector3 = l.path(i/40.0); if i/40.0 > l.BRIDGE.x - .02 and i/40.0 < l.BRIDGE.y + .02: continue
		var off := 9.0
		for v in land: if Vector2(v.x-p.x, v.z-p.z).length() < .004: off = minf(off, absf(v.y-p.y))
		worst = maxf(worst, off if off < .010 else 0.0); for h in l.HOUSES: ok(h.distance_to(Vector2(p.x, p.z)) > .021, "around the houses") if h.distance_to(Vector2(p.x, p.z)) <= .021 else null
	ok(worst < .004, "they walk on the ground (%.4f)" % worst)
	var z = N("Specimens"); var K = root.get_node("Climate"); K.speed = 0; K.clock = .80; await secs(.2); E.slow_changes_skipped.emit(); await secs(.2); ok(z.is_open() and z._pollen.emitting and z._moonlight.visible, "the moonflower is open at night"); z._lean.active = true
	for i in 5: ok(said[-1] == z.TEXTS[i], "label %d" % i); z._lean.confirmed.emit(); ok(z.MOMENTS[i] in seen and said[-1] == z.TAP_LINES[i] and z._busy[i] > 0.0, "answers %d" % i); await secs(.3); ok(z._awake.visible == (i == 2 or i == 3) or i > 3, "awake %d" % i); z.choose(1)
	ok(z.chosen == 4, "the last one"); ok(z._painted == 1, "painted anew"); await secs(1.0); ok(not z._koi.visible, "a cloud of ink"); await secs(8.0); ok(z._koi.visible, "a fish again"); K.clock = .32; await secs(.3); ok(z.is_open(), "it takes its time"); await secs(5.0); ok(not z.is_open() and not z._moonlight.visible or z._open < .02, "shut by day"); z._lean.confirmed.emit(); ok(z.SHUT_MOMENT in seen and said[-1] == z.SHUT_LINE, "it sulks"); await secs(4.2); ok(z._asleep.visible and z._busy.values().all(func(b): return b == 0.0), "all quiet"); var eye: Vector3 = z._eye.global_basis.z.normalized(); var to: Vector3 = (root.get_node("Party").nearest_eyes(z._eye.global_position) - z._eye.global_position).normalized(); ok(eye.dot(to) > .97, "it looks at you (%.3f)" % eye.dot(to)); z._lean.active = false
	var b = N("BottledStorm"); b.charge = .5; b._lean.active = true; b._point(Vector2(9000,0)); ok(absf(b._finger.x - b.REACH.x) < .001, "the finger stays on the glass"); b._lean.confirmed.emit(); ok(b.charge < .25 and &"storm_let_go" in seen and b._burst > .4, "let go"); b._lean.confirmed.emit(); b._lean.confirmed.emit(); ok(b.charge == b.LEAST and said[-1] == b.TOO_LITTLE, "empty"); for i in 9: E.lightning_flashed.emit(Vector3.FORWARD, 1.0)
	ok(b.charge == 1.0 and &"storm_fed" in seen, "a thunderstorm fills it"); b._lean.active = false
	root.get_node("Progress").saving.emit(); var pr = root.get_node("Progress"); ok(pr.recall("land_visits", 0) == 9 and pr.recall("crystals_grown", 0.0) > 0.0 and pr.recall("ship_miles", 0.0) > 70.0 and pr.recall("storm_charge", 0.0) == 1.0 and pr.recall("koi_painted", 0) == 1, "remembered")
# The train of the high shelf: its way, its rooms, whoever rides it.
func t_train() -> void:
	var t = N("Railway"); var cx = root.get_node("Codex"); var seen := []; cx.moment_passed.connect(func(m): seen.append(m)); var said := []; E.remarked.connect(func(x): said.append(x)); t._process(.01)
	ok(t.stretches.size() == 6 and t.holes.size() == 3, "six stretches"); ok(t.stage == 0 and absf(t.along - t._stop_at()) < .01, "it waits at the station"); ok(t.TAIL >= t.cars[3].behind + .07 and t._leaves_at(0) < t._length(0) - .1, "room to turn inside the wall")
	# rails under all of it
	for q in [[0,"rail_station"],[2,"rail_shelf"],[4,"rail_mantel"]]:
		var spots := {}; for v in load("res://assets/models/wizard_props/%s.res" % q[1]).get_faces(): spots[Vector2i(roundi(v.x*20), roundi(v.z*20))] = 1
		var gaps := 0; for i in range(int(t.holes[q[0]/2].x*100), int(t.holes[q[0]/2].y*100)): var p: Vector3 = t.stretches[q[0]][i]; var c := Vector2i(roundi(p.x*20), roundi(p.z*20)); gaps += int(not range(9).any(func(n): return spots.has(c+Vector2i(n%3-1, n/3-1))))
		ok(gaps == 0, "%s: %d places without" % [q[1], gaps])
	# nothing in the way of the cars, wherever they are in the room
	var tris := []; for m in main.get_node("TowerRoom").find_children("*","MeshInstance3D",true,false):
		if not m.mesh or not m.is_visible_in_tree() or "Railway/" in str(m.get_path()) or "Structure/Seam" in str(m.get_path()) or "Cobweb" in str(m.name): continue
		var b: AABB = m.global_transform*m.mesh.get_aabb(); if b.size.length() > 30 : continue
		tris.append([b, m])
	var hits := {}
	for k in [0,2,4]:
		var a: int = int(t.holes[k/2].x*100)+3; var z: int = int(t.holes[k/2].y*100)-3
		for i in range(a, z, 2):
			var p: Vector3 = t.stretches[k][i]; var side: Vector3 = (t.stretches[k][i+1]-t.stretches[k][i]).cross(Vector3.UP).normalized(); var box := AABB(p + V3(-.05,.004,-.05), V3(.10,.155,.10))
			for e in tris:
				if not e[0].intersects(box): continue
				if not e.has(2): var f: PackedVector3Array = e[1].mesh.get_faces(); e.append(f); e.append(e[1].global_transform.affine_inverse())
				if e.size() < 3: continue
				var inv: Transform3D = e[1].global_transform.affine_inverse(); var c: Vector3 = inv*(p+V3(0,.08,0)); var r: float = .055*inv.basis.x.length()
				for q in e[2]: if absf(q.y-c.y) < r*1.25 and Vector2(q.x-c.x, q.z-c.z).length() < r*.9: hits[str(e[1].get_path()).get_slice("TowerRoom/",1)] = i; break
	ok(hits.is_empty(), "the way is free: %s" % hits)
	# large: no seat; the signal sends it
	ok(t.seats.all(func(s): return not s.interactable.enabled), "no seats for large people"); t.perform(&"call", [], true); ok(t.stage == 1 and &"train_called" in seen and cx.holds(&"train"), "it leaves"); var from: Vector3 = t.cars[0].position; await secs(3); ok(t.cars[0].position.distance_to(from) > .3, "it moves")
	var worst := 0.0; var last: Vector3 = t.cars[1].global_position; var been := {}; var lap := 0.0; pl.global_position = V3(0,.02,2.0)
	while t.stage == 1 and lap < 160.0:
		await process_frame; lap += 1.0/60; var now: Vector3 = t.cars[1].global_position; been[t.stretch] = 1
		if now.distance_to(last) < 1.0: worst = maxf(worst, now.distance_to(last))
		last = now
		for c in t.cars: if not c.position.is_finite(): ok(false, "a car is nowhere")
	ok(been.size() == 6 and t.stage == 0, "a whole lap in %.0f s" % lap); ok(worst < .012 or t._is_called, "no jumps in sight (%.3f)" % worst); ok(absf(t.along - t._stop_at()) < .02, "and stops where it began")
	# somebody on the rails
	t.perform(&"leave", [], false); t.stretch = 0; t.along = t.holes[0].x - .1; t.speed = .3; var on: Vector3 = RailCarAt(t, 0, t.holes[0].x + .45); pl.global_position = V3(on.x, .02, on.z); await secs(3); ok(t.speed < .01 and said.slice(-4).any(func(x): return "watch" in x or "line" in x), "it stops for you: " + said[-1]); var stood: float = t.along; await secs(1); ok(absf(t.along-stood) < .001, "and stands"); pl.global_position = V3(0,.02,1); await secs(2); ok(t.speed > .1, "and goes on")
	# tiny: aboard, once around, and off
	T.begin(by("wisecaps")); T.make_small(); T.skip_stage(); T.current.peak_seconds = 9999.0; await secs(2.5); ok(pl.size < .1, "tiny"); t.stage = 0; t.stretch = 0; t.along = t._stop_at(); t.speed = 0; t._pause = 50; await secs(.2)
	ok(t.seats.all(func(s): return s.interactable.enabled), "four seats"); t.seats[1].interactable.interact(); await secs(2); ok(pl.state == 2 and t.is_aboard() and &"train_boarded" in seen, "aboard"); ok(t.stage == 0 and t._pause < 5.0, "it will leave soon"); await secs(4.5); ok(t.stage == 1, "off we go")
	var off := 0.0; var jump := 0.0; var y0: float = pl._head.global_rotation.y; var cellars := 0
	while t.stage == 1 and off < 200.0:
		await process_frame; off += 1.0/60; var y1: float = pl._head.global_rotation.y; if t.speed > 0 and absf(angle_difference(y0, y1)) < .8: jump = maxf(jump, absf(angle_difference(y0, y1)))
		y0 = y1; if t.stretch % 2 == 1 and t._halls[t.stretch/2].visible: cellars |= 1 << (t.stretch/2)
		if t.stretch == 1 and off > 3.0 and off < 30.0 and not NOT_YET.has(1): NOT_YET[1] = 1; await act("jump"); ok(pl.state == 2 and said[-1] == t.NOT_NOW, "nobody gets off in the dark")
		ok(pl.size < .1, "still tiny") if pl.size >= .1 else null
	ok(cellars == 7, "all three halls"); ok(jump < .06, "the view turns gently (%.3f)" % jump); ok(&"train_ridden" in seen, "a whole ride in %.0f s" % off); await secs(.5)
	await act("jump"); await secs(1.5); ok(pl.state == 0 and pl.is_on_floor() and pl.global_position.distance_to(t.cars[0].global_position) < .6, "off at the station %s" % pl.global_position)
	# not off the shelf either, and what happens when the caps wear off on the way
	t.stage = 0; t.along = t._stop_at(); t._pause = 90; t.seats[0].interactable.interact(); await secs(2); t.stage = 1; t.stretch = 2; t.along = 5.0; await secs(.6); said.clear(); await act("jump"); await secs(.4); ok(pl.state == 2 and said.has(t.NOT_NOW), "nor on the shelf"); t.stretch = 0; t.along = t._stop_at() - .1; await act("jump"); await secs(.3); ok(pl.state == 2, "nor just before the stop"); t._arrive(false); await act("jump"); await secs(1.5); ok(pl.state == 0 and pl.is_on_floor(), "but once it stands")
	t.stage = 0; t.stretch = 0; t.along = t._stop_at(); t._pause = 90; await secs(.2); t.seats[2].interactable.interact(); await secs(2); t.stage = 1; t.stretch = 5; t.along = 3.0; E.sober_requested.emit(); await secs(7); ok(pl.size < .1 and pl.state == 2 and said.has(t.NOT_WHILE_GROWN), "stays tiny aboard")
	var wait := 0.0; while pl.state == 2 and wait < 40.0: await process_frame; wait += 1.0/60
	await secs(4); ok(pl.state == 0 and pl.size > .95 and pl.global_position.y < .3 and Vector2(pl.position.x, pl.position.z).length() < 5.3, "grows at the station %.2f %s" % [pl.size, pl.position]); ok(t.seats.all(func(s): return not s.interactable.enabled), "no seats left")
	t.buttons = 3; t._show_buttons(); root.get_node("Progress").saving.emit(); ok(root.get_node("Progress").recall("train_buttons", 0) == 3 and t._button_pile.filter(func(b): return b.visible).size() == 3, "buttons kept")
var NOT_YET := {}
func by(id: String): return T.all.filter(func(x): return str(x.id) == id)[0]
func RailCarAt(t, k: int, a: float) -> Vector3: return t.stretches[k][int(a*100)]
# Nobody slips through a gap when tiny: walks from the middle of balcony, terrace and room in every direction.
func t_slip() -> void:
	T.begin(by("wisecaps")); T.make_small(); T.skip_stage(); T.current.peak_seconds = 9999.0; await secs(2.5); main.find_child("TeaMood", true, false).set_process(false); pl.haste = 3.3; Input.action_press("move_forward"); Input.action_press("hurry"); Engine.time_scale = 1.0
	for s in [["balcony", V3(0,.05,-7.4)], ["east", V3(1.9,.05,-7.6)], ["terrace", V3(-4.7,.05,-5.7)], ["steps", V3(-3.2,.05,-7.4)], ["room", V3(0,.05,0)], ["south", V3(-.5,.05,3.0)], ["west", V3(-3.6,.05,-.6)]]:
		var bad := []
		for d in range(0, 360, 20):
			pl.global_position = s[1]; pl.velocity = Vector3.ZERO; pl.rotation.y = deg_to_rad(d); pl._head.rotation.y = 0.0; await secs(5.0)
			var p: Vector3 = pl.position; var r: float = Vector2(p.x, p.z).length(); if p.y < -.25 or p.z > -5.0 and r > 5.75 or p.z < -10.0: bad.append([d, p.snapped(V3(.01,.01,.01))])
		ok(bad.is_empty(), "%s: nobody gets out %s" % [s[0], bad])

# The dome over the tub: raised by wand, keeps smoke, weather and noise apart, fills up, pops into a cloud.
# The high shelf: nothing in the way of the train, titles that fit, and residents who are glad to see it.
func t_shelf() -> void:
	var shelf = root.find_child("HighShelf", true, false); var folk = get_first_node_in_group("shelf_folk"); var r = get_first_node_in_group("railway"); var bad := []
	for i in 6:
		for v in shelf.get_node("Segment%d" % (i+1)).mesh.get_faces(): if v.y > .002 and (v.z > .16 or v.z < -.2 or absf(v.x) > .70 or v.y > .44): bad.append([i, v])
	ok(bad.is_empty(), "everything keeps to its place %s" % [bad.slice(0,3)]); var n := 0
	for l in shelf.find_children("Title*", "Label3D", true, false):
		n += 1; if l.get_aabb().size.x > .26 or l.get_aabb().size.y > .06 or l.visibility_range_end <= 0: bad.append(l.text)
	ok(bad.is_empty(), "titles fit %s" % [bad])
	ok(n == 95, "all the titles, %d" % n); ok(folk.get_child_count() == 8, "eight residents"); await secs(1); var put: Array = folk.get_children().map(func(m): return m.position)
	r.send(); var glad := {}; var cam := Camera3D.new(); root.add_child(cam); cam.global_position = V3(-3.6,3.2,.4); cam.make_current(); var t0 := 0.0; var far := 0.0
	while glad.size() < 7 and t0 < 60:
		await secs(.1); t0 += .1
		for i in 8:
			far = maxf(far, folk.get_child(i).position.distance_to(put[i]))
			if folk.joy_of(i) > .9: glad[i] = 1
	ok(glad.size() == 7, "all but the sleeper hop: %s" % [glad.keys()]); ok(far < .02, "on the spot, %.3f" % far); cam.queue_free()
# Star Tincture opens the roof: what hangs from the beams is cut away, and all of it comes back.
func t_sky() -> void:
	var T = root.get_node("Trips"); var room = main.get_node("TowerRoom"); var beams = get_nodes_in_group("overhead"); ok(beams.size() == 51, "%d things hang or hold" % beams.size())
	var worn := func() -> Array:
		var o := []
		for b in beams:
			for m in [b] + b.find_children("*","GeometryInstance3D",true,false): if m is GeometryInstance3D: o.append([m.visible, m.material_override, m.get_surface_override_material_count() if m is MeshInstance3D else 0, m.get_active_material(0) if m is MeshInstance3D and m.mesh and m.mesh.get_surface_count() else null])
		return o
	var before: Array = worn.call(); T.begin(T.all.filter(func(x): return x.id == &"star_tincture")[0]); T.skip_stage(); T._process(.01); await secs(.5); ok(T.amount(&"cosmos") > .9, "the night is here")
	var left := []
	for b in beams:
		for m in [b] + b.find_children("*","MeshInstance3D",true,false):
			if not (m is MeshInstance3D and m.is_visible_in_tree() and m.mesh): continue
			for i in m.mesh.get_surface_count(): var q = m.get_active_material(i); if not (q is ShaderMaterial and "overhead_" in q.shader.resource_path): left.append(m.name)
	ok(left.is_empty(), "nothing stays behind %s" % [left]); var cut = func(x): return "open_" in x.shader.resource_path
	ok(room.find_child("Roof").visible and cut.call(load("res://materials/wood_dark.tres")) and cut.call(load("res://materials/stone.tres")), "and tower and balcony can be cut"); ok(not room.get_node("Window/Glass").visible, "no panes in the air")
	var L = N("MagicLantern"); L.running = true; await secs(.2); ok(not "overhead_" in L.get_node("Visual/Model").get_active_material(0).shader.resource_path, "a lantern in use can be seen"); L.running = false; await secs(.2)
	E.sober_requested.emit(); await secs(4); ok(worn.call() == before, "everything is back as it was"); ok(not cut.call(load("res://materials/wood_dark.tres")) and not cut.call(load("res://materials/stone.tres")) and room.get_node("Window/Glass").visible, "and so is the tower")
func t_dome() -> void:
	var t = N("HotTub"); var d = t.get_node("Dome"); var cx = root.get_node("Codex"); var W = root.get_node("Wind"); var P = root.get_node("Progress"); var C = root.get_node("Climate"); C.speed = 0; var seen := []; cx.moment_passed.connect(func(m): seen.append(str(m)))
	var bus := AudioServer.get_bus_index("Outside"); var use_it = d.get_node("Interactable"); var tricks = pl.get_node("Head/Camera/Mouth")
	pl.global_position = t.to_global(V3(0,.2,.2)); await secs(1); ok(not d.up and d._film.visible == false, "none at first"); use_it.interact(); await secs(3.5)
	ok(d.up and d._spread == 1.0 and cx.holds(&"tub_dome") and "dome_raised" in seen, "raised by the wand"); ok(use_it.prompt == "Pop the dome", use_it.prompt); await secs(1); ok(AudioServer.get_bus_volume_db(bus) < -9 and t._bubbles.bus == &"Effects", "hushed, but not the water")
	ok(W.at(t.to_global(V3(.3,1.5,0))).length() < .1 and W.at(t.to_global(V3(0,3.5,0))).length() > .15, "no wind in there")
	var eye := Transform3D(Basis.looking_at(V3(-.4,.1,-1)), t.to_global(V3(0,1.5,0))); var plum := Color(.77,.54,.84); var out := []
	for i in 9:
		for s in 3: tricks.blow(tricks.puff, 1.0, plum, eye.rotated_local(Vector3.UP, i*1.3+s))
		for k in 40:
			await secs(.1)
			for s in get_nodes_in_group(&"smoke"): if t.to_local(s.global_position).distance_to(d.MIDDLE) > d.RADIUS + .02: out.append(s.global_position)
		if i == 0: ok(d.haze > .08 and d.haze < .16, "one breath is %.3f" % d.haze)
	ok(out.is_empty(), "no smoke gets out %s" % [out.slice(0,3)]); ok(d.haze > .95 and "dome_full" in seen, "full after nine: %.2f" % d.haze); var c: Color = d._mean_color(); ok(absf(c.r-plum.r)+absf(c.g-plum.g)+absf(c.b-plum.b) < .03, "in the color of the smoke %s" % c)
	d.take_in(t.to_global(V3(0,1.5,0)), .3, Color(.56,.9,.86)); await secs(15); c = d._mean_color(); ok(c.g > .56 and c.g < .8, "another color mixes in %s" % c)
	# from outside, smoke stays outside
	var there: Vector3 = t.to_global(V3(0,1.6,2.6)); var s0 = tricks.blow(tricks.puff, 1.0, Color.WHITE, Transform3D(Basis.looking_at(t.to_global(V3(0,1.6,0))-there), there)); var near := 9.0
	for k in 40:
		await secs(.05)
		if is_instance_valid(s0): near = minf(near, t.to_local(s0.global_position).distance_to(d.MIDDLE))
	ok(near > d.RADIUS - .02, "nor in %.2f" % near)
	P.saving.emit(); ok(P.recall("tub_dome", false) and P.recall("tub_haze", 0.0) > .95, "remembered")
	pl.global_position = V3(0,.02,-7); await secs(1.5); ok(AudioServer.get_bus_volume_db(bus) > -1 and t._bubbles.bus == &"Outside", "outside it is loud"); pl.global_position = t.to_global(V3(0,.2,.2)); await secs(.5)
	use_it.interact(); await secs(2.0); ok(not d.up and "cloud_released" in seen and d._cloud.visible, "popped, and the cloud is out"); ok(W.calm.w == 0.0 and not cx.holds(&"tub_dome"), "the wind is back"); var o: Vector3 = d._cloud.OUT; var last := 9.0; var falls := true
	while d._cloud._time > 0 and d._cloud._time < 40.0:
		await secs(.5); var b: Vector4 = d._cloud._balls[4]; falls = falls and b.y < last + .9; last = b.y
		if d._cloud._time > 14 and d._cloud._time < 15: ok(V3(b.x,0,b.z).dot(o) > 6 and b.y < -2, "over the railing and down %s" % b)
	ok(falls, "never back up"); await secs(6); ok(not d._cloud.visible, "gone"); ok(d._shown == 0.0 and d.haze == 0.0, "nothing left in the tub")
	use_it.interact(); await secs(3.5); use_it.interact(); await secs(2.5); ok(seen.count("cloud_released") == 1 and not d._cloud.visible, "an empty dome only pops"); ok(AudioServer.get_bus_volume_db(bus) > -1, "loud again")
# The slim wizard: everything is there, light enough, slim enough, and moves on its bones.
func t_figure() -> void:
	var f = load("res://player/wizard/wizard_figure.tscn").instantiate(); main.add_child(f); f.global_position = V3(0,0,1); await secs(.1); var s: Skeleton3D = f.skeleton; var parts: Dictionary = f._parts
	for n in ["Body","Eyes","Legs_stockings","Legs_trousers","Boots_round","Boots_point"]: ok(parts.has(n), "part "+n)
	var missing := []; for b in ["hips","spine","chest","neck","head","jaw","lip_up","lip_low","hat","hat_4","trinket","hair_1","beard_3","skirt_11_2","cape_4_2"]: if s.find_bone(b) < 0: missing.append(b)
	for b in ["shoulder","upperarm","lowerarm","wrist","hand","Index_Distal","Middle_Distal","Ring_Distal","Little_Distal","Thumb_Distal","eye","lid_up","lid_low","brow","brow_out","corner","ear","stache","side","upperleg","lowerleg","foot","toes"]: for d in [".l",".r"]: if s.find_bone(b+d) < 0: missing.append(b+d)
	ok(missing.is_empty(), "every bone %s" % [missing]); var hands: Mesh = f.find_child("Body", true, false).mesh; var arrays := hands.surface_get_arrays(0); var skinned := 0; for uv in arrays[Mesh.ARRAY_TEX_UV2]: skinned += int(uv.y > 1.5)
	ok(skinned > 2000 and arrays[Mesh.ARRAY_CUSTOM0] != null and load("res://player/wizard/wizard_own_arm.gd").DIGITS.all(func(d): return d.ends_with("_Tip") or s.find_bone(d+".l") >= 0 and s.find_bone(d+".r") >= 0), "his hands have the very skin and joints of the player's own, %d points" % skinned); ok(absf(s.get_bone_global_rest(s.find_bone("eye.l")).origin.y - f.EYE_HEIGHT) < .005, "eyes at 1.6 m"); ok(s.get_bone_global_rest(s.find_bone("eye.l")).origin.x > 0 and (f.global_transform.affine_inverse()*s.global_transform*s.get_bone_global_rest(s.find_bone("eye.l")).origin).z < 0, "faces -Z")
	for r in f.LEGS:
		for t in f.TRINKETS:
			f.robe = r; f.trinket = t; var worn: Array = parts.values().filter(func(p): return p.visible); if worn.size() != (5 if r == &"Swim" else 6): ok(false, "%s with %s shows %d" % [r,t,worn.size()])
		var tris := 0; var box := AABB(); var bad := 0
		for p in parts.values(): if p.visible:
			tris += p.mesh.surface_get_array_index_len(0)/3; box = p.get_aabb() if box.size == Vector3.ZERO else box.merge(p.get_aabb())
			for c in (p.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR] if p.name != "Eyes" else []): if absf(c.a*255.0/8.0 - roundf(c.a*255.0/8.0)) > .1 or roundi(c.a*255.0/8.0) >= f.DYES.size(): bad += 1
		ok(tris > 40000 and tris < 111000, "%s: %d triangles" % [r,tris]); ok(box.size.x < .75, "%s: %.2f m wide" % [r,box.size.x]); ok(bad == 0, "%s: every place has a color" % r)

# how the slim wizard moves: feet that stand, legs inside the robe, seats, gestures that end
func t_motion() -> void:
	var f = load("res://player/wizard/wizard_figure.tscn").instantiate(); main.add_child(f); var mo = load("res://player/wizard/wizard_motion.gd").new(); mo.figure = f; f.add_child(mo); mo.restless = false; await secs(.1); var s: Skeleton3D = f.skeleton; var step := 1.0/60.0
	var sane := func() -> bool:
		for i in s.get_bone_count():
			if not s.get_bone_global_pose(i).is_finite() or s.get_bone_global_pose(i).origin.length() > 4.0: return false
		return true
	var far := func(a: String, b: String) -> float: return s.get_bone_global_pose(s.find_bone(a)).origin.distance_to(s.get_bone_global_pose(s.find_bone(b)).origin)
	for r in ["Panel","Walk","Night"]:
		f.robe = StringName(r)
		for g in {"stroll": V3(0,0,-2.1), "hurry": V3(0,0,-3.5), "back": V3(0,0,1.6), "side": V3(1.8,0,0), "slow": V3(0,0,-.7)}.values():
			f.global_position = V3(0,0,0); mo.fresh = true; mo.velocity = g; var out := 0; var n := 0; var slid := 0.0; var was := [null,null]; var steps := 0; var low := 9.0; var high := 0.0
			for k in 200:
				f.global_position += g*step; mo.advance(step); if k < 50: continue
				low = minf(low, mo.bones.at[mo._trunk[0]].y); high = maxf(high, mo.bones.at[mo._trunk[0]].y)
				for side in 2:
					var knee: Vector3 = mo.bones.at[mo._legs[side][1]]; var ankle: Vector3 = mo.bones.at[mo._legs[side][2]]
					for t in [0.0,.3,.6,.9]: n += 1; out += int(mo.drape.outside(knee.lerp(ankle,t)) + .034 > 0)
					if mo.feet[side].way < 0.0:
						if was[side] == null: steps += 1
						else: slid = maxf(slid, was[side].distance_to(mo.feet[side].stands))
						was[side] = mo.feet[side].stands
					else: was[side] = null
			ok(slid < .001 and steps >= 4 and float(out)/n < .015 and high-low < .11 and sane.call(), "%s at %s: %d steps, slid %.4f, legs out %.1f %%, hips move %.2f" % [r,g,steps,slid,100.0*out/n,high-low])
	mo.velocity = V3(0,0,0); mo.fresh = true; for k in 90: mo.advance(step)
	ok(mo.feet[0].way < 0 and mo.feet[1].way < 0, "standing on both feet"); ok(absf(s.get_bone_global_pose(s.find_bone("eye.l")).origin.y - f.EYE_HEIGHT) < .05, "eyes at %.2f" % s.get_bone_global_pose(s.find_bone("eye.l")).origin.y)
	for g in mo.GESTURES:
		mo.act(g); for k in int(mo.GESTURES[g]*60)/2: mo.advance(step)
		var fine: bool = sane.call() and far.call("upperarm.r","hand.r") < .56 and far.call("upperarm.l","hand.l") < .56; for k in int(mo.GESTURES[g]*60)/2 + 60: mo.advance(step)
		ok(fine and mo.gesture == &"" and mo.hands[0].weight == 0.0 and mo.hands[1].weight == 0.0, "gesture %s ends" % g)
	for p in [[1,.45],[2,.02],[3,.5],[4,.45]]:
		mo.posture = p[0]; mo.seat_height = p[1]; for k in 150: mo.advance(step)
		var h: float = mo.bones.at[mo._trunk[0]].y; ok(absf(h - p[1] - mo.HIPS_ABOVE) < .02 and sane.call(), "seat %d: hips %.2f above it" % [p[0],h-p[1]])
		mo.posture = 0; for k in 150: mo.advance(step)
		ok(mo.bones.at[mo._trunk[0]].y > .76, "gets up again")
	mo.on_floor = false; mo.velocity = V3(0,3.3,0); for k in 40: mo.velocity.y -= 9.8*step; f.global_position += mo.velocity*step; mo.advance(step)
	ok(sane.call(), "in the air"); mo.on_floor = true; mo.velocity = V3(0,0,0); f.global_position.y = 0.0; var dip := 9.0; for k in 60: mo.advance(step); dip = minf(dip, mo.bones.at[mo._trunk[0]].y)
	ok(dip < .77 and mo.bones.at[mo._trunk[0]].y > .77, "gives way on landing, %.2f" % dip)
	mo.talk = 0.0; for k in 60: mo.advance(step)
	var gap := func() -> float: return s.get_bone_global_pose(s.find_bone("lip_up")).origin.y - s.get_bone_global_pose(s.find_bone("lip_low")).origin.y
	var shut: float = gap.call(); mo.talk = 1.0; for k in 30: mo.advance(step)
	ok(gap.call() > shut + .03, "opens its mouth")
	# In the window he sits along the bench, the back against the pillow, and on the cushion the robe lies over folded legs.
	var WS = load("res://player/wizard/wizard_seats.gd")
	for n in ["WindowSeat","HearthCushion"]:
		var place: Node3D = N(n); var seat = place.get_node("Seat"); mo.outline.clear(); var at: Transform3D = WS.where(seat, mo, 0.0); f.global_transform = at; mo.fresh = true
		for k in 90: mo.advance(step)
		var spot := func(bone: String) -> Vector3: return place.to_local(f.skeleton.to_global(f.skeleton.get_bone_global_pose(f.skeleton.find_bone(bone)).origin))
		var hips: Vector3 = spot.call("hips"); var top := .53 if n == "WindowSeat" else .2
		ok(f.cloth.get_shader_parameter("lap") > .99 and f.cloth.get_shader_parameter("folded").size() == 12, "the robe is laid over the legs: %s" % n)
		if n == "WindowSeat":
			ok(mo.posture == 4 and absf(hips.y-top-.06) < .03, "on the bench %s" % hips)
			for foot in ["foot.l","foot.r"]: var q: Vector3 = spot.call(foot); ok(q.x > hips.x+.5 and q.x < .45 and absf(q.z-hips.z) < .15 and q.y > top, "legs along the bench %s" % q)
			var back: Vector3 = spot.call("chest"); ok(back.x < hips.x-.03 and back.x > -.62, "leans on the pillow %s" % back)
			ok(absf(angle_difference(seat.resting_yaw(), place.global_rotation.y)) < 1.0, "looks out of the window")
		else: ok(mo.posture == 2 and spot.call("foot.l").distance_to(spot.call("foot.r")) > .12, "feet beside each other, not in each other")
	mo.posture = 0; mo.outline.clear(); f.global_transform = Transform3D.IDENTITY; mo.fresh = true
	f.queue_free()
func t_grasp() -> void:
	# the slim wizard's hands: everything has a grip, he reaches it standing, on a chair, cross-legged and lying down, and no wrist breaks
	var own = load("res://player/wizard/wizard_own_arm.gd"); var step := 1.0/60.0
	var f = load("res://player/wizard/wizard_figure.tscn").instantiate(); main.add_child(f); f.global_position = V3(0,0,1.2)
	var mo = load("res://player/wizard/wizard_motion.gd").new(); mo.figure = f; f.add_child(mo); mo.restless = false; mo.set_process(false)
	var gh = load("res://net/guest_hands.gd");
	for n in ["tankard","teacup","bliss_glass","long_pipe","joint","watering_can","fishing_rod","letter","lute"]:
		var t = load("res://items/%s.tscn" % n).instantiate(); t.is_puppet = true; main.add_child(t); t.set_process(false); gh._hide_arms(t)
		mo.held.squeeze = .42 if n == "long_pipe" else 1.0; mo.held.take(t); var worst := 0.0; var gap := 0.0; var sane := true
		for p in [[0,0.0],[1,.45],[2,.02],[3,.5]]:
			mo.posture = p[0]; mo.seat_height = p[1]
			for u in (1 if n == "lute" else 2):
				mo.held.lift = float(u); mo.fresh = true; for k in 40: mo.advance(step)
				for i in 2: if mo.grip[i]: worst = maxf(worst, mo.strain[i]); gap = maxf(gap, mo.short[i]); sane = sane and t.global_transform.is_finite()
		ok(sane and gap < .01 and rad_to_deg(worst) < 60 and (mo.grip[0] != null) == (n == "lute") and mo.grip[1] != null, "%s: wrist at most %.0f degrees, %.3f m out of reach" % [n, rad_to_deg(worst), gap])
		if n == "tankard":
			mo.posture = 0; mo.held.lift = 1.0; mo.fresh = true; for k in 30: mo.advance(step)
			var rim: Vector3 = f.skeleton.global_transform.affine_inverse()*(t.global_transform*V3(0,.155,.06)); ok(rim.distance_to(mo.lips().origin) < .01, "drinks from the rim, %.3f from the lips" % rim.distance_to(mo.lips().origin))
		mo.held.lift = 0.0; mo.held.take(null); for k in 60: mo.advance(step)
		ok(mo.grip[1] == null and mo._held_weight[1] == 0.0, "lets go of it"); t.free()
	f.queue_free(); var arms := 0
	for path in ["items/tankard","items/teacup","items/bliss_glass","items/long_pipe","items/joint","items/watering_can","items/fishing_rod","items/letter","items/lute","player/wand","grimoire/grimoire","props/petting_hand"]:
		var t = load("res://%s.tscn" % path).instantiate(); for q in t.find_children("*","Node3D",true,false): if q.get_script() == own and q.name != "Below": arms += 1
		t.free()
	ok(arms == 14, "%d hands of one's own" % arms)
# The stool by the hot tub: into the bathing suit and back into exactly what was worn before.
func t_swim() -> void:
	var t = N("HotTub"); var w = N("Wardrobe"); var WG = load("res://player/wizard/wizard_clothing.gd"); var WF = load("res://player/wizard/wizard_figure.gd"); var seen := []; K.moment_passed.connect(func(m): seen.append(str(m)))
	w.piece = 0; w.chosen[0] = 1; w._wear(); w.piece = 1; w.chosen[1] = 3; w._wear(); await secs(.2); var before: Array = w.worn.duplicate(); ok(WF.worn == before[0].part and not t._clothes.visible, "dressed")
	t._towels.interact(); await secs(.2); var F = pl.get_node("Reflection").figure()
	ok(WF.worn == &"Swim" and F.robe == &"Swim" and F._parts["Robe_Swim"].visible and F._parts["Legs_bare"].visible, "in the bathing suit"); ok(not F._parts["Boots_point"].visible and not F._parts["Boots_round"].visible and not F._parts["Legs_stockings"].visible, "barefoot"); ok(F._parts["Trinket_Moon"].visible, "hat and trinket stay")
	ok(t._clothes.visible and (t._clothes.get_surface_override_material(0).get_shader_parameter("albedo") as Color).is_equal_approx(before[1].dyes[&"robe"]), "robe folded on the stool, in its color"); ok("back" in t._towels.prompt and "swimwear_on" in seen and K.holds(&"swimwear"), t._towels.prompt)
	ok(w.worn == before and Pr.recall("swimwear", false) and str(Pr.recall("clothes", {})[0]) == str(before[0].id), "both remembered"); ok(str(w.kept_now()[0]) == "swimwear" and WG.worn_from(w.kept_now())[0].part == &"Swim", "others hear of it")
	ok(WG.all().all(func(g): return g.id != &"swimwear"), "it does not hang in the wardrobe")
	var skin = F.find_children("Legs_bare","MeshInstance3D",true,false)[0].mesh.get_aabb().end.y; var cloth = F.find_children("Robe_Swim","MeshInstance3D",true,false)[0].mesh.get_aabb().position.y; ok(cloth < skin and skin < cloth+.09, "the legs end just inside the shorts, or they show through: %.3f, %.3f" % [cloth, skin])
	t._towels.interact(); await secs(.2); ok(WF.worn == before[0].part and F.robe == before[0].part and w.worn == before and not t._clothes.visible and not K.holds(&"swimwear"), "back in the same clothes"); ok("bathing" in t._towels.prompt, t._towels.prompt)
	t._towels.interact(); await secs(.1); w.piece = 0; w.chosen[0] = 1; w._wear(); await secs(.1); ok(WF.worn == before[0].part and not w.swims and not t._clothes.visible, "putting on a robe ends it, even the same one")
	t._towels.interact(); await look(t.to_global(V3(1.0,0,1.9)), t.to_global(V3(1.64,.5,.62))); await secs(.3); ok(pl.get_node("Head/Camera/Interactor").focused == t._towels, "within reach")
	t._bathers[0].at = Vector2.ZERO; await secs(.1); ok(t._bathers[0].swims, "seen in the water")
# Behind the small door: a room, and somebody in it who looks up at whoever knocks.
func t_house() -> void:
	var d = N("SmallDoor"); await secs(.3); ok(not d._home.visible and not d._wizard.visible and not d._light.visible and not d._upstairs.visible and not d._passage.visible and not d._leaf_shape.disabled, "nothing drawn behind a shut door")
	d.perform(&"open", [], false); pl.global_position = d.to_global(V3(.1,.02,.45)); await secs(1.6); ok(d._home.visible and d._figure.visible and not d._upstairs.visible, "open"); ok(d._figure.robe == &"Coat" and d._figure._parts["Robe_Coat"].visible, "dressed for visitors")
	ok(d._motion.look.y < -.2, "looks up at them %s" % d._motion.look); var S: Skeleton3D = d._figure.skeleton; var hat := 0.0; var low := 9.0
	for b in S.get_bone_count(): var y: float = d.to_local(S.global_transform*S.get_bone_global_pose(b).origin).y; hat = maxf(hat, y); low = minf(low, y)
	ok(hat < .245 and low > .004, "stands on the floor, below the ceiling (%.3f to %.3f)" % [low, hat])
	ok(d._speaks > 0.0 and d._motion.gesture != &"", "talks with both hands"); ok(not d._leaf_shape.disabled, "still shut for anybody large")
	pl.global_position = V3(1,.02,2); await secs(6.5); ok(not d._is_open and not d._wizard.visible, "and shut")
	# the water of the aquarium has a surface of its own to look down on
	var a = N("Aquarium"); var top: MeshInstance3D = a.get_node("%Top"); ok(top.visible and top.material_override != null and absf(top.global_position.y - top.get_parent().global_position.y) < .5, "surface of the aquarium")
# Somebody even smaller lives under the stairs in there: knock, talk, and they go in again.
func t_smaller() -> void:
	var seen := []; root.get_node("Codex").moment_passed.connect(func(m): seen.append(str(m))); var words := []; E.remarked.connect(func(w): words.append(w))
	var d = N("SmallDoor"); var s = d._home.get_node("SmallerDoor"); await secs(.3); ok(not s._interactable.enabled, "not from the tower")
	T.begin(T.all.filter(func(x): return str(x.id) == "wisecaps")[0]); T.make_small(); T.skip_stage(); T.current.peak_seconds = 9999.0; await secs(2.4); d.perform(&"open", [], false); await secs(1.2); pl.global_position = d.to_global(V3(.045,.012,-.36)); await secs(.6)
	ok(d.is_mine_inside() and s._interactable.enabled and not s._wizard.visible, "in front of an even smaller door"); s._interactable.interact(); await secs(.3); ok(not s._interactable.enabled, "one knock at a time"); await secs(2.6)
	ok(s._is_open and s._wizard.visible and words[-1] in s.KNOCKS and "smaller_door" in seen, "somebody answers"); ok(s._wizard.position.distance_to(s.OUTSIDE) < .01, "out on the step %s" % s._wizard.position); ok(s._motion.look.y < -.2, "looks up %s" % s._motion.look)
	s._interactable.interact(); await secs(.2); ok(words[-1] in s.TALKS, "and has opinions"); await secs(s.PATIENCE + 3.0); ok(not s._is_open and not s._wizard.visible and absf(s._door.rotation.y) < .01, "in again, door shut")
	s.take_state({"open": true}); await secs(.2); ok(s._wizard.visible and s._interactable.prompt == s.PROMPT_OPEN, "open for whoever comes late")
# Tiny and close: the small door, large furniture one stands inside the shape of, and other tiny wizards.
func t_closeby() -> void:
	T.begin(T.all.filter(func(x): return str(x.id) == "wisecaps")[0]); T.make_small(); T.skip_stage(); T.current.peak_seconds = 9999.0; await secs(2.4); ok(pl.size < .1, "small"); var X = pl.get_node("Head/Camera/Interactor"); var h = pl.get_node("Head"); pl.set_physics_process(false)
	var face := func(at: Vector3, to: Vector3) -> void: pl.global_position = at; pl.reset_physics_interpolation(); h.look_at(Vector3(to.x, h.global_position.y, to.z)); await secs(.2)
	var name_of := func() -> String: return str(X.focused.id) if X.focused else "nothing"
	var d = N("SmallDoor")
	for z in [.197, .22, .26, .35, .6]: await face.call(d.to_global(V3(-.04,.01,z)), d.to_global(V3(-.04,.01,0))); ok(X.focused == d._interactable, "the door from %.3f (%s)" % [z, name_of.call()])
	var a = N("Armchair").find_children("*","Area3D",true,false).filter(func(q): return "prompt" in q and str(q.id) == "armchair")[0]; var m: Vector3 = a.find_children("*","CollisionShape3D",true,false)[0].global_position; var by: Vector3 = Vector3(m.x-.5,.01,m.z)
	await face.call(by, m); ok(X.focused == a, "the armchair from within its shape (%s)" % name_of.call()); await face.call(by, by+V3(-1,0,0)); ok(X.focused != a, "not with one's back to it")
	var g = load("res://net/guest.tscn").instantiate(); main.add_child(g); g.introduce("Vera", {}); g._reach.collision_layer = 2; var at := V3(-.6,0,1.6); var s = load("res://player/wizard/wizard_state.gd").new(); s.size = pl.TINY_SIZE; s.feet = at; s.eyes = at+V3(0,.144,0); s.walking = true; g.receive(Time.get_ticks_msec(), s); await secs(.2)
	ok(absf(g._reach.scale.x - pl.TINY_SIZE) < .001, "a visitor's reach is as small as they are"); g.set_process(false); g._reach.enabled = true
	for z in [.05, .1, .2, .5]: await face.call(at+V3(0,0,z), at); ok(X.focused == g._reach, "a tiny friend from %.2f (%s)" % [z, name_of.call()])
	var joint = N("ApothecaryTable"); joint.receive_joint(.7, joint.global_transform); await secs(1.5); g.set_process(true); E.sober_requested.emit(); await secs(4.0); pl.set_physics_process(true); await secs(1.5); pl.set_physics_process(false); ok(pl.size > .98, "large again"); pl.global_position = at+V3(0,.02,.9); pl.reset_physics_interpolation(); h.look_at(g._reach.global_position + V3(.06,0,0)); await secs(.3); ok(g._reach.enabled and X.focused == g._reach, "found from above (%s)" % name_of.call()); g.free()
# Aboard the train nothing that goes by calls to be used, and sitting does not hurry the day.
func t_ride() -> void:
	var X = pl.get_node("Head/Camera/Interactor"); var i = N("Fireplace").find_child("Interactable", true, false); var C = root.get_node("Climate"); X.set_physics_process(false)
	var look := func(): X.global_position = i.global_position + Vector3(-1.2,.1,0); X.look_at(i.global_position); X.force_raycast_update(); X._physics_process(.016)
	look.call(); ok(X.focused != null, "the fire can be used on foot"); var seat = N("Railway").find_children("*","",true,false).filter(func(n): return "turns_along" in n and n.turns_along)[0]
	E.seated_changed.emit(seat); look.call(); ok(X.focused == null, "but not from the train"); E.seated_changed.emit(null); look.call(); ok(X.focused != null, "and again afterwards"); X.set_physics_process(true)
	E.seated_changed.emit(N("Armchair").find_children("*","",true,false).filter(func(n): return "turns_along" in n)[0]); await process_frame; ok(absf(C._pace() - C.speed) < .001, "no faster in the armchair"); E.seated_changed.emit(null)
# Gestures and dances: every one moves sanely, begins and ends as it should, and the wheel finds each.
func t_emotes() -> void:
	var EM = load("res://player/emotes.gd"); var f = load("res://player/wizard/wizard_figure.tscn").instantiate(); main.add_child(f); var mo = load("res://player/wizard/wizard_motion.gd").new(); mo.figure = f; f.add_child(mo); mo.restless = false; await secs(.1); var s: Skeleton3D = f.skeleton
	var at := func(b: String) -> Vector3: return s.get_bone_global_pose(s.find_bone(b)).origin
	for id in EM.DANCES.keys() + EM.GESTURES.keys():
		mo.fresh = true; mo.dance = id if EM.is_dance(id) else &""; mo.gesture = &""; mo.advance(.016); if not EM.is_dance(id): mo.act(id)
		var longest := 0.0; var jump := 0.0; var sane := true; var before: Vector3 = at.call("hand.r"); var went := 0.0; var other: Vector3 = at.call("hand.l"); var head: Vector3 = at.call("head")
		for k in 900:
			mo.advance(1.0/60.0); var now: Vector3 = at.call("hand.r"); sane = sane and now.is_finite()
			if k > 20: jump = maxf(jump, now.distance_to(before))
			went += now.distance_to(before); before = now; if k > 20: jump = maxf(jump, maxf(other.distance_to(at.call("hand.l")), head.distance_to(at.call("head"))))
			other = at.call("hand.l"); head = at.call("head")
			for side in ["l","r"]: longest = maxf(longest, at.call("upperarm."+side).distance_to(at.call("hand."+side)))
		ok(sane and longest < .6 and jump < .09, "%s: arm %.2f, step %.3f" % [id, longest, jump]); ok(went > .1 or id in [&"nod", &"no"], "%s moves (%.2f)" % [id, went])
	# Applause: the hands meet, with flat fingers side by side, and part widely; every sound comes while they are together.
	var es = pl.emotes()._sound; mo.fresh = true; mo.dance = &""; mo.advance(.016); mo.act(&"applaud"); var met := 1.0; var parted := 0.0; var heard := 0; var off := 0.0
	for k in 204:
		var t := (k+1)/60.0; mo.advance(1.0/60.0); var d: float = at.call("Middle_Intermediate.l").distance_to(at.call("Middle_Intermediate.r")); if t > .7 and t < 2.6: met = minf(met, d); parted = maxf(parted, d)
		es.stop(); es.follow(&"applaud", t); if es.playing: heard += 1; off = maxf(off, d)
	es.stop(); ok(met < .09 and parted > .2, "hands meet %.3f and part %.3f" % [met, parted]); ok(heard >= 7 and off < met + .04, "%d claps heard, hands at most %.3f apart" % [heard, off])
	# The middle finger alone is up, back of the hand ahead, and either hand aims where he looks.
	mo.fresh = true; mo.advance(.016); mo.act(&"finger"); for k in 90: mo.advance(1.0/60.0)
	var high := func(n: String) -> float: return at.call(n+"_Distal.r").y - at.call(n+"_Proximal.r").y
	ok(high.call("Middle") > .04 and high.call("Index") < .02 and high.call("Ring") < .02 and high.call("Little") < .02, "only one finger is up: %.3f %.3f %.3f %.3f" % [high.call("Index"), high.call("Middle"), high.call("Ring"), high.call("Little")])
	f.queue_free()
	for id in EM.DANCES.keys() + EM.GESTURES.keys(): ok(EM.name_of(EM.number_of(id)) == id, "sent as %s" % id)
	ok(EM.name_of(63) == &"" and EM.name_of(-1) == &"", "nonsense is nothing")
	var W = main.get_node("Hud/EmoteWheel"); var me = pl.emotes(); var cx = root.get_node("Codex"); var seen := []; cx.moment_passed.connect(func(m): seen.append(m))
	pl.global_position = V3(0,.02,1); await secs(.3); ok(me.can_perform(), "free"); var press := func(down: bool): var e := InputEventAction.new(); e.action = "emote"; e.pressed = down; W._input(e)
	press.call(true); ok(W.is_open, "open"); await secs(.4); var found := {}
	for k in 72: W._point(Vector2.UP.rotated(TAU*(k+.5)/72)*80); found[W.chosen] = 1
	ok(found.size() == EM.GESTURES.size() + EM.DANCES.size(), "%d to find" % found.size())
	W._point(Vector2.UP.rotated(.1)*80); var dance: StringName = W.chosen; ok(EM.is_dance(dance), "dances on the right"); press.call(false); ok(not W.is_open and me.current == dance and cx.holds(&"dancing"), "dancing")
	await secs(4.6); ok(me.current == dance and &"danced" in seen, "it counts after a while"); press.call(true); await secs(.05); press.call(false); ok(me.current == &"" and not cx.holds(&"dancing"), "a tap ends it")
	me.perform(&"wave"); await secs(.2); ok(me.current == &"wave" and &"emote:wave" in seen, "waving"); await secs(5.0); ok(me.current == &"", "over by itself")
	me.perform(&"jig"); await secs(.6); Input.action_press("move_forward"); await secs(.2); Input.action_release("move_forward"); ok(me.current == &"", "walking ends a dance"); await secs(.4)
	press.call(true); E.menu_opened.emit(true); ok(not W.is_open, "a menu closes it"); E.menu_opened.emit(false)
	for id in EM.DANCES: me.perform(id); me._count()
	ok(&"every_dance" in seen, "every dance"); me.stop()
# The self-turning book: what it writes about and when, its habits, and that every line can be true and fits its page.
func t_chronicle() -> void:
	var b = N("SelfTurningBook"); var c = b._chronicler; var K = root.get_node("Codex"); var Pr = root.get_node("Progress"); var seen := []; K.moment_passed.connect(func(m): seen.append(str(m))); var lines: Array = c.chronicle.lines; b._timer.stop()
	var source := ""; source = FileAccess.get_file_as_string("res://codex/codex.gd" if FileAccess.file_exists("res://codex/codex.gd") else OS.get_environment("SOURCE").path_join("codex/codex.gd")) # an export has no sources
	var ids := {}; for i in main.find_children("*","Area3D",true,false): if "id" in i: ids["used:%s" % i.id] = 1
	var wrong := []; for l in lines:
		var names: Array = l.needs.duplicate(); if l.foretells: names.append(l.foretells)
		if l.moment: names.append(l.moment)
		for n in names:
			var s := str(n); var known: bool = ids.has(s) or s.trim_suffix(":") in source or (":" in s and not s.begins_with("used:") and s.get_slice(":",0)+":<" in source)
			if not known: wrong.append(s)
	ok(wrong.is_empty(), "everything it waits for exists: %s" % str(wrong)); var long := []
	for l in lines:
		b._open.show_line(l, 1213, true); await process_frame; if b._open._text.get_content_height() > b._open._text.size.y: long.append(l.text)
	ok(long.is_empty(), "%d lines fit the page: %s" % [lines.size(), long])
	var near := []; var desk := Transform3D(Basis(Vector3.RIGHT, deg_to_rad(22)), V3(0,1.03,0))
	for o in ["Mirror","RecordPlayer","OrbAlcove"]:
		for m in N(o).find_children("*","MeshInstance3D",true,false):
			if m.layers & 32 or not m.is_visible_in_tree() or not m.mesh: continue
			var to: Transform3D = b.global_transform.affine_inverse()*m.global_transform
			for v in m.mesh.get_faces():
				var p: Vector3 = to*v; var q: Vector3 = desk.affine_inverse()*p; if (absf(q.x) < .30 and absf(q.z) < .22 and q.y > -.05 and q.y < .09) or (Vector2(p.x,p.z).length() < .224 and p.y < .1) or (Vector2(p.x-.37,p.z+.1).length() < .06 and p.y > .95 and p.y < 1.3): near.append(o+"/"+m.name); break
	ok(near.is_empty(), "touches nothing beside it %s" % str(near))
	# when: what happened comes first, the latest before the rest, each of it once
	c._moments.clear(); c._ages.clear(); E.happened.emit(&"kettle_sang"); E.happened.emit(&"cat_petted"); ok(c._moments.size() >= 2, "it noticed"); var l1 = c.next_line(); ok(l1.moment == &"cat_petted", "the latest first"); c._looked_back = false; ok(c.next_line().moment == &"kettle_sang", "then the one before"); c._looked_back = false; ok(c.next_line().is_about_now(), "then how things are")
	var told := {}; for i in 12: told[c.next_line().text] = 1
	ok(told.size() == 12, "no line twice in a row of twelve"); E.happened.emit(&"cat_petted"); c._process(800.0); ok(c._moments.is_empty(), "old news is dropped")
	# reading
	var page: int = b._page; b._lean.interactable.interact(); await secs(2.4); ok(b._lean.active and b._open.is_writing() and b._page == page+2, "it writes when somebody leans in"); ok(b._quill_sound.playing, "one hears the quill"); b.leaf(1); ok(not b._open.is_writing() and b._page == page+2, "a click finishes the line"); var first = b._open.line
	b.leaf(1); await secs(1.3); ok(b._page == page+4 and b._open.line != first, "another turns the page"); b._open.finish(); b.leaf(-1); await secs(1.3); ok(b._page == page+2 and b._open.line == first and not b._open.is_writing(), "and back again")
	for i in 30: b.leaf(-1); await secs(1.1)
	ok(b._at == 0, "to the beginning and no further"); b.leaf(1); await secs(1.2); ok(b._at == 1, "and forward")
	# crossed out
	var l = lines.filter(func(x): return "{graceful|brave}" in x.text)[0]; b._add(l); b._turn(l, 1, 1, true); await secs(1.2); ok(not "[s]" in b._open._text.text, "not yet"); await secs(3.0); ok("[s]graceful[/s] brave." in b._open._text.text and b._open._text.get_parsed_text() == "They danced. It was graceful brave.", b._open._text.text)
	# secretive
	b._add(l); await b._turn(l, 1, 1, true); await secs(.6); var at_: int = b._open._text.visible_characters; b.cover(); await secs(1.2); ok(b._sheets[0].visible and b._other._refusal.visible and b._open._text.visible_characters <= at_+3, "covered, and it holds still"); await secs(2.6); ok(not b._sheets[0].visible and not b._busy, "uncovered"); await secs(3.0); ok(not b._open.is_writing() and "brave" in b._open._text.text, "and finished")
	# what is about to happen
	seen.clear(); K.set_state(&"passer:dragon", true); await secs(2.6); ok(b._open.line.foretells == &"passer:dragon" and "foretold" in seen, "the dragon, announced to whoever reads"); var again = b._at; await secs(1.5); ok(b._at == again, "once"); K.set_state(&"passer:dragon", false)
	b._lean.leave(); await secs(1.5); ok(not b._lean.active and not b._timer.is_stopped(), "left alone"); seen.clear(); K.set_state(&"passer:witch", true); await secs(2.5); ok(b._is_news and b._open.line.foretells == &"passer:witch" and not "foretold" in seen and b._timer.time_left > 30, "it holds the page open"); page = b._page
	b._lean.interactable.interact(); await secs(1.6); ok(b._page == page and "foretold" in seen and not b._is_news, "and one reads it there"); b._lean.leave(); K.set_state(&"passer:witch", false); await secs(1.2)
	b._idle(); await secs(1.3); ok(b._page == page+2, "leafs about by itself"); Pr.saving.emit(); ok(int(Pr.recall("book_page", 0)) == b._page, "the page is remembered"); ok(b._open.render_target_update_mode in [SubViewport.UPDATE_ONCE, SubViewport.UPDATE_DISABLED], "nothing drawn while nothing changes")
	var perch = N("RavenPerch"); perch.call_raven(); await secs(.1); ok(K.holds(&"raven_coming"), "the raven is on its way"); await secs(14.0); ok(K.holds(&"raven_here") and not K.holds(&"raven_coming"), "and there")
# The rules of chess: positions counted against the known numbers, and every way a match can end.
func fen71(text: String) -> RefCounted:
	var g = load("res://props/chess/chess_game.gd").new(); var p := text.split(" "); g.board.fill(0); g._seen.clear(); var at := 56
	for ch in p[0]:
		if ch == "/": at -= 16
		elif ch.is_valid_int(): at += int(ch)
		else: var k: int = "pnbrqk".find(ch.to_lower())+1; g.board[at] = k if ch == ch.to_upper() else -k; at += 1
	g.white_moves = p[1] == "w"; g.castling = 0
	for ch in p[2]: if ch != "-": g.castling |= 1 << "KQkq".find(ch)
	g.passant = -1 if p[3] == "-" else "abcdefgh".find(p[3][0]) + 8*(int(p[3][1])-1); g._seen[g._position()] = 1; return g
func count71(g, deep: int) -> int:
	var n := 0
	for from in 64:
		for to in g.targets_of(from):
			for kind in (g.PROMOTIONS if g.promotes(from,to) else [0]):
				if deep == 1: n += 1; continue
				var was := [g.board,g.white_moves,g.castling,g.passant,g.quiet,g._seen.duplicate()]; g.play(g.move_of(from,to,kind)); n += count71(g,deep-1)
				g.board = was[0]; g.white_moves = was[1]; g.castling = was[2]; g.passant = was[3]; g.quiet = was[4]; g._seen = was[5]; g.result = 0; g.reason = &""; g.moves.resize(g.moves.size()-1)
	return n
func sq71(n: String) -> int: return "abcdefgh".find(n[0]) + 8*(int(n[1])-1)
func play71(g, line: String) -> bool:
	for m in line.split(" "): if not g.play(g.move_of(sq71(m.left(2)), sq71(m.substr(2,2)), "?pnbrq".find(m[4]) if m.length() > 4 else 0)): print("REFUSED ", m); return false
	return true
func t_chessrules() -> void:
	var G = load("res://props/chess/chess_game.gd"); ok(count71(G.new(),3) == 8902, "8902 ways to begin")
	for q in [["r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq -",2,2039],["8/2p5/3p4/KP5r/1R3p1k/8/4P1P1/8 w - -",3,2812],["r3k2r/Pppp1ppp/1b3nbN/nP6/BBP1P3/q4N2/Pp1P2PP/R2Q1RK1 w kq -",2,264],["rnbq1k1r/pp1Pbppp/2p5/8/2B5/8/PPP1NnPP/RNBQK2R w KQ -",2,1486]]:
		var n := count71(fen71(q[0]),q[1]); ok(n == q[2], "%d positions, %d known" % [n,q[2]])
	var g = G.new(); ok(play71(g,"f2f3 e7e5 g2g4 d8h4") and g.result == 2 and g.reason == &"mate" and not g.is_legal(G.move_of(sq71("a2"),sq71("a3"))), "fool's mate, and nothing after it")
	g = fen71("7k/5Q2/8/8/8/8/8/K7 w - -"); g.play(G.move_of(sq71("f7"),sq71("f6"))); ok(g.is_open() and g.is_in_check(), "check"); g = fen71("7k/8/5Q2/8/8/8/8/K7 w - -"); g.play(G.move_of(sq71("f6"),sq71("f7"))); ok(g.reason == &"stalemate" and g.result == 3, "stalemate")
	g = G.new(); ok(play71(g,"g1f3 g8f6 f3g1 f6g8 g1f3 g8f6 f3g1") and g.is_open() and play71(g,"f6g8") and g.reason == &"repeated", "three times the same")
	g = fen71("7k/8/8/8/8/8/6p1/K6B w - -"); g.play(G.move_of(sq71("h1"),sq71("g2"))); ok(g.reason == &"material", "too little left"); g = fen71("7k/8/8/8/8/8/8/K6R w - -"); g.quiet = 99; g.play(G.move_of(sq71("h1"),sq71("g1"))); ok(g.reason == &"fifty", "fifty quiet moves")
	g = fen71("4k3/P7/8/8/8/8/8/4K3 w - -"); ok(not g.is_legal(G.move_of(sq71("a7"),sq71("a8"))) and not g.is_legal(G.move_of(sq71("a7"),sq71("a8"),6)) and g.is_legal(G.move_of(sq71("a7"),sq71("a8"),2)), "a pawn has to become something, but no king"); var fine := true
	for m in [-1,-99999,4096*9,1<<40,9223372036854775807]: fine = fine and not g.is_legal(m)
	ok(fine, "nonsense is refused")
	var sent := {}; for who in ["skull","toad","raven"]: for l in load("res://characters/data/%s.tres" % who).lines: if str(l.topic).begins_with("chess_"): sent[str(l.topic)] = 1
	ok(sent.keys().all(func(t): return t in ["chess_begun","chess_queen_taken","chess_promoted","chess_check","chess_mate","chess_given_up","chess_draw"]) and sent.size() == 7, "a word for every moment")
	var b = N("Chessboard"); b._interactable.interact(); await secs(.4); ok(pl.state == 0 and not b._lean.active and b.game == null, "alone, only a remark"); b.game = G.new(); b._set_up(false); var over := 0
	for line in ["e2e4","d7d5","e4d5","d8d5","b1c3","d5c5","d2d4","c5d4","d1d4"]: var m: int = G.move_of(sq71(line.left(2)), sq71(line.right(2))); b._carry_out(m, true); b.game.play(m); await secs(.05)
	await secs(2.0); var all = b._pieces.get_children()
	for i in all.size(): for k in i: over += int(all[i].position.distance_to(all[k].position) < .034)
	ok(over == 0 and b._standing.size() == 28, "none stands in another"); for n in b._standing: ok(signi(b.game.board[n]) == (1 if b._is_white(b._standing[n]) else -1), "board and rules agree on " + G.name_of(n)) if signi(b.game.board[n]) != (1 if b._is_white(b._standing[n]) else -1) else null
	var h = main.get_node("Hud"); E.lean_requested.emit(b._lean); await secs(.8); E.lean_described.emit("Your move"); E.remarked.emit("Skull:  Ha."); await secs(.2); ok(h._lean_text.text == "Skull:  Ha." and h._remark.modulate.a < .05, "one hears the skull while leaning in"); await secs(5.0); ok(h._lean_text.text == "Your move", "then it is about the match again")

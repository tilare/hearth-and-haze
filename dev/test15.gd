extends "test12.gd"
# Later work: the reach of the arms, ways out of every seat, the ring around a held key, chimneys, fireworks, curiosities.
func arms_in(n: Node) -> Array: return n.find_children("*","Node3D",true,false).filter(func(x): return x.has_method("is_reaching"))
# No arm is ever longer than an arm, wherever the thing it reaches for is: own view, mirror and visitors.
func t_reach() -> void:
	var hn = pl.get_node("Head/Camera/Hands"); var J = N("ApothecaryTable"); var j = J._joint; pl.global_position = V3(-1.5,.02,-1.5); await secs(.3)
	var far := Transform3D(Basis(), V3(3.2,1.4,2.6)); var most := 0.0; ok(J.receive_joint(.7, far), "taken")
	for i in 50: await process_frame; for a in arms_in(j): most = maxf(most, a.stretch)
	ok(most > .02 and most <= .56, "at most a little longer (%.2f)" % most); await secs(.8); ok(j.held and absf(j.left-.7) < .02, "in the hand"); var P = J.get_node("JointHome")
	j.give(); await secs(.2); ok(j.held and not j.get_node("Paper").visible, "passed on, the hand is still out"); ok(j.get_node("Hand").visible, "and empty"); await secs(2.0); ok(hn.state == 0 and not P.is_away() and not j.visible and j.get_node("Paper").visible, "nothing left behind")
	var R = pl.get_node("Reflection") if pl.has_node("Reflection") else main.find_child("Reflection", true, false); var B = R._body; B.awake = true; var S: Skeleton3D = B.pose._s; var goal: Vector3 = V3(0,1.0,-9.0)
	for name_ in ["l","r"]:
		var l: float = S.get_bone_rest(S.find_bone("lowerarm."+name_)).origin.length() + B.pose._length_below("lowerarm."+name_); ok(l > .1 and l < 1.0, "an arm of %.2f" % l)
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
	for t in [-.24, -.12, 0.0, .12, .24]: R._tilt = t; R._roll(); swung.merge(cells.call(R))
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
	await process_frame; await process_frame; ok(here.call().size() == 1 and here.call()[0].position.distance_to(V3(1,0,0)) < .1, "one circle, under the one who is new"); var look: ShaderMaterial = guests[0].body.figure().own_materials()[&"robe"]; ok(look.get_shader_parameter("arrived") == 0.0, "nobody in it yet"); ok(guests[1].body.figure().own_materials()[&"robe"].get_shader_parameter("arrived") == null, "the other is simply there")
	await secs(1.3); var half: float = look.get_shader_parameter("arrived"); ok(half > .1 and half < .95, "halfway (%.2f)" % half); await secs(1.0); ok(look.get_shader_parameter("arrived") == 1.0 and guests[0].body.figure().own_materials()[&"eye"].get_shader_parameter("arrived") == 1.0, "all there"); await secs(1.6); ok(here.call().is_empty(), "the light is gone")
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
	for seat in main.find_children("*","",true,false).filter(func(x): return x is Node3D and x.has_method("rest") or "yaw_limit" in x and "exit" in x):
		var at: Vector3 = seat.exit.global_position; if at.y > .15: print("HIGH ", seat.get_path()); continue
		var near := 99.0; for c in free: near = minf(near, Vector2(at.x, at.z).distance_to(Vector2(c)*G))
		count += 1; ok(near < .15, "%s lets one walk away (%.2f)" % [seat.get_parent().name, near])
	ok(count >= 9, "%d seats" % count)
	# and there is room to spare before the second chair on the balcony
	var g = N("GardenChair"); var room := 0; for c in free: if Vector2(c).distance_to(Vector2(g.get_node("Exit").global_position.x, g.get_node("Exit").global_position.z)/G) < 6: room += 1
	print("ROOM ", room); ok(room > 35, "comfortable")
# Smoke rises out of real chimney pots: each mouth has the rim of a pot around it.
func t_chimneys() -> void:
	var V = main.get_node("ValleyLife"); var S = V.get_node("ChimneySmoke"); ok(S.pots.size() == 22, "%d chimneys" % S.pots.size()); var meshes: Array = main.find_children("*","MeshInstance3D",true,false).filter(func(m): return m.mesh and ("village_houses" in m.mesh.resource_path or "valley_land" in m.mesh.resource_path or "valley_south" in m.mesh.resource_path or "tower_roof" in m.mesh.resource_path)); var points := []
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
	ok(l.statue_parts() == 4 and &"land_statue" in seen and l._statue.all(func(x): return x.visible), "the statue is finished")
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
	var z = N("Specimens"); z._lean.active = true
	for i in 5: ok(said[-1] == z.TEXTS[i], "label %d" % i); z._lean.confirmed.emit(); ok(z.MOMENTS[i] in seen and said[-1] == z.TAP_LINES[i] and z._busy[i] > 0.0, "answers %d" % i); await secs(.3); ok(z._awake.visible == (i == 2 or i == 3) or i > 3, "awake %d" % i); z.choose(1)
	ok(z.chosen == 4, "the last one"); await secs(9.0); ok(z._asleep.visible and z._busy.values().all(func(b): return b == 0.0), "all quiet"); var eye: Vector3 = z._eye.global_basis.z.normalized(); var to: Vector3 = (root.get_node("Party").nearest_eyes(z._eye.global_position) - z._eye.global_position).normalized(); ok(eye.dot(to) > .97, "it looks at you (%.3f)" % eye.dot(to)); z._lean.active = false
	var b = N("BottledStorm"); b.charge = .5; b._lean.active = true; b._point(Vector2(9000,0)); ok(absf(b._finger.x - b.REACH.x) < .001, "the finger stays on the glass"); b._lean.confirmed.emit(); ok(b.charge < .25 and &"storm_let_go" in seen and b._burst > .4, "let go"); b._lean.confirmed.emit(); b._lean.confirmed.emit(); ok(b.charge == b.LEAST and said[-1] == b.TOO_LITTLE, "empty"); for i in 9: E.lightning_flashed.emit(Vector3.FORWARD, 1.0)
	ok(b.charge == 1.0 and &"storm_fed" in seen, "a thunderstorm fills it"); b._lean.active = false
	root.get_node("Progress").saving.emit(); var pr = root.get_node("Progress"); ok(pr.recall("land_visits", 0) == 7 and pr.recall("crystals_grown", 0.0) > 0.0 and pr.recall("ship_miles", 0.0) > 70.0 and pr.recall("storm_charge", 0.0) == 1.0, "remembered")

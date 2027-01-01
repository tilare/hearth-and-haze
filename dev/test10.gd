extends "test9.gd"
# Stage 9, part 1: furnishings, light that follows the time, life in the valley.
func F(n: String) -> Node: return main.get_node("TowerRoom/Furnishings/" + n)
func at_time(id: String, weather := "clear") -> void:
	C.set_weather(C.weathers.filter(func(w): return str(w.id) == weather)[0]); C.clock = C.find_time(id).center; await process_frame; await process_frame; E.slow_changes_skipped.emit(); await secs(3.5)
func t_hang() -> void:
	C = root.get_node("Climate"); C.speed = 0; await at_time("day"); var all := F("Hanging").get_children(); ok(all.size() == 8, "eight things hang"); var wild := []
	for i in 40:
		await secs(.1)
		for s in all: if s._swing.length() > .25: wild.append(s.name)
	ok(wild.is_empty(), "calm air barely moves them %s" % [wild])
	var h = all[0]; var before: float = h._swing.length(); h.nudge(Vector3(1.2,0,0)); var most := 0.0; var where := 0.0
	for i in 30:
		await process_frame
		if h._swing.length() > most: most = h._swing.length(); where = (h.global_basis * Vector3.DOWN).x
	ok(most > before + .15 and most <= 1.11, "a push swings it %.2f" % most); ok(where > 0, "the way it was pushed"); await secs(12); ok(h._swing.length() < .25, "and it settles")
	await at_time("day", "blizzard"); var far := 0.0
	for i in 60: await process_frame; far = maxf(far, main.get_node("TowerRoom/Balcony/Sock1")._swing.length())
	ok(far > .02 and far <= 1.11, "socks move in a storm %.2f" % far)
func t_daylight() -> void:
	C = root.get_node("Climate"); C.speed = 0; var a = F("Daylight/Arch"); var c = main.get_node("TowerRoom").find_children("*", "FlickerLight", true, false).filter(func(l): return l.follows_time); ok(c.size() >= 5, "%d candle lights follow the time" % c.size())
	await at_time("day"); var noon: float = a.light_energy; var share: float = c[0]._share();
	await at_time("night"); ok(noon > a.light_energy * 4, "day brighter than night %.2f %.2f" % [noon, a.light_energy]); ok(c[0]._share() > share * 2, "candles come forward"); ok(not N("TableLantern").lit, "nobody lights the lantern but the player")
	await at_time("day", "thunderstorm"); await secs(20); ok(a.light_energy < noon * .8, "clouds dim the arch"); ok(c[0]._share() > share * 1.3, "candles answer clouds")
func t_vale() -> void:
	C = root.get_node("Climate"); C.speed = 0; var v = main.get_node("ValleyLife"); await at_time("day"); var B = v.get_node("Balloon"); ok(B.is_out() and B.position.y > 60 and B.pilot.visible and not B.moorings.visible, "balloon out by day"); var r: Basis = v.mill.basis; await secs(1); ok(not r.is_equal_approx(v.mill.basis), "the mill turns"); var p: Vector3 = B.position; C.clock += .004; await secs(1); ok(p.distance_to(B.position) > .5, "the balloon drifts")
	await at_time("morning"); var m: float = v.mist.get_shader_parameter("amount"); await at_time("day"); ok(m > .6 and v.mist.get_shader_parameter("amount") < .3, "mist in the morning only"); await at_time("night"); ok(not B.is_out() and B.visible and B.moorings.visible and not B.pilot.visible and absf(B.position.y - B.PLAN.balloon.origin.y - 15.4) < .1, "balloon at its station at night")
	# One whole day: three flights, each begins and ends on the platform, no jump, never into the ground; then rain in the middle of one
	var F = v.get_node("ValleyFolk/Villagers"); var L = main.get_node("RoomEnvironment/LandShadow"); F.set_process(false); B.set_process(false); var ups := 0; var downs := 0; var was := false; var jump := 0.0; var low := 99.0; var near := 999.0; C.clock = 0.0; F.settle(); var at: Vector3 = B.position
	for i in 3600:
		C.clock = i / 6000.0; F._process(.05); B._process(.05); jump = maxf(jump, at.distance_to(B.position)); at = B.position
		if B.is_out() != was: was = B.is_out(); ups += int(was); downs += int(not was); ok(B._way.sample_baked(0).distance_to(B.position) < 1.5, "%s at the station, clock %.3f" % ["leaves" if was else "lands", C.clock])
		if B.is_out(): low = minf(low, B.position.y - 14.6 - 70 - L.ground_at(B.position)); near = minf(near, B.position.distance_to(B.TOWER))
	ok(ups == 3 and downs == 3, "%d flights, %d landings" % [ups, downs]); ok(jump < 4.0, "no jumps, %.1f m in half a second" % jump); ok(low > -.1, "never in the ground %.2f" % low); ok(near > 70 and near < 130, "passes the balcony at %.0f m" % near)
	C.clock = .34; F.settle(); ok(B.is_out() and F.person(&"balloonist").place.id == &"aloft", "up again, with its pilot"); C.air.overcast = 1.0
	for i in 6000:
		if B.is_out(): C.air.overcast = 1.0; B._process(.05); F._process(.05)
	ok(not B.is_out(), "bad weather sends it home"); B._process(.05); ok(B.moorings.visible, "and it is tied up")
func t_clear() -> void:
	var space: PhysicsDirectSpaceState3D = pl.get_world_3d().direct_space_state; var cap := CapsuleShape3D.new(); cap.radius = .25; cap.height = 1.5; var bad := []; var mine := []
	for w in ["Furnishings","Balcony"]:
		for b in main.get_node("TowerRoom/" + w).find_children("*", "StaticBody3D", true, false): mine.append(b)
	ok(mine.size() >= 3, "%d solid furnishings" % mine.size())
	var spots := {}
	for s in main.find_children("*", "Seat", true, false): spots["seat " + str(s.get_path())] = s
	for s in get_nodes_in_group("cat_spots") + main.find_children("*", "CatSpot", true, false): spots["cat " + str(s.name)] = s
	ok(spots.size() > 4, "%d places" % spots.size())
	for k in spots:
		var q := PhysicsPointQueryParameters3D.new(); q.position = spots[k].global_position + Vector3.UP * .15
		for hit in space.intersect_point(q): if hit.collider in mine: bad.append(k)
	ok(bad.is_empty(), "seats and cat spots are free %s" % [bad]); bad.clear()
	# Each interactable still has a clear line from somewhere the player can stand.
	for i in main.get_node("TowerRoom/Props").find_children("*", "Interactable", true, false):
		var to: Vector3 = i.global_position
		for c in i.get_children(): if c is CollisionShape3D: to = c.global_position; break
		var blocked := true
		for a in 16:
			var from := to + Vector3(cos(a*TAU/16),0,sin(a*TAU/16)) * 1.4; from.y = 1.5
			if Vector2(from.x,from.z).length() > 5: continue
			var ray := PhysicsRayQueryParameters3D.create(from, to, 1); var hit := space.intersect_ray(ray)
			if hit.is_empty() or not hit.collider in mine: blocked = false; break
		if blocked and Vector2(to.x,to.z).length() < 5.2: bad.append(str(i.get_path()))
	ok(bad.is_empty(), "nothing hides an interactable %s" % [bad])
	# From the rug out to the balcony, over the doormat.
	await look(Vector3(0,0,-2), Vector3(0,1.5,-20)); Input.action_press("move_forward"); await secs(6); Input.action_release("move_forward"); ok(pl.global_position.z < -6.2, "can walk out to the balcony %s" % pl.global_position)

# The covered balcony, its chair and lantern, and the second window.
func t_porch() -> void:
	C = root.get_node("Climate"); C.speed = 0; await at_time("night"); var l = N("TableLantern"); var pr = root.get_node("Progress")
	ok(not l.lit and not l._light.visible and not l._flame.visible, "lantern starts dark"); use("TableLantern"); await secs(2); ok(l.lit and l._light.visible and l._flame.visible and l._light.light_energy > 1, "lit by hand"); ok(l._interactable.prompt.begins_with("Put out"), "offers to put it out")
	pr.saving.emit(); ok(pr.recall("lantern_lit", false) == true, "and is remembered"); await at_time("day"); ok(l.lit, "daylight does not put it out"); use("TableLantern"); await secs(2); ok(not l.lit and not l._light.visible, "put out by hand")
	var c = N("RockingChair"); await secs(4); ok(absf(c._tilt) < .02, "the empty chair rests %.3f" % c._tilt); await look(Vector3(1.0,0,-6.4), c.global_position + Vector3.UP); use("RockingChair"); await secs(2.5); ok(pl.state == 2 and c._seat.occupied, "seated"); ok(absf(c._tilt) > .001, "sitting down rocks it")
	await secs(8); var most := 0.0; var low := 9.0; var high := 0.0
	for i in 10:
		var a := "move_forward" if c._speed >= 0 else "move_back"; Input.action_press(a); await secs(.5); Input.action_release(a); most = maxf(most, absf(c._tilt)); var y: float = c._seat.eye.global_position.y; low = minf(low, y); high = maxf(high, y)
	ok(most > .05 and most <= .24, "leaning rocks it %.2f" % most); ok(low > 1.0 and high < 1.35, "eyes stay at a sensible height %.2f %.2f" % [low, high])
	var lap = c.find_child("CatLap", true, false); ok(lap != null and lap.is_lap, "it has a lap for the cat"); await act("jump"); await secs(2); ok(pl.state == 0 and Vector2(pl.position.x, pl.position.z + 5.9).length() < 3.0 and pl.position.y > -.1, "gets up onto the balcony %s" % pl.position); await secs(12); ok(absf(c._tilt) < .02, "and the chair settles")
	var cam = pl.get_node("Head/Camera"); use("Telescope"); await secs(1.5); ok(not cam.get_cull_mask_value(3), "the roof is out of the telescope's way"); await act("put_away"); await secs(1.5)
	if not cam.get_cull_mask_value(3): E.sober_requested.emit(); await secs(.1)
	ok(cam.get_cull_mask_value(3), "and back afterwards")
	var seen := 0
	for n in main.get_node("TowerRoom/Balcony/Cover").find_children("*", "VisualInstance3D", true, false): if n.layers != 4: seen += 1
	ok(seen == 0, "the whole roof is on its own layer"); var path = N("RavenPerch"); ok(path != null, "raven perch is there")
	var a = main.get_node("TowerRoom/Window/Frost"); var b = main.get_node("TowerRoom/Window2/Frost"); use("Fireplace"); await secs(.2); E.slow_changes_skipped.emit(); await secs(.2); ok(a.frost == b.frost, "both windows freeze alike %.2f" % b.frost)
	ok(F("Daylight").windows.size() == 2, "both windows let light in")
# The kitchen: leaf, kettle, cup, cabinet, and what is remembered.
func t_tea() -> void:
	C = root.get_node("Climate"); C.speed = 0; var k = N("Kitchen"); var cx = root.get_node("Codex"); var pr = root.get_node("Progress"); var said := []; E.remarked.connect(func(t): said.append(t))
	ok(k.kettle == 0 and k._cup.fill == 0 and not k._steam.emitting, "cold and empty at first"); use("Kitchen","KettleUse"); await secs(.2); ok(k.kettle == 0 and said[-1].contains("leaf"), "it asks for a leaf")
	var tin = k._tins.get_child(1); var place: Transform3D = tin.transform; var lid_at: Transform3D = k._lid.transform; use("Kitchen","Tin2"); await secs(.6); ok(tin.position.distance_to(place.origin) > .1 and k._tins.has_node("Cap") and not k.get_node("Tin1").enabled, "the tin floats off without its cap"); await secs(1.2); ok(k._leaves.emitting and k._lid_open == 1.0 and k._lid.position.distance_to(lid_at.origin) > .07 and tin.basis.y.y < -.2, "it pours into the open kettle"); ok(k._leaves.global_position.distance_to(k._pot.to_global(Vector3(0,.2,0))) < .22, "right above it %.2f" % k._leaves.global_position.distance_to(k._pot.to_global(Vector3(0,.2,0)))); await secs(1.2); ok(k.kettle == 1 and k.leaf.id == &"hearthroot" and cx.holds(&"kettle_on"), "kettle heats"); await secs(1.2); ok(tin.transform == place and tin.has_node("Cap") and tin.get_node("Cap").position.is_equal_approx(Vector3(0,.134,0)) and k._lid_open == 0.0 and not k._busy, "tin, cap and lid back in place"); use("Kitchen","KettleUse"); await secs(.2); ok(k.kettle == 1, "watching does not help")
	use("Kitchen","Tin3"); await secs(4.2); ok(k.leaf.id == &"starflower" and k.kettle == 1, "another leaf may replace it"); await secs(11.0); ok(k.kettle == 2 and k._whistle.playing and k._steam.emitting, "it sings"); ok(k._kettle_use.prompt == "Pour the Starflower", "offers to pour")
	use("Kitchen","KettleUse"); await secs(1.5); ok(k._stream.visible and k._cup.fill > .1, "it pours %.2f" % k._cup.fill); await secs(4.5); ok(k._cup.held and k._cup.fill == 1 and k._cup.tea.id == &"starflower", "a full cup in hand"); ok(k._pot.transform.is_equal_approx(k._pot_home) and not k._stream.visible and not k._whistle.playing, "kettle back in its place, quiet")
	use("Kitchen","KettleUse"); await secs(.3); ok(k._cup.held and k._cup.fill == 1, "a full cup is not filled again")
	k._cup.get_parent().set_process(false); k._cup.use(); await secs(2.2); k._cup.stop_using(); await secs(.5); k._cup.get_parent().set_process(true); await secs(.5); ok(k._cup.fill < 1 and k._cup.fill > .4, "sipped %.2f" % k._cup.fill); pr.saving.emit(); ok(absf(float(pr.recall("teacup_fill", 0.0)) - k._cup.fill) < .01 and pr.recall("teacup_leaf", -1) == 2, "the cup is remembered")
	use("Kitchen","KettleUse"); await secs(7); ok(k._cup.held and k._cup.fill == 1, "topped up while in the hand"); E.put_away_requested.emit(); await secs(1.5); ok(not k._cup.held and k._cup.get_parent() == k._cup_home, "cup goes home"); use("Kitchen","CupUse"); await secs(1.5); ok(k._cup.held, "and can be taken again")
	E.slow_changes_skipped.emit(); await secs(.3); ok(k.kettle == 0 and not cx.holds(&"kettle_on"), "goes cold in the end")
	use("Kitchen","CabinetUse"); await secs(1); ok(k.cabinet_open and k._left_door.rotation.y < -1.5 and k._right_door.rotation.y > 1.5, "cabinet opens"); pr.saving.emit(); ok(pr.recall("cabinet_open", false) == true, "stays open"); use("Kitchen","CabinetUse"); await secs(1); ok(absf(k._left_door.rotation.y) < .01, "and closes")
# What each tea does, and that all of it ends.
func t_sips() -> void:
	C = root.get_node("Climate"); C.speed = 0; var m = pl.get_node("TeaMood"); var cx = root.get_node("Codex"); var pr = root.get_node("Progress"); var T := {}
	for id in ["dusk_chamomile","hearthroot","starflower","thunderleaf"]: T[id] = load("res://tea/leaves/%s.tres" % id)
	var drink := func(id): for i in 5: E.tea_sipped.emit(T[id], .2)
	var candle = main.get_node("TowerRoom/FloatingCandles").get_child(0); await secs(.5); var bright: float = candle._light.intensity
	drink.call("dusk_chamomile"); await secs(7); ok(cx.holds(&"tea:dusk_chamomile") and m._view.visible and candle._light.intensity < bright * .65, "candles settle %.2f %.2f" % [bright, candle._light.intensity]); E.happened.emit(&"tea:dusk_chamomile")
	drink.call("thunderleaf"); await secs(4); ok(not cx.holds(&"tea:dusk_chamomile") and cx.holds(&"tea:thunderleaf"), "one mood at a time"); ok(pl.haste > 1.3 and pl._target_speed() > 2.7, "quicker feet %.2f" % pl._target_speed()); E.happened.emit(&"tea:thunderleaf")
	await look(Vector3(0,0,2), Vector3(0,1.5,-20)); Input.action_press("move_forward"); await secs(1.5); Input.action_release("move_forward"); ok(m._sparks.global_position.distance_to(pl.global_position) < 2.0, "sparks underfoot")
	E.sober_requested.emit(); await secs(2.5); ok(m.tea == null and pl.haste == 1.0 and pl.spring == 1.0 and not cx.holds(&"tea:thunderleaf"), "the bell clears tea as well"); await secs(.5); ok(not m._view.visible, "nothing left to see")
	var f = main.get_node("TowerRoom/Window2/Frost"); N("Fireplace").get_node("Interactable").interact(); await secs(3); E.slow_changes_skipped.emit(); await secs(.2); ok(f.frost == 1, "windows frozen"); drink.call("hearthroot"); await secs(20); ok(f.frost == 0, "hearthroot clears them"); E.happened.emit(&"tea:hearthroot")
	drink.call("starflower"); await secs(4); ok(m._motes.emitting and m._motes.amount_ratio > .8, "small lights gather"); ok(not pr.has("codex/every_leaf"), "three leaves are not all"); E.happened.emit(&"tea:starflower"); await secs(.2); ok(pr.has("codex/every_leaf") and pr.has("codex/hearthroot"), "all leaves, and their entries")
	m.level = .01; await secs(4); ok(m.tea == null and not cx.holds(&"tea:starflower"), "wears off by itself")
# Walks into things for real, then checks that every Bump answers and settles exactly.
func t_bumps() -> void:
	C = root.get_node("Climate"); C.speed = 0; root.get_node("Climate").set_process(false); var got := []; E.bumped.connect(func(b, _p, v): got.append([b, v.length()]))
	var chair = N("Armchair"); var c: Vector3 = chair.global_position; var out := Vector3(-c.x, 0, -c.z).normalized()
	pl.global_position = c + out * 1.6 + Vector3.UP * .05; pl.reset_physics_interpolation(); pl.rotation.y = atan2(out.x, out.z); pl.get_node("Head").rotation = Vector3.ZERO; await secs(.4)
	var v: Node3D = chair.get_node("Visual"); var most := [0.0]; Input.action_press("move_forward")
	for i in 90: await process_frame; most[0] = maxf(most[0], v.rotation.length())
	Input.action_release("move_forward"); ok(got.size() >= 1 and got[0][0] == chair.get_node("Body"), "walking into the armchair counts, %d" % got.size()); ok(got.size() <= 2, "but only once"); ok(rad_to_deg(most[0]) > .4 and rad_to_deg(most[0]) < 4.0, "it rocks %.2f degrees" % rad_to_deg(most[0])); await secs(2.5); ok(v.rotation.is_zero_approx(), "and stands exactly as before")
	pl.global_position = Vector3(0,.05,0); var all := main.find_children("*", "Bump", true, false); ok(all.size() == 34, "34 things notice, found %d" % all.size()); var bad := []; var loud := 0
	for b in all:
		if not b.body or not b.body is CollisionObject3D: bad.append(b.get_parent().name); continue
		if b.sound: loud += 1
		var rests := []; for r in b.rattles: rests.append(r.rotation)
		var t0 = b.target.rotation if b.target else Vector3.ZERO; var moved := 0.0; E.bumped.emit(b.body, b.global_position, Vector3(1.5,0,1.5))
		for i in 20:
			await process_frame
			if b.target: moved = maxf(moved, (b.target.rotation-t0).length())
			for k in b.rattles.size(): moved = maxf(moved, (b.rattles[k].rotation-rests[k]).length())
			for k in b._parts.size(): moved = maxf(moved, b._parts[k].transform.basis.get_euler().distance_to(b._part_rests[k].basis.get_euler()))
		if moved < .0008 and (b.tilt > 0 or b.rattles.size() > 0): bad.append("still "+b.get_parent().name)
		b.set_meta("rests", [t0, rests])
	await secs(3.5)
	for b in all:
		var q = b.get_meta("rests"); if b.target and b.target.rotation.distance_to(q[0]) > .0001: bad.append("moved "+b.get_parent().name)
		for k in b.rattles.size(): if b.rattles[k].rotation.distance_to(q[1][k]) > .0001: bad.append("rattle "+b.rattles[k].name)
		if b.is_processing(): bad.append("restless "+b.get_parent().name)
	ok(bad.is_empty(), "all answer and settle %s" % str(bad)); ok(loud >= 20, "%d make a sound" % loud)
	N("RecordPlayer").play(N("RecordPlayer").current); await secs(8); var mu = N("RecordPlayer").get_node("%Music"); var pos: float = mu.get_playback_position(); E.bumped.emit(N("RecordPlayer").get_node("Body"), Vector3.ZERO, Vector3(2.1,0,0)); await secs(.3); ok(mu.playing and N("RecordPlayer").playing, "the record skips and plays on %.1f %.1f" % [pos, mu.get_playback_position()])
	N("Hammock")._speed = 0; var a0: float = N("Hammock")._angle; E.bumped.emit(N("Hammock").get_node("Body"), Vector3.ZERO, N("Hammock").global_basis.z * 2.0); await secs(.5); ok(absf(N("Hammock")._angle - a0) > .05, "the hammock swings")
	N("Cat").awake = 0; E.bumped.emit(N("Cat").get_node("Body"), Vector3.ZERO, Vector3(2,0,0)); await secs(.1); ok(N("Cat").awake > 4, "the cat looks at you")
# Heads, candles, landings, and the camera's knees.
func t_brush() -> void:
	C = root.get_node("Climate"); C.speed = 0; var candle = main.get_node("TowerRoom/FloatingCandles").get_child(2); await secs(.5); var rest: Vector3 = candle._base
	candle._time = 0.6; pl.global_position = Vector3(rest.x, .8, rest.z); pl.set_physics_process(false); await secs(2); ok(candle.position.distance_to(rest) > .25, "a candle steps aside %.2f" % candle.position.distance_to(rest)); pl.set_physics_process(true); pl.global_position = Vector3(0,.05,2); await secs(4); ok(Vector2(candle.position.x-rest.x, candle.position.z-rest.z).length() < .01, "and returns to its exact place")
	var sock = main.get_node("TowerRoom/Balcony/Sock1"); var calm: Vector2 = sock._swing; pl.global_position = sock.global_position + Vector3(.14,-1.78,.05); pl.set_physics_process(false); await secs(.6); ok(sock._swing.distance_to(calm) > .1, "a sock gives way to a head %.2f" % sock._swing.distance_to(calm)); pl.set_physics_process(true)
	pl.global_position = Vector3(-3.0,.05,-.6); pl.velocity = Vector3.ZERO; await secs(.6); var land := []; E.landed.connect(func(_p, s): land.append(s)); var herb = F("Hanging/Herbs1"); var s0: float = herb._speed.length(); var low := [0.0]; var herbs := [0.0]; Input.action_press("jump"); await secs(.1); Input.action_release("jump")
	for i in 90: await process_frame; low[0] = minf(low[0], pl.dip()); herbs[0] = maxf(herbs[0], herb._speed.length())
	ok(land.size() == 1 and land[0] > 2.5, "one landing %s" % str(land)); ok(low[0] < -.008 and low[0] > -.08, "knees bend %.3f" % low[0]); ok(herbs[0] > s0 + .05, "the herbs noticed %.2f" % herbs[0]); await secs(1); ok(absf(pl.dip()) < .001, "and straighten")
	var hud = main.get_node("Hud"); hud._on_focus_changed(N("Hourglass").get_node("Interactable")); await secs(.3); ok(hud._prompt.modulate.a > .99 and "[E]" in hud._prompt.text, "prompt eases in"); hud._on_focus_changed(null); await secs(.3); ok(hud._prompt.text == "", "and out")
	var gaze = load("res://characters/gaze.gd"); var g := Node3D.new(); main.add_child(g); var top := 0.0; for i in 200: await process_frame; gaze.turn(g, 1.0, 0, 5.0, 1.0/60); top = maxf(top, g.rotation.y)
	ok(top < 1.0001 and top > .99, "necks do not overshoot %.4f" % top)
# Every shape has its volume and takes form.
func t_smoke() -> void:
	C = root.get_node("Climate"); C.speed = 0; var m = pl.get_node("Head/Camera/Mouth"); m.unlock_all()
	for d in [m.puff] + m.library.shapes:
		var s = m.blow(d, .8, Color.WHITE, m.global_transform); await secs(.2); var mat: ShaderMaterial = s._material; var f0: float = mat.get_shader_parameter("form"); await secs(1.2)
		ok(f0 < .2 and is_equal_approx(mat.get_shader_parameter("form"), 1.0) and mat.get_shader_parameter("noise") is Texture3D and (int(mat.get_shader_parameter("motion")) in [0,1,5] or mat.get_shader_parameter("volume") is Texture3D), "%s forms out of a cloud" % d.id)

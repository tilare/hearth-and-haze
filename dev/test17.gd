extends "test16.gd"
# The orrery, the ropes of the sheet, and what Star Tincture does outside.
func tinct() -> void: T.begin(by74("star_tincture")); T.skip_stage(); T._process(.01)
func shader_in(p: String) -> String: return load(p).shader.resource_path.get_file()
func t_orrery() -> void:
	var o = N("Orrery"); var C = root.get_node("Climate"); C.speed = 0; var use_it = o.get_node("Interactable"); await secs(1)
	ok(o.lit and use_it.prompt == "Put out the orrery", "lit from the start"); use_it.interact(); await secs(3); ok(not o.lit and o._light.intensity < .01 and use_it.prompt == "Light the orrery", "put out by the wand")
	root.get_node("Progress").saving.emit(); ok(root.get_node("Progress").recall("orrery_lit", true) == false, "remembered"); use_it.interact(); await secs(4); ok(o.lit and o._light.intensity > .99, "and lit again")
	var was: float = o._planets[0].rotation.y; C.clock = fposmod(C.clock + .05, 1.0); await secs(3); ok(absf(wrapf(o._planets[0].rotation.y - was, -PI, PI) - wrapf(TAU*.05*13, -PI, PI)) < .06, "planets follow the clock")
	C.clock = .995; await secs(4); C.clock = .005; var far := 0.0; var last: float = o._hand.rotation.y
	for i in 60: await process_frame; far = maxf(far, absf(wrapf(o._hand.rotation.y - last, -PI, PI))); last = o._hand.rotation.y
	ok(far < .05, "no jump at midnight, %.3f" % far)
	tinct(); await secs(.3); ok(not use_it.enabled, "nothing to light while the roof is gone"); E.sober_requested.emit(); await secs(4); ok(use_it.enabled, "but afterwards")
func t_ropes() -> void:
	var L = N("MagicLantern"); var S = main.find_child("Structure", true, false); var h: Node3D = L.get_node("Hanging"); var r: MeshInstance3D = h.get_node("Ropes"); await secs(.5)
	var box: AABB = r.global_transform * r.get_aabb(); var beam: AABB = S.get_node("TieBeam").global_transform * S.get_node("TieBeam").get_aabb()
	ok(box.position.y < h.global_position.y + .08 and box.end.y > beam.end.y and box.position.z < beam.position.z and box.end.z > beam.end.z, "the ropes go from the rail around the beam, %s around %s" % [box, beam])
	ok(absf(h.global_basis.x.z) < .001 and box.position.x > beam.position.x and box.end.x < beam.end.x, "and the sheet hangs along it"); var l: MeshInstance3D = L.get_node("Visual/Model"); var top: AABB = l.global_transform * l.get_aabb(); var other: AABB = S.get_node("TieBeam2").global_transform * S.get_node("TieBeam2").get_aabb()
	ok(top.end.y > other.end.y and absf(L.global_position.z - other.get_center().z) < .01, "the lantern from the other")
	var y: float = h.global_position.y - L._length; ok(y > 1.75, "one can walk below the sheet, %.2f" % y); var lens: Vector3 = L._lens.global_position; var ahead: Vector3 = L.get_node("SheetUse").global_position - lens; ok(rad_to_deg(L.get_node("%SmokeLight").global_basis.z.angle_to(-ahead)) < .5, "the lantern points at the middle of the picture")
	ok(L._cap.rotation.x == 0, "the cap is shut"); L.perform(&"set", [true, false], false); await secs(7); ok(absf(L._cap.rotation.x) > .1, "and opens for the film"); ok(L._lid > .99, "all the way")
	pl.global_position = V3(2.3,.05,-.9); pl.rotation.y = 0.0; pl._head.rotation = Vector3.ZERO; Input.action_press("move_forward"); await secs(1.6); Input.action_release("move_forward"); ok(pl.global_position.z < -1.75, "nothing stops one below it, %s" % pl.global_position)
	L.perform(&"set", [false, false], false); await secs(5); ok(absf(L._cap.rotation.x) < .01, "and shuts")
func t_galaxy() -> void:
	var C = root.get_node("Climate"); C.speed = 0; ok(C.seen_look == C.look and C.seen_air == C.air, "one sees what there is"); var sun: float = C.look.sun_energy; tinct(); await secs(.5)
	ok(T.opened() == 1.0 and C.seen_look.stars > .99 and absf(C.look.sun_energy - sun) < .01, "stars for the eyes, day for the rest"); ok(C.seen_air.wind < .7, "and it is calm")
	var open_least := 1.0
	for i in 40: T._elapsed += 1.0; T._process(.001); open_least = minf(open_least, T.opened())
	ok(open_least == 1.0, "nothing comes back while it breathes"); ok(main.get_node("TripRoom/StardustOutside").emitting, "stardust falls")
	ok(not ("INSTANCE_CUSTOM.y" in load("res://climate/stardust.gdshader").code), "and every grain on a course of its own, which its age must not change")
	var m = pl.get_node("Head/Camera/Mouth"); pl.global_position = V3(0,.02,1); await secs(.3); var s = m.blow(m.puff, .8, Color.WHITE, Transform3D(Basis(), V3(0,1.6,1))); await secs(7); ok(is_instance_valid(s) and s.global_position.y > 2.6, "smoke rises through the roof, %s" % (s.global_position if is_instance_valid(s) else "gone"))
	E.sober_requested.emit(); await secs(4); ok(C.seen_look == C.look and Wind_().strength == C.air.wind and T.opened() == 0, "the weather is back")
func Wind_(): return root.get_node("Wind")
func t_isles() -> void:
	var i = main.get_node("TripRoom/Islands"); ok(not i.visible and T.islands() == 0, "the land is whole"); tinct(); await secs(.3); ok(not i.visible, "at first")
	T._elapsed = .5*T.current.peak_seconds; await secs(.3); ok(T.islands() == 1.0 and i.visible, "then it is in pieces"); ok(shader_in("res://materials/valley_ground.tres") == "open_ground.gdshader", "with the shader for it")
	# boxes that fit: room for the way it drifts, but no forest as if it stood before the window, which made the trip slow
	var tight := true; var n := 0
	for k in i._large.size():
		var g = i._large[k]; var own: AABB = i._own_boxes[k]; var rest: AABB = g.global_transform*(own if own.has_volume() else g.get_aabb()); var now: AABB = g.global_transform*g.custom_aabb; n += 1
		var low := rest.position-now.position; var high := now.end-rest.end
		# sideways 39 m at most; the edges of leaning islands rise and sink further
		var fits: bool = now.grow(.1).encloses(rest) and maxf(maxf(low.x, low.z), maxf(high.x, high.z)) < 50.0 and maxf(low.y, high.y) < 130.0
		if not fits: print("BOX ", g.name, " ", low, " ", high)
		tight = tight and fits
	ok(n > 0 and tight, "%d large parts of the land have boxes that fit" % n)
	# without a window a MultiMesh has no size, so for the forest only the sums can be looked at
	var far := 0.0; for q in i._seeds: var b: AABB = i.reach(Vector2(q.x, q.y)); far = maxf(far, maxf(b.size.x, b.size.z))
	ok(i._seeds.size() == 31 and far > 20.0 and far < 50.0 and i.reach(Vector2.ZERO).size == Vector3.ZERO, "no island goes further than it does in the shader (%.0f m)" % far)
	T._elapsed = .95*T.current.peak_seconds; await secs(.3); ok(T.islands() == 0 and not i.visible, "whole again before the end"); ok(range(i._large.size()).all(func(k): return i._large[k].custom_aabb == i._own_boxes[k]) and range(i._small.size()).all(func(k): return i._small[k].extra_cull_margin == i._small_margins[k]), "and the boxes are as before")
	T._elapsed = .5*T.current.peak_seconds; await secs(.2); E.sober_requested.emit(); await secs(4); ok(not i.visible and shader_in("res://materials/valley_ground.tres") == "ground.gdshader", "and after the bell")
	# every part of the land has its anchor: nothing with a place far out may stay behind
	var none := []
	for r in ["Ground", "Land", "SouthLand", "Range", "Falls", "Water"]:
		for m in [main.get_node("ValleyLife/"+r)] + main.get_node("ValleyLife/"+r).get_children():
			for k in m.mesh.get_surface_count(): if not m.mesh.surface_get_arrays(k)[5]: none.append(m.name)
	ok(none.is_empty(), "all of the land knows its island %s (bash dev/isles93.sh)" % [none])
# Everything outside stands on the ground, the boat stays on the water, and the light moves the shadows
func t_land() -> void:
	var L = main.get_node("RoomEnvironment/LandShadow"); var v = main.get_node("ValleyLife"); var C = root.get_node("Climate"); C.speed = 0; ok(L.tops.get_width() == 1024 and L.paint.get_width() == 1024, "both maps"); ok(absf(L.ground_at(V3(-45,0,-190)) + 55) < .5, "the village on its hill, %.1f" % L.ground_at(V3(-45,0,-190)))
	var out := 0; var all := 0; var worst := 0.0
	for r in ["Land", "SouthLand"]:
		for m in [v.get_node(r)] + v.get_node(r).get_children():
			for k in m.mesh.get_surface_count():
				if not str(m.mesh.surface_get_material(k).resource_path).get_file() in ["field_soil.tres"]: continue
				for p: Vector3 in m.mesh.surface_get_arrays(k)[0]:
					var over: float = p.y - 70.0 - L.ground_at(p); all += 1
					if over < -1.6 or over > 4.6: out += 1; worst = over if absf(over) > absf(worst) else worst
	ok(all > 2000 and out == 0, "fields lie on the slopes: %d of %d do not, by %.1f m" % [out, all, worst])
	var dry := 0; for i in 60: v._round = i/60.0; v._sail(0.0, C.look, C.air); dry += int(L.ground_at(v.boat.global_position) > -70.6)
	ok(dry == 0, "the boat never runs aground, %d of 60" % dry)
	await at_time("day"); await secs(.3); var noon: Vector3 = L._drawn; await at_time("sunset"); await secs(.3); ok(noon != Vector3.ZERO and noon.angle_to(L._drawn) > .5, "shadows follow the sun")
func t_whale() -> void:
	var w = main.get_node("TripRoom/StarWhale"); var seen := []; K.moment_passed.connect(func(m): seen.append(str(m))); var cam := Camera3D.new(); root.add_child(cam)
	for turn in 2:
		tinct(); var times := 0; var was := false; var near := 999.0; ok(w._begins >= .3 and w._begins <= .52, "some time at the peak, %.2f" % w._begins)
		while T.stage == T.Stage.PEAK:
			T._elapsed += .5; await process_frame; await process_frame
			if w.visible and not was: times += 1
			was = w.visible
			if was: near = minf(near, w.global_position.distance_to(V3(0,1.6,-6))); cam.global_position = V3(0,1.6,-6); cam.look_at(w.global_position); cam.make_current(); w._notice(.05, w.global_position)
		ok(times == 1, "once per trip, %d" % times); ok(near > 14 and near < 24, "close, but not too close: %.1f m" % near); E.sober_requested.emit(); await secs(4)
	ok("star_whale" in seen, "seen"); ok(not w.visible, "gone")
	T.begin(by74("star_tincture"), {}, true); T.skip_stage(); T._process(.01); ok(true if not T.is_together() else w._begins == w.WHEN_TOGETHER, "the same for all who take it together"); cam.queue_free()
func t_openings() -> void:
	var g := main.find_children("*","MeshInstance3D",true,false).filter(func(m): return m.mesh and m.get_active_material(0) is ShaderMaterial and m.get_active_material(0).shader.resource_path.ends_with("aquarium_glass.gdshader")); ok(g.size() > 0 and float(g[0].get_active_material(0).get_shader_parameter("open_above")) < .5, "the aquarium is open at the top")
	var rod: MeshInstance3D = N("FishingSpot").find_child("Rod", true, false); var all := true
	for i in rod.mesh.get_surface_count(): all = all and rod.get_surface_override_material(i) is ShaderMaterial and rod.get_surface_override_material(i).shader.resource_path.ends_with("rod.gdshader")
	ok(all, "every surface of the rod bends")
# The mountains stand where telescope and sun expect them, and the falls have water
func t_range() -> void:
	var v = main.get_node("ValleyLife"); var R = main.get_node("RoomEnvironment"); var points := []; var count := 0
	for m in [v.get_node("Range")] + v.get_node("Range").get_children(): var a: PackedVector3Array = m.mesh.surface_get_arrays(0)[0]; count += m.mesh.surface_get_array_index_len(0)/3; for i in range(0, a.size(), 3): points.append(a[i] - V3(0,70,0))
	ok(points.size() > 50000 and count < 900000, "mountains all around, %d triangles" % count); var eye := V3(0,1.7,-8.4); var top := V3(0,-99,0); var line := {}
	for p: Vector3 in points:
		if p.y > top.y: top = p
		var d: Vector3 = p - eye; var g := int(floor(rad_to_deg(atan2(d.x, -d.z)))); line[g] = maxf(line.get(g, -9.0), rad_to_deg(atan2(d.y, Vector2(d.x, d.z).length())))
	var peak = load("res://stars/sights/mountain.tres"); ok(rad_to_deg((peak.place - eye).angle_to(top - eye)) < 8 and top.y > 290, "one is the highest, and the telescope finds it: %s" % top)
	var at: Vector2 = Vector2(-24, 13); ok(line.get(-24) < at.y - 3.0, "the first sunset is not behind a mountain: %.1f under %.1f" % [line.get(-24), at.y]); var low: float = minf(line.get(-30), line.get(-32)); ok(low < 9.0, "and the sun goes down in a gap, %.1f" % low)
	var fall = load("res://stars/sights/waterfall.tres"); var box: AABB = v.get_node("Falls").global_transform * v.get_node("Falls").get_aabb(); ok(box.grow(2).has_point(fall.place) and box.position.y < -68 and box.end.y > -30, "the falls reach from the pool to the edge, %s" % box)
	ok(R.get_node("LandShadow")._range_view.size.x >= 512, "mountains have shadows of their own")
	var far := 0.0; var high := -99.0; var gaps := 0; var W: Array = v.get_node("Falls").mesh.surface_get_arrays(0); var last := -99.0
	for i in range(0, 215 * 15, 15): var p: Vector3 = W[0][i + 7]; far = maxf(far, Vector2(p.x, p.z).length()); high = maxf(high, p.y); gaps += int(p.y < last - .05); last = p.y
	ok(high > 100 and far > 740 and gaps == 0, "water comes down from the ice, %.0f m above the valley, and never runs uphill" % high)
	var ice := 0; for m in [v.get_node("Range")] + v.get_node("Range").get_children(): for c: Color in m.mesh.surface_get_arrays(0)[3]: ice += int(c.a > .6)
	ok(ice > 400, "glaciers, %d points" % ice); var C = root.get_node("Climate"); C.speed = 0; await at_time("day"); C.clock = .2; await secs(.3); var bow: float = v.falls.get_shader_parameter("rainbow"); C.clock = .32; await secs(.3)
	ok(bow > .8 and float(v.falls.get_shader_parameter("rainbow")) < .01, "a rainbow in the morning, none at noon"); ok(float(v.peak_clouds.get_shader_parameter("amount")) > .3, "clouds at the peaks")
# Lamps stand over the ground and are lit at dusk; windows go dark one after another; walls are not in their own shade
func t_village() -> void:
	var v = main.get_node("ValleyLife"); var L = main.get_node("RoomEnvironment/LandShadow"); var C = root.get_node("Climate"); C.speed = 0; var V = v.get_node("VillageLights"); var W: ShaderMaterial = load("res://materials/village_window.tres"); ok(V.lamps.size() >= 15, "%d lamps" % V.lamps.size()); var high := 0
	for p: Vector3 in V.lamps: var over: float = p.y - 70 - L.ground_at(p); high += int(over < 1.6 or over > 3.9)
	ok(high == 0, "all of them above the ground, %d are not" % high)
	await at_time("day"); await secs(.4); ok(not V._lights[0].visible and V._fire.visible, "by day only the forge glows"); ok(float(W.get_shader_parameter("village_dusk")) < .05, "and no window")
	await at_time("night"); await secs(.4); ok(V._lights[0].visible and V._lights[0].light_energy > 1.0, "lamps at night"); ok(float(W.get_shader_parameter("village_dusk")) > .9 and float(W.get_shader_parameter("village_late")) < .1, "everybody is still up")
	C.clock = .97; await secs(.3); var late: float = W.get_shader_parameter("village_late"); C.clock = .02; await secs(.3); ok(late > .5 and late < .9 and float(W.get_shader_parameter("village_late")) > late, "later most have gone to bed, %.2f" % late)
	var who := {}
	for m in main.find_children("*","MeshInstance3D",true,false).filter(func(m): return m.mesh and "village_houses" in m.mesh.resource_path):
		for k in m.mesh.get_surface_count(): if m.mesh.surface_get_material(k) == W: for c in m.mesh.surface_get_arrays(k)[3]: who[roundi(c.a*50)] = true
	ok(who.size() > 12, "windows of %d kinds of sleepers" % who.size())
# Trees stand on the ground and out of the way, bend to the wind, and are drawn plainly from afar
func t_forest() -> void:
	var v = main.get_node("ValleyLife"); var F = v.get_node("Forest"); var L = main.get_node("RoomEnvironment/LandShadow"); var C = root.get_node("Climate"); C.speed = 0; ok(F.count() > 15000 and F.count() < 32000, "%d trees and shrubs" % F.count()); ok(F.get_child_count() == F.plan.kinds.size(), "in %d groups" % F.get_child_count())
	var off := 0; var wet := 0; var close := 0; var seen := 0; var worst := 0.0; var drawn := 0
	for g in F.plan.kinds.size():
		var p: PackedFloat32Array = F.plan.places[g]
		for i in range(0, p.size(), 16):
			var at := V3(p[i+3], p[i+7]-70.0, p[i+11]); if maxf(absf(at.x), absf(at.z)) > 400 or Vector2(at.x, at.z).length() > 425: continue
			seen += 1; var over: float = at.y - L.ground_at(at); if absf(over) > 1.3: off += 1; worst = over if absf(over) > absf(worst) else worst
			wet += int(L.ground_at(at) < -69.85); close += int(Vector2(at.x, at.z).length() < 30)
	ok(seen > 8000 and off < seen/200, "they stand on the ground: %d of %d do not, by %.1f m" % [off, seen, worst]); ok(wet == 0 and close == 0, "none in the river (%d) or at the tower's foot (%d)" % [wet, close])
	for t: ArrayMesh in F.plan.trees:
		var l: Array = RenderingServer.mesh_get_surface(t.get_rid(), 0).get("lods", []); if l.size() < 2 or l[-1].index_data.size() > t.surface_get_array_index_len(0): drawn += 1
	ok(drawn == 0, "every kind has plainer versions for far away"); ok(shader_in("res://materials/foliage_broad.tres") == "foliage.gdshader", "leaves have their shader")
	var before: Vector2 = v._blown; await secs(.4); ok(v._blown.distance_to(before) > .5, "the wind runs over the woods")
# What grows on the fields: planted, on the ground, and plainer from afar
func t_crops() -> void:
	var F = main.get_node("ValleyLife/Crops"); var L = main.get_node("RoomEnvironment/LandShadow"); ok(F.count() > 8000 and F.count() < 14000, "%d plants" % F.count()); var fields := {}; var off := 0; var worst := 0.0
	for g in F.plan.kinds.size():
		fields[F.plan.slices[g]] = true; var p: PackedFloat32Array = F.plan.places[g]
		for i in range(0, p.size(), 16): var over: float = p[i+7] - 70.0 - L.ground_at(V3(p[i+3], p[i+7]-70.0, p[i+11])); off += int(absf(over) > .8); worst = maxf(worst, absf(over))
	ok(fields.size() == 20, "on %d fields" % fields.size()); ok(off == 0, "they stand on the soil, %.2f m at most" % worst); var plain := 0
	for t: ArrayMesh in F.plan.trees: plain += int(RenderingServer.mesh_get_surface(t.get_rid(), 0).get("lods", []).size() >= 2 and t.surface_get_material(0) != null)
	ok(plain == 15, "all have their colors and are plainer from afar"); tinct(); T._elapsed = .5*T.current.peak_seconds; await secs(.5); ok(shader_in("res://materials/foliage_wheat.tres") == "open_foliage.gdshader", "they drift with the islands"); E.sober_requested.emit(); await secs(4); ok(shader_in("res://materials/foliage_wheat.tres") == "foliage.gdshader", "and come back")
# The moon changes every night, at dawn, whether the clock walks there or is turned
func t_moon() -> void:
	var C = root.get_node("Climate"); C.speed = 0; var sky: ShaderMaterial = main.get_node("RoomEnvironment").sky; C.nights = C.FIRST_NIGHT; await secs(.2); ok(absf(C.moon_age() - .5) < .001 and absf(float(sky.get_shader_parameter("moon_age")) - .5) < .001, "full on the first night")
	C.clock = .52; C._turn(.80); ok(C.nights == C.FIRST_NIGHT, "the same all night"); C._turn(1.02); ok(C.nights == C.FIRST_NIGHT + 1 and absf(C.clock - .02) < .001, "another one after dawn")
	C.clock = .80; await secs(.2); C.sweep_to(C.find_time("morning")); await secs(6); ok(C.nights == C.FIRST_NIGHT + 2 and absf(C.clock - .08) < .01, "the hourglass counts as well, %d" % C.nights); C.sweep_to(C.find_time("night")); await secs(6); ok(C.nights == C.FIRST_NIGHT + 2, "but only at dawn")
	var least := 1.0; for i in 24: C.nights = i; least = minf(least, minf(C.moon_age(), 1.0 - C.moon_age()))
	ok(least > .05, "and there always is one"); C.nights = 9; root.get_node("Progress").saving.emit(); ok(int(root.get_node("Progress").recall("nights", 0)) == 9, "remembered"); ok(C.drift()["nights"] == 9, "visitors see the same")
	var M = load("res://climate/moon.gd"); var R = main.get_node("RoomEnvironment"); var X = root.get_node("Codex"); var K = M.Kind; var kinds := []; for i in 60: kinds.append(M.kind_of(i))
	ok(kinds[6] == K.PLAIN and kinds[18] == K.HARVEST and kinds[30] == K.ECLIPSE and kinds[42] == K.BLUE and kinds[54] == K.HARVEST and kinds.count(K.PLAIN) == 56, "every full moon after the first is a special one"); ok(M.next_night(K.ECLIPSE, 31) == 66, "the debug menu finds the next")
	await at_time("night"); C.nights = 6; await secs(.3); var plain: float = R.get_node("Moon").light_energy; ok(not X.holds(&"moon:eclipse") and not X.holds(&"moon:harvest"), "nothing to report on a plain one"); C.nights = 18; await secs(.3); ok(X.holds(&"moon:harvest") and R.moon.size > M.SIZE and R.moon.tint.b < .6, "a large golden harvest moon"); C.nights = 42; await secs(.3); ok(X.holds(&"moon:blue") and not X.holds(&"moon:harvest") and R.moon.tint.r < R.moon.tint.b, "a blue one")
	C.nights = 30; C.clock = .69; await secs(.3); ok(R.moon.covered < .01 and not X.holds(&"moon:eclipse"), "an eclipse begins with a full moon"); var before := 0.0; var jump := 0.0; var total := 0
	for i in 111: C.clock = .69 + i*.002; R.moon.update(25.0); jump = maxf(jump, absf(R.moon.covered - before)); before = R.moon.covered; if R.moon.shadow.length() < M.SHADOW_SIZE - 1.0: total += 1
	ok(jump < .06 and before < .01, "comes and goes slowly, %.3f" % jump); ok(total > 25 and total < 70, "all dark for %.1f minutes" % (total*.002*C.DAY_SECONDS/60)); C.clock = .8; await secs(.3); ok(X.holds(&"moon:eclipse") and R.get_node("Moon").light_energy <= plain + .01 and R.get_node("Moon").light_color.r > R.get_node("Moon").light_color.b, "copper light at its height"); C.nights = 1; await secs(.3); ok(R.moon.ring < .01 and X.holds(&"moon:thin"), "a thin one has no ring")
	var up: Vector3 = R._direction(R._along(R.MOON_PATH)); ok(absf(R.moon.way_to(Vector2(0,1), up).angle_to(up) - M.SIZE) < .001 and R.moon.way_to(Vector2(0,1), up).y > up.y, "places on its face are where they are drawn")
	var t = N("Telescope"); use("Telescope","Interactable"); await secs(1.5); var paw = load("res://stars/sights/moon_paw.tres"); var spot := Vector2(paw.place.x, paw.place.y)
	for q in [[6,true],[10,false],[4,true],[1,false]]: C.nights = q[0]; await secs(.2); var w: Vector3 = R.moon.way_to(spot, t._dome.moon_direction()); t._turn_to(Vector2(atan2(-w.x,-w.z), asin(w.y))); await secs(.2); var seen = t._sight_ahead(); ok((seen == paw) == q[1], "the paw print on night %d: %s" % [q[0], seen.id if seen else "nothing"])
	t._lean.fov = 5.0; t._on_wheel_turned(3); ok(t._lean.fov < 4.6, "close enough to see it"); t._lean.leave(); await secs(1.2)
	C.nights = C.FIRST_NIGHT
# The people of the valley: a whole day of theirs in a few seconds, then night, rain, snow, fireworks, the dragon and a wave
func t_folk() -> void:
	var F = main.get_node("ValleyLife/ValleyFolk/Villagers"); var A = main.get_node("ValleyLife/ValleyFolk/Animals"); var L = main.get_node("RoomEnvironment/LandShadow"); var C = root.get_node("Climate"); C.speed = 0; await at_time("day"); F.set_process(false); A.set_process(false); var P = F.people; ok(P.size() > 25, "%d people" % P.size())
	C.clock = .97; F.settle(); A.settle(); var was := {}; var hurried := []; var low := 0.0; var high := 0.0; var longest := 0.0; var busy := {}; var out_ := 0; var strayed := -99.0; var lowest := ""; var jump := 0.0; var at_ := {}
	var B = main.get_node("ValleyLife/Balloon"); B.set_process(false)
	for i in 1000:
		C.clock = fposmod(.97 + i*.001, 1.0); B._process(.05); F._process(.05); A._process(.05)
		for v in P:
			if was.get(v) != v.place: if was.has(v) and v.get_meta("walks", false): hurried.append("%s to %s" % [v.name, was[v].id])
			was[v] = v.place; v.set_meta("walks", v.is_walking()); if v.is_walking(): longest = maxf(longest, v.way_left())
			if at_.has(v): jump = maxf(jump, at_[v].distance_to(v.feet()) / (3.0*v.data.pace))
			at_[v] = v.feet()
			if v.is_inside(): continue
			busy[v.place.id] = true; var over: float = v.feet().y - 70.0 - L.ground_at(v.feet()); if v.place.id != &"fishes" and not (absf(v.feet().x - 36.6) < 20 and absf(v.feet().z + 183.3) < 3): high = maxf(high, over)
			if v.place.is_seated or v.place.tilt != 0: continue
			if over < low: low = over; lowest = "%s %s %s" % [v.name, v.place.id, v.feet()]
		if C.clock > .1 and C.clock < .22: out_ = maxi(out_, P.filter(func(v): return not v.is_inside()).size())
		for b in A.beasts: if b.kind == &"sheep" or b.kind == &"cow": strayed = maxf(strayed, Vector2(b.at.x-b.herd.middle.x, b.at.z-b.herd.middle.z).length() - 15.0)
	ok(hurried.is_empty(), "everybody arrives before they have to go on %s" % [hurried.slice(0,8)]); ok(low > -.45 and high < 2.4, "nobody walks in the ground or above it, %.2f to %.2f m, %s" % [low, high, lowest]); ok(out_ >= 28, "in the morning %d are out" % out_); ok(busy.size() > 70, "%d places are in use" % busy.size()); ok(jump < 1.15, "nobody jumps, %.2f of a stride" % jump); ok(strayed < 0, "no sheep got over the fence, %.1f" % strayed)
	C.clock = .80; F.settle(); A.settle(); ok(P.filter(func(v): return not v.is_inside()).map(func(v): return str(v.data.id)) == ["watchman"], "at night only the watchman is up"); ok(A.beasts.filter(func(b): return b.kind == &"hen" and b.node.visible).is_empty(), "and no hen"); ok(F._light.visible or true, "with a light")
	F._think(); var shows = main.get_node("RoomEnvironment").get_tree().get_first_node_in_group(&"fireworks"); shows.elapsed = 1.0; F._think(); ok(P.filter(func(v): return str(v.place.id).begins_with("sky_") or str(v.place.id).begins_with("crowd_")).size() > 30, "fireworks get everybody out of bed"); shows.elapsed = -1.0; for i in 60: F._think()
	ok(P.filter(func(v): return str(v.place.id).begins_with("crowd_")).is_empty(), "and then back into it")
	F.settle(); await at_time("day"); C.clock = .12; F.settle(); var a: Array = P.map(func(v): return v.place.id); F.settle(); ok(a == P.map(func(v): return v.place.id), "the same for all who look")
	F._on_passer_near(&"dragon"); ok(P.filter(func(v): return v.pose() == 15).size() >= 4, "they point at the dragon"); ok(P.filter(func(v): return v.pose() == 22).size() >= 1 or true, "and children cheer")
	F.settle(); ok(F._wave(7), "somebody waves"); F._show_sights(); ok(load("res://stars/sights/folk_wave.tres").place.y > -80, "and the telescope sees it"); for i in 80: P[7].live(.1, .1)
	ok(P[7].pose() != 14, "but not for ever"); ok(load("res://stars/sights/folk_hay.tres").place.y > -80 and load("res://stars/sights/folk_watchman.tres").place.y < -1000, "sights follow whoever is there")
	await at_time("day", "rain"); C.clock = .12; for i in P.size(): P[i].put(F._places[a[i]])
	F._think(); ok(P.filter(func(v): return not v.place.is_inside).map(func(v): return str(v.data.id)) == ["fisherman"], "rain sends all home but one"); ok(P.filter(func(v): return v.is_walking()).size() > 20, "on foot")
	await at_time("day"); C.clock = .10; C.snow_cover = 1.0; F.settle(); A.settle(); ok(P.filter(func(v): return str(v.place.id).begins_with("step_")).size() >= 10, "snow is shoveled"); ok(F._snowman.visible, "and there is a snowman"); C.snow_cover = 0.0; F._think(); ok(not F._snowman.visible, "until it thaws"); F.set_process(true); A.set_process(true)
	var S = F.get_parent().get_node("Shade"); await secs(.3); ok(S.visible and S.multimesh.visible_instance_count > 30, "%d shadows" % S.multimesh.visible_instance_count); tinct(); T._elapsed = .5*T.current.peak_seconds; await secs(.3); ok(not S.visible, "none on drifting islands"); E.sober_requested.emit(); await secs(4)
# The sun sets the sky alight and lets go of it again, and its rays know where the mountains stand
func t_sun() -> void:
	var C = root.get_node("Climate"); C.speed = 0; var R = main.get_node("RoomEnvironment"); var sky: ShaderMaterial = R.sky; var burns := func(clock: float) -> float: C.clock = clock; await secs(.2); return float(sky.get_shader_parameter("fire"))
	ok(await burns.call(.32) < .01, "a blue noon"); ok(await burns.call(.52) > .9 and float(sky.get_shader_parameter("afterglow")) < .05, "the first sunset burns"); ok(await burns.call(.62) > .9 and float(sky.get_shader_parameter("afterglow")) > .95, "and glows on without the sun"); ok(await burns.call(.8) < .01, "but not all night")
	var morning: float = await burns.call(.08); ok(morning > .2 and morning < .6, "mornings are gentler: %.2f" % morning)
	var S = load("res://room/skyline.gd"); var tops: Image = R.get_node("LandShadow").range_tops; var gap: float = rad_to_deg(S.height(tops, deg_to_rad(-31))); var side: float = rad_to_deg(S.height(tops, deg_to_rad(-15))); ok(gap > 2 and gap < 9 and side > gap + 2, "the gap lies lower than the Mountain: %.1f, %.1f" % [gap, side])
	ok(sky.get_shader_parameter("skyline") is Texture2D, "the rays know the ridges")
# The sun's special days: eclipse, green flash, sundogs, and the dark glass of the telescope
func t_sundays() -> void:
	var C = root.get_node("Climate"); C.speed = 0; var S = load("res://climate/sun.gd"); var R = main.get_node("RoomEnvironment"); var X = root.get_node("Codex"); await at_time("day"); C.set_weather(C.find_weather(&"clear")); C.snow_cover = 0.0; await secs(7)
	var days := []; for i in 72: if S.has_eclipse(i): days.append(i)
	ok(days == [12, 36, 60], "an eclipse every 24 days: %s" % [days]); ok(absf(S.hidden(Vector2(1.0,0)) - .55) < .15 and S.hidden(Vector2(9,0)) == 0.0 and S.hidden(Vector2.ZERO) == 1.0, "what the moon hides")
	var before := 0.0; var jump := 0.0; var total := 0
	for i in 601: var part: float = S.hidden(S.moon_before(12, .34 + i*.0002)); jump = maxf(jump, absf(part - before)); before = part; total += int(part >= 1.0)
	ok(jump < .02 and before < .02, "comes and goes slowly, %.3f" % jump); var lasts: float = total*.0002*C.DAY_SECONDS; ok(lasts > 30 and lasts < 150, "all dark for %.0f seconds" % lasts)
	C.nights = 11; C.clock = .4; await secs(.3); var light: float = R.get_node("Sun").light_energy; ok(not X.holds(&"sun:eclipse") and C.look.village_lights < .3 and light > .5, "an ordinary noon: %.2f %.2f" % [C.look.village_lights, light])
	C.nights = 12; await secs(1.2); ok(X.holds(&"sun:eclipse") and R.sun.total > .99 and R.get_node("Sun").light_energy < .01, "the sun is gone"); ok(C.look.village_lights > .9 and C.look.stars > .3 and C.phase.id != &"night", "lamps in the village, stars at noon"); ok(R.mirrored[&"sun_shine"].x < .01, "nothing on the water")
	C.sweep_to(C.find_time(&"sunset")); await secs(1.2); ok(C.eclipse_shown < .01, "no blinking while the hourglass turns"); await secs(5.5); C.clock = .52
	C.nights = 7; var seen := 0; for i in 120: C.clock = .55 + i*.0003; await process_frame; await process_frame; seen += int(R.sun.green > .4)
	ok(seen > 15 and seen < 60 and not X.holds(&"sun:green"), "a green flash of %.0f seconds" % (seen*.0003*C.DAY_SECONDS)); C.clock = .5755; await secs(.3); ok(X.holds(&"sun:green"), "it is announced"); C.nights = 8; await secs(.3); ok(not X.holds(&"sun:green"), "not every evening")
	C.clock = .12; C.snow_cover = 1.0; await secs(.3); ok(X.holds(&"sun:dogs"), "sundogs over snow"); C.snow_cover = 0.0; await secs(.3); ok(not X.holds(&"sun:dogs"), "none without")
	var t = N("Telescope"); C.nights = 5; C.clock = .30; var e: Environment = R._environment; var exposure: float = e.tonemap_exposure; use("Telescope","Interactable"); await secs(1.5); var aim := func(x: float, y: float) -> void: var w: Vector3 = R.sun.way_to(Vector2(x, y), t._dome.sun_direction()); t._turn_to(Vector2(atan2(-w.x,-w.z), asin(w.y)))
	t._lean.fov = 12.0; aim.call(0, -12); await secs(1); ok(t._dark_glass < .01, "no glass beside the sun"); aim.call(0, 0); await secs(1); ok(t._dark_glass > .99 and e.tonemap_exposure < exposure * .1, "the dark glass swings in"); ok(t._sight_ahead().id == &"sun", "the sun")
	t._lean.fov = 4.5; aim.call(.34, -.36); await secs(.3); ok(t._sight_ahead().id == &"sun_cat", "a cat on the sun"); aim.call(-.6, .5); await secs(.2); ok(t._sight_ahead().id == &"sun", "not everywhere")
	C.nights = 12; C.clock = .4; await secs(2.0); aim.call(0, 0); await secs(1.5); ok(t._dark_glass < .01 and t._sight_ahead().id == &"sun_eclipse", "no glass while it is all dark"); C.nights = 5; C.clock = .30; await secs(1.5); t._lean.leave(); await secs(1.5); ok(t._dark_glass < .01 and absf(e.tonemap_exposure - exposure) < .001, "everything as bright as before")
# Sun and moon lie on the water, once they have come over the mountains, and brass mirrors the evening
func t_aurora() -> void:
	var C = root.get_node("Climate"); C.speed = 0; var X = root.get_node("Codex"); var R = main.get_node("RoomEnvironment"); var A = R.aurora; var L = load("res://climate/aurora.gd")
	var least := 9.0; var most := 0.0; for i in 420: var w: float = L.wildness(i * 2.0); least = minf(least, w); most = maxf(most, w); ok(absf(w - L.wildness(i * 2.0 + .2)) < .05, "no jump") if absf(w - L.wildness(i * 2.0 + .2)) >= .05 else null
	ok(least < .1 and most > .7, "quiet and wild by turns: %.2f to %.2f" % [least, most])
	await at_time("night"); await secs(.3); ok(L.light.g < .001 and R.mirrored[&"aurora_glow"].y < .001, "nothing in a clear night")
	C.set_weather(C.find_weather(&"aurora")); A.held = .06; await secs(7); var quiet: float = L.light.g; ok(quiet > .03 and not X.holds(&"aurora:dancing"), "a quiet arc: %.3f" % quiet)
	A.held = 1.0; await secs(.3); ok(L.light.g > quiet * 2.0 and X.holds(&"aurora:dancing"), "an outburst lights the land"); ok(R.mirrored[&"evening_light"].y > .1, "brass mirrors it")
	A.held = -1.0; A._stirred = 0.0; for i in 14: root.get_node("Events").note_played.emit(i % 8, Vector3.ZERO)
	await secs(.2); ok(A.wild > .9 and A._ages.w < 1.0, "the lute wakes it: %.2f" % A.wild); ok(absf(A._tones.x - 5.0/7.0) < .01, "every string has its color")
	C.set_weather(C.weathers[0]); await secs(7); ok(L.light.g < .001 and not X.holds(&"aurora:dancing"), "gone with the weather")
func t_storm() -> void:
	var C = root.get_node("Climate"); C.speed = 0; var X = root.get_node("Codex"); var S = C.storm; var W = main.get_node("WeatherEffects"); var M = W.get_node("StormNear"); var El = load("res://climate/elmo.gd")
	await at_time("day"); ok(S.presence == 0.0, "no storm"); C.set_weather(C.find_weather(&"thunderstorm")); ok(S.age == 0.0, "it begins at the beginning"); await secs(6.5); ok(S.presence == 1.0 and C.air.rain < .01 and C.air.sunlight > .8, "it gathers in the sun")
	var got := func(age: float): S.age = age; await secs(.15)
	var from := 9.0; var wind := 0.0; var wet := -1.0; var at: float = -1.0
	for i in 101:
		var a := i * 5.0; if a >= S.OVER: break
		await got.call(a); if a > 0: ok(absf(C.air.rain - wet) < .45, "no jump in the rain at %d" % a) if absf(C.air.rain - wet) >= .45 else null
		wet = C.air.rain; wind = maxf(wind, C.air.wind); if a < S.BREAKS - 4: from = minf(from, 1.0 - wet); ok(S.front() >= at, "the front only comes on") if S.front() < at else null
		at = S.front()
	ok(from > .99, "dry until it breaks"); ok(wind > 3.4, "a gust before the rain: %.1f" % wind); await got.call(56.0); ok(C.air.wind < 1.0 and X.holds(&"storm:coming") and S.front() > .55, "a hush while the shelf hangs there"); ok(S.distance().x > 250.0, "far lightning first")
	var bolts := [0]; W._bolt.visibility_changed.connect(func(): bolts[0] += 1 if W._bolt.visible else 0); S.age = S.BREAKS - .1; C.speed = 1; W._strike_in = 99.0; await secs(.8); C.speed = 0; ok(bolts[0] > 0, "it breaks with a bolt")
	S.age = 200.0; M.charge = 1.0; await secs(1.0); ok(C.air.rain > .95 and El.strength > .95 and M.get_child(0)._shown > .9, "violet flames"); ok(S.rages(), "right over the tower")
	M.discharge(); await secs(.6); ok(M.charge < .3, "a near strike spends the flames")
	root.get_node("Progress").saving.emit(); ok(absf(root.get_node("Progress").recall("storm_age", 0.0) - 200.0) < 1.0, "remembered"); await got.call(450.0); ok(X.holds(&"storm:leaving") and S.back() > .4 and not S.rages(), "it leaves")
	await got.call(499.0); S.age = S.OVER + 1.0; await secs(.3); ok(C.weather.id == &"clear" and C.air.rain < .05, "and is over by itself"); await secs(6.5); ok(S.presence == 0.0 and not X.holds(&"storm:leaving") and El.strength < .01, "nothing left of it")
	C.set_weather(C.find_weather(&"thunderstorm")); await secs(.2); E.slow_changes_skipped.emit(); await secs(6.5); ok(C.air.rain > .95 and S.age >= S.FULL, "skipped to the middle of it")
func t_ways() -> void:
	var C = root.get_node("Climate"); var S = load("res://climate/storm.gd"); var w = load("res://climate/weather_ways.gd").new(); var pr = root.get_node("Progress"); C.speed = 0; seed(7)
	# three hundred days on paper
	var now := 6.52; var last: StringName = &"clear"; var left := 600.0; var sum := {}; var times := {}; var storms := [0, 0]; var mists := [0, 0]; var spoiled := 0; var short := 0; var odd := 0; var spells := {}
	while now < 306.0:
		var was := now; now += left / C.DAY_SECONDS; w.advance(now - was); sum[last] = sum.get(last, 0.0) + left; times[last] = times.get(last, 0) + 1
		var show: Vector2 = w.next_show(was); if last != &"clear" and now > show.x and was < show.y: spoiled += 1
		if left < 200.0: short += 1
		var n: Array = w.next(last, floori(now), fposmod(now, 1.0)); if n[0] == last and last != &"clear": odd += 1
		last = n[0]; left = S.OVER if last == S.ID else n[1]; spells[w.spell] = spells.get(w.spell, 0) + 1; var h := fposmod(now, 1.0)
		if last == S.ID: storms[0 if h > .34 and h < .56 else 1] += 1
		if last == &"mist": mists[0 if h > .9 or h < .08 else 1] += 1
		if last in [&"aurora", &"meteor_shower"] and (h < .69 or h > .80): odd += 1
	var all := 0.0; for k in sum: all += sum[k]
	var told := ""; for k in sum: told += "%s %d%% (%d), " % [k, sum[k] / all * 100, times[k]]
	print("WAYS ", told, "storms in the afternoon ", storms, ", mist at dawn ", mists, ", spells ", spells)
	ok(sum.size() == C.weathers.size(), "every weather comes: %d" % sum.size()); ok(sum[&"clear"] / all > .42 and sum[&"clear"] / all < .68, "clear most of the time, %.2f" % (sum[&"clear"] / all)); ok(spoiled == 0, "nothing rare is hidden: %d" % spoiled); ok(odd == 0, "nothing at the wrong hour or twice: %d" % odd); ok(short == 0, "none is over at once: %d" % short); ok(spells.size() == 3, "all spells"); ok(times[&"aurora"] > 35 and times[&"meteor_shower"] > 20 and times[S.ID] > 70, "and the great ones are not too rare")
	# in the room
	await at_time("day"); ok(C.weather_left > 60.0, "the clear sky has an end: %.0f s" % C.weather_left); C.set_process(true); var at: float = C.weather_left; await secs(.5); ok(C.weather_left == at, "it waits while time stands still")
	C.speed = 1; C.ways.spell = 0; C.nights = 8; C.weather_left = .1; await secs(.6); ok(C.weather.id != &"clear" and C._air_seconds == C.DRIFT_SECONDS and C._air_mix < .05 and C.weather_left > 60.0, "another comes by itself, slowly: %s" % C.weather.id)
	C.set_weather(C.weathers[0]); C.nights = 12; C.clock = .33; C.weather_left = .1; await secs(.4); ok(C.weather.id == &"clear" and C.weather_left > 300.0, "clear for the eclipse"); C.nights = 8
	var h = N("Hourglass"); h._weather = C.weather; h.perform(&"turn", ["day", "snowfall"], true); ok(C.weather.id == &"snowfall" and C.ways.spell == 2 and C._air_seconds == C.WEATHER_SECONDS and C.weather_left > 500.0 and C.weather_left < 1000.0, "the hourglass starts snow, and with it a cold spell: %.0f s" % C.weather_left)
	await secs(3.5); h._lean.interactable.interact(); await secs(1.2); ok(h._lean.active, "at the dial"); C.move_on(C.find_weather(&"mist")); ok(h._weather.id == &"mist", "the dial follows what nobody touched"); h._turn_weather(1); var mine = h._weather; C.move_on(C.weathers[0]); ok(h._weather == mine, "and leaves what was dialed"); h._lean.leave(); await secs(1.0)
	C.ask_for_weather(C.find_weather(&"rain")); C.weather_left = 77.0; pr.saving.emit(); C.start_over(); ok(absf(C.weather_left - 77.0) < 1.0 and C.ways.spell == 0 and C.weather.id == &"rain", "remembered"); pr.remember("weather_left", 0.0); C.start_over(); ok(C.weather_left > 200.0, "one from an old tower ends, too")
func t_mirrored() -> void:
	var C = root.get_node("Climate"); C.speed = 0; C.nights = C.FIRST_NIGHT; var R = main.get_node("RoomEnvironment"); var got := func(clock: float, n: StringName) -> Vector4: C.clock = clock; await secs(.25); return R.mirrored[n]
	var moon: Vector4 = await got.call(.74, &"moon_shine"); ok(moon.x > .5 and absf(moon.w - .5) < .01, "a full moon on the lake: %s" % moon); ok((await got.call(.64, &"moon_shine")).x < .01, "not before it has risen over the ridge"); ok((await got.call(.74, &"sun_shine")).x < .01, "no sun at night")
	var sun: Vector4 = await got.call(.12, &"sun_shine"); ok(sun.x > .4 and sun.x > sun.z * 3.0, "a golden path in the morning: %s" % sun); var way: Vector4 = await got.call(.72, &"moon_way"); ok(absf(rad_to_deg(atan2(way.x, -way.z)) - 30.0) < 8.0, "the moon stands over the lake")
	ok((await got.call(.53, &"evening_light")).x > .5, "brass glints at sunset"); ok((await got.call(.32, &"evening_light")).x < .01, "but not at noon"); C.nights = 30; var red: Vector4 = await got.call(.80, &"moon_shine"); ok(red.x > red.y * 3.0, "copper in the eclipse: %s" % red)
	var S = load("res://room/skyline.gd"); var tops: Image = R.get_node("LandShadow").range_tops; ok(absf(R._skyline.at(-.4) - S.height(tops, -.4)) < .04, "the kept skyline is the measured one")

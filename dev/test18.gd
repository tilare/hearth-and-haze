extends "test17.gd"
# Wisecaps: size, the odd cap, surfaces, forest, tree, closed eyes.
func at(p: Vector3, yaw: float, pitch: float) -> void: pl.global_position = p; pl.velocity = Vector3.ZERO; pl.rotation.y = yaw; pl.get_node("Head").rotation = Vector3(pitch, 0, 0)
func why() -> String: var r = pl.get_node("Head/Camera/Interactor"); return "%s %s %s" % [r.get_collider().get_path() if r.get_collider() else "nothing", r.get_collision_point(), r.global_position]
func wise() -> void: T.begin(by74("wisecaps")); T.skip_stage(); T.current.peak_seconds = 190.0; await secs(.1)
func t_oddcap() -> void:
	var o = main.find_child("OddCap", true, false); var use_it = o.get_node("Interactable"); ok(not o.visible and not use_it.enabled, "nothing there without the trip"); var St = root.get_node("Settings")
	T.begin(by74("wisecaps")); await secs(8); ok(not use_it.enabled and pl.size > .98, "nor at once"); await secs(10); ok(o.visible and use_it.enabled, "then it stands there"); ok(pl.size > .98 and not T.small, "at full size")
	await look(V3(-3.9,0,-.45), use_it.global_position); await secs(.3); ok(pl.get_node("Head/Camera/Interactor").focused == use_it, "in reach (%s)" % why())
	use_it.interact(); await secs(5); ok(pl.size < .1 and K.holds("small") and "odd_cap" in notes, "a bite makes small (%.2f)" % pl.size); pl.global_position = V3(-5.0,.05,-.2); await secs(.5); await look(V3(-5.15,.02,-.13), use_it.global_position); await secs(.3); ok(pl.get_node("Head/Camera/Interactor").focused == use_it, "small ones reach it too (%s)" % why())
	use_it.interact(); await secs(5); ok(pl.size > .98 and not K.holds("small"), "another one large (%.2f)" % pl.size)
	St._loading = true; St.trip_intensity = .25; use_it.interact(); await secs(5); ok(pl.size < .1, "however weak the trip is set (%.2f)" % pl.size); E.sober_requested.emit(); await secs(6); ok(pl.size > .98 and not T.small and not o.visible, "the bell ends that"); St.trip_intensity = 1.0
	await wise(); T.make_small(); await secs(3); T.skip_stage(); await secs(.3); ok(T.small, "small into the afterglow"); T._elapsed = T.current.afterglow_seconds*T.GROWS_AT; await secs(5); ok(pl.size > .98 and not T.small and T.is_active(), "and large before it is over (%.2f %s %s)" % [pl.size, T.small, pl.global_position]); T._finish()
	await wise(); T.make_small(); T.begin(by74("prism_tabs")); await secs(4); ok(pl.size > .98, "no other trip leaves one small"); T._finish()
	var Pr = root.get_node("Progress"); Pr._found["codex/moon_caps"] = true; Pr._write(); Pr._found.clear(); Pr._ready(); ok(Pr.has("codex/wisecaps"), "an old save keeps its page")
func t_living() -> void:
	var L = main.find_child("LivingRoom", true, false); var tinted = load("res://materials/tinted.gdshader"); var wood = load("res://materials/wood_dark.tres"); ok(wood.shader == tinted, "own shader")
	var air := []; for p in main.find_children("*","GPUParticles3D",true,false): if not main.get_node("TripRoom").is_ancestor_of(p): air.append([p, p.speed_scale])
	var brief := GPUParticles3D.new(); main.add_child(brief); main.move_child(brief, 0)
	await wise(); T.strength = 1.0; await secs(1.5); ok(wood.shader == load("res://materials/alive_tinted.gdshader") and L._worn.size() > 40, "%d materials come alive" % L._worn.size()); ok(air.any(func(q): return q[0].speed_scale < q[1]*.8), "what hangs in the air slows down")
	at(V3(0,.05,1), 0, 0); await secs(12); ok(L.stare > .9, "a gaze that rests is answered (%.2f)" % L.stare); pl.get_node("Head").rotation.y += .8; await secs(1.6); ok(L.stare < .1, "looking away settles it (%.2f)" % L.stare)
	T._elapsed = T.current.peak_seconds*.55; await secs(.3); ok(L.union() > .4, "in the middle everything is one"); T._elapsed = T.current.peak_seconds*.9; await secs(.3); ok(L.union() < .01, "and comes apart again")
	ok(L._floating.keys()[0] == brief.get_instance_id(), "a brief one is slowed as well"); brief.free(); await secs(.2)
	T._finish(); await secs(.5); ok(wood.shader == tinted and L._worn.is_empty(), "own shaders again"); ok(air.all(func(q): return not is_instance_valid(q[0]) or is_equal_approx(q[0].speed_scale, q[1])), "own pace again")
	T.begin(by74("star_tincture")); T.skip_stage(); await secs(.5); ok(wood.shader == load("res://materials/open_tinted.gdshader"), "the tincture still opens the roof"); await wise(); await secs(.3); ok(wood.shader == load("res://materials/alive_tinted.gdshader"), "one after the other"); T._finish(); await secs(.5); ok(wood.shader == tinted, "clean at the end")
func t_grove() -> void:
	var G = main.get_node("TripRoom/%Grove"); await wise(); await secs(2); T._elapsed = 5.0; G._rest.clear(); var rung := [0]; var m = G._mushrooms.filter(func(x): return x.global_position.y < .1)[0]
	pl.set_physics_process(false); pl.global_position = m.global_position + V3(.2,0,.2); await secs(1); ok(not G._rest.is_empty() and not G._lit.is_empty(), "a mushroom answers whoever comes near"); var n: int = G._rest.size(); await secs(4); ok(G._rest.size() >= n and G._rest.size() < 14, "not all at once (%d)" % G._rest.size())
	var low: int = 0; var high: int = 0; for x in G._mushrooms: low = mini(low, G._own_note(x)); high = maxi(high, G._own_note(x)); 
	ok(low <= -10 and high >= 10, "large ones low, small ones high (%d to %d)" % [low, high])
	E.note_played.emit(3, V3(1.4,1,-4.6)); E.note_played.emit(5, V3(1.4,1,-4.6)); await process_frame; ok(G._heard == [3,5] and G._strengths.count(1.0) >= 1, "it listens"); await secs(3.2); ok(G._heard.is_empty(), "and plays it back")
	var th = G.get_node("Threads"); ok(th.mesh.get_surface_count() == 1 and th.get_aabb().size.x > 7, "threads through the whole room"); T._finish(); await secs(1); ok(not G.get_node("%Fungi").is_visible_in_tree() and not G.get_node("%Vines").is_visible_in_tree() and not G.is_visible_in_tree(), "all gone")
func t_greattree() -> void:
	var t = main.find_child("GreatTree", true, false); at(V3(-2,.05,2), 0, 0); ok(not t.visible, "no tree"); await wise(); ok(t._begins >= t.WHEN.x and t._begins <= t.WHEN.y, "it will come"); T._elapsed = T.current.peak_seconds*t._begins - 1; await secs(.5); ok(not t.visible, "not yet"); await secs(2); ok(t.visible and t._sound.playing, "there it is")
	T._elapsed += t.SECONDS*.45; await secs(1); ok(notes.count("great_tree") == 1 and t._light.light_energy > .5 and t.grove.called > .5, "all threads run to it"); T._elapsed += t.SECONDS*.6; await secs(1); ok(not t.visible and t.grove.called == 0.0, "gone"); T._elapsed = T.current.peak_seconds - 3; await secs(1); ok(not t.visible, "and only once"); T._finish()
	T.begin(by74("prism_tabs")); T.skip_stage(); await secs(.3); ok(t._begins < 0, "on no other trip"); T._finish()
func t_eyes() -> void:
	var y = main.find_child("ClosedEyes", true, false); await wise(); T.current.peak_seconds = 9999.0; at(V3(0,.05,1), 0, 0); await secs(16); ok(y.closed == 0.0, "never while standing"); N("Armchair").get_node("Seat").interactable.interact(); await secs(9); ok(y.closed == 0.0, "nor at once"); await secs(9); ok(y.closed == 1.0 and y.visible and "eyes_closed" in notes, "but after sitting still")
	var e := InputEventMouseMotion.new(); e.relative = Vector2(1,0); e.screen_relative = e.relative; root.push_input(e); await secs(.3); ok(y.closed == 1.0, "a trembling mouse is no movement"); e = InputEventMouseMotion.new(); e.relative = Vector2(12,0); e.screen_relative = e.relative; root.push_input(e); await secs(1); ok(y.closed == 0.0 and not y.visible, "a glance opens them")
	await secs(16.5); ok(y.closed > .9, "they close again"); E.sober_requested.emit(); await secs(1.2); ok(y.closed == 0.0, "sober eyes are open"); await secs(20); ok(y.closed == 0.0, "and stay open"); T.current = null
# The woods behind the walls are left out, and are there whenever they could be seen.
func t_walls_hide() -> void:
	var B = main.get_node("BehindWalls"); var M = main.get_node("TowerRoom/Props/Mirror"); pl.set_physics_process(false); seed(3)
	# without a window the planted trees have no extent, so the groups get boxes around the tower
	for i in B._boxes.size(): var a: float = TAU*i/B._boxes.size(); var r: float = randf_range(130,500); B._boxes[i] = AABB(V3(sin(a)*r-60, -75, -cos(a)*r-60), V3(120,40,120))
	at(V3(0,.05,2), 0, 0); await secs(.3); var g: Vector2i = B.shown_groups(); ok(g.y > 60 and g.x > 2 and g.x < g.y*.5, "only what the openings show (%s)" % g)
	# whatever a straight line through an opening meets has to be shown, from many places
	var cuts: Array = ["ArchCut","WindowCut","WindowCut2"].map(func(n): return main.get_node("TowerRoom/Shell/" + n)); var missing := 0; var met := 0
	for k in 40:
		at(V3(randf_range(-2.8,2.8), randf_range(0,1), randf_range(-2.8,2.8)), 0, 0); await process_frame; await process_frame; var eye: Vector3 = pl.get_viewport_camera().global_position
		for c in cuts:
			for q in 30:
				var to: Vector3 = c.global_transform * (Vector3(randf_range(-.5,.5), randf_range(-.5,.5), 0) * c.size); var way: Vector3 = (to - eye).normalized()
				for i in B._boxes.size(): if B._boxes[i].intersects_ray(eye, way) != null: met += 1; missing += int(not B._groups[i][0].visible)
	ok(met > 1000 and missing == 0, "nothing missing that an opening shows (%d of %d)" % [missing, met])
	at(V3(0,.05,-7.5), 0, 0); await secs(.2); g = B.shown_groups(); ok(g.x == g.y, "everything outdoors")
	at(V3(0,.05,2), 0, 0); await secs(.2); ok(B.shown_groups().x < g.y, "less again inside"); T.begin(by74("star_tincture")); T.skip_stage(); await secs(.5); g = B.shown_groups(); ok(g.x == g.y, "everything under the open roof"); T._finish(); await secs(.5)
	at(V3(-1.6,.05,2.4), PI, 0); await look(V3(-1.6,.05,2.4), M.global_position + V3(0,1.2,0)); await secs(.3); ok(not M.watched or B._eyes.size() == 2, "the mirror has eyes of its own")
# The first picture of the game: alone it ends at the title; with an invitation followed meanwhile, in the room that is there.
func t_warmup() -> void:
	var till_gone := func(w: Node) -> void: while is_instance_valid(w): await process_frame
	var w: Node = load("res://ui/warm_up.tscn").instantiate(); root.add_child(w); current_scene = w; await till_gone.call(w)
	ok(current_scene == main and root.get_children().filter(func(n): return n.name.begins_with("Main")).size() == 1, "one room, the one that was there"); ok(pl.get_viewport_camera().current, "seen through the own eyes")
	current_scene = null; main.free(); await process_frame
	w = load("res://ui/warm_up.tscn").instantiate(); root.add_child(w); current_scene = w; var slept := true; var most := 0.0; var fell := false; var copies := 0
	while is_instance_valid(w):
		fell = fell or w._share < most; most = maxf(most, w._share); copies = maxi(copies, w._kinds.size())
		if w._main and is_instance_valid(w._main) and w._main.is_inside_tree() and current_scene == w: slept = slept and not w._main.can_process()
		await process_frame
	main = current_scene; ok(main != null and main.scene_file_path == "res://main.tscn", "the room is the scene now"); ok(slept, "it slept until then"); ok(not fell and most > .9, "the bar never goes back (%.2f)" % most); ok(copies > 100, "%d kinds of things prepared" % copies)
	ok(main.can_process() and main.get_node("Opening").stage == 1 and main.get_node("Opening/Camera").current, "and the title begins"); ok(w == null or not is_instance_valid(w), "nothing is left of it")
	pl = main.get_node("Player"); main.get_node("Opening")._finish(); await process_frame; ok(pl.can_process() and pl.get_viewport_camera().current, "then one is in the tower")

extends "shot7.gd"
# Stage 8 screenshots.
func boot() -> void:
	await super(); out = ProjectSettings.globalize_path("res://dev/s8_")
func D() -> Node: return main.get_node("StarDome")
func held() -> Node: return pl.get_node("Head/Camera/Hands").home.item
func motion(x: float, y: float) -> void:
	var e := InputEventMouseMotion.new(); e.relative = Vector2(x,y); root.push_input(e)
func stand(_a) -> void:
	near("Lute",V(.5,1.2,1.35),V(0,.5,0)); await secs(.5); await snap("stand"); near("Lute",V(-.35,.85,.75),V(0,.55,.1)); await secs(.3); await snap("stand2"); near("SmallDoor",V(.15,.55,.75),V(0,.16,.05)); await secs(.3); await snap("door"); near("SmallDoor",V(.6,1.55,1.9),V(0,.5,.05)); await secs(.3); await snap("door_far")
	N("SmallDoor")._receive(); near("SmallDoor",V(-.05,.30,.60),V(-.02,.14,.05)); await secs(1.9); await snap("door_open")
	near("Telescope",V(1.6,1.6,-1.2),V(0,1.1,0)); await secs(.3); await snap("scope"); near("Telescope",V(-.9,1.5,-1.4),V(0,1.15,0)); await secs(.3); await snap("scope2"); near("Telescope",V(.5,1.5,1.8),V(0,1.2,.2)); await secs(.3); await snap("scope3")
func lute(_a) -> void:
	at(V(.4,0,1.4), -60, -4); use("Lute","Interactable"); await secs(1.2); await snap("lute_rest"); var l = held(); l.play(2); await secs(.25); l.play(0); await secs(.12); await snap("lute_low"); await secs(.3); l.play(4); await secs(.3); l.play(7); await secs(.10); await snap("lute_high"); l.use(); await secs(.25); await snap("lute_strum")
	var cam := Camera3D.new(); main.add_child(cam); cam.fov = 45; cam.near = .01; l.play(3); await secs(.5)
	var i := 0
	for d in [V(0,.45,.15),V(.35,.25,.35),V(-.5,.2,.1)]:
		var c: Vector3 = l.to_global(V(0,.4,.05)); cam.look_at_from_position(c + pl.get_node("Head/Camera").global_basis * d, c); cam.current = true; await snap("lutec%d" % i); i += 1
func sky8(a) -> void:
	await sky("night","clear"); at(V(-.4,0,-6.6), 0, 40); await secs(1.0); await snap("sky_bare"); D().reveal_all(); await secs(.3); await snap("sky_all"); at(V(-.4,0,-6.6), 30, 24); await secs(.3); await snap("sky_left"); at(V(-.4,0,-6.6), -35, 34); await secs(.3); await snap("sky_right"); at(V(-.3,0,-1.5), 0, 12); await secs(.3); await snap("sky_room")
	C.clock = .72; await secs(.4); at(V(-.4,0,-6.6), 0, 40); await secs(.3); await snap("sky_early"); C.clock = .87; await secs(.4); await snap("sky_late")
func aim(dir: Vector3) -> void:
	N("Telescope")._turn_to(Vector2(atan2(-dir.x,-dir.z), asin(dir.y))); await process_frame; await process_frame
func eyepiece(_a) -> void:
	await sky("night","clear"); at(V(1.0,0,-6.2), 0, 0); await secs(.3); use("Telescope","Interactable"); await secs(.2); await snap("iris"); await secs(2.0); await snap("ep_start"); var t = N("Telescope"); var d = D()
	for f in d.chart.figures.size():
		var fig = d.chart.figures[f]; var ids := []
		for i in d.chart.stars.size(): if d.chart.stars[i].figure == f: ids.append(i)
		var mid := V(0,0,0)
		for i in ids: mid += d.direction_of(i)
		d.chosen = -1; await aim(mid.normalized()); await secs(.4); await snap("fig%d_a" % f)
		for i in ids.size()-1:
			await aim(d.direction_of(ids[i])); await act("use_item"); await aim(d.direction_of(ids[i+1])); await act("use_item"); d.chosen = -1
			if i == int(ids.size()/2.0): await aim(mid.normalized()); await secs(.4); await snap("fig%d_b" % f)
		await aim(mid.normalized()); await secs(1.3); await snap("fig%d_c" % f); await secs(6)
		await snap("fig%d_d" % f)
	print("links ", d.chart.links.size(), " found ", d.chart.figures.map(func(q): return root.get_node("Progress").has(q.progress_id())))
func far(_a) -> void:
	await sky("night","clear"); at(V(1.0,0,-6.2), 0, 0); await secs(.3); use("Telescope","Interactable"); await secs(1.6); var t = N("Telescope"); var e: Vector3 = t._lean.global_position
	for q in [["village",V(-47,-51,-190),20.0],["watcher",V(-16,-44.4,-179),9.0],["mountain",V(-69,112,-624),26.0]]:
		t._lean.fov = q[2]; await aim(t._lean.global_position.direction_to(q[1])); await aim(t._lean.global_position.direction_to(q[1])); await secs(2.2); await snap("n_"+q[0])
	t._lean.fov = 5; await aim(t._lean.global_position.direction_to(V(-16,-44.4,-179))); await secs(1.6); await snap("n_wave"); t._lean.fov = 12; await aim(D().moon_direction()); await secs(2); await snap("n_moon"); await sky("day","clear")
	for q in [["village",V(-47,-51,-190),20.0],["watcher",V(-16,-44.4,-179),9.0]]:
		t._lean.fov = q[2]; await aim(t._lean.global_position.direction_to(q[1])); await secs(2.2); await snap("d_"+q[0])
	await act("put_away"); await secs(.3); await snap("leave"); await secs(1.5); await snap("left")
func hover(_a) -> void:
	await sky("night","clear"); at(V(1.0,0,-6.2), 0, 0); await secs(.3); use("Telescope","Interactable"); await secs(2.2); var d = D()
	await aim(d.direction_of(14)); await secs(.3); await snap("hov_a"); d.chosen = 10; await secs(.3); await snap("hov_b")
	var far := 0.0; var who := ""
	for n in root.find_children("*", "GeometryInstance3D", true, false):
		if d.is_ancestor_of(n) or not n.is_visible_in_tree(): continue
		var ab: AABB = n.global_transform * n.get_aabb()
		for k in 8:
			var l := ab.get_endpoint(k).length()
			if l > far: far = l; who = str(n.get_path())
	print("FAR ", far, " ", who)
func mel(id: String) -> void: root.get_node("Events").melody_played.emit(load("res://lute/melodies/%s.tres" % id))
func waltz(_a) -> void:
	await sky("night","clear"); at(V(1.2,0,1.8), 25, 14); await secs(.6); await snap("w0"); mel("toads_waltz"); await secs(5); await snap("w1"); await secs(3); await snap("w2")
func doze(_a) -> void:
	await sky("night","clear"); at(V(1.4,0,.2), -90, 2); await secs(1.0); await snap("d0"); mel("lullaby"); await secs(5); await snap("d1")
func nap(_a) -> void:
	await sky("sunset","clear"); at(V(1.2,0,1.8), 25, 5); await secs(.5); mel("unfinished_nap"); await secs(.6); await snap("nap1"); await secs(.5); await snap("nap2"); await secs(3.2); await snap("nap3")
func menu(_a) -> void:
	await secs(.5); var e := InputEventKey.new(); e.keycode = KEY_F1; e.physical_keycode = KEY_F1; e.pressed = true; root.push_input(e); await secs(.6); await snap("menu")
func faces(_a) -> void:
	await sky("night","clear"); var T = root.get_node("Trips"); T.begin(T.all.filter(func(t): return str(t.id).contains("venom"))[0]); T._elapsed = 60.0; await secs(5); T._elapsed = 60.0; near("Telescope",V(.2,1.5,-1.9),V(0,1.27,-.7)); await secs(.4); await snap("f_tele"); near("Lute",V(.5,1.2,1.35),V(0,.5,0)); await secs(.4); await snap("f_lute")

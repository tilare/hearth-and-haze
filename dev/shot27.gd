extends "shot26.gd"
# Fishing, the aquarium and the mirror.
func rod() -> Node: return get_nodes_in_group("fishing_rod")[0]
func lib() -> Array: return load("res://fishing/catch_library.gd").all()
func catches(a) -> void:
	# every model beside the others, in the light of the balcony or the room
	await sky("day","clear"); var all := lib().duplicate(); all.sort_custom(func(x, y): return str(x.id) < str(y.id)); var box := Node3D.new(); root.add_child(box); var part := int(a[0]) if a.size() else 0
	var o := V(0,1.9,-7.4); all = all.slice(part*12, part*12+12)
	for i in all.size(): var m = all[i].scene.instantiate(); box.add_child(m); m.global_position = o+V((i%6-2.5)*.42,.40-.62*(i/6),0); m.rotation.y = .5; print(i, " ", all[i].id)
	eye(o+V(0,-.0,1.35), o+V(0,-.02,0)); await secs(1.2); await snap("catch%d" % part)
func fishing(_a) -> void:
	await sky("sunset","clear"); await secs(.4); var r = rod(); eye(V(.9,1.62,-6.3),V(2.2,1.2,-8.6)); await secs(.4); await snap("rod_holder")
	at(V(1.2,0,-7.6),-20,-6); await secs(.3); N("FishingSpot").get_node("Interactable").interact(); await secs(1.6); await snap("rod_hand"); Input.mouse_mode = 2; pl.set_process(false); Input.action_press("use_item"); await secs(1.0); await snap("rod_back"); Input.action_release("use_item"); await secs(.7); await snap("rod_cast"); await secs(1.6); await snap("rod_out"); await secs(3); await snap("rod_wait"); r.bite(); await secs(.55); await snap("rod_bite")
	r.caught = load("res://fishing/catch_library.gd").find(&"left_boot"); Input.action_press("use_item"); await secs(4.7); await snap("rod_reel"); await secs(2.8); Input.action_release("use_item"); await secs(.7); await snap("rod_show")
	Input.action_press("use_item"); await secs(.35); Input.action_release("use_item"); await snap("rod_throw"); await secs(.8)
	for id in ["goldfish","signpost"]:
		if r.stage == 6: r._let_go()
		r.caught = load("res://fishing/catch_library.gd").find(StringName(id)); r._model = r.caught.scene.instantiate(); r.add_child(r._model); r._model.top_level = true; r._show_catch(); await secs(1.4); await snap("rod_"+id)
func keeps(_a) -> void:
	await sky("day","clear"); for n in get_nodes_in_group("keepsakes"): n.show()
	for q in [["boot",V(-.4,1.6,-3.6),V(-1.3,.2,-5.0)],["sock",V(-1.0,1.7,-6.9),V(-2.9,1.8,-7.5)],["vane",V(1.6,1.5,-6.6),V(2.75,1.2,-7.36)],["post",V(-.3,1.6,-7.6),V(-1.75,.9,-6.4)],["pub",V(2.2,1.65,1.0),V(4.3,2.4,2.5)],["bottle",V(2.4,1.65,-3.4),V(3.6,1.2,-4.0)],["gnome",V(-3.6,1.5,-1.2),V(-5.1,.3,-1.1)],["cloud",V(-1.4,1.65,.2),V(-3.1,1.6,.65)],["seat",V(1.6,1.2,-7.0),V(1.6,1.1,-9.5)]]:
		eye(q[1],q[2]); await secs(.4); await snap("keep_"+q[0])
	var cam := Camera3D.new(); root.add_child(cam); cam.projection = 1; cam.size = 11; cam.global_position = V(0,3.0,0); cam.rotation = V(-PI/2,0,0); cam.far = 3.2; cam.make_current(); await secs(.4); await snap("plan")
func globe(_a) -> void:
	var g = N("Aquarium"); var see := func(n: String) -> void:
		eye(g.to_global(V(.9,1.62,2.3)),g.to_global(V(0,1.0,0))); await secs(.5); await snap("globe_"+n); var l = g.get_node("LeanIn"); eye(l.global_position, l.global_position-l.global_basis.z); await secs(.3); await snap("globe_%s_close" % n)
	await sky("day","clear"); await secs(1); await see.call("empty")
	for d in lib(): if d.kind == 2: for n in d.most: g._add(d, V(randf()*.3-.15,randf()*.3-.1,randf()*.3-.1))
	await secs(6); await see.call("full"); await sky("night","clear"); await secs(5); await see.call("night"); g._stir(.22, V(1,0,0)); await secs(.25); await snap("globe_slosh"); eye(V(1.2,1.65,1.4),V(-3.1,.9,.4)); await secs(.4); await snap("globe_room"); g._carry(lib().filter(func(d): return d.id == &"goldfish")[0], V(1.5,1.6,-9)); await secs(1.9); eye(V(-.6,1.7,-1.0),V(-.4,1.7,-5)); await snap("globe_flight")
	g._lean.active = true; g._step(3); await secs(3); var l = g.get_node("LeanIn"); eye(l.global_position, l.global_position-l.global_basis.z); await secs(4); await snap("globe_chosen")
func M() -> Node: return N("Mirror")
func stand(local: Vector3, look := Vector3(0,1.5,0)) -> void:
	# the whole player goes there, not only the eyes
	var p: Vector3 = M().to_global(Vector3(local.x,0,local.z)); pl.set_process(false); pl.global_position = p; var h = pl.get_node("Head"); h.position = V(0,local.y,0); h.look_at(M().to_global(look))
func begin27(id: String, at_s: float) -> void:
	var T = root.get_node("Trips"); T.begin(T.all.filter(func(t): return str(t.id) == id)[0]); T._elapsed = at_s; await secs(2.5); await secs(3.0)
func mirror(_a) -> void:
	await sky("day","clear"); await secs(.6); stand(V(0,1.6,1.7)); await secs(1.0); await snap("mir_front"); stand(V(0,1.6,1.0),V(0,1.62,0)); await secs(.6); await snap("mir_close"); stand(V(1.1,1.6,2.4),V(0,1.2,0)); await secs(.6); await snap("mir_side"); stand(V(-.4,1.6,4.4),V(0,1.1,0)); await secs(.6); await snap("mir_far")
	stand(V(0,.9,1.5),V(0,.9,0)); await secs(.8); await snap("mir_crouch"); await sky("night","clear"); stand(V(0,1.6,1.7)); await secs(1.0); await snap("mir_night"); N("LongPipe") if false else null
	N("PipeStand").get_node("PipeSpot").interact(); await secs(1.5); await snap("mir_pipe"); await act("put_away"); await secs(1.2); pl.get_node("Head/Camera/Grimoire").open(); await secs(1.6); stand(V(0,1.6,1.7),V(0,1.2,0)); await secs(.3); await snap("mir_book")
func mirtalk(_a) -> void:
	await sky("sunset","clear"); await secs(.6); stand(V(0,1.6,1.7)); await secs(.5); var m = M(); m._was_rude = true; m._talker.say("I have reflected on you. There was very little to go on."); await secs(1.4); await snap("mir_talk"); stand(V(0,1.6,.75),V(0,1.62,0)); await secs(.8); await snap("mir_face")
	eye(V(.6,1.65,1.2),V(-2.1,1.0,4.4)); await secs(.4); await snap("mir_room"); eye(V(-1.6,1.65,1.6),V(.9,.5,4.8)); await secs(.4); await snap("mir_crate"); eye(V(-.8,1.65,1.4),V(-2.9,.9,3.8)); await secs(.4); await snap("mir_book2")
func mirtrip(a) -> void:
	await sky("sunset","clear"); await secs(.6); stand(V(0,1.6,1.5)); await begin27(a[0], float(a[1])); 
	if a[0] == "moon_caps": pl.size = .34; stand(V(0,.54,1.2),V(0,1.15,0)); await secs(1.0)
	await snap("mir_"+a[0]); stand(V(0,1.6*pl.size,.8),V(0,1.6,0)); await secs(.8); await snap("mir_%s2" % a[0])
func mirbuzz(_a) -> void:
	await sky("night","clear"); await secs(.6); stand(V(0,1.6,1.1)); pl.get_node("Buzz").levels[&"joint"] = .8; pl.get_node("Buzz").levels[&"beer"] = .6; await secs(3); await snap("mir_buzz")
	N("Armchair").get_node("Interactable").interact(); pl.set_process(true); await secs(2.5); var c := Camera3D.new(); root.add_child(c); c.global_position = V(-.6,1.6,.2); c.look_at(V(2,.8,1.2)); c.make_current(); await secs(.5); await snap("mir_sit"); c.global_position = V(1.1,1.3,-.9); c.look_at(V(2,.8,1.2)); await secs(.3); await snap("mir_sit2"); await act("jump"); await secs(1.5); N("Hammock").get_node("Interactable").interact(); await secs(2.6); c.global_position = V(1.6,1.6,-.6); c.look_at(V(3.1,.8,-2.6)); await secs(.3); await snap("mir_lie"); await act("jump"); await secs(1.5)
	E27().adrift_changed; pl.adrift = true; await secs(2.5); c.global_position = pl.global_position+V(-.9,1.1,1.5); c.look_at(pl.global_position+V(0,.6,0)); await secs(.3); await snap("mir_floor"); pl.adrift = false
func E27() -> Node: return root.get_node("Events")
func mirwand(_a) -> void:
	await sky("night","clear"); await secs(.6); stand(V(.1,1.6,1.6),V(0,1.4,0)); var W = pl.get_node("Head/Camera/Wand"); E27().spell_requested.emit(W.GUST, N("Fireplace"), func(): pass); await secs(.9); await snap("mir_wand"); await secs(1.5); N("Lute").get_node("Interactable").interact(); await secs(1.6); await snap("mir_lute")
func body(_a) -> void:
	await sky("day","clear"); pl.global_position = V(-.4,.02,.6); pl.get_node("Head").rotation = V(0,0,0); pl.set_process(false); pl.get_node("Head").position.y = 1.6; var c := Camera3D.new(); root.add_child(c); c.fov = 50; c.make_current(); var o := V(-.4,1.1,.6)
	for q in [["front",V(0,.1,-2.6)],["side",V(2.6,.1,-.3)],["back",V(.4,.3,2.6)]]: c.global_position = o+q[1]; c.look_at(o); await secs(.4); await snap("body_"+q[0])
	c.global_position = V(-.4,1.68,-.35); c.look_at(V(-.4,1.6,.6)); await secs(.4); await snap("body_face")
func holder(_a) -> void:
	await sky("day","clear"); await secs(.4); var s = N("FishingSpot")
	for q in [["a",V(.75,1.25,.35)],["b",V(-.55,1.45,.75)],["c",V(.35,1.9,.5)]]: eye(s.to_global(q[1]), s.to_global(V(0,1.03,.12))); await secs(.3); await snap("holder_"+q[0])

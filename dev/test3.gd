extends SceneTree
var fails := 0; var said: Array = []; var unl: Array = []
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m)
	if not c: fails += 1
func secs(s: float) -> void: await create_timer(s, false).timeout
func key(a: String) -> void:
	var ev := InputEventAction.new(); ev.action = a; ev.pressed = true; root.push_input(ev); await process_frame; await process_frame
func _initialize() -> void: run()
func run() -> void:
	var part := OS.get_cmdline_user_args()[0]
	print("user dir ", OS.get_user_data_dir())
	if not "isolated" in OS.get_user_data_dir(): print("FAIL not isolated"); quit(); return
	var main: Node = load("res://main.tscn").instantiate()
	var sub := GDScript.new(); sub.source_code = "extends Hands\nfunc _is_using() -> bool: return Input.is_action_pressed(\"use_item\") and not _leaning\n"; sub.reload()
	var hn = main.get_node("Player/Head/Camera/Hands"); hn.set_script(sub); hn.tricks = main.get_node("Player/Head/Camera/Mouth"); root.add_child(main); Input.mouse_mode = 0
	var E := root.get_node("Events"); var Pr := root.get_node("Progress"); var pl = main.get_node("Player"); var hd = pl.get_node("Head"); var P := "TowerRoom/Props/"
	var hands = hd.get_node("Camera/Hands"); var tr = hd.get_node("Camera/Mouth"); var t = main.get_node(P+"ApothecaryTable"); var st = main.get_node(P+"PipeStand"); var bz = pl.get_node("Buzz")
	E.remarked.connect(func(x): said.append(x)); E.smoke_shape_unlocked.connect(func(d): unl.append(str(d.id)))
	await secs(.5)
	if part == "items":
		var k = t.get_node("%TankardHome"); var m = k.item; var th = t.get_node("TankardSpot")
		th.interact(); await secs(1); ok(hands.state == 2 and m.held and hands.home == k, "take the empty tankard")
		Input.action_press("use_item"); await secs(.2); Input.action_release("use_item"); ok("Empty" in str(said[-1]), "empty mug remark")
		t.get_node("Keg").interact(); t.get_node("Keg").interact(); await secs(5.5); ok(hands.state == 2 and m.fill > .99 and hands.home == k, "keg takes it back, fills it, hands it over: %.2f" % m.fill)
		Input.action_press("use_item"); await secs(6); ok(m.fill < .01 and not m.raised, "five gulps empty it"); ok(t.get_node("%BeerRings").get_child(0).visible and not t.get_node("%BeerRings").get_child(1).visible, "one beer ring left")
		ok(bz.levels[&"beer"] > .2, "beer buzz %.2f" % bz.levels[&"beer"]); Input.action_release("use_item"); await secs(.3)
		await key("put_away"); await secs(1.2); ok(hands.state == 0 and m.get_parent() == k and m.global_position.distance_to(k.global_position) < .001 and not m.get_node("Hand").visible, "right mouse floats it home")
		# race: pipe held, ask tankard, then keg at once
		st.get_node("PipeSpot").interact(); await secs(1); th.interact(); await secs(.2); t.get_node("Keg").interact(); await secs(5); ok(hands.home == k and hands.state == 2 and m.fill > .99, "keg during a swap still works"); ok(st.get_node("%PipeHome").item.get_parent() == st.get_node("%PipeHome"), "pipe went home")
		t.get_node("Tray").interact(); await secs(4); var j = t.get_node("%JointHome").item; ok(hands.home.item == j and j.left == 1 and k.item.get_parent() == k, "tray rolls a joint and swaps the mug home")
		var n := 0
		while not j.is_finished() and n < 12: n += 1; Input.action_press("use_item"); await secs(3.4); Input.action_release("use_item"); await secs(.3)
		ok(n < 9, "joint finishes after %d draws" % n); await secs(2.5); ok(hands.state == 0 and not j.visible and t.get_node("%Ash").visible, "goes home, vanishes, leaves ash"); ok(t.get_node("Tray").prompt == "Roll a joint", "prompt resets")
		ok(bz.levels[&"joint"] > .3 and bz.total() < 1, "stacked buzz %.2f" % bz.total()); ok(pl.lean.length() > .005, "head sways")
		main.get_node(P+"BrassBell/Interactable").interact(); await secs(3); ok(bz.total() == 0 and pl.lean.length() < .001 and not bz.get_node("%Filter").visible, "bell sobers up in under 3 s")
		t.get_node("Tray").interact(); await secs(3.5); ok(j.left == 1 and j.visible, "rolls a fresh one"); await key("put_away"); await secs(1.2); ok(j.visible and t.get_node("Tray").prompt == "Take the joint", "unfinished joint waits")
		t.get_node("Tray").interact(); await secs(1); ok(hands.home.item == j and hands.state == 2, "takes it again")
		E.buzz_added.emit(&"beer", .5); main.get_node("DebugMenu").press("Sober up"); await secs(3); ok(bz.total() == 0, "debug sober up")
		var b = main.get_node(P+"SelfTurningBook/Interactable"); var rid := {}
		for i in 4: b.interact(); rid[said[-1]] = 1
		ok(rid.size() == 4, "book cycles four riddles")
	if part in ["unlock", "dragon"]:
		var pipe = st.get_node("%PipeHome").item; st.get_node("Jar3").interact(); await secs(1.2); ok(hands.home.item == pipe and pipe.weed.title == "Emberleaf", "jar packs and hands over the pipe")
		await key("shape_next"); ok(tr.unlocked().size() == 1, "only the ring at first")
		pl.set_physics_process(false)
	if part == "unlock":
		var draw := func(s: float) -> void: Input.action_press("use_item"); await secs(s); Input.action_release("use_item"); await process_frame; await process_frame; await process_frame
		pl.global_position = Vector3(0,.02,-2.5); hd.global_rotation = Vector3(0, PI, 0); await secs(.2)
		tr.selected = 1; await draw.call(3.4); await secs(.3); ok(tr.selected == 0, "back to a puff after one shape"); tr.selected = 1; await draw.call(1.2); await secs(6); ok("leapfrog" in unl, "small quick ring through a big one, played with real timing: " + str(unl))
		pl.global_position = Vector3(0,.02,-7); hd.global_rotation = Vector3(0,0,0); await secs(.2); tr.selected = 1; await draw.call(2.0); ok("ship" in unl, "balcony ring: ship"); await secs(1)
		pl.set_physics_process(true); pl.respawn(); await secs(.2); main.get_node(P+"Hammock/Interactable").interact(); await secs(2); tr.selected = 1; await draw.call(2.0); ok(not "jellyfish" in unl, "half draw in the hammock is not enough"); tr.selected = 1; await draw.call(3.5); ok("jellyfish" in unl, "full draw in the hammock: jellyfish")
		var c := ConfigFile.new(); c.load("user://progress.cfg"); ok(Array(c.get_value("progress","found")).filter(func(x): return x.begins_with("smoke/")).size() == 3, "saved " + str(c.get_value("progress","found")))
		var H = main.get_node("Hud"); var k: int = tr.selected; await key("shape_next"); await secs(.3); ok(tr.selected != k, "wheel selects, now " + tr.current().title); ok("%Shape" != "" and H.get_node("%Shape").modulate.a > 0, "shape label: " + H.get_node("%Shape").text)
		await secs(16); ok(get_nodes_in_group("smoke").is_empty(), "all smoke dissolves, left %d" % get_nodes_in_group("smoke").size())
	if part == "dragon":
		var f = main.get_node(P+"Fireplace"); f.toggle(); await secs(3)
		for a in 2:
			if a: f.toggle(); await secs(3.5)
			pl.global_position = Vector3(2.2,.02,0); var d: Vector3 = f.fire_position()-tr.global_position; hd.global_rotation = Vector3(atan2(d.y, Vector2(d.x,d.z).length()), atan2(-d.x,-d.z), 0); await secs(.2)
			tr.selected = 1; Input.action_press("use_item"); await secs(2.2); Input.action_release("use_item"); await secs(5)
			ok(("dragon" in unl) == (a == 1), "ring at %s fire, unlocked %s" % ["lit" if a else "unlit", str(unl)])
		tr.selected = 2; hd.global_rotation = Vector3(0, PI*.5, 0); var before := get_nodes_in_group("smoke").size(); tr.exhale(1, Color.WHITE); await secs(5); ok(get_nodes_in_group("smoke").any(func(s): return s.kind == 5) and get_nodes_in_group("smoke").any(func(s): return s.kind == 1 and s._age < 1.5), "dragon puffs its own ring")
		var far := 0.0; var low := 9.0
		for i in 60:
			await secs(.15)
			for s in get_nodes_in_group("smoke"): if s.kind == 5: far = maxf(far, Vector2(s.global_position.x,s.global_position.z).length()); low = minf(low, s.global_position.y)
		ok(far < 5.6 and low > .2, "dragon stays in the room, r %.1f lowest %.1f" % [far, low])
	print("FAILS ", fails); quit()

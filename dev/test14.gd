extends SceneTree
# Several games on this computer in one tower. dev/pair.sh starts them: <scenario> <role> <port>.
# They run in real time and tell each other how far they are with files in user://../shared.
var fails := 0; var main: Node; var P; var Pr; var K; var said: Array = []; var role := ""; var what := ""; var board := ""
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + role + ": " + m)
	if not c: fails += 1
func secs(s: float) -> void: await create_timer(s, true, false, true).timeout
func until(test: Callable, patience := 12.0) -> bool:
	var end := Time.get_ticks_msec() + patience * 1000
	while Time.get_ticks_msec() < end:
		if test.call(): return true
		await process_frame
	return false
func mark(name: String, text := "1") -> void: var f := FileAccess.open(board + name, FileAccess.WRITE); f.store_string(text); f.close()
func marked(name: String, patience := 25.0) -> bool:
	var there: bool = await until(func(): return FileAccess.file_exists(board + name), patience)
	if not there: ok(false, "waited for " + name)
	return there
func _initialize() -> void: run()
func me(): return P.own_player()
func section(name: String) -> Dictionary:
	var c := ConfigFile.new(); c.load("user://progress.cfg"); var d := {}
	if c.has_section(name): for k in c.get_section_keys(name): d[k] = c.get_value(name, k)
	return d
func found() -> Array: var c := ConfigFile.new(); c.load("user://progress.cfg"); return Array(c.get_value("progress", "found", []))
func run() -> void:
	if not "isolated" in OS.get_user_data_dir(): print("FAIL not isolated"); quit(); return
	Engine.max_fps = 60
	var a := OS.get_cmdline_user_args(); what = a[0]; role = a[1]; board = a[3] + "/"
	P = root.get_node("Party"); Pr = root.get_node("Progress"); K = root.get_node("Codex")
	P.told.connect(func(x): said.append(x); print("SAID %.1f s %s" % [Time.get_ticks_msec() * .001, x])); P.changed.connect(func(): print("THERE %.1f s stage %d, %d of us" % [Time.get_ticks_msec() * .001, P.stage, P.members.size()]))
	var link = load("res://net/local_link.gd").new(); link.port = int(a[2]); link.player_name = {"host": "Hilda", "v1": "Vera", "v2": "Vito", "v3": "Vic", "v4": "Vim"}[role]; P.link = link; P.add_child(link); P.listen_to_link()
	root.get_node("Climate").speed = 0
	main = load("res://main.tscn").instantiate(); root.add_child(main); await secs(.5)
	await call("t_" + what); print("FAILS ", fails); quit()
func open_up() -> void:
	P.open_tower(); await until(func(): return P.stage == P.Stage.HOSTING); ok(P.code.length() == 4, "open with code " + P.code); mark("code", P.code)
func go_in(code := "") -> bool:
	await marked("code"); await secs(.1); P.visit(code if code else FileAccess.get_file_as_string(board + "code"))
	var there: bool = await until(func(): return (P.stage == P.Stage.VISITING and P.is_there and not P._veil.visible) or P.stage == P.Stage.ALONE, 20.0)
	return there and P.stage == P.Stage.VISITING
func alone() -> bool: return await until(func(): return P.stage == P.Stage.ALONE and not P._veil.visible, 25.0)
# Coming late, what each sees of the other, and above all: the visitor's own save stays as it was.
func t_visit() -> void:
	if role == "host":
		Pr.remember("wardrobe_test", 7); Pr.discover("catch/test_of_host"); Pr.discover("codex/only_the_hosts"); Pr._file.set_value("counts", "fish/test", 3)
		await open_up(); ok(not P.in_company(), "nobody here yet"); main.get_node("PauseMenu").set_open(true); ok(paused, "alone, the menu stops the room")
		ok(await until(func(): return P.members.size() == 2, 25.0), "a visitor"); await process_frame; ok(not paused and P.in_menu, "the room goes on, the menu stays"); ok(P.members.values()[1]["name"] == "Vera", "called Vera")
		var was: Vector3 = me().global_position; Input.action_press("move_forward"); await secs(.6); ok(me().global_position.distance_to(was) < .05, "standing still in the menu"); main.get_node("PauseMenu").set_open(false); await secs(.8); Input.action_release("move_forward"); ok(me().global_position.distance_to(was) > .5 and not P.in_menu, "and walking again")
		me().global_position = Vector3(1, .02, 1); await secs(.3); mark("host_there"); await marked("v_there"); await secs(.5)
		var g = P.guests()[0]; ok(g.visible and g.body.state.feet.distance_to(Vector3(-1, 0, 2)) < .1, "sees the visitor at %s" % g.body.state.feet); ok(absf(angle_difference(g.body.state.yaw, 1.0)) < .05, "looking the right way"); ok(P.members.values()[1]["worn"].values().has(FileAccess.get_file_as_string(board + "v_there")), "in what they put on")
		mark("host_done"); ok(await until(func(): return P.members.size() == 1, 25.0), "alone again"); ok(P.guests().is_empty() and "Vera has gone home." in said, "nobody left over"); ok(not found().has("codex/only_the_visitors"), "nothing of the visitor's Grimoire here")
		await marked("v_home", 30.0); return
	Pr.remember("wardrobe_test", 2); Pr.remember("frost", .4); Pr.discover("catch/test_of_visitor"); Pr.save(); var room := section("room"); var before := found(); var counts := section("counts")
	ok(await go_in(), "came in"); ok(Pr.recall("wardrobe_test", 0) == 7 and Pr.has("catch/test_of_host") and not Pr.has("catch/test_of_visitor") and Pr.count("fish/test") == 3, "the host's room"); ok(not Pr.has("codex/only_the_hosts"), "not the host's Grimoire")
	ok(root.find_children("Player", "", true, false).size() == 1 and me().global_position.z < -3.0, "one room, at the arch %s" % me().global_position); main = me().owner; ok(not paused, "running")
	var worn := ""; for x in load("res://player/wizard/wizard_clothing.gd").of_slot(1): worn = str(x.id)
	var kept := {1: worn}; Pr.remember("clothes", kept); root.get_node("Events").clothes_changed.emit(kept)
	me().global_position = Vector3(-1, .02, 2); me().get_node("Head").rotation.y = 0; me().rotation.y = 1.0; await secs(.3); mark("v_there", worn); await marked("host_there"); await secs(.4)
	var g = P.guests()[0]; ok(g.body.state.feet.distance_to(Vector3(1, 0, 1)) < .3 and g.wizard_name == "Hilda", "sees the host at %s" % g.body.state.feet)
	Pr.remember("wardrobe_test", 99); Pr.remember("frost", .9); Pr.discover("catch/found_there"); Pr.discover("codex/only_the_visitors"); Pr.add_to_count("fish/test"); Pr.save(); await marked("host_done"); await secs(.2)
	main.get_node("PauseMenu").set_open(true); ok(not paused, "the menu does not stop somebody else's room"); P.leave(); ok(await alone(), "home"); main = me().owner; await secs(.3); ok(not paused and not P.in_menu and not main.get_node("PauseMenu").visible, "awake at home"); Pr.save()
	var after := section("room"); after.erase("clothes"); room.erase("clothes"); room.erase("seated_seconds"); after.erase("seated_seconds"); var odd := []
	for k in room: if not after.has(k) or (absf(after[k] - room[k]) > (.5 if k == "ship_miles" else .05) if room[k] is float else str(after[k]) != str(room[k])): odd.append("%s %s -> %s" % [k, room[k], after.get(k)])
	for k in after: if not room.has(k): odd.append("new " + k)
	ok(odd.is_empty(), "THE OWN ROOM IS UNTOUCHED %s" % str(odd)); ok(Pr.has("catch/test_of_visitor") and not Pr.has("catch/found_there") and not Pr.has("catch/test_of_host"), "nor what was found in it"); ok(found().has("codex/only_the_visitors"), "but the Grimoire remembers"); ok(section("counts").get("fish/test", 0) == counts.get("fish/test", 0), "no fish of theirs"); ok(Pr.recall("clothes", {}) == kept, "and the clothes came along"); mark("v_home")
# Four are the most, everybody sees everybody, one goes, one is shown out, then the tower closes.
func t_four() -> void:
	var others := ["v1", "v2", "v3"]
	if role == "host":
		await open_up(); ok(await until(func(): return P.members.size() == 4, 40.0), "four of us"); mark("four"); for v in others: await marked(v + "_sees")
		mark("full"); await marked("v4_out"); ok(P.members.size() == 4, "still four"); await until(func(): return P.members.size() == 3); ok(P.members.size() == 3, "one went")
		var ids: Array = P.members.keys(); var out: int = 0; for i in ids: if P.members[i]["name"] == "Vito": out = i
		P.show_out(out); ok(await until(func(): return P.members.size() == 2), "one shown out"); await marked("v2_home"); await secs(.3); P.leave(); ok(await alone(), "closed"); ok(me() != null and P.guests().is_empty(), "still in the own room"); await marked("v3_home"); return
	if role == "v4":
		await marked("full", 60.0); ok(not await go_in(), "no fifth"); ok(P.REFUSED_FULL in said, "told why"); mark("v4_out"); return
	ok(await go_in(), "came in"); await marked("four", 40.0); ok(await until(func(): return P.guests().size() == 3 and P.guests().all(func(g): return g.visible)), "sees three others"); mark(role + "_sees"); await marked("v4_out", 60.0)
	if role == "v1": await secs(.5); P.leave(); ok(await alone(), "home"); return
	ok(await until(func(): return P.members.size() <= 3), "one less"); ok(await alone(), "home"); ok((P.SHOWN_OUT if role == "v2" else P.HOST_GONE) in said, "with the right words %s" % str(said)); ok(not Pr.is_visiting(), "in the own room"); mark(role + "_home")
# Everything that is refused.
func t_refused() -> void:
	if role == "host": await open_up(); await marked("done", 40.0); ok(P.members.size() == 1 and P._strangers.is_empty(), "nobody got in"); return
	var p0 := main; await marked("code"); P.visit("K7"); ok(P.stage == P.Stage.ALONE and said.size() == 1, "too short"); ok(P.tidy_code(" k7-qm9 ") == "K7QM", "tidied")
	var real := FileAccess.get_file_as_string(board + "code"); ok(not await go_in("2222" if real != "2222" else "3333") and P.REFUSED_CODE in said, "wrong code"); await secs(.6)
	P.version_override = "0 other"; ok(not await go_in() and P.REFUSED_VERSION in said, "wrong version"); P.version_override = ""; ok(P.version().length() > 8, "version " + P.version()); ok(is_instance_valid(p0) and me().owner == p0 and not Pr.is_visiting(), "never left home"); await secs(.6); mark("done")
# The host vanishes without a word, then a visitor does.
func t_vanish() -> void:
	if role == "host": await open_up(); await until(func(): return P.members.size() == 2, 25.0); await marked("in"); print("FAILS ", fails); OS.kill(OS.get_process_id()); return
	ok(await go_in(), "came in"); mark("in"); ok(await until(func(): return P.stage != P.Stage.VISITING, 40.0), "noticed"); ok(await alone(), "home"); ok(P.HOST_GONE in said and not Pr.is_visiting(), "told"); P.open_tower(); ok(P.stage == P.Stage.HOSTING, "and can open a tower"); P.leave(); ok(await alone(), "and close it")
func t_drop() -> void:
	if role == "v1": ok(await go_in(), "came in"); mark("in"); await secs(.5); print("FAILS ", fails); OS.kill(OS.get_process_id()); return
	await open_up(); await marked("in"); ok(await until(func(): return P.members.size() == 1, 40.0), "noticed that nobody is there"); ok(P.guests().is_empty(), "and nobody stands around")
# Nonsense from another computer.
func t_nonsense() -> void:
	if role == "v1":
		ok(await go_in(), "came in"); var n: PackedFloat32Array = PackedFloat32Array(); n.resize(18); n.fill(NAN); P._be_seen.rpc(9999999, n, 0, "", "", ""); P._be_seen.rpc(9999999, PackedFloat32Array([1, 2]), 255, "../../../..", "../../..", "none"); P.shown._breathed.rpc(&"nothing", NAN, Color(9, 9, 9)); P.shown._cast.rpc(&"nothing", Vector3(1e9, 0, 0)); P.shown._stumbled.rpc("../../..", Vector3.ZERO, Vector3.INF); P.shown._offered.rpc(-5.0); P._dress.rpc({0: 5, "x": [1], 1: "no_such_robe"}); P._be_seen.rpc(1, PackedFloat32Array(), -1, "Player", "Player", ""); P._welcome.rpc_id(1, {}, {}); P._farewell.rpc_id(1, "x"); P._part.rpc_id(1, 1); P._knock.rpc_id(1, "", "", {}); await secs(1.0); mark("sent"); await marked("seen"); return
	await open_up(); await marked("sent"); ok(P.stage == P.Stage.HOSTING and P.members.size() == 2, "still open"); var g = P.guests()[0]; ok(g.visible and g.body.state.feet.is_finite(), "still a wizard"); mark("seen")

# One room for both: whoever does something, both see it, whoever comes late finds it, and what exists once is used by one.
func N(name: String) -> Node: return me().owner.get_node("TowerRoom/Props/" + name) if me().owner.has_node("TowerRoom/Props/" + name) else me().owner.find_child(name, true, false)
func step(name: String) -> void: mark(role + name); await marked(("v1" if role == "host" else "host") + name)
func both(name: String, test: Callable, patience := 9.0) -> void: ok(await until(test, patience), name); await step(name.left(12).replace(" ", "_").replace(":", ""))
func t_room() -> void:
	var C = root.get_node("Climate"); var E = root.get_node("Events"); var host := role == "host"
	if host:
		N("Kitchen")._choose(1); N("RecordPlayer").play(N("RecordPlayer").records[2]); C.speed = 1.0; C.clock = .3; await secs(6.0); N("Armchair").get_node("Interactable").interact(); await secs(1.5); await open_up(); await until(func(): return P.members.size() == 2, 25.0)
	else: ok(await go_in(), "came in")
	await both("late: the kettle is on", func(): return N("Kitchen").kettle == 1 and N("Kitchen").leaf == N("Kitchen").teas[1] and N("Kitchen")._seconds > 2.0)
	var r = N("RecordPlayer"); await both("late: music", func(): return r.playing and r.current == r.records[2] and r.get_node("%Music").get_playback_position() > 1.0)
	var chair = N("Armchair").get_node("Interactable"); var seat = N("Armchair").find_children("*", "", true, false).filter(func(x): return x.has_method("facing_yaw"))[0]
	if not host: ok(chair.taken and chair.shown_prompt() == "Somebody is using it", "late: the chair is taken"); chair.interact(); await secs(.5); ok(not seat.occupied, "and stays so")
	await step("chair"); if host: me().get_up()
	await both("free again", func(): return not chair.taken and P.room._holders.is_empty()); var fire = N("Fireplace")
	if not host: fire.toggle()
	await both("fire out", func(): return not fire.lit and not fire._busy and fire.intensity < .01 and K.holds(&"fire_out")); ok((Pr.count("fire_out") == 1) == (not host), "counted for whoever did it, not the other")
	if host: fire.toggle()
	else: await secs(.25); fire.toggle()
	await both("both cast, one fire", func(): return fire.lit and not fire._busy and fire._interactable.enabled)
	await secs(3.0); await both("still lit and usable", func(): return fire.lit and not fire._busy); var L = N("TableLantern"); var tub = N("HotTub"); var ward = N("ArchWard"); var kitchen = N("Kitchen")
	if host: tub._cast()
	else: L._cast()
	await both("lantern lit, stove out", func(): return L.lit and not tub.lit and not L._waiting and not tub._waiting)
	if not host: ward._on_interacted()
	await both("the ward stands", func(): return ward.up and ward._spread > .99 and not ward._busy and K.holds(&"ward")); 
	if host: ward._on_interacted()
	await both("and is gone", func(): return not ward.up and not ward._busy)
	if not host: kitchen._use_cabinet()
	await both("cabinet", func(): return kitchen.cabinet_open)
	if not host: kitchen._choose(0)
	else: kitchen._choose(3)
	await secs(5.0); await both("one leaf wins", func(): return not kitchen._busy and not kitchen._filling); mark(role + "leaf", str(kitchen.teas.find(kitchen.leaf))); await marked("hostleaf"); await marked("v1leaf"); await secs(.1); ok(FileAccess.get_file_as_string(board + "hostleaf") == FileAccess.get_file_as_string(board + "v1leaf"), "the same for both")
	if not host: r.play(r.records[0])
	await both("another record", func(): return r.playing and r.current == r.records[0] and not r._busy, 14.0)
	if host: r._on_deck_used()
	await both("silence", func(): return not r.playing and not r._busy); var plant = N("MoodyPlant"); 
	if host: plant.water = .1
	await both("soil follows", func(): return absf(plant.water - .1) < .02)
	if not host: for i in 20: plant._on_watered(.1); await process_frame
	await both("watered", func(): return plant.water > .15); var h = N("Hourglass")
	if not host: h._interactable_use() if h.has_method("_interactable_use") else h._lean.interactable.interact(); await secs(1.0); ok(h._lean.active, "leaning over the hourglass"); mark("leaning"); await marked("tried"); h._time = C.find_time(&"night"); h._weather = C.find_weather(&"snowfall"); h._flip()
	else: await marked("leaning"); await until(func(): return h._lean.interactable.taken); h._lean.interactable.interact(); await secs(.4); ok(not h._lean.active, "not two at the hourglass"); mark("tried")
	await both("night and snow", func(): return C.phase.id == &"night" and C.weather.id == &"snowfall" and not C.is_sweeping() and not h._flipping, 14.0); await secs(4.5); mark(role + "clock", str(C.clock)); await marked("hostclock"); await marked("v1clock"); await secs(.1); ok(absf(float(FileAccess.get_file_as_string(board + "hostclock")) - float(FileAccess.get_file_as_string(board + "v1clock"))) < .004, "one clock")
	if host: C.set_weather(C.find_weather(&"clear"))
	await both("clear", func(): return C.weather.id == &"clear")
	if not host: N("Armchair").get_node("Interactable").interact(); await secs(3.0); mark("v1sits")
	else: await marked("v1sits")
	ok(absf(C._pace() - 1.0) < .01, "time does not hurry for whoever sits")
	if not host: me().get_up()
	await secs(2.0)
	# a dance is seen by the other, in the same beat, and ends for them too
	if not host: ok(me().emotes().can_perform(), "free to dance"); me().emotes().perform(&"jig")
	var dancer = (null if not host else P.guests()[0])
	if host: await until(func(): return dancer.body.motion().dance == &"jig"); ok(dancer.body.motion().dance == &"jig", "the jig arrives"); mark("sawjig")
	else: await marked("sawjig"); me().emotes().stop()
	if host: await until(func(): return dancer.body.motion().dance == &""); ok(dancer.body.motion().dance == &"", "and ends")
	if host: me().emotes().perform(&"bow")
	else: var o = P.guests()[0]; var bow: int = me().emotes().number_of(&"bow"); ok(await until(func(): return o.body.state.emote == bow), "a bow arrives")
	await step("danced")
	# one lute, and both reach for it
	var lute = N("Lute").find_children("*", "", true, false).filter(func(x): return x.has_method("is_away"))[0]; await secs(2.5); lute.request(); await secs(2.0); var mine: bool = lute.is_away(); mark(role + "lute", str(mine)); await marked("hostlute"); await marked("v1lute"); await secs(.1)
	ok((FileAccess.get_file_as_string(board + "hostlute") == "true") != (FileAccess.get_file_as_string(board + "v1lute") == "true"), "one of them has it"); ok(lute.item.visible == mine, "the other sees an empty stand"); E.put_away_requested.emit(); await both("back", func(): return lute.item.visible and not lute.interactable.taken and not lute.is_away())
	var jar = N("JarUniverse"); jar.tap(); await both("two stars", func(): return jar.stars == 2)
	# the curiosities: each does something to all five, and both see all of it
	var cr = N("Crystals"); var sh = N("BottleShip"); var la = N("LittleLand"); var sp = N("Specimens"); var st = N("BottledStorm"); st.charge = .9; la._next_sky_in = 99.0; la.sky = 0; await step("shelves")
	cr.choose(1 if host else 2); cr._lean.confirmed.emit(); la._lean.interactable.enabled = true; P.room.ask(la, &"look"); P.room.ask(sp, &"tap", [1 if host else 3]); if host: P.room.ask(la, &"weather", [3])
	if not host: P.room.ask(st, &"let_go"); P.room.ask(sh, &"blow"); P.room.ask(la, &"pass", [2]); P.room.ask(sh, &"whale")
	await both("two crystals", func(): return absf(cr.grown - 2 * cr.GROWTH_PER_RING) < .0001 and cr._ringing[1] > 0 and cr._ringing[2] > 0); await both("snow in there, and two visits", func(): return la.sky == 3 and la.visits == 2)
	await both("both jars", func(): return sp._busy[1] > 0 and st.charge < .65 and sh._puff > 0); await both("one hour, one log", func(): return true); ok(sh._whale_for < 0, "whales are for the host to send")
	if not host: E.joint_finished.emit()
	await both("ash in the tray", func(): return N("ApothecaryTable")._ash > 0.0); var dome = me().owner.find_child("StarDome", true, false); var tel = N("Telescope") 
	if not host: tel._dome = dome; dome.chart.toggle(1, 2); tel._pass_on_links(); P.room.tell(tel, &"found", [str(dome.chart.figures[0].id)]); Pr.discover(dome.chart.figures[0].progress_id())
	await both("the same sky", func(): return dome.chart.links.size() == 1 and dome.chart.is_found(0)); var rang: bool = N("BrassBell")._wave.visible; if host: E.sober_requested.emit()
	await both("the bell", func(): return N("BrassBell")._wave.visible, 2.5); ok(not rang or not host, "it was quiet before")
	# somebody leaves with the can in hand
	var can = N("MoodyPlant").get_node("%CanHome")
	if not host: can.request(); await secs(1.0); ok(can.is_away(), "the can in hand"); mark("can"); await marked("cantaken"); P.leave(); await alone(); ok(not N("Fireplace")._busy and N("Fireplace").lit and N("JarUniverse").stars == 0 and not N("TableLantern").lit, "home, where nothing happened"); mark("over"); return
	await marked("can"); ok(await until(func(): return can.interactable.taken and not can.item.visible), "somebody has the can"); mark("cantaken"); ok(await until(func(): return P.members.size() == 1), "gone"); await secs(.2); ok(can.item.visible and not can.interactable.taken, "it floats home"); await marked("over")
	P.leave(); ok(await alone(), "closed"); fire.toggle(); await secs(4.0); ok(not fire.lit and not fire._busy, "alone, all as ever")
# Being together: what the other holds, blows, plays, casts and hands over.
func home(prop: String, item: String) -> Node:
	for x in N(prop).find_children("*", "", true, false): if x.has_method("is_away") and x.item and x.item.scene_file_path.get_file() == item + ".tscn": return x
	return null
func smoke() -> Array: return get_nodes_in_group("smoke")
func t_together() -> void:
	var E = root.get_node("Events"); var host := role == "host"
	if host: await open_up(); await until(func(): return P.members.size() == 2, 25.0)
	else: ok(await go_in(), "came in")
	me().global_position = Vector3(.8, .02, .5) if host else Vector3(-.8, .02, .5); await secs(.5); var g = P.guests()[0]; var hands = me().get_node("Head/Camera/Hands")
	var pipe = home("PipeStand", "long_pipe"); if host: pipe.request()
	await step("pipe"); await secs(1.2)
	if host: ok(pipe.item.held and g.hands.item == null, "the pipe is mine"); pipe.item.raised = true
	else: ok(g.hands.item != null and g.hands.item.get_script() == pipe.item.get_script() and g.hands.item != pipe.item and not pipe.is_away(), "they hold a pipe, mine is still there"); ok(await until(func(): return g.hands.item.lift > .9 and g.hands.item.charge > .2), "at the mouth, drawing")
	await step("drawn"); E.put_away_requested.emit(); hands.tricks.selected = 1; var before: int = Pr.count("smoke:ring")
	if host: var c: float = .8; hands.tricks.exhale(c, Color.AQUAMARINE)
	await both("a ring in the air", func(): return smoke().any(func(x): return x.kind == 1 and x.is_mine == host)); ok(Pr.count("smoke:ring") == before + (1 if host else 0), "a trick of whoever blew it")
	hands.tricks.selected = 0; await both("hands empty", func(): return hands.state == 0 and g.hands.item == null); var mug = home("ApothecaryTable", "tankard"); mug.item.fill = .6 if host else 0.0
	if host: mug.request()
	await secs(1.2); await both("beer", func(): return (g.hands.item != null and absf(g.hands.item.fill - .6) < .02 and mug.item.fill == 0.0) if not host else mug.item.held)
	E.put_away_requested.emit(); await secs(1.2); var heard: Array = []; E.note_played.connect(func(s, _f): heard.append(s)); var lute = home("Lute", "lute")
	if host: await secs(2.5); lute.request()
	await both("a lute", func(): return (g.hands.item != null and g.hands.item.has_method("ring")) if not host else lute.item.held); var tunes: Array = []; E.melody_played.connect(func(m): tunes.append(m.id)); var m0: int = Pr.count("melody:lullaby")
	if host: for s in [0, 3, 5]: lute.item.play(s); await secs(.1)
	if host: lute.item._perform(lute.item.melodies.filter(func(m): return m.id == &"lullaby")[0])
	await both("three notes", func(): return heard == [0, 3, 5]); await both("a melody", func(): return tunes == [&"lullaby"] and N("Fireplace").is_dozing()); ok(Pr.count("melody:lullaby") == m0 + (1 if host else 0), "learned by whoever played")
	E.put_away_requested.emit(); await secs(1.2); var L = N("TableLantern"); if not host: L._cast()
	if host: ok(await until(func(): return g.hands.wand != null and g.hands.wand._grip.visible), "their wand comes out"); ok(not me().get_node("Head/Camera/Wand")._grip.visible, "mine does not")
	await both("lit by them", func(): return L.lit); var bump = N("HotTub").get_node("Bump"); var rack = N("PipeStand").find_children("Bump", "", true, false)
	bump = N("SelfTurningBook").get_node("Bump"); var hits: Array = []; bump.bumped.connect(func(_p, _s): hits.append(1)); var steps: int = Pr.count("bumped:toad"); await step("listening")
	if host: E.bumped.emit(bump.body, Vector3(1, 1, 1), Vector3(2, 0, 0)); E.bumped.emit(N("Toad").get_node("Bump").body, Vector3(1, .3, 1), Vector3(2, 0, 0))
	await both("it rocks for both", func(): return hits.size() == 1); await secs(.3); ok(Pr.count("bumped:toad") == steps + (1 if host else 0), "their own fault")
	var ham = N("Hammock"); if host: ham.get_node("Interactable").interact(); await secs(1.5); ham._angle = .3; ham._speed = 0.0
	if not host: await secs(1.6); ok(await until(func(): return absf(ham._angle) > .12), "it swings with them"); ok(ham.get_node("Seat").interactable.taken, "taken")
	await step("swung"); if host: me().get_up()
	var G = me().get_node("Head/Camera/Grimoire"); if not host: await secs(1.0); G.open()
	await both("a book", func(): return (g.hands.book != null and g.hands.book._openness > .9) if host else G.is_open()); if not host: await until(func(): return G.state == 2); G.close()
	await both("shut", func(): return (not g.hands.book.visible) if host else not G.is_open()); await secs(1.0); var joint = home("ApothecaryTable", "joint")
	if host: joint.item.left = .7; joint.item.visible = true; joint.request()
	else: joint.item.left = 0.0
	await secs(1.3); if host: ok(g._reach.enabled and "Vera" in g._reach.prompt, "may pass it"); g._reach.interact()
	else: ok(not g._reach.enabled, "nothing to pass")
	await both("handed over", func(): return joint.item.left < .02 and not joint.is_away() if host else joint.item.held and absf(joint.item.left - .7) < .02); ok(Pr.count("joint_shared") == 1, "both remember")
	if not host: ok(await until(func(): return hands.state == 2), "in hand"); await secs(.3); var c2: float = joint.item.left; joint.item.raised = true; await secs(.8); Input.action_release("use_item"); ok(joint.item.left <= c2, "and burning")
	E.put_away_requested.emit(); await step("end")
# Trips together: offered, declined, joined, ignored, refused, and all on one clock.
func dose(id: StringName) -> Node: return get_nodes_in_group("doses").filter(func(d): return d.trip.id == id)[0]
func share(name: String, text: String) -> String: mark(role + name, text); await marked(("v1" if role == "host" else "host") + name); await secs(.1); return FileAccess.get_file_as_string(board + ("v1" if role == "host" else "host") + name)
func act(action: String) -> void: var e := InputEventAction.new(); e.action = action; e.pressed = true; root.push_input(e); await process_frame
func t_trip() -> void:
	var T = root.get_node("Trips"); var host := role == "host"; var C = P.circle; var remarks: Array = []; root.get_node("Events").remarked.connect(func(x): remarks.append(x))
	if host: ok(dose(&"wisecaps").interactable.held_prompt == "", "alone there is nobody to offer it to"); await open_up(); await until(func(): return P.members.size() == 2, 25.0); await process_frame
	else: ok(await go_in(), "came in")
	me().global_position = Vector3(1.2, .02, 3.6) if host else Vector3(-2, .02, -1); await secs(.4); var moon = dose(&"wisecaps"); ok(moon.interactable.held_prompt != "", "may be offered"); var hud = me().owner.get_node("Hud"); await step("in")
	if host: moon.interactable.hold()
	await both("offered", func(): return C.trip != null and C.trip.id == &"wisecaps"); ok(("Waiting" in hud._offer.text) if host else ("Hilda offers Wisecaps" in hud._offer.text and "[F]" in hud._offer.text and "[X]" in hud._offer.text), hud._offer.text); await step("read")
	if not host: await act("not_now")
	await both("declined, nobody takes any", func(): return C.trip == null and hud._offer.text == ""); await secs(1.5); ok(not T.is_active() and (not host or C.NOBODY in remarks), "back where it was"); await step("none")
	if not host: C.offer(moon.trip)
	await until(func(): return C.trip != null); await secs(.3); if host: ok(C.answer == 0, "asked"); await act("join_in")
	await both("both on it", func(): return T.is_active() and T.current.id == &"wisecaps"); await secs(1.0); ok(T.shared_plan.is_empty() and T._together_since > 0, "together")
	var other := float(await share("at", str(T.seconds_in() - Time.get_unix_time_from_system()))); ok(absf(other - (T.seconds_in() - Time.get_unix_time_from_system())) < .35, "at the same point, %.2f s apart" % absf(other - (T.seconds_in() - Time.get_unix_time_from_system())))
	if not host: OS.delay_msec(1500)
	await secs(.5); other = float(await share("again", str(T.seconds_in() - Time.get_unix_time_from_system()))); ok(absf(other - (T.seconds_in() - Time.get_unix_time_from_system())) < .35, "also after one hung for a moment")
	if host: root.get_node("Events").sober_requested.emit()
	await secs(3.0); ok(T.is_active() == (not host), "the bell is only for whoever rings it"); await step("bell"); var before := remarks.size()
	if host: await secs(.6); dose(&"star_tincture").interactable.hold()
	await both("who trips cannot join", func(): return C.trip == null and (host or remarks.size() > before), 6.0); ok(not host or not T.is_active(), "so nobody does"); root.get_node("Events").sober_requested.emit(); await secs(3.0); ok(not T.is_active(), "sober"); await step("sober")
	me().owner.find_child("Breakthrough", true, false); var B = me().owner.find_child("Breakthrough", true, false)
	dose(&"toad_venom").interactable.enabled = true; await step("unlocked")
	var body = P.guests()[0].body
	if host: T.begin(dose(&"toad_venom").trip); ok(await until(func(): return T.amount(&"faces") > .05), "alone on Toad Venom"); await secs(.5); ok(body.state.toad == 0.0, "the other one is no toad"); await step("toad"); T.start_over()
	else: ok(await until(func(): return body.state.toad > .05) and body._toad() > .05 and not T.is_active(), "a toad comes through, for the sober too"); await step("toad")
	await both("and is gone again", func(): return body._toad() == 0.0 and not T.is_active())
	if host: C.offer(dose(&"toad_venom").trip)
	await until(func(): return C.trip != null); if not host: await act("join_in")
	await both("Toad Venom for both", func(): return T.is_active() and T.current.id == &"toad_venom"); var route := str(B.route.map(func(x): return x.id)) + str(B._place.get_shader_parameter("palette")).left(6) + str(B._place.get_shader_parameter("petals")); ok(await share("route", route) == route, "the same way there: " + route)
	T.start_over(); C._left = 1.0; await step("over"); if not host: C.offer(moon.trip)
	await until(func(): return C.trip != null); await secs(.3); if host: C._left = .5
	await both("no answer is a no", func(): return C.trip == null); await secs(1.3); ok(not T.is_active(), "nobody was given anything")
	if not host: C.offer(moon.trip); await secs(.4); ok(C.trip != null, "one more"); mark("offered"); P.leave(); ok(await alone(), "home"); ok(C.trip == null and dose(&"wisecaps").interactable.held_prompt == "", "all as ever"); return
	await marked("offered"); ok(await until(func(): return P.members.size() == 1 and C.trip == null), "called off when they left"); await secs(.3); ok(not T.is_active() and moon.interactable.held_prompt == "", "nothing happened")
# What lives here, the rod, the tub and the magic lantern: the host decides, both see the same.
# Without a window the mouse is never caught, and the hands would let go at once.
func grab(on: bool) -> void:
	var h = me().get_node("Head/Camera/Hands"); h.set_process(not on)
	if on: h.home.item.use()
	else: h.home.item.stop_using()
func hold(seconds: float) -> void: grab(true); await secs(seconds); grab(false); await secs(.1)
func t_living() -> void:
	var E = root.get_node("Events"); var C = root.get_node("Climate"); var host := role == "host"; var remarks: Array = []; var talk: Array = []; E.remarked.connect(func(x): if not P.shown.is_echo: remarks.append(x))
	var cat0 = N("Cat"); if host: cat0._settle_at(cat0._spots()[3]); N("RavenPerch").crumbs = 1.0; N("RavenPerch").call_raven(); await until(func(): return N("RavenPerch").state == 2, 20.0); await open_up(); await until(func(): return P.members.size() == 2, 25.0)
	else: ok(await go_in(), "came in")
	var cat = N("Cat"); var raven = N("RavenPerch"); var toad = N("Toad"); var skull = N("Skull"); raven._timer = 999.0
	ok(raven._is_here() and raven._raven.visible and raven._raven.state == 2, "late: the raven sits there"); await both("late: the cat", func(): return cat._spot != null and cat._spot == cat._spots()[3])
	me().global_position = Vector3(1.2, .02, 2.6) if host else Vector3(1.6, .02, -7.2); await secs(.5); await step("placed")
	# the toad, three visits by two wizards
	if host: toad.get_node("Interactable").interact()
	await both("one visit", func(): return toad._visits == 1 and toad._talker.talking); mark(role + "line", toad._talker._text); await marked("hostline"); await marked("v1line"); await secs(.1); ok(FileAccess.get_file_as_string(board + "hostline") == FileAccess.get_file_as_string(board + "v1line"), "the same words: " + toad._talker._text.left(50)); toad._talker.hush()
	if not host: toad.get_node("Interactable").interact(); await secs(.3); toad.get_node("Interactable").interact()
	await both("the gift", func(): return toad._visits == 3 and Pr.has("toad_venom_given"), 14.0); ok((toad.GIFT_REMARK in remarks) == (not host), "told to whoever asked"); toad._talker.hush()
	if not host: skull.perform(&"best", [8], true); P.room.tell(skull, &"best", [8])
	await both("the best on the slate", func(): return skull._best == 8)
	# the cat
	var spot = cat._spots()[5]; if host: cat._settle_at(spot); cat._tell_move(spot, false)
	await both("the cat moved", func(): return cat._spot == spot and cat.global_position.distance_to(spot.global_position) < .05); cat.content = 0.0
	if not host: cat.stroke()
	await both("purrs for both", func(): return cat.content > .2); ok(Pr.count("cat_petted") == (0 if host else 1), "petted by whoever did"); await secs(1.0)
	var chair = N("Armchair"); if not host: chair.get_node("Interactable").interact(); await secs(1.6)
	await step("sat"); await until(func(): return cat._lap != null if host else true); cat._lap_in = -30.0; cat._petted = 0.0
	await both("on the visitor's lap", func(): return cat.on_lap and cat._lap_of != 1, 14.0); ok(cat._lap_use.enabled == (not host), "theirs to pet"); ok((cat.LAP_LINE in remarks) == (not host) and Pr.count("cat_on_lap") == (0 if host else 1), "and they know it"); await step("lap")
	if not host: me().get_up()
	await both("and off again", func(): return not cat.on_lap and not cat._hopping and cat._floor_use.enabled); ok(cat.global_position.distance_to(cat._spot.global_position) < .05, "at " + cat._spot.name); mark(role + "spot", cat._spot.name); await marked("hostspot"); await marked("v1spot"); await secs(.1); ok(FileAccess.get_file_as_string(board + "hostspot") == FileAccess.get_file_as_string(board + "v1spot"), "the same spot")
	# the raven pays, the visitor takes it
	var letters: int = N("TrinketShelf")._letter.count(); var things: int = N("TrinketShelf")._shown.size(); await step("count")
	if host: raven._timer = -1.0; raven.crumbs = .02; raven.state = 3; raven._become(3)
	await both("a parcel", func(): return raven._parcel != null and raven.state == 2, 12.0);
	if not host: P.room.ask(raven, &"take")
	await both("opened, on both shelves", func(): return raven._parcel == null and N("TrinketShelf")._letter.count() + N("TrinketShelf")._shown.size() == letters + things + 1); await secs(1.5); ok(N("TrinketShelf")._letter.held == (not host) or things + 1 == N("TrinketShelf")._shown.size(), "read by whoever took it"); E.put_away_requested.emit(); await secs(1.2)
	if host: raven._timer = 60.0; raven._leave(&"goodbye")
	await both("gone", func(): return not raven._is_here(), 14.0)
	# egg, passers, sky
	var egg = N("MysteriousEgg"); var knocks: int = Pr.count("egg_answers"); if not host: egg.warmth = 1.0; egg.knock()
	await until(func(): return egg._busy); await both("the egg answers", func(): return not egg._busy, 12.0); await secs(.3); ok(Pr.count("egg_answers") == knocks + (0 if host else 1), "to whoever knocked")
	var by = me().owner.get_node("PassersBy"); if by.who: by._arrive()
	await step("sky")
	if host: by.send(&"dragon")
	await both("a dragon", func(): return by.who == &"dragon"); await secs(.4); var at0: String = await share("dragon", "%.2f %.2f %.2f" % [by._over.x, by._over.y, by._over.z]); ok(at0 == "%.2f %.2f %.2f" % [by._over.x, by._over.y, by._over.z], "the same way across " + at0); await step("d2"); by._arrive()
	var sky = me().owner.get_node("WeatherEffects"); if host: sky.send_meteor()
	await both("a meteor", func(): return sky._meteor != null and sky._meteor.is_running()); var bolts := [0]; sky._flash_light.visibility_changed.connect(func(): bolts[0] += 1)
	if host: await secs(.3); sky.strike()
	await both("lightning", func(): return bolts[0] > 0)
	# fishing: the visitor casts, both see it, the rod stays with the line out, the host reels in
	var spot2 = N("FishingSpot"); var rod = spot2._rod; var g = P.guests()[0]; me().global_position = Vector3(3.4, .02, 1.0) if host else Vector3(1.4, .02, -8.0); me().get_node("Head").global_rotation = Vector3(0, -.3, 0); await secs(.4)
	if not host: spot2._home.request(); await secs(1.4); await hold(.9)
	await both("the portal opens", func(): return rod.portal.is_open and rod.portal.amount > .9); if host: ok(await until(func(): return g.hands.item != null and g.hands.item.stage == 2 or g.hands.item.stage == 3) and not rod.visible, "their rod, their line"); ok(await until(func(): return g.hands.item.out > .9), "in the water")
	mark(role + "portal", str(rod.portal.global_position.snapped(Vector3.ONE * .01))); await marked("hostportal"); await marked("v1portal"); await secs(.1); ok(FileAccess.get_file_as_string(board + "hostportal") == FileAccess.get_file_as_string(board + "v1portal"), "in the same place"); await until(func(): return rod.stage == 3, 8.0)
	await step("cast"); if not host: E.put_away_requested.emit()
	await both("left with the line out", func(): return rod.visible and not spot2._use.taken and rod.stage == 3 and rod.out > .95 and not rod.held); ok(K.holds(&"line_out"), "both know")
	if host: rod.make_next_a_fish(); rod.bite()
	await both("something bites", func(): return rod.stage == 4 and rod.caught != null and K.holds(&"bite")); me().global_position = Vector3(1.4, .02, -8.0) if host else Vector3(2.4, .02, 2.0); await secs(.3); var fish: int = N("Aquarium").fish.size()
	if host: spot2._home.request(); await secs(1.4); grab(true); await until(func(): return rod.stage == 6, 14.0); grab(false); ok(rod.stage == 6, "reeled in " + str(rod.caught.id)); mark("reeled"); await secs(.6); await hold(.1)
	else: await marked("reeled"); ok(await until(func(): return g.hands.item.stage == 6 and g.hands.item._model != null), "they show their fish")
	await both("a fish in both globes", func(): return N("Aquarium").fish.size() == fish + 1, 9.0); ok(Pr.count("caught_fish") == (1 if host else 0), "caught by one"); await until(func(): return not rod.portal.visible); ok(not rod.portal.visible, "shut"); E.put_away_requested.emit(); await secs(1.4)
	if host: N("Aquarium")._on_tapped()
	await step("tapped"); var lib = load("res://fishing/catch_library.gd"); var keep = lib.of_kind(1).filter(func(x): return x.is_wanted())[0]
	if not host: E.catch_landed.emit(keep, Vector3(0, 1, -9)); rod.parted.emit(keep, Vector3(0, 1, -9), true)
	await both("a keepsake for the room", func(): return not keep.is_wanted())
	# the tub
	var tub = N("HotTub"); if not host: me().global_position = tub.to_global(Vector3(.3, .3, .1))
	await both("somebody bathes", func(): return tub._bathers.size() == 2 and tub._bathers.values()[1].inside if host else tub._in_water); ok(host != tub._in_water, "and the other is dry"); if host: tub._duck_at = Vector2(-.6, .3); tub._duck_speed = Vector2.ZERO
	await secs(5.0); var duck: String = await share("duck", "%f %f" % [tub._duck_at.x, tub._duck_at.y]); ok(Vector2(float(duck.split(" ")[0]), float(duck.split(" ")[1])).distance_to(tub._duck_at) < .25, "one duck, %.2f apart" % Vector2(float(duck.split(" ")[0]), float(duck.split(" ")[1])).distance_to(tub._duck_at))
	if not host: tub.squeeze()
	await both("squeak", func(): return tub._squeezed > 0.0, 4.0); ok(Pr.count("duck_squeezed") == (0 if host else 1), "by one"); me().global_position = Vector3(0, .02, 1.0) if host else Vector3(0, .02, 2.6); await both("dry again", func(): return not tub._bathers.values().any(func(b): return b.inside))
	# its dome: one raises it, one breathes, the other lets it go
	var dome = tub.get_node("Dome"); if not host: dome._use.interact()
	await both("dome raised", func(): return dome.up and dome._spread == 1.0, 10.0); if host: dome.take_in(tub.to_global(Vector3(0, 1.6, 0)), .5, Color(.77, .54, .84))
	await both("haze for both", func(): return dome.haze > .4 and dome.haze < .6, 8.0); if host: dome._use.interact()
	await both("dome gone", func(): return not dome.up and dome._cloud.visible, 10.0)
	# the magic lantern, without a page
	var ml = N("MagicLantern"); var pic = ml.get_node("Picture"); if not host: ml.get_node("CordUse").interact()
	await both("the sheet comes down", func(): return ml.running and ml._drop > .98 and ml._sheet_use.enabled, 12.0); ok(ml._leads == (not host), "led by whoever lit it")
	if not host: pic.film = "dQw4w9WgXcQ"; pic.film_at = 42.0; pic.playing = true; ml._tell_in = 0.0
	else: ok(await until(func(): return pic._goal == "dQw4w9WgXcQ" and pic._goal_plays) and pic._goal_now() > 41.9 and pic._goal_now() < 47.0, "told what runs, at %.1f" % pic._goal_now())
	await step("film"); if not host: P.room._asked.rpc_id(1, P.room._key(ml), &"film", ["https://bad.example", 1.0, true], true); P.room._asked.rpc_id(1, P.room._key(ml), &"film", ["x');alert(1)//", 1.0, true], true); await secs(.5)
	else: await secs(.8); ok(pic._goal == "dQw4w9WgXcQ", "nothing but names of videos")
	await step("bad"); if host: ml._lean.interactable.interact()
	await secs(1.0); if host: ok(ml._lean.active and ml._leads, "the host chooses now")
	else: ok(ml._sheet_use.taken, "one at a time"); ml._heard_ago = 0.0
	if host: ml._tell_in = 0.0
	await both("roles change", func(): return ml._leads == host); if host: ml._lean.leave(); await secs(.8); ml.get_node("CordUse").interact()
	await both("rolled up", func(): return not ml.running and ml._drop < .02, 12.0)
	# reserved for the host
	if not host: P.room._asked.rpc_id(1, P.room._key(cat), &"move", ["TowerRoom/Props/Toad", 1, false], true); P.room._asked.rpc_id(1, P.room._key(raven), &"become", [1, 0.0], true); P.room._asked.rpc_id(1, P.room._key(sky), &"strike", [1.0, Vector3.UP], true); await secs(.4)
	await step("nonsense"); if host: ok(raven.state == 0 or raven.state == 5, "a visitor cannot order the raven around")
	if not host: spot2._home.request(); await secs(.2); me().global_position = Vector3(1.4, .02, -8.0); await secs(1.4); me().get_node("Head").global_rotation = Vector3(0, -.3, 0); await hold(.9); await until(func(): return rod.stage == 3, 9.0); mark("gone"); await secs(.4); P.leave(); ok(await alone(), "home"); ok(not N("FishingSpot")._rod.portal.visible and N("Toad")._visits == 0 and N("Aquarium").fish.is_empty(), "nothing of it at home"); return
	await marked("gone"); await until(func(): return P.members.size() == 1); await secs(.5); ok(rod.visible and rod.stage == 3 and rod.portal.is_open, "their line is still out"); rod._bite_in = .1; ok(await until(func(): return rod.stage == 4), "and the host's to reel in")
# Three of them: whoever comes late finds everything in use, sees what the others do to each other, and somebody vanishes with their hands full.
# One train for all: called by either, both aboard, once around together.
func t_train() -> void:
	var T = root.get_node("Trips"); var E = root.get_node("Events"); var host := role == "host"; var said: Array = []; E.remarked.connect(func(x): if not P.shown.is_echo: said.append(x))
	var t0 = N("Railway"); if host: t0.buttons = 4; Pr.remember("train_buttons", 4); t0._pause = 900.0; await open_up(); await until(func(): return P.members.size() == 2, 25.0)
	else: ok(await go_in(), "came in")
	var t = N("Railway"); if host: t._pause = 900.0
	ok(t.buttons == 4, "the buttons of the host"); await both("the same load", func(): return share_now("load", str(t._load))); me().global_position = Vector3(1.2 if host else -1.2, .02, 2.0); await secs(.3)
	if not host: t._signal.interacted.emit()
	await both("called by the visitor", func(): return t.stage == 1); ok(said.any(func(x): return x in t.LINES_LEAVE) == (not host), "told to whoever called"); await secs(4.0)
	mark(role + "at", "%d %f" % [t.stretch, t.along]); await marked("hostat"); await marked("v1at"); await secs(.1); var q := FileAccess.get_file_as_string(board + ("v1at" if host else "hostat")).split(" "); ok(int(q[0]) == t.stretch and absf(float(q[1]) - t.along) < .35, "at the same place %s, %d %.2f" % [q, t.stretch, t.along])
	if host: t.stretch = 5; t.along = 5.9; t.speed = .4
	await both("it comes home", func(): return t.stage == 0, 40.0); if host: t._pause = 900.0
	T.begin(T.all.filter(func(x): return str(x.id) == "wisecaps")[0]); T.make_small(); T.skip_stage(); T.current.peak_seconds = 9999.0; await secs(2.6); await step("small"); if host: t._pause = 900.0
	t.seats[0 if host else 1].interactable.interact(); await both("both aboard", func(): return t.seats.filter(func(s): return s.is_busy()).size() == 2 and t.is_aboard()); await both("off together", func(): return t.stage == 1, 14.0); await secs(5.0)
	var g = P._guests.values()[0]; var s = t.seats[1 if host else 0]; ok(g.body.state.seat == s, "the other one sits there"); ok(g.body.state.eyes.distance_to(s.eye.global_position) < .01, "right in the seat"); ok(g.body.state.size < .1, "as small")
	if host: t.stretch = 1; t.along = 6.3
	await both("on the shelf", func(): return t.stretch == 2 and t.along > 2.2, 25.0); if not host: await act("jump")
	await secs(1.5); await both("nobody gets off on the way", func(): return t.seats.filter(func(x): return x.is_busy()).size() == 2 and t.is_aboard(), 8.0); if host: t.stretch = 5; t.along = 5.9
	await both("home again", func(): return t.stage == 0, 40.0); if not host: await act("jump")
	await both("one got off at the station", func(): return t.seats.filter(func(x): return x.is_busy()).size() == 1, 8.0); ok(me().size < .1, "and still small"); await step("done")
	if host: P.leave()
	else: await until(func(): return P.stage == P.Stage.ALONE and not P._veil.visible, 25.0); ok(N("Railway").buttons == 0, "their own station has no buttons yet")
	await secs(1.0)
# In the club of the mice together: one door, one rope, one piece of music, and everybody sees everybody.
func t_club() -> void:
	var T = root.get_node("Trips"); var host := role == "host"; if host: await open_up(); await until(func(): return P.members.size() == 2, 25.0)
	else: ok(await go_in(), "came in")
	var d = N("SmallDoor"); var c = N("MouseClub"); var g = P._guests.values()[0]; await step("there"); T.begin(T.all.filter(func(x): return str(x.id) == "wisecaps")[0]); T.make_small(); T.skip_stage(); T.current.peak_seconds = 9999.0; await secs(2.6); me().global_position = d.to_global(Vector3(-.09 if host else .01,.012,.24)); await step("small")
	if host: d._interactable.interact()
	await both("the door is open for both", func(): return d._is_open and d._door.rotation.y < -1.5, 14.0); me().global_position = d.to_global(Vector3(.02 if host else .10,.266,-.25)); await both("both upstairs", func(): return d.is_upstairs(me().global_position) and d.is_upstairs(g.body.state.eyes) and d._upstairs.visible); ok(T.keep_small, "kept small")
	if not host: d._bouncer._interactable.interact()
	await both("the rope opens for both", func(): return d._bouncer.is_open, 14.0); c.bring(me()); await both("down there", func(): return K.holds(&"in_club") and c.is_below(g.body.state.eyes), 14.0); me().global_position = c.to_global(Vector3(-.2 if host else .2,.004,.05)); await secs(1.0)
	if host: c._crowd.call_up(1)
	await both("one conga line for both", func(): return c._crowd.going_on() == 1 and c._crowd._called == 1, 6.0)
	if host: c._crowd.call_up(0)
	else: c._crowd.call_up(3)
	await both("and only the host calls for one", func(): return c._crowd._called == 0, 6.0)
	if not host: c._fog._use.interact(); c._popper._use.interact()
	await both("fog and paper for both", func(): return c._fog.amount > .1 and c._popper._clouds[0].visible and c._popper._clouds[0].material_override.get_shader_parameter("number") > 0.0, 8.0)
	ok(g.body.state.size < .1 and c.to_local(g.body.state.feet).distance_to(Vector3(.2 if host else -.2,0,.05)) < .05, "one sees the other on the floor %s" % c.to_local(g.body.state.feet)); await both("the same music", func(): return share_now("song", c._beat.track.title))
	mark(role + "at74", "%f" % c._beat._now().y); var mine: float = c._beat._now().y; await marked(("v1" if host else "host") + "at74"); ok(absf(float(FileAccess.get_file_as_string(board + ("v1" if host else "host") + "at74")) - mine) < 1.5, "at the same place in it"); var was: String = c._beat.track.title
	if not host: c.ask_for_next()
	await both("the next one for both", func(): return c._beat.track.title != was); if host: c._bar._barrel.interact()
	var q = c._queue; if not host: q.add("aaaaaaaaaa1", "From the visitor")
	await both("one list for both", func(): return q.songs.size() == 1 and q.current().title == "From the visitor"); if host: q.add("bbbbbbbbbb2", "From the host")
	await both("and the second", func(): return q.songs.size() == 2 and q.songs[1].by == 1); if not host: q.remove(q.songs[1])
	await secs(1.0); ok(q.songs.size() == 2, "a visitor cannot take back what the host chose"); if not host: c._song.film = "aaaaaaaaaa1"; c._song.film_at = 40.0; c._song.length = 200.0; c._song.playing = true
	await both("one clock for the song", func(): return q.begun and absf(q.elapsed() - 40.0) < 14.0 and q.length == 200.0); await step("clock"); if host: q.skip()
	await both("skipped for both", func(): return q.current().title == "From the host" and not q.begun); await step("skipped"); if host: q.skip()
	await both("a beer in the hand of one", func(): return c._bar._mug.held if host else g.body.state.held != null and g.body.state.held.item.get_script().get_global_name() == &"Tankard", 14.0); ok(host or not c._bar._mug.held, "everybody has their own")
	if not host: me().respawn(); await secs(3.0)
	await both("one is home, one stays", func(): return K.holds(&"in_club") == host); if host: ok(c._hall.visible and d._is_open, "the door waits"); me().respawn(); E74().put_away_requested.emit()
	await secs(1.0); await both("the door closes behind the last", func(): return not d._is_open, 20.0); await step("done")
	if host: P.leave()
	else: await until(func(): return P.stage == P.Stage.ALONE and not P._veil.visible, 25.0)
	await secs(1.0)
# Bliss Bombs with friends: only those in the club are asked; pupils, light, and a hug.
func t_bliss() -> void:
	var T = root.get_node("Trips"); var C = P.circle; var X = P.closeness; var host := role == "host"; var third := role == "v2"; var remarks: Array = []; E74().remarked.connect(func(x): remarks.append(x)); var moments: Array = []; K.moment_passed.connect(func(m): moments.append(str(m)))
	if host: await open_up()
	elif third: await marked("v1in", 40.0); ok(await go_in(), "came in")
	else: ok(await go_in(), "came in"); mark("v1in")
	await all3("all here", func(): return P.guests().size() == 2, 40.0); var c = N("MouseClub"); var B = dose(&"bliss_bombs"); var hud = me().owner.get_node("Hud")
	if third: me().global_position = Vector3(1.2,.02,3.0)
	else: c.bring(me()); await secs(1.0); me().global_position = c.to_global(Vector3(-.3 if host else .3,.004,.05))
	var other = null if third else P.guest(other_id())
	await all3("two are down", func(): return third or K.holds(&"in_club") and c.is_below(other.body.state.eyes)); await secs(.5)
	if host: B.interactable.hold(); await secs(.05); ok(C.trip != null and C._answers.size() == 2, "two are asked")
	if not host: await secs(1.2); ok((C.line() == "") if third else C.trip != null, "asked only down there"); if third: ok(hud._offer.text == "", "nothing to read upstairs")
	if role == "v1": ok("Hilda offers Bliss Bombs" in hud._offer.text, hud._offer.text); await act("join_in")
	if not third: ok(await until(func(): return B._glass.held, 14.0), "a glass for each"); var other_glass: bool = await until(func(): return other.body.state.held != null and other.body.state.held.item.get_script().get_global_name() == &"BlissGlass" and other.body.state.variety != "", 6.0); ok(other_glass, "and both see it")
	if not third: await secs(1.0); ok(await until(func(): B._glass.raised = true; return T.current and str(T.current.id) == "bliss_bombs", 9.0), "drunk"); await secs(1.5); T.skip_stage(); await secs(.3)
	else: ok(not T.is_active(), "still sober")
	await all3("wide pupils, for everybody to see", func(): return P.guests().filter(func(g): return g.body.state.bliss > .3).size() == (2 if third else 1), 20.0)
	ok(third or not X.can_hug(other_id()), "too far away for a hug"); if not third: me().global_position = c.to_global(Vector3(-.055 if host else .055,.004,.05)); await secs(.8)
	if not third: ok(X._ribbons.size() == 1, "light between the two"); ok(X.can_hug(other_id()) and other._reach.enabled and other._reach.prompt.begins_with("Hug "), "near enough")
	await all3("ready", func(): return true)
	# declined
	if host: other._reach.interact(); ok(X.OPEN_ARMS in remarks, "asks")
	if role == "v1": ok(await until(func(): return X.wished_by == 1) and "Hilda would like a hug" in hud._offer.text and "[F]" in hud._offer.text, hud._offer.text); await act("not_now"); ok(hud._offer.text == "", "declined")
	if host: ok(await until(func(): return X.NOT_NOW in remarks), "is told")
	await all3("nobody was hugged", func(): return X._hugs.is_empty() and "hugged" not in moments)
	# not answered at all
	if host: X.ask(other_id())
	if role == "v1": await until(func(): return X.wished_by == 1); X._wish_left = .3; await secs(.6); ok(X.wished_by == 0, "no answer is a no")
	await secs(1.0); if host: ok(X._asked_of == 0, "for both")
	await all3("still nobody", func(): return X._hugs.is_empty())
	# accepted: the third one, upstairs, is told as well
	if role == "v1": X.ask(other_id())
	if host: await until(func(): return X.wished_by != 0); T._wave_to = 0.0; T._elapsed = 40.0; T._wave_due = 999.0; await act("join_in")
	await all3("a hug, known to all", func(): return X._hugs.size() == 1, 8.0)
	if not third:
		await secs(2.0); var gap: float = me().global_position.distance_to(other.body.state.feet) / me().size; ok(gap > .38 and gap < .50, "in each other's arms, %.2f" % gap); ok(me().is_embraced() and "hugged" in moments, "both"); if host: ok(T._wave_from > 39.0, "and a wave")
	await all3("and apart again", func(): return X._hugs.is_empty() and not me().is_embraced(), 8.0); if not third: ok(not X.can_hug(other_id()), "with a rest between")
	await all3("rested", func(): return true)
	# somebody leaves in the middle of it
	if role == "v1": X._rests = 0.0
	if host: X._rests = 0.0; await secs(.5); X.ask(other_id())
	if role == "v1": ok(await until(func(): return X.wished_by == 1), "asked again"); X.reply(true); await secs(1.5); mark("v1_gone"); P.leave(); await alone(); ok(not me().is_embraced() and X._hugs.is_empty() and X._ribbons.is_empty(), "home, and free"); return
	ok(await until(func(): return P.members.size() == 2, 20.0), "one is gone"); await secs(1.5); ok(not me().is_embraced() and X._hugs.is_empty(), "nobody holds on to nobody"); ok(X._ribbons.is_empty() or not host, "no light left"); mark(role + "end"); await marked(("v2" if host else "host") + "end"); await secs(.5)
func other_id() -> int: return P.members.keys().filter(func(i): return i != P.own_id() and P.members[i]["name"] in ["Hilda", "Vera"])[0]
func E74() -> Node: return root.get_node("Events")
func share_now(name: String, text: String) -> bool:
	mark(role + name, text); var f: String = board + ("v1" if role == "host" else "host") + name; return FileAccess.file_exists(f) and FileAccess.get_file_as_string(f) == text
func all3(name: String, test: Callable, patience := 12.0) -> void:
	ok(await until(test, patience), name); var n := name.left(14).replace(" ", "_"); mark(role + n)
	for r in ["host", "v1", "v2"]: if r != role and not FileAccess.file_exists(board + "v1_gone"): await marked(r + n, 40.0)
func t_crowd() -> void:
	var host := role == "host"
	if host: await open_up(); await until(func(): return P.members.size() == 2, 25.0)
	elif role == "v1": ok(await go_in(), "came in")
	else: await marked("busy", 60.0); ok(await go_in(), "came in late")
	var cat = N("Cat"); var S = N("FishingSpot"); var rod = S._rod; var ml = N("MagicLantern"); var pic = ml.get_node("Picture"); var chair = N("RockingChair"); if not chair: chair = me().owner.find_child("RockingChair", true, false)
	var seat = chair.find_children("*", "", true, false).filter(func(x): return x.has_method("facing_yaw"))[0]
	if role == "v1":
		ml.get_node("CordUse").interact(); await until(func(): return ml.running); pic.film = "dQw4w9WgXcQ"; pic.film_at = 100.0; pic.playing = true; ml._tell_in = 0.0
		S._home.request(); await secs(1.6); seat.interactable.interact(); await secs(2.0); ok(seat.occupied and rod.held, "in the rocking chair, rod in hand"); await hold(.9); ok(await until(func(): return rod.stage == 3), "the line is out"); mark("cast")
	if host: await marked("cast", 40.0); await until(func(): return cat._lap != null); cat._lap_in = -30.0; cat._petted = 0.0; ok(await until(func(): return cat.on_lap, 14.0), "the cat on their lap"); mark("busy")
	if role == "v1": await marked("busy")
	await all3("three wizards", func(): return P.members.size() == 3 and P.guests().size() == 2 and P.guests().all(func(g): return g.visible), 40.0); await secs(.6)
	await all3("chair taken", func(): return seat.is_busy()); await all3("cat on that lap", func(): return cat.on_lap and cat._lap_of > 1 and cat._lap_of != (0 if role == "v1" else P.own_id()))
	var angler = null if role == "v1" else P.guest(cat._lap_of)
	await all3("the line for all", func(): return rod.portal.is_open and rod.portal.amount > .9 and (rod.held if role == "v1" else not rod.visible and angler.hands.item != null and angler.hands.item.stage == 3 and angler.hands.item.out > .9))
	await all3("the film for all", func(): return ml.running and (ml._leads if role == "v1" else pic._goal == "dQw4w9WgXcQ" and pic._goal_now() > 100.0))
	# one visitor does, the other sees: everything between them goes by way of the host
	var hands = me().get_node("Head/Camera/Hands"); var fire = N("Fireplace"); if role == "v2": me().global_position = Vector3(0, .02, 1.5); await secs(.3); hands.tricks.exhale(.8, Color.AQUAMARINE); fire.toggle()
	await all3("smoke of another", func(): return smoke().any(func(x): return x.is_mine == (role == "v2"))); await all3("fire out for all", func(): return not fire.lit); if role == "v2": N("Toad").get_node("Interactable").interact()
	await all3("the toad speaks", func(): return N("Toad")._talker.talking and N("Toad")._visits == 1)
	# offered by a visitor: one joins, one does not
	var C = P.circle; var T = root.get_node("Trips"); if role == "v2": C.offer(dose(&"star_tincture").trip)
	await until(func(): return C.trip != null); await secs(.3); if role == "v1": await act("not_now")
	if host: await act("join_in")
	await all3("two of three", func(): return C.trip == null and T.is_active() == (role != "v1")); root.get_node("Events").sober_requested.emit(); await all3("sober again", func(): return not T.is_active())
	await secs(.4); if role == "v1": mark("v1_gone"); print("FAILS ", fails); OS.kill(OS.get_process_id()); return
	await marked("v1_gone"); ok(await until(func(): return P.members.size() == 2 and P.guests().size() == 1, 45.0), "one has vanished"); ok(await until(func(): return not cat.on_lap and not cat._hopping, 10.0), "the cat jumps down"); ok(await until(func(): return not seat.is_busy()), "the chair is free")
	ok(await until(func(): return rod.visible and not S._use.taken and rod.stage == 3 and rod.portal.is_open), "the rod is back, its line still out"); if host: ok(await until(func(): return ml._leads, 20.0), "the host leads the film"); rod._bite_in = .1
	ok(await until(func(): return rod.stage == 4, 20.0), "something bites for whoever comes"); await secs(.5); mark(role + "_bite"); await marked(("v2" if host else "host") + "_bite")
	if not host: N("Telescope").find_children("*", "", true, false).filter(func(x): return x.has_method("handle_input"))[0].interactable.interact(); await secs(1.2); ok(me().lean_in != null, "at the telescope"); mark("leaning"); ok(await alone(), "shown out in the middle of it"); ok(P.SHOWN_OUT in said, "and told"); await secs(.4); ok(me().lean_in == null and me().state == 0 and not P.in_menu, "standing at home"); mark("home"); return
	await marked("leaning"); P.show_out(P.members.keys().filter(func(i): return i != 1)[0]); ok(await until(func(): return P.members.size() == 1), "alone"); await marked("home", 40.0); ok(rod.stage == 4 and ml.running and not fire.lit, "and everything goes on")
# What one sees of the others: stars in the eyes of whoever took Star Tincture, and the bathing suit.
func t_looks() -> void:
	var host := role == "host"; var T = root.get_node("Trips"); var E = root.get_node("Events"); var WC = load("res://player/wizard/wizard_clothing.gd")
	if host: await open_up(); await until(func(): return P.members.size() == 2, 25.0)
	else: E.swimwear_asked.emit(); ok(N("Wardrobe").swims, "changed at home"); ok(await go_in(), "came in"); await secs(.3); ok(N("Wardrobe").swims and N("HotTub")._clothes.visible, "still in the suit here")
	await until(func(): return P.guests().size() == 1); await secs(1.0); var body = P.guests()[0].body; var F = body.figure()
	if host: ok(F.robe == &"Swim" and F._parts["Legs_bare"].visible and not F._parts["Boots_point"].visible, "comes in a bathing suit")
	else: ok(F.robe == &"Panel", "the host is dressed")
	await step("seen"); if not host: E.swimwear_asked.emit()
	else: E.swimwear_asked.emit()
	await both("and changes for all to see", func(): return F.robe == (&"Panel" if host else &"Swim")); ok(N("Wardrobe").swims == host, "everybody their own")
	if host: T.begin(dose(&"star_tincture").trip)
	await both("stars in the eyes of whoever took it", func(): return (body.state.stars > .1) != host if not host else T.amount(&"cosmos") > .1, 60.0)
	if not host: body.watched = true; await secs(.4); ok(float(F.eyes.get_shader_parameter("stars")) > .05 and not T.is_active(), "seen by the sober (%.2f)" % float(F.eyes.get_shader_parameter("stars"))); ok(F.cloth.get_shader_parameter("toad") < .01, "no toad")
	else: ok(body.state.stars == 0.0, "none in the eyes of the other")
	await step("stars"); if host: T.start_over()
	await both("and gone", func(): return body.state.stars < .01 and not T.is_active())
	if not host: P.leave(); ok(await alone(), "home"); ok(not N("Wardrobe").swims, "dressed at home, as they left")
	else: await until(func(): return P.members.size() == 1)
# A match of chess between a host and a visitor, watched by one who comes late.
func sq(n: String) -> int: return "abcdefgh".find(n[0]) + 8*(int(n[1])-1)
func click71(b, n: String) -> void: b._pointer = Vector2(b.place_of(sq(n)).x, b.place_of(sq(n)).z); b._refresh_marks(); await secs(.05); b._confirm(); await secs(.12)
func go71(b, n: String) -> void: await click71(b, n.left(2)); await click71(b, n.right(2))
func stands(b, n: String, who: String) -> bool: var p = b._standing.get(sq(n)); return p != null and str(p.name).begins_with(who) and p.get_meta("square") == n and p.position.distance_to(b.place_of(sq(n))) < .002
func t_chess() -> void:
	var host := role == "host"; var here := func(n: int) -> bool: return P.members.size() == n and P.guests().size() == n-1
	if host: await open_up(); await until(func(): return P.members.size() == 2, 25.0)
	elif role == "v1": ok(await go_in(), "came in")
	else: await marked("moves_done", 60.0); ok(await go_in(), "came in late")
	var b = N("Chessboard"); var own = b._white if host else b._black; var seen := []; K.moment_passed.connect(func(m): seen.append(str(m))); var lean = b._lean; var use = b.get_node("Interactable")
	if role != "v2":
		if host: own.interactable.interact(); await secs(2.0); ok(b.game == null, "alone on a cushion nothing begins")
		await step("sit"); if not host: ok(b._white.interactable.taken, "White is taken"); own.interactable.interact()
		await both("a match", func(): return b.is_on() and K.holds(&"chess"), 8.0); await secs(3.0); ok(b._standing.size() == 32 and stands(b,"e1","WhiteKing") and stands(b,"d8","BlackQueen") and stands(b,"a2","WhitePawn") and stands(b,"h8","BlackRook2"), "all 32 at home"); ok(seen.count("chess_begun") == int(host), "counted once")
		use.interact(); await secs(.8); ok(lean.active, "leans in from the cushion"); ok(b._my_seat() == own and b._is_my_turn() == host, "White begins"); await step("lean")
		if not host: await go71(b,"e7e5"); ok(b.game.moves.is_empty() and b._lifted == -1, "Black has to wait"); P.room.ask(b, &"move", [0, b.game.move_of(sq("e7"),sq("e5"))]); P.room.ask(b, &"begin"); P.room.ask(b, &"give_up", [true]); P.room.ask(b, &"move", [0, b.game.move_of(sq("e2"),sq("e4"))]); await secs(.5); ok(b.game.moves.is_empty() and b.is_on(), "however loudly they ask")
		await step("cheat")
		if host: await click71(b,"e2"); ok(b._lifted == sq("e2") and b._targets.size() == 2, "lifted"); await click71(b,"e5"); ok(b._lifted == -1 and b.game.moves.is_empty(), "not there"); await go71(b,"f2f3")
		await both("one move", func(): return b.game.moves.size() == 1 and stands(b,"f3","WhitePawn6"))
		if not host: await go71(b,"e7e5")
		await both("two moves", func(): return b.game.moves.size() == 2 and stands(b,"e5","BlackPawn5"))
		# a break: Black gets up, and nothing moves until they are back
		if not host: lean.leave(); await secs(.8); me().get_up(); await secs(1.5)
		await both("a break", func(): return not b.both_seated() and b.is_on()); if host: await go71(b,"g2g4"); ok(b.game.moves.size() == 2 and b._lifted == -1, "the match waits")
		await step("waits"); if host: mark("moves_done")
	await all3("three of us", func(): return here.call(3), 40.0); await secs(.5); await all3("same board", func(): return b.is_on() and b.game.moves.size() == 2 and stands(b,"e5","BlackPawn5") and stands(b,"f3","WhitePawn6") and b._standing.size() == 32)
	if role == "v2": use.interact(); await secs(.8); ok(lean.active and b._my_seat() == null, "one can watch"); await go71(b,"g2g4"); ok(b._lifted == -1, "but only watch")
	if role == "v1": own.interactable.interact(); await secs(1.5); ok(own.occupied, "back again"); use.interact(); await secs(.8); ok(lean.active, "and leaning in")
	await all3("goes on", func(): return b.both_seated() and b.is_on() and b.game.moves.size() == 2)
	if host: await go71(b,"g2g4")
	await all3("third move", func(): return b.game.moves.size() == 3 and stands(b,"g4","WhitePawn7")); seen.clear()
	if role == "v1": await go71(b,"d8h4")
	await all3("mate", func(): return b.game.reason == &"mate" and b.game.result == 2 and not K.holds(&"chess") and stands(b,"h4","BlackQueen")); ok(seen.count("chess_mate") == int(role == "v1"), "to whoever did it"); await secs(1.6); ok(b.game != null and not b.is_on(), "it stays there as it ended")
	# another one, given up by holding the king
	if role == "v1": lean.leave(); await secs(.8); me().get_up(); await secs(2.6); own.interactable.interact()
	await all3("another match", func(): return b.is_on() and b.game.moves.is_empty() and b._standing.size() == 32, 14.0); await secs(3.0)
	if host:
		if not lean.active: use.interact(); await secs(.8)
		Input.action_press("use_item"); await click71(b,"e1"); await secs(.8); ok(b.is_on() and b._holding > .5, "holding"); Input.action_release("use_item"); await secs(1.5); ok(b.is_on() and b._holding < 0, "let go, nothing happened"); b._put_down(); Input.action_press("use_item"); await click71(b,"e1"); await secs(2.2); Input.action_release("use_item")
	await all3("given up", func(): return b.game.reason == &"given_up" and b.game.result == 2); await secs(.8); ok(absf(b._standing[sq("e1")].basis.y.y) < .2, "the king lies"); await all3("lying", func(): return true)
	if role == "v2": P.leave(); ok(await alone(), "home"); ok(N("Chessboard").game == null, "the old game at home"); mark("v2_out"); return
	await marked("v2_out", 40.0); await until(func(): return here.call(2)); ok(b.game != null, "two are company enough"); await step("two")
	if not host: P.leave(); ok(await alone(), "home"); ok(N("Chessboard").game == null and not K.holds(&"chess"), "the old game at home"); return
	ok(await until(func(): return b.game == null, 30.0), "alone: the match is gone"); await secs(2.0); var wrong := []; var fresh = load("res://props/chessboard.tscn").instantiate()
	for p in b._pieces.get_children(): var o = fresh.get_node("Visual/Pieces/"+str(p.name)); if not p.transform.is_equal_approx(o.transform) or p.mesh != o.mesh or p.get_meta("square") != o.get_meta("square"): wrong.append(p.name)
	fresh.free(); ok(wrong.is_empty(), "every piece back in the Immortal Game %s" % str(wrong)); ok(not K.holds(&"chess") and use.id == &"chessboard" and not lean.active, "as if nothing had been"); ok(P.stage == P.Stage.HOSTING, "and the tower still open")

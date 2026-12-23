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
	P.told.connect(func(x): said.append(x))
	var link = load("res://net/local_link.gd").new(); link.port = int(a[2]); link.player_name = {"host": "Hilda", "v1": "Vera", "v2": "Vito", "v3": "Vic", "v4": "Vim"}[role]; P.link = link; P.add_child(link); P.listen_to_link()
	root.get_node("Climate").speed = 0
	main = load("res://main.tscn").instantiate(); root.add_child(main); await secs(.5)
	await call("t_" + what); print("FAILS ", fails); quit()
func open_up() -> void:
	P.open_tower(); await until(func(): return P.stage == P.Stage.HOSTING); ok(P.code.length() == 4, "open with code " + P.code); mark("code", P.code)
func go_in(code := "") -> bool:
	await marked("code"); await secs(.1); P.visit(code if code else FileAccess.get_file_as_string(board + "code"))
	var there: bool = await until(func(): return (P.stage == P.Stage.VISITING and P._is_there and not P._veil.visible) or P.stage == P.Stage.ALONE, 20.0)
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
	var worn := ""; for x in load("res://player/wizard/wizard_garment.gd").all(): if x.slot == 0 and x.found_by == "": worn = str(x.id)
	var kept := {0: worn}; Pr.remember("wearing", kept); root.get_node("Events").clothes_changed.emit(kept)
	me().global_position = Vector3(-1, .02, 2); me().get_node("Head").rotation.y = 0; me().rotation.y = 1.0; await secs(.3); mark("v_there", worn); await marked("host_there"); await secs(.4)
	var g = P.guests()[0]; ok(g.body.state.feet.distance_to(Vector3(1, 0, 1)) < .3 and g.wizard_name == "Hilda", "sees the host at %s" % g.body.state.feet)
	Pr.remember("wardrobe_test", 99); Pr.remember("frost", .9); Pr.discover("catch/found_there"); Pr.discover("codex/only_the_visitors"); Pr.add_to_count("fish/test"); Pr.save(); await marked("host_done"); await secs(.2)
	main.get_node("PauseMenu").set_open(true); ok(not paused, "the menu does not stop somebody else's room"); P.leave(); ok(await alone(), "home"); main = me().owner; await secs(.3); ok(not paused and not P.in_menu and not main.get_node("PauseMenu").visible, "awake at home"); Pr.save()
	var after := section("room"); after.erase("wearing"); room.erase("wearing"); room.erase("seated_seconds"); after.erase("seated_seconds"); var odd := []
	for k in room: if not after.has(k) or (absf(after[k] - room[k]) > .05 if room[k] is float else str(after[k]) != str(room[k])): odd.append("%s %s -> %s" % [k, room[k], after.get(k)])
	for k in after: if not room.has(k): odd.append("new " + k)
	ok(odd.is_empty(), "THE OWN ROOM IS UNTOUCHED %s" % str(odd)); ok(Pr.has("catch/test_of_visitor") and not Pr.has("catch/found_there") and not Pr.has("catch/test_of_host"), "nor what was found in it"); ok(found().has("codex/only_the_visitors"), "but the Grimoire remembers"); ok(section("counts").get("fish/test", 0) == counts.get("fish/test", 0), "no fish of theirs"); ok(Pr.recall("wearing", {}) == kept, "and the clothes came along"); mark("v_home")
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
		ok(await go_in(), "came in"); var n: PackedFloat32Array = PackedFloat32Array(); n.resize(16); n.fill(NAN); P._be_seen.rpc(9999999, n, 0, ""); P._be_seen.rpc(9999999, PackedFloat32Array([1, 2]), 255, "../../../.."); P._dress.rpc({0: 5, "x": [1], 1: "no_such_robe"}); P._be_seen.rpc(1, PackedFloat32Array(), -1, "Player"); P._welcome.rpc_id(1, {}, {}); P._farewell.rpc_id(1, "x"); P._part.rpc_id(1, 1); P._knock.rpc_id(1, "", "", {}); await secs(1.0); mark("sent"); await marked("seen"); return
	await open_up(); await marked("sent"); ok(P.stage == P.Stage.HOSTING and P.members.size() == 2, "still open"); var g = P.guests()[0]; ok(g.visible and g.body.state.feet.is_finite(), "still a wizard"); mark("seen")

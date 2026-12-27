extends "shot44.gd"
# Visitors, without a network: guests47 <time>  poses47 <time>  company47 <alone|busy|host|visit>  SHOT=shot47 bash dev/snap.sh
var stood: Array = []
func outfits() -> Array:
	var W = load("res://player/wizard/wizard_clothing.gd"); var o: Array = [{}, {}, {}]
	for i in 3: for slot in 7: var fit: Array = W.of_slot(slot); o[i][slot] = str(fit[(i*(1 if slot == 0 else 2)+(1 if slot == 0 else 3)) % fit.size()].id)
	return o
func guest47(called: String, worn: Dictionary, feet: Vector3, yaw: float, more := {}) -> Node:
	var g = load("res://net/guest.tscn").instantiate(); main.add_child(g); g.introduce(called, worn)
	var s = load("res://player/wizard/wizard_state.gd").new(); s.feet = feet; s.yaw = yaw; s.eyes = feet + Vector3.UP * 1.6
	for k in more: s.set(k, more[k])
	if s.walking and not more.has("eyes"): s.eyes = feet + Vector3.UP * more.get("tall", 1.6) * s.size
	stood.append([g, s]); return g
func _process(_d: float) -> bool:
	for one in stood: one[0].receive(Time.get_ticks_msec(), one[1])
	return false
func guests47(a) -> void:
	await calm(a[0], "clear"); var o := outfits(); var n: String = "_" + a[0]
	guest47("Vera", o[0], V(.6,0,-.6), 2.6); guest47("Vito", o[1], V(-.7,0,.3), -2.6, {"velocity": V(-.6,0,1.2)}); guest47("Vic", o[2], V(1.7,0,.9), 1.2, {"redness": .9, "buzz": .5}); await secs(2.0)
	await cam33(V(-.6,1.6,3.4),V(.5,1.05,0),60,"g_all"+n); await cam33(V(.1,1.5,.75),V(.6,1.25,-.6),42,"g_near"+n); await cam33(V(3.2,1.6,-2.2),V(0,1.0,.2),62,"g_back"+n)
	at(V(-3.0,.02,2.2),0,0); var m = N("Mirror"); var mt: Transform3D = m.global_transform.orthonormalized(); stood[0][1].feet = mt*V(.35,0,1.5); stood[0][1].eyes = stood[0][1].feet+V(0,1.6,0); await secs(1.0); await cam33(mt*V(-.35,1.6,2.2),mt*V(0,1.2,0),60,"g_mirror"+n)
func poses47(a) -> void:
	await calm(a[0], "clear"); var o := outfits(); var tiny: float = load("res://player/player.gd").TINY_SIZE; var P = main.get_node("TowerRoom/Props")
	guest47("Tiny", o[0], V(.2,0,.2), 3.1, {"size": tiny}); guest47("Low", o[1], V(1.0,0,.2), 3.1, {"tall": 1.0}); guest47("Adrift", o[2], V(-.9,0,.2), 3.1, {"adrift": true}); await secs(2.0)
	await cam33(V(0,1.3,3.0),V(0,.6,.2),52,"p_floor"); await cam33(V(.2,.45,1.1),V(.2,.15,.2),40,"p_tiny")
	for one in [["Armchair", "p_chair"], ["Hammock", "p_hammock"]]:
		var seat = P.get_node(one[0]).find_children("*", "", true, false).filter(func(x): return "eye" in x and "exit" in x)[0]; var s = stood[1][1]; s.seat = seat; s.walking = false; s.yaw = seat.facing_yaw(); s.eyes = seat.eye.global_position; await secs(1.8)
		var e: Vector3 = seat.eye.global_position; var f := Basis(Vector3.UP, seat.facing_yaw()); await cam33(e+f*V(.9,.35,-1.9),e+V(0,-.45,0),56,one[1])
func company47(a) -> void:
	var P = root.get_node("Party"); await calm("sunset","clear"); var m = main.get_node("PauseMenu"); P.code = "K7QM"; var who: Dictionary = {1: {"name": "Tilly", "worn": {}}, 2: {"name": "Rowan", "worn": {}}, 3: {"name": "Somebody with a long name", "worn": {}}} if a[0] in ["host", "visit"] else {}
	for id in who: P.members[id] = who[id]
	P.stage = {"alone": 0, "main": 0, "busy": 3, "host": 2, "visit": 5}[a[0]]; P.set_process(false); m.set_open(true)
	if a[0] != "main": m._show_page(m._company_page, m._company_page.first_button()); P.changed.emit()
	await secs(.5); await snap("c_"+a[0])
# Everything they hold: held47 <time>; a tiny one and a mirror: small47
func held47(a) -> void:
	await calm(a[0], "clear"); var o := outfits(); var P = main.get_node("TowerRoom/Props"); var n := 0; P.get_node("ApothecaryTable")._show_venom(false)
	for one in [["PipeStand", "long_pipe"], ["ApothecaryTable", "tankard"], ["ApothecaryTable", "joint"], ["Kitchen", "teacup"], ["Lute", "lute"], ["MoodyPlant", "watering_can"], ["TrinketShelf", "letter"], ["", "book"]]:
		for up in [false, true]:
			for g in stood: g[0].queue_free()
			stood.clear(); var more := {"raised": up, "amount": .7, "variety": "starflower" if one[1] == "teacup" else ""}
			if one[1] == "book": more["reading"] = true
			else: for x in P.get_node(one[0]).find_children("*", "", true, false): if x.has_method("is_away") and x.item.scene_file_path.get_file() == one[1] + ".tscn": more["held"] = x
			var g = guest47("Vera", o[n % 3], V(0,0,0), PI, more); await secs(1.9 if one[1] != "tankard" else 1.4); await cam33(V(.45,1.4,1.5),V(0,1.05,0),44,"h_%s_%d_%s" % [one[1], int(up), a[0]])
			if up and one[1] == "book": g.hands.cast(&"spark", V(1.5,1.0,2.0)); await secs(.75); await cam33(V(.45,1.4,1.5),V(0,1.05,0),44,"h_cast")
			if up and one[1] == "long_pipe": g.breathe(&"ring", .7, Color(.7,.9,1)); await secs(1.2); await cam33(V(1.6,1.4,.9),V(0,1.2,.6),50,"h_ring")
			n += 1
# Somebody on Toad Venom, seen by whoever is sober: toad47 <time>
func toad47(a) -> void:
	await calm(a[0], "clear"); var o := outfits(); main.get_node("Hud").hide(); guest47("Hilda", o[0], V(-.55,.02,0), PI, {"toad":1.0}); guest47("Rowan", o[1], V(.55,.02,0), PI, {}); guest47("Wim", o[2], V(1.6,.02,.3), PI, {"toad":.6,"adrift":true,"walking":false,"eyes":V(1.6,.8,.3)})
	await secs(4.5); await cam33(V(.45,1.55,2.3), V(.45,1.2,0), 50, "td_1"); await cam33(V(-.5,1.6,.85), V(-.55,1.55,0), 45, "td_2")
func reads47(a) -> void:          # reads47 <time>: a visitor with the Grimoire, from the front and over the shoulder
	await calm(a[0], "clear"); var g = guest47("Vera", outfits()[0], V(0,0,0), PI, {"reading": true}); await secs(2.0); await cam33(V(.45,1.4,1.5),V(0,1.05,0),44,"reads_front"); await cam33(V(.55,1.9,-.9),V(0,1.2,.4),50,"reads_back")

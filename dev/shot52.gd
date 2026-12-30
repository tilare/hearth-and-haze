extends "shot51.gd"
# The train on the high shelf. SHOT=shot52 bash dev/snap.sh
func P52(a: float, r: float, y: float) -> Vector3: a = deg_to_rad(a); return V(sin(a)*r, y, -cos(a)*r)
func look52(a) -> void:
	await calm(a[0], "clear"); main.get_node("Hud").hide(); var i := 0
	for d in [217,232,247,262,277,292]: await cam33(P52(d,3.2,3.3), P52(d,5.4,3.15), 60, "sf_%d" % i); i += 1
	await cam33(P52(255,1.0,2.0), P52(255,5.4,2.9), 85, "sf_all"); await cam33(P52(90,2.3,1.75), P52(90,5.4,1.6), 75, "sf_mantel"); await cam33(P52(90,3.6,2.0), P52(90,5.4,1.55), 75, "sf_mantel2")
	await cam33(P52(281,3.3,.8), P52(281,5.4,.35), 75, "sf_door"); await cam33(P52(275,4.5,.25), P52(278,5.4,.17), 60, "sf_door2"); await cam33(P52(285,4.3,.9), P52(300,5.4,.35), 75, "sf_side")
	await cam33(P52(300,1.0,1.7), P52(300,5.4,2.2), 85, "sf_nw"); await cam33(P52(90,-2.0,1.7), P52(90,5.4,2.0), 85, "sf_east")
# the player's own view when tiny: tiny52 <time>
func shrunk() -> void: T.begin(by52("wisecaps")); T.make_small(); T.skip_stage(); T._process(.01); pl.set_physics_process(true); pl.set_process(true); pl.process_mode = 0; pl.get_node("Head/Camera/Hands").show(); await secs(2.0); T._together_since = 0
func by52(id: String): return T.all.filter(func(x): return str(x.id) == id)[0]
func eyes52(place: Vector3, goal: Vector3, name_: String, wait := .6) -> void:
	pl.global_position = place; pl.velocity = V(0,0,0); await secs(.2); var h = pl.get_node("Head"); var d: Vector3 = goal - h.global_position; h.rotation.y = atan2(-d.x, -d.z) - pl.global_rotation.y; h.rotation.x = atan2(d.y, Vector2(d.x, d.z).length()); await secs(wait); pl.get_viewport_camera().make_current(); await snap(name_)
func hold52(name_: String) -> void:
	var home = null
	for n in main.find_children("*", "Node3D", true, false): if "item" in n and n.has_method("receive") and n.item and n.item.get_script() and n.item.get_script().get_global_name() == name_: home = n; break
	if home: E.item_requested.emit(home); await secs(1.4)
func tiny52(a) -> void:
	await calm(a[0], "clear"); main.get_node("Hud").hide(); await shrunk(); print("SIZE ", pl.get_viewport_camera().scale, pl.get_viewport_camera().near, main.get_node("Player").is_processing(), pl.size, " eyes ", pl.get_node("Head").position.y, " cap ", pl.get_node("Collider").shape.height)
	await eyes52(V(-4.6,.02,-.62), V(-5.4,.15,-.70), "ti_door"); await eyes52(V(-4.0,.02,-.3), V(-5.4,.5,-.9), "ti_far"); await eyes52(V(0,.02,1), V(5,.8,0), "ti_room"); await eyes52(V(1.6,.02,3), V(3.2,.6,3.2), "ti_table")
	for i in ["LongPipe","Tankard","Joint","Lute","Teacup"]: await hold52(i); await eyes52(V(-3.6,.02,-1.2), V(-5.4,.3,-.7), "ti_"+i); var hh = pl.get_node("Head/Camera/Hands"); print("SIZE ", i, " ", hh.state, " cam ", pl.get_viewport_camera().global_position, " hands ", hh.global_transform, " item ", hh.home.item.global_transform if hh.home else 0, hh.home.item.get_parent() if hh.home else 0)
	E.put_away_requested.emit(); await secs(1.5)
func top52(a) -> void:
	await calm(a[0], "clear"); main.get_node("Hud").hide(); await cam33(V(4.75,3.4,.001), V(4.75,1.58,0), 80, "to_mantel"); await cam33(V(4.1,1.95,-1.9), V(4.9,1.6,-.8), 65, "to_mleft"); await cam33(V(4.1,1.95,1.9), V(4.9,1.6,.8), 65, "to_mright")
	await cam33(P52(277.5,4.95,2.0), P52(277.5,4.951,0), 60, "to_floor"); await cam33(P52(232,4.6,3.8), P52(232,5.2,2.8), 70, "to_shelf"); await cam33(P52(213,4.4,3.3), P52(209,5.4,2.9), 60, "to_send")
# models alone: models52
func M52(n: String) -> MeshInstance3D: var m := MeshInstance3D.new(); m.mesh = load("res://assets/models/wizard_props/%s.res" % n); return m
func models52(_a) -> void:
	await calm("day", "clear"); main.get_node("Hud").hide(); var tray := Node3D.new(); main.add_child(tray); tray.position = V(0, 1.2, .6); var l := OmniLight3D.new(); l.position = V(.5,.7,.9); l.light_energy = .9; l.omni_range = 4; tray.add_child(l)
	var x := 0.0
	for q in [["train_engine",["train_lamp","train_driver"]],["train_coach_red",[]],["train_coach_blue",[]],["train_wagon",["cargo_snail"]]]:
		var m = M52(q[0]); m.position = V(0,0,-x); tray.add_child(m); x += .16
		for e in q[1]:
			var c = M52(e); m.add_child(c); if e == "train_driver": c.position = V(0,.050,-.068)
	for i in 6: var c = M52(["button","crumb","marble","letter","thimble","snail"][i].insert(0,"cargo_")); c.position = V(.35+(i%3)*.12,0,-.1-(i/3)*.14); tray.add_child(c)
	var b = M52("rail_book"); b.position = V(-.6,0,-.2); tray.add_child(b); var p = M52("rail_platform"); p.position = V(-.6,0,.35); tray.add_child(p); for e in ["rail_lamp"]: p.add_child(M52(e))
	var o := tray.position
	await cam33(o+V(.42,.24,.28), o+V(0,.05,-.18), 40, "mo_train"); await cam33(o+V(.15,.11,.30), o+V(0,.07,.03), 45, "mo_face"); await cam33(o+V(.16,.20,-.02), o+V(0,.05,-.07), 45, "mo_cab"); await cam33(o+V(0,.135,-.22), o+V(0,.10,.1), 75, "mo_ride")
	await cam33(o+V(.47,.26,.28), o+V(.47,.05,-.17), 45, "mo_cargo"); await cam33(o+V(-1.0,.25,.35), o+V(-.6,.16,-.2), 45, "mo_book"); await cam33(o+V(-.6,.14,1.05), o+V(-.6,.08,.60), 40, "mo_station"); await cam33(o+V(.3,.12,-.30), o+V(0,.05,-.18), 40, "mo_side")
# the train itself, on its way: run52 <time>
func tr52(): return main.get_node("TowerRoom/Props/Railway")
func put52(st: int, at_: float) -> void: var t = tr52(); t._is_called = false; t.stage = 1; t.stretch = st; t.along = at_; t.speed = .34; t._behind = 0; await secs(.25); 
func run52(a) -> void:
	await calm(a[0], "clear"); main.get_node("Hud").hide(); var t = tr52(); t.along = t._stop_at(); await secs(.5)
	await cam33(P52(276,4.35,.42), P52(277.5,5.3,.10), 55, "ru_halt"); await cam33(P52(275,4.75,.16), P52(278,5.2,.07), 60, "ru_halt2"); await cam33(P52(266,3.2,1.5), P52(280,5.4,.4), 60, "ru_corner")
	await put52(2, 3.4); await cam33(P52(228,3.4,3.3), P52(236,5.2,3.0), 60, "ru_shelf"); await put52(2, 5.4); await cam33(P52(243,3.9,3.35), P52(246,5.2,3.05), 60, "ru_book"); await put52(2, 9.0); await cam33(P52(285,3.6,3.2), P52(287,5.2,3.0), 60, "ru_end")
	await put52(2, 6.0); await cam33(P52(250,1.0,1.7), P52(250,5.4,2.7), 80, "ru_far")
	await put52(4, 3.3); await cam33(V(3.0,1.9,.3), V(5.0,1.6,0), 60, "ru_mantel"); await cam33(V(.8,1.65,0), V(5.3,1.6,0), 70, "ru_mfar"); await put52(4, 1.42); await cam33(V(3.9,1.9,-1.9), V(5.2,1.68,-1.1), 55, "ru_out")
# riding: ride52 <time>
func ride52(a) -> void:
	await calm(a[0], "clear"); main.get_node("Hud").hide(); await shrunk(); var t = tr52(); t.along = t._stop_at(); t._process(.01); t.stage = 0; t.stretch = 0; t.along = t._stop_at(); t._pause = 99.0; E.seat_requested.emit(t.seats[2]); t._pause = 99.0; await secs(2.0)
	pl.get_viewport_camera().make_current(); await snap("ri_halt"); print("HALT ", t.stage, " ", t.along, " ", t.cars[0].position, " eyes ", pl.get_viewport_camera().global_position, " way ", -pl.get_viewport_camera().global_basis.z, " size ", pl.size); var i := 0
	for q in [[1,1.6],[1,3.3],[2,2.2],[2,4.8],[2,5.7],[2,7.6],[3,3.3],[4,2.6],[4,4.2],[5,3.3]]:
		t.stage = 1; t.stretch = q[0]; t.along = q[1]; t.speed = .4; await secs(1.0); await snap("ri_%d" % i); i += 1
func near52(a) -> void:
	await calm(a[0], "clear"); main.get_node("Hud").hide(); var t = tr52(); t._pause = 99; await secs(.5)
	await cam33(P52(275.5,4.72,.20), P52(276.5,5.2,.10), 50, "ne_sign"); await cam33(P52(281.5,4.62,.14), P52(279,5.2,.06), 55, "ne_engine"); await cam33(P52(273.8,4.95,.12), P52(273.8,5.5,.10), 50, "ne_hole"); await cam33(P52(273,4.75,.15), P52(275.5,5.1,.0), 45, "ne_buttons")
	await cam33(P52(223.5,4.75,3.12), P52(223.5,5.2,3.0), 45, "ne_upper"); await cam33(V(4.1,1.75,.5), V(4.6,1.66,.5), 45, "ne_hearth"); await put52(2,9.6); await cam33(P52(296,4.4,3.15), P52(300,5.4,3.05), 50, "ne_web")
func blue52(a) -> void:
	await calm(a[0], "clear"); main.get_node("Hud").hide(); await put52(2,9.6); await cam33(P52(294,4.4,3.1), P52(295,5.1,3.0), 40, "bl_1"); await cam33(P52(294,4.75,3.05), P52(294,5.1,3.0), 40, "bl_2"); await put52(0,2.95); tr52().speed = 0; await cam33(P52(283.5,4.75,.12), P52(281,5.6,.08), 60, "bl_in"); await put52(0,1.1); await cam33(P52(275,4.75,.12), P52(273.5,5.6,.1), 60, "bl_out")
# visitors aboard and in the mirror: both52 <time>
func both52(a) -> void:
	await calm(a[0], "clear"); main.get_node("Hud").hide(); var o := outfits(); var t = tr52(); t.along = t._stop_at(); t._pause = 99; await secs(.3); var z: float = load("res://player/player.gd").TINY_SIZE; pl.global_position = V(0,.02,2)
	for i in 4: guest47(["Vera","Vito","Vic","Vesna"][i], o[i%3], t.seats[i].eye.global_position-V(0,.144,0), t.seats[i].facing_yaw(), {"seat": t.seats[i], "walking": false, "size": z, "eyes": t.seats[i].eye.global_position, "pitch": -.05})
	guest47("Vim", o[1], P52(277.3,5.12,.012), 0.6, {"size": z, "eyes": P52(277.3,5.12,.156)}); await secs(2.0)
	await cam33(P52(283,4.72,.22), P52(278,5.05,.09), 50, "bo_halt"); await cam33(P52(276,4.78,.17), P52(277.4,5.0,.1), 45, "bo_side"); await put52(2,5.6); t.speed = .34; await secs(1.0); await cam33(P52(262,4.3,3.35), P52(256,5.1,3.0), 45, "bo_shelf")
func joint52(a) -> void:
	await calm(a[0], "clear"); main.get_node("Hud").hide(); if a.size() > 1: await shrunk()
	else: pl.set_physics_process(true); pl.set_process(true); pl.process_mode = 0; pl.get_node("Head/Camera/Hands").show()
	for i in ["Joint"]:
		await hold52(i); await secs(1.5); await eyes52(V(-3.6,.02,-1.2), V(-5.4,.3,-.7), "jo_%d" % a.size()); var j = pl.get_node("Head/Camera/Hands").home.item
		for n in j.find_children("*","Node3D",true,false): if n is VisualInstance3D: print("J ", n.name, " ", n.visible, " ", n.is_visible_in_tree(), " ", n.global_position, " layers ", n.layers)

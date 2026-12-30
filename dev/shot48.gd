extends "shot47.gd"
# The new seats and wizards on them: plan48 <time>  seats48 <time>; SHOT=shot48 bash dev/snap.sh
func plan48(a) -> void:
	await calm(a[0], "clear"); await cam33(V(3.0,3.6,0.01),V(3.0,0,0),70,"pl_hearth"); await cam33(V(1.9,2.6,-7.0),V(1.9,0,-7.01),75,"pl_balc"); await cam33(V(-1.6,1.9,-1.6),V(-4.3,1.2,-4.3),70,"pl_win"); await cam33(V(-3.4,3.2,-3.4),V(-3.41,0,-3.41),75,"pl_wtop"); await cam33(V(.4,1.6,1.2),V(1.9,.4,3.4),70,"pl_stool"); await cam33(V(1.0,1.6,.4),V(5,.6,0),75,"pl_fire")
	await cam33(V(-6.2,2.2,-9.0),V(-4.3,1.9,-4.3),60,"pl_wout"); await cam33(V(.2,1.7,-6.1),V(2.4,.6,-6.8),75,"pl_balc2")
func seat48(n: String) -> Node: return main.get_node("TowerRoom/Props/" + n).find_children("*", "", true, false).filter(func(x): return "eye" in x and "exit" in x)[0]
func on48(called: String, worn: Dictionary, seat: Node, look := 0.0) -> Node:
	return guest47(called, worn, seat.eye.global_position - V(0,1.6,0), seat.facing_yaw() + look, {"seat": seat, "walking": false, "eyes": seat.eye.global_position, "pitch": -.05})
func seats48(a) -> void:
	await calm(a[0], "clear"); var o := outfits(); var t: String = "_" + a[0]
	await cam33(V(-1.9,1.6,-1.9),V(-4.4,1.3,-4.4),72,"se_nook"+t); await cam33(V(-2.6,1.9,-4.2),V(-4.2,1.0,-4.1),70,"se_nook2"+t); await cam33(V(-6.2,2.2,-9.0),V(-4.3,1.9,-4.3),42,"se_out"+t)
	on48("A", o[0], seat48("WindowSeat")); on48("B", o[1], seat48("HearthCushion"), .5); on48("C", o[2], seat48("HearthCushion2")); on48("D", o[0], seat48("Stool")); on48("E", o[1], seat48("GardenChair")); on48("F", o[2], seat48("RockingChair")); on48("G", o[0], seat48("Chessboard")); await secs(2.2)
	await cam33(V(-1.9,1.6,-1.9),V(-4.4,1.3,-4.4),60,"se_nook3"+t); await cam33(V(1.0,1.5,-.3),V(3.6,.6,-.3),70,"se_fire"+t); await cam33(V(.2,1.4,1.7),V(1.7,.6,3.1),62,"se_stool"+t); await cam33(V(-.2,1.8,-6.4),V(2.2,.7,-6.9),66,"se_balc"+t); await cam33(V(1.6,1.7,-9.3),V(1.9,.8,-6.7),66,"se_balc2"+t); await cam33(V(-1.0,1.3,-1.2),V(-2.5,.4,-2.5),60,"se_chess"+t)
	for x in [["WindowSeat","v1"],["HearthCushion","v2"],["GardenChair","v3"],["Stool","v4"]]:
		for g in stood: g[0].queue_free()
		stood.clear(); var e = seat48(x[0]).eye; await cam33(e.global_position, e.global_position - e.global_basis.z + V(0,-.12,0), 75, "se_"+x[1]+t)
func nook48(a) -> void:
	await calm(a[0], "clear"); var f := func(p: Vector3) -> Vector3: return Transform3D(Basis(V(.70710677,0,-.70710677),V(0,1,0),V(.70710677,0,.70710677)),V(-3.9598,0,-3.9598))*p
	await cam33(f.call(V(0,1.5,1.7)),f.call(V(0,.9,0)),60,"no_a"); await cam33(f.call(V(.35,1.3,.9)),f.call(V(-.5,.6,.0)),60,"no_b"); await cam33(f.call(V(-.4,1.25,.9)),f.call(V(.5,.6,.0)),60,"no_c"); await cam33(f.call(V(0,.9,2.2)),f.call(V(0,1.6,0)),70,"no_d")
func whole48(n: String) -> void: main.get_node("Hud").show(); await secs(.5); await process_frame; root.get_texture().get_image().save_png(out+n+".png")
func offer48(a) -> void:
	await calm(a[0], "clear"); var o := outfits(); var P = root.get_node("Party"); guest47("Rowan", o[1], V(1.0,.02,2.2), 2.4, {}); var hud = main.get_node("Hud"); P.circle.set_process(false)
	P.members.assign({1:{"name":"Hilda","worn":{}},2:{"name":"Rowan","worn":{}}}); P.circle._host_of_it = 2; P.circle.trip = root.get_node("Trips").all[0]; P.circle.changed.emit()
	var t = N("ApothecaryTable").get_node("Wisecaps"); t.held_prompt = "Offer it to everyone"; await cam33(V(1.9,1.6,2.7),V(2.6,1.0,3.9),70); hud._on_focus_changed(t); await whole48("of_a"); P.circle.answer = 1; P.circle.changed.emit(); await whole48("of_b")
	var pm = main.get_node("PauseMenu"); P.circle.finish(); pm.set_open(true); pm._show_page(pm._controls_page, pm._controls_page.back); await secs(.6); await process_frame; root.get_texture().get_image().save_png(out+"of_c.png")

extends "shot49.gd"
# Chimneys, fireworks, passers-by, the shelf of curiosities, the second chair. SHOT=shot50 bash dev/snap.sh
func shelves50(a) -> void:
	await calm(a[0], "clear"); await cam33(V(-1.2,2.6,.6),V(-5.0,3.3,.9),75,"sh_high1"); await cam33(V(-1.0,2.6,-.2),V(-5.0,3.2,-.9),60,"sh_high2"); await cam33(V(-.6,2.6,1.4),V(-3.6,3.3,3.9),70,"sh_high3")
	await cam33(V(2.2,1.75,2.0),V(3.8,1.9,3.9),62,"sh_rem"); await cam33(V(2.9,1.75,2.7),V(3.9,1.9,3.7),62,"sh_rem2"); await cam33(V(-2.8,1.6,-.4),V(-5.2,1.6,-.65),62,"sh_trink"); await cam33(V(-1.2,1.7,1.0),V(-5.2,1.6,.8),75,"sh_kit"); await cam33(V(0,1.7,0),V(4.2,1.7,3.6),80,"sh_se"); await cam33(V(.2,1.7,.5),V(0,1.7,5.3),85,"sh_s")
func chair50(a) -> void:
	await calm(a[0], "clear"); main.find_child("Cover",true,false).hide(); main.get_node("TowerRoom/Outside").hide(); main.get_node("TowerRoom/Roof").hide(); await cam33(V(1.4,3.9,-7.2),V(1.4,0,-7.21),75,"ch_top"); main.find_child("Cover",true,false).show(); main.get_node("TowerRoom/Outside").show(); main.get_node("TowerRoom/Roof").show(); await cam33(V(2.7,2.0,-8.6),V(1.6,.4,-6.4),75,"ch_back"); await cam33(V(-.2,1.7,-6.0),V(2.2,.6,-7.0),75,"ch_side"); await cam33(V(.4,1.7,-9.0),V(2.0,.6,-6.4),75,"ch_front"); await cam33(V(0,1.6,-5.2),V(1.8,.6,-7.4),75,"ch_arch"); await cam33(N("GardenChair").get_node("Eye").global_position,V(1.6,.9,-12),75,"ch_eye")
func passers50(a) -> void:
	await calm(a[0], "clear"); var P = main.get_node("PassersBy"); var kind: String = a[1]; P.set_process(false); var f: Node3D = P._flyers[StringName(kind)]; f.show(); f.global_transform = Transform3D(Basis.IDENTITY, V(0,30,-90)); var s: float = float(a[2]) if a.size() > 2 else 1.0
	var c := V(0,30,-90) if kind == "dragon" else V(0,31.2,-90); var d := 26.0 if kind == "dragon" else 7.5
	for w in P._wings: w.set_shader_parameter("beat", 1.0); w.set_shader_parameter("flap", .3)
	await cam33(c+V(-d*.8,d*.25,-d*.6),c,42,"pa_%s_a"%kind); await cam33(c+V(d,d*.06,0),c,42,"pa_%s_b"%kind); await cam33(c+V(d*.5,d*.45,d*.8),c,42,"pa_%s_c"%kind); await cam33(c+V(-d*.25,d*.08,-d*.62),c+V(0,0,-d*.2),42,"pa_%s_d"%kind)
	await cam33(c+V(d*1.6,-d*.7,-d*2.4),c,42,"pa_%s_e"%kind); await cam33(V(0,1.7,-8.4),c,30,"pa_%s_f"%kind)
func village50(a) -> void:
	await calm(a[0], a[1] if a.size() > 1 else "clear"); await secs(1); var n: String = "_%s" % a[0]
	await cam33(V(-1.6,1.75,-8.3),V(-45,-50,-190),50,"vi_far"+n); await cam33(V(-1.6,1.75,-8.3),V(-42,-50,-190),14,"vi_near"+n); await cam33(V(-20,-38,-160),V(-42,-46,-192),45,"vi_close"+n); await cam33(V(-27,-44,-176),V(-34,-47,-184),50,"vi_pot"+n); await cam33(V(9,7,-14),V(4.4,10.5,0),50,"vi_tower"+n); await cam33(V(60,-45,60),V(74,-66,118),45,"vi_farm"+n)
func ring50(a) -> void:
	await calm(a[0], "clear"); var hud = main.get_node("Hud"); hud.show(); pl.get_node("Head/Camera/Interactor").set_physics_process(false); var t = N("ApothecaryTable").find_children("*","Area3D",true,false).filter(func(x): return "held_prompt" in x)[0]; print("ID ",t.id); t.held_prompt = "Offer it to everyone"; await cam33(V(1.9,1.6,2.7),V(2.6,1.0,3.9),70); hud._on_focus_changed(t); await secs(.4)
	for x in [0.0,.3,.7]: E27().hold_changed.emit(x); await secs(.1); root.get_texture().get_image().save_png(out+"ring_%d.png" % int(x*10))
	E27().hold_changed.emit(1.0); await secs(.12); root.get_texture().get_image().save_png(out+"ring_10.png")
# the hand while something floats toward it: own eyes, then the mirror
func reach50(a) -> void:
	await calm(a[0], "clear"); main.get_node("Hud").hide(); var T = N("ApothecaryTable"); at(V(.3,.02,.6),150,-6); pl.get_node("Head/Camera/Hands").show(); await secs(.5); var from := Transform3D(Basis(), V(-1.0,1.35,2.9)); from.origin = pl._camera.global_transform*V(.1,-.15,-1.7)
	T._tray.enabled = false; T.receive_joint(.8, from)
	for i in 6: await secs(.07); await process_frame; root.get_texture().get_image().save_png(out+"re_%d.png"%i)
	await secs(1); root.get_texture().get_image().save_png(out+"re_6.png"); T._joint_home.item.give(); await secs(.25); await process_frame; root.get_texture().get_image().save_png(out+"re_7.png")
# one hands it to the other, as a third sees it
func pass50(a) -> void:
	await calm(a[0], "clear"); var o := outfits(); var J = N("ApothecaryTable")._joint_home; var g1 = guest47("Vera", o[0], V(-.55,0,0), -PI/2, {"held": J, "amount": .8}); var g2 = guest47("Vito", o[1], V(.55,0,0), PI/2); await secs(1.6); await cam33(V(0,1.5,2.0),V(0,1.05,0),50,"ps_0")
	g2.hands.expect(g1.hands.place_of_item()); g1.hands.give(); stood[0][1].held = null; stood[1][1].held = J; stood[1][1].amount = .8
	for i in 7: await secs(.07); await process_frame; root.get_texture().get_image().save_png(out+"ps_%d.png"%(i+1))
func fire50(a) -> void:
	await calm("night", "clear"); var F = main.get_node("Fireworks"); var c := V(-42,20,-206); F.set_process(false); var i := 0
	for s in 9:
		var one = F._pool[0]; one.global_transform = Transform3D(Basis.looking_at(-(V(0,0,-7)-V(c.x,0,c.z))), c); one.launch(s, F.COLORS[s%8], F.COLORS[(s+3)%8], c-V(0,74,0), 1.0, 0.0); one.advance(1.7+[1.0,1.0,2.2,1.6,1.3,1.3,1.3,1.4,1.4][s], V(.6,0,-.2)); await cam33(V(-.6,1.7,-8.4), c-V(0,14,0), 40, "fw_%d" % s); one.put_out()
	F.set_process(true); F.begin(5, 0.0); pl.get_node("Head/Camera/Hands").hide(); await cam33(V(-.6,1.7,-8.4), V(-42,-8,-206), 70)
	for t in [6.0, 24.0, 50.0]:
		for o in F._pool: o.put_out()
		F.begin(5, t); await secs(4.2); await snap("fs_%d" % int(t))
	F.begin(5, F.plan[-1].time-5.0); await secs(3.0); await snap("fs_end"); await secs(7.0); await snap("fs_willow"); await cam33(V(.5,1.6,1.0), V(-4,1.8,-20), 75, "fs_room")
# the curiosities, as one sees them leaning in: curio50 <time> <node> [weather]; land50 for the little land by hour and weather
func lean50(n: Node3D, name_: String, z := 1.0) -> void:
	var l: Node3D = n.get_node("LeanIn"); var t := l.global_transform; await cam33(t.origin, t.origin - t.basis.z, l.fov*z, name_)
func curio50(a) -> void:
	await calm(a[0], a[2] if a.size() > 2 else "clear"); main.get_node("Hud").hide(); var n = N(a[1]); n.get_node("LeanIn").active = true; await secs(1.5); await lean50(n, "cu_%s_%s" % [a[1], a[0]]); await secs(1.0); await lean50(n, "cu_%s_%s_near" % [a[1], a[0]], .5)
# the row of crystals with one after the other chosen: crystals50 <time>
func crystals50(a) -> void:
	await calm(a[0], "clear"); main.get_node("Hud").hide(); var n = N("Crystals"); n.get_node("LeanIn").active = true; await secs(1.0)
	for i in 8: n.chosen = i; n._mark(); await secs(.3); await lean50(n, "cr_%d" % i)
func land50(a) -> void:
	await calm(a[0], "clear"); main.get_node("Hud").hide(); var n = N("LittleLand"); n.visits = 9; n._show_statue(); var i := 0
	for x in [[.5,0],[.72,0],[.0,0],[.45,2],[.4,3],[.02,3]]:
		n.hour = x[0]; n.sky = x[1]; n._next_sky_in = 99.0; n._settle(); await secs(3.2); n.hour = x[0]; await lean50(n, "la_%d" % i); i += 1
	n.hour = .45; n.sky = 0; n._settle(); n._watched_for = 0.0; await secs(2.2); await lean50(n, "la_wave", .35)
func jars50(a) -> void:
	await calm(a[0], "clear"); main.get_node("Hud").hide(); var n = N("Specimens"); n.get_node("LeanIn").active = true
	for i in 5:
		n.chosen = i; await secs(1.6); await lean50(n, "ja_%d" % i, .6); n.perform(&"tap", [i], false); await secs([.3,1.0,1.0,.4,2.0][i]); await lean50(n, "ja_%d_t" % i, .6)
func row50(a) -> void:
	await calm(a[0], a[1] if a.size() > 1 else "clear"); main.get_node("Hud").hide(); var r := V(3.35,1.85,3.35); await cam33(V(1.3,1.62,1.3),r,62,"ro_a_"+a[0]); await cam33(V(2.3,1.62,1.5),r+V(.5,.0,-.5),55,"ro_b_"+a[0]); await cam33(V(1.5,1.62,2.5),r+V(-.4,0,.5),55,"ro_c_"+a[0]); await cam33(V(0,1.7,0),r-V(0,.3,0),80,"ro_d_"+a[0])
func sea50(a) -> void:
	await calm(a[0], a[1]); main.get_node("Hud").hide(); var n = N("BottleShip"); await secs(4.0); n.miles = 26.0*2+2.0; n.perform(&"whale", [], false); await secs(2.9); await lean50(n, "se_%s" % a[1]); n.miles = 26.0*2+3.4; await secs(.2); await lean50(n, "se_%s_b" % a[1])
	var c = N("Crystals"); c.grown = 1.0; c._grow(); for i in [1,4,7]: c._ring(i, 1.0); await lean50(c, "se_ring"); var s = N("BottledStorm"); s.charge = 1.0; s._touched = 0.0; await secs(.5); await lean50(s, "se_storm"); s._burst = 1.0; await lean50(s, "se_burst")

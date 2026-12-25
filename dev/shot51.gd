extends "shot50.gd"
# Balcony seats, birds, witch beside dragon, the ceiling from outside, arriving visitors. SHOT=shot51 bash dev/snap.sh
func birds51(a) -> void:
	await calm(a[0], "clear"); main.get_node("Hud").hide(); var W = main.get_node("WeatherEffects"); var F: Node3D = W.get_node("%Flock"); W.set_process(false); F.show(); var b: Node3D = F.get_child(0)
	for i in 8:
		await secs(.13); var p := b.global_position; var g := b.global_basis; await cam33(p+g*V([1.4,-1.5,.2,1.2][i%4],[.7,-.6,1.7,.1][i%4],[-1.2,1.1,.2,.3][i%4]), p, 46, "bi_%d" % i)
	await cam33(V(-.6,1.7,-8.4), F.global_position, 40, "bi_far"); await cam33(V(-.6,1.7,-8.4), F.global_position, 12, "bi_glass")
func size51(a) -> void:
	await calm(a[0], "clear"); main.get_node("Hud").hide(); var P = main.get_node("PassersBy"); P.set_process(false); var i := 0
	for k in [&"dragon", &"witch"]:
		var f: Node3D = P._flyers[k]; f.show(); f.global_transform = Transform3D(Basis(Vector3.UP, PI/2).scaled(Vector3.ONE*P.SIZE[k] if P.SIZE is Dictionary else Vector3.ONE*P.SIZE), V(-14+28*i, 24, -110)); i += 1
	await cam33(V(-.6,1.7,-8.4), V(0,24,-110), 45, "sz_both"); P._flyers[&"dragon"].hide(); await cam33(V(-.6,1.7,-8.4), V(14,24,-110), 75, "sz_witch")
# the ceiling on the way out, step by step, as the player sees it
func ceiling51(a) -> void:
	await calm(a[0], "clear"); main.get_node("Hud").hide(); var i := 0
	for z in [-5.0,-5.6,-5.8,-6.2,-7.0,-8.2]:
		for up in [2.4, 3.6]: await cam33(V(-.2,1.62,z), V(0,up,0), 75, "ce_%d_%d" % [i, int(up)])
		i += 1
	await cam33(V(-1.8,1.62,-7.4), V(.6,3.4,0), 75, "ce_6_3"); await cam33(V(1.0,1.62,-8.6), V(-.2,3.2,0), 40, "ce_7_3")
func arrive51(a) -> void:
	await calm(a[0], "clear"); main.get_node("Hud").hide(); await cam33(V(1.7,1.6,-1.6), V(0,1.0,-4.1), 62); var g = guest47("Vera", outfits()[0], V(0,.02,-4.1), PI); g.arrives = true
	for i in 9: await secs([.35,.3,.25,.25,.25,.25,.3,.5,.5][i]); await process_frame; root.get_texture().get_image().save_png(out+"ar_%s_%d.png" % [a[0], i])
	stood.clear(); root.get_node("Party")._guests.clear(); g.free(); at(V(0,.02,-4.3),180,-4); eye_back(); load("res://net/arrival.gd").begin(main, pl.global_position)
	for i in 5: await secs(.55); await process_frame; root.get_texture().get_image().save_png(out+"aw_%s_%d.png" % [a[0], i])
func seats51(a) -> void:
	await calm(a[0], "clear"); main.get_node("Hud").hide(); main.find_child("Cover",true,false).hide(); main.get_node("TowerRoom/Outside").hide(); main.get_node("TowerRoom/Outside").set_process(false); main.get_node("TowerRoom/Balcony/Cover").hide(); main.get_node("TowerRoom/Roof").hide(); await cam33(V(1.7,3.3,-7.2),V(1.7,0,-7.0),70,"se_top"); main.get_node("TowerRoom/Outside").show(); main.get_node("TowerRoom/Balcony/Cover").show(); main.get_node("TowerRoom/Roof").show()
	await cam33(V(1.9,1.5,-9.0),V(1.8,.55,-6.7),62,"se_front"); await cam33(V(.2,1.6,-8.0),V(1.9,.5,-6.7),62,"se_left"); await cam33(V(0,1.62,-3.6),V(.5,1.0,-8),75,"se_room"); await cam33(V(-1.0,1.6,-7.2),V(2.0,.6,-6.8),70,"se_side")
	var o := outfits(); var i := 0
	for n in ["RockingChair","GardenChair"]:
		var seat = N(n).get_node("Seat"); guest47("V%d" % i, o[i], V(i,0,-7), PI, {"seat": seat, "walking": false, "yaw": seat.facing_yaw(), "eyes": seat.eye.global_position}); i += 1
	await secs(2.0); await cam33(V(1.9,1.5,-9.0),V(1.8,.8,-6.7),62,"se_both")
	root.get_node("Party")._guests.clear()
	for one in stood: one[0].free()
	stood.clear()
	for n in ["RockingChair","GardenChair"]: var e: Node3D = N(n).find_child("Eye",true,false); await cam33(e.global_position, e.global_position+V(.0,-.1,-3), 75, "se_eye_"+n); 
# the witch where she really passes, at three moments
func witch51(a) -> void:
	await calm(a[0], "clear"); main.get_node("Hud").hide(); var P = main.get_node("PassersBy"); seed(4); P.send(&"witch"); var i := 0
	for t in [.36,.44,.5]: P._along = t; await cam33(V(-.6,1.7,-8.4), P._flyers[&"witch"].global_position-V(0,3,0), 75, "wi_%s_%d" % [a[0], i]); i += 1
	P._along = .40; await secs(3.6); var w: Node3D = P._flyers[&"witch"]; P.set_process(false); await cam33(V(-.6,1.7,-8.4), w.global_position, 14, "wi_%s_near" % a[0]); print("WITCH ", w.global_position)
func roof51(a) -> void:
	await calm(a[0], "clear"); await cam33(V(9,7,-14),V(1.4,7.5,0),50,"rf_0"); await cam33(V(-13,9,-8),V(0,7,0),50,"rf_1"); await cam33(V(-6,10,12),V(0,7,0),50,"rf_2")

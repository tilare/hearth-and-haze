extends "shot42.gd"
# seen43 <time> <group>: places the user pointed at on 2026-12-23. free43: one view, x y z  x y z  fov name
func seen43(a) -> void:
	await calm(a[0],"clear"); var n: String = "_"+a[0]
	var d = N("SmallDoor").global_transform.orthonormalized(); var r = N("RecordPlayer").global_transform.orthonormalized(); var t = N("ApothecaryTable").global_transform.orthonormalized(); var f = N("Fireplace").global_transform.orthonormalized()
	var W := V(-16,-44.4,-179)
	var L := {"door":[[d*V(.1,.5,1.3),d*V(0,.2,0),50],[d*V(1.0,.6,1.0),d*V(.4,.2,0),50],[d*V(-1.0,.6,1.0),d*V(-.4,.2,0),50]],
		"rec":[[r*V(0,1.9,1.9),r*V(0,1.2,-.3),60],[r*V(1.0,1.7,.6),r*V(-.2,1.0,-.4),60],[r*V(-1.2,1.7,.6),r*V(.2,1.0,-.4),60],[r*V(.6,1.0,1.4),r*V(.5,.5,-.4),60]],
		"apo":[[t*V(0,1.7,1.9),t*V(0,1.8,-.4),55],[t*V(-.9,1.9,.6),t*V(.1,1.8,-.3),55],[t*V(.9,1.9,.6),t*V(-.1,1.8,-.3),55]],
		"fire":[[f*V(0,1.0,2.0),f*V(0,.6,0),45],[f*V(.35,.7,1.1),f*V(-.6,.5,-.1),55],[f*V(-.35,.7,1.1),f*V(.6,.5,-.1),55]],
		"tower":[[V(9,3,-17),V(0,2,-2),50],[V(-14,3,-13),V(0,2,-2),50],[V(-12,2,10),V(0,2,0),50],[V(3.0,1.65,-6.9),V(6,3,8),75],[V(-5.9,1.6,-6.2),V(-3,2.5,4),75],[V(0,-10,-28),V(0,0,0),45],[V(-1.9,1.6,-8.6),V(0,2.2,-5),75]],
		"watch":[[W+V(3,1.5,9),W+V(0,-1,0),50],[W+V(-6,3,14),W+V(0,-5,0),60],[V(.45,1.5,-9),W,3.2],[V(.45,1.5,-9),W,9]],
		"boots":[[V(-1.0,.9,-4.0),V(-1.3,.12,-5.0),40]],
		"socks":[[V(1.2,1.7,-7.6),V(3.1,1.7,-7.6),60],[V(1.0,1.7,-6.6),V(2.4,1.7,-6.3),70],[V(-1.0,1.7,-6.9),V(-2.9,1.8,-7.5),60]]}
	for g in a.slice(1):
		var i := 0; await secs(.1)
		for q in L[g]: await cam33(q[0],q[1],q[2],"s_%s%d%s" % [g,i,n]); i += 1
func free43(a) -> void:
	await calm(a[0],"clear"); var i := 1
	while i+7 < a.size()+0: var x = a.slice(i,i+6).map(func(s): return float(s)); await cam33(V(x[0],x[1],x[2]),V(x[3],x[4],x[5]),float(a[i+6]),str(a[i+7])); i += 8
# close43 <time> [weather]: the tower from where one can stand, and the watcher near
func close43(a) -> void:
	var w: String = a[1] if a.size() > 1 else "clear"; await calm(a[0],w); await secs(3.0); if w != "clear": root.get_node("Events").slow_changes_skipped.emit(); await secs(1.0)
	var n: String = "_%s_%s" % [a[0],w]; var i := 0; var W := V(-16,-55,-179)
	for q in [[V(-4.6,1.6,-7.6),V(-4.4,2.0,-4.2),75],[V(-6.2,1.6,-7.6),V(-5.0,3.2,-3.5),75],[V(-1.2,1.6,-8.2),V(.0,2.6,-6.0),75],[V(1.5,1.6,-8.0),V(3.2,1.8,-5.4),70],[V(2.6,1.6,-7.2),V(6.5,2.6,-1.5),75],[V(-3.0,1.7,-8.8),V(-3.2,1.6,-5.4),75],[W+V(.6,11.4,7.0),W+V(.1,10.6,0),36],[W+V(1.6,11.2,3.2),W+V(-.1,10.7,.3),36],[W+V(-6,6,15),W+V(0,4.8,0),48]]:
		await cam33(q[0],q[1],q[2],"cl%d%s" % [i,n]); i += 1
# notes43: a record during Prism Tabs. sit43: on both cushions, and the wizard there. boot43: the boots near
func notes43(_a) -> void:
	await calm("sunset","clear"); var T = root.get_node("Trips"); T.begin(T.all.filter(func(t): return str(t.id) == "prism_tabs")[0]); T._elapsed = 60.0; var r = N("RecordPlayer"); r._deck.interact(); await secs(5.0)
	var n = main.get_node("TripRoom/MusicNotes"); print("NOTES ", n.count(), " avg ", n._average)
	var k: Transform3D = r.global_transform.orthonormalized(); await cam33(k*V(.7,1.7,2.1),k*V(-.1,1.45,0),60,"no_horn"); await secs(8); print("NOTES ", n.count()); await cam33(V(.8,1.65,.2),V(-3.4,1.4,2.6),70,"no_room"); await cam33(k*V(.25,1.6,1.1),k*V(-.05,1.5,.1),50,"no_near"); await secs(2); await cam33(V(1.6,1.65,-1.6),V(-2.0,1.5,2.6),75,"no_far")
func sit43(_a) -> void:
	await sky("sunset","clear"); main.get_node("Hud").hide(); at(V(-1.3,.02,-1.2),30,-20); await secs(1.0); var c = N("Chessboard"); var g: Transform3D = c.global_transform.orthonormalized(); await cam33(g*V(1.2,1.1,.9),g*V(0,.1,0),55,"si_0"); await cam33(g*V(.5,.55,1.1),g*V(0,.08,.6),50,"si_1"); eye_back()
	for s in ["White","Black"]:
		c.get_node(s+"Seat/Use").interact(); await secs(2.4); eye_back(); await secs(.2); await snap("si_"+s); pl.get_node("Head").rotation.y += .9; pl.get_node("Head").rotation.x += .5; await secs(.4); await snap("si_"+s+"2")
		await cam33(g*V(1.5,1.0,.2),g*V(0,.3,0),60,"si_%s3" % s); eye_back(); pl.get_up(); await secs(1.8); print("STANDS ", pl.global_position)
func boot43(_a) -> void:
	await calm("day","clear"); var L := OmniLight3D.new(); root.add_child(L); L.global_position = V(-.7,1.1,-4.2); L.omni_range = 4; L.light_energy = 1.2
	await cam33(V(-1.0,.62,-4.25),V(-1.46,.14,-4.95),32,"bo_pair"); await cam33(V(-1.2,.45,-4.15),V(-1.46,.14,-4.95),32,"bo_side"); var i := 0; await secs(.1)
	L.global_position = V(.4,2.0,-3.6)
	for q in ["left_boot","spare_sock","third_boot"]:
		var m: Node3D = load("res://fishing/models/%s.tscn" % q).instantiate(); main.add_child(m); m.global_position = V(-.6,1.5,-4.2); await cam33(V(-.6+.55,1.4,-4.2+.35),V(-.6,1.34,-4.2),36,"bo_%d" % i); m.rotation.y = 2.2; await snap("bo_%db" % i); m.free(); i += 1
	await cam33(V(-4.2,.75,-1.0),V(-4.75,.08,-1.45),50,"bo_scroll")
# wave43 <time>: the wizard on the watchtower waving
func wave43(a) -> void:
	await calm(a[0],"clear"); var w = main.find_children("*","Watcher",true,false)[0] if main.find_children("*","Watcher",true,false) else main.get_node("Watcher"); root.get_node("Events").happened.emit(&"sight:watcher"); var W := V(-16,-55,-179)
	for i in 3: await secs(.5); await cam33(W+V(.6,11.4,7.0),W+V(.1,10.9,0),40,"wv_%d" % i)

extends "shot52.gd"
# The high shelf from close by, the mantel, the dome over the tub and the mirror for the tiny. SHOT=shot53 bash dev/snap.sh
func shelf53(a) -> void:
	await calm(a[0], "clear"); main.get_node("Hud").hide(); var i := 0
	for d in range(207, 303, 8): await cam33(P52(d,4.60,3.20), P52(d,5.4,3.07), 62, "sh_%02d" % i); i += 1
func rider53(a) -> void:
	await calm(a[0], "clear"); main.get_node("Hud").hide(); var i := 0
	for d in range(212, 300, 11): await cam33(P52(d,5.03,3.06), P52(d+9,5.22,3.06), 75, "rd_%02d" % i); i += 1
func mantel53(a) -> void:
	await calm(a[0], "clear"); main.get_node("Hud").hide(); await cam33(V(3.0,1.9,.3), V(5.0,1.6,0), 60, "ma_front"); await cam33(V(4.0,1.8,.7), V(4.6,1.58,0), 60, "ma_near"); await cam33(V(4.0,1.8,-1.5), V(4.7,1.6,-.8), 60, "ma_left"); await cam33(V(4.75,3.0,.001), V(4.75,1.58,0), 70, "ma_top"); await cam33(V(4.45,1.72,1.25), V(4.45,1.6,-1), 70, "ma_ride")

# dome53 <time> [weather] [r,g,b]: the dome over the tub, empty, with haze, full, and its cloud
func dome53(a) -> void:
	await sky(a[0], a[1] if a.size() > 1 else "clear"); await secs(1.5); root.get_node("Events").slow_changes_skipped.emit(); main.get_node("Hud").hide(); var t = N("HotTub"); var d = t.get_node("Dome"); var n: String = "_"+a[0]; var col := Color(.56,.90,.86)
	if a.size() > 2: var q: PackedStringArray = a[2].split(","); col = Color(float(q[0]),float(q[1]),float(q[2]))
	cam33(t.to_global(V(1.6,1.5,1.7)), t.to_global(V(.84,1.08,.84)), 40, ""); await secs(.4); await snap("do_ring"+n)
	d.perform(&"set", [true], false); cam33(V(-3.3,1.75,-6.2),V(-5.6,1.15,-7.4),66,""); await secs(.8); await snap("do_grow"+n); await secs(2.5); await snap("do_near"+n)
	var tubcam := func(tag: String) -> void:
		cam33(t.to_global(V(-.5,1.5,.6)), t.to_global(V(.8,1.35,-1.0)), 75, ""); await secs(.4); await snap("do_in"+tag+n)
	await tubcam.call("0")
	for i in 3: d.take_in(t.to_global(V(.3,1.7,-.4+.3*i)), .1, col); await secs(1.0)
	await secs(4.0); await tubcam.call("3"); cam33(V(-3.3,1.75,-6.2),V(-5.6,1.15,-7.4),66,""); await secs(.3); await snap("do_near3"+n)
	d.take_in(t.to_global(V(0,1.7,0)), 1.0, col); d._settle(); await secs(.5); await tubcam.call("9"); cam33(V(-3.3,1.75,-6.2),V(-5.6,1.15,-7.4),66,""); await secs(.3); await snap("do_near9"+n); cam33(V(-7.5,3.4,-12.5),V(-3.6,.4,-6.9),52,""); await secs(.3); await snap("do_out9"+n)
# cloud53 <time> [seconds between]: popped, from the tub and from outside
func cloud53(a) -> void:
	await sky(a[0], "clear"); await secs(1.5); root.get_node("Events").slow_changes_skipped.emit(); main.get_node("Hud").hide(); var t = N("HotTub"); var d = t.get_node("Dome"); d.perform(&"set", [true], false); await secs(2.0); d.take_in(t.to_global(V(0,1.7,0)), 1.0, Color(.77,.54,.84) if a.size() < 2 else Color(.56,.90,.86)); d._settle()
	var from: Vector3 = t.to_global(V(-.55,1.5,.68)); var at: Vector3 = t.to_global(V(1.6,.2,-2.0)); await cam33(from,at,78,"cl_00_"+a[0]); d.perform(&"set", [false], false); var last := 0.0; var k := 0
	for s in [.25,1.2,2.4,3.6,5.0,7.0,10.0,16.0,24.0]:
		while d._cloud._time < s: await process_frame
		k += 1; await cam33(from,at,78,"cl_%02d_%s" % [k,a[0]]); await cam33(V(-13,3.5,-10.5),V(-6.2,-1.5,-9.0),60,"co_%02d_%s" % [k,a[0]])
# folk53 <time>: everybody who lives on the shelf, from close by
func folk53(a) -> void:
	await calm(a[0], "clear"); main.get_node("Hud").hide(); var f = root.get_tree().get_first_node_in_group("shelf_folk") if false else get_first_node_in_group("shelf_folk")
	for m in f.get_children():
		var p: Vector3 = m.global_position; var d: Vector3 = -Vector3(p.x,0,p.z).normalized(); var s: Vector3 = d.cross(Vector3.UP); await cam33(p + d*.21 + s*.07 + Vector3(0,.075,0), p + Vector3(0,.034,0), 50, "fo_" + String(m.name).to_lower())
# train53 <time>: the same while the train passes, and how glad they are
func train53(a) -> void:
	await calm(a[0], "clear"); main.get_node("Hud").hide(); var f = get_first_node_in_group("shelf_folk"); var r = get_first_node_in_group("railway"); r.send(); var seen := {}
	while r.stretch != 3 and seen.size() < f.get_child_count():
		await process_frame
		for i in f.get_child_count():
			if not seen.has(i) and f.joy_of(i) > .95: seen[i] = 1; var p: Vector3 = f.get_child(i).global_position; var d: Vector3 = -Vector3(p.x,0,p.z).normalized(); cam33(p+d*.75+Vector3(0,.22,0), p, 45, ""); await secs(.12); await snap("tr_"+String(f.get_child(i).name).to_lower())
	print("GLAD ", seen.size(), " of ", f.get_child_count())

extends "shot53.gd"
# After the train ride: the hall of lost things, the cook's stand, leaning books, and the open sky of Star Tincture. SHOT=shot54 bash dev/snap.sh
func hall(k: int, at: Vector3) -> Vector3: # as Sub.put in make_train.py: x to the side, y up, z along the way from its middle
	var t = tr52(); var s: PackedVector3Array = t.stretches[k]; var m: float = (s.size()-1)*.01/2 + at.z; var p: Vector3 = load("res://props/railway/rail_car.gd").place_on(s, m); var d: Vector3 = load("res://props/railway/rail_car.gd").way_on(s, m, .03); return p + Vector3.UP.cross(d).normalized()*at.x + Vector3(0,at.y,0)
func lost54(_a) -> void:
	await calm("day", "clear"); main.get_node("Hud").hide(); var t = tr52(); t.process_mode = Node.PROCESS_MODE_DISABLED
	for n in t.find_children("*","Node3D",true,false): if "Below" in str(n.get_path()) or n.name.begins_with("Below"): n.show()
	print("HALL ", hall(5,V(0,0,0)))
	await cam33(hall(5,V(.06,.24,-.42)), hall(5,V(.31,.05,-.18)), 60, "lo_pile"); await cam33(hall(5,V(.10,.10,-.20)), hall(5,V(.32,.07,-.18)), 60, "lo_near"); await cam33(hall(5,V(-.20,.22,-.20)), hall(5,V(-.46,.235,-.20)), 75, "lo_keys")
	await cam33(hall(5,V(-.02,.22,.02)), hall(5,V(-.42,.08,.30)), 65, "lo_office"); await cam33(hall(5,V(.05,.16,.06)), hall(5,V(.44,.04,.26)), 65, "lo_chess"); await cam33(hall(5,V(0,.17,-.62)), hall(5,V(0,.12,.2)), 85, "lo_ride")
	await cam33(hall(5,V(.0,.17,.62)), hall(5,V(0,.15,-.2)), 85, "lo_back"); await cam33(hall(1,V(0,.17,-.60)), hall(1,V(0,.12,.2)), 85, "lo_cellar"); await cam33(hall(3,V(0,.17,-.60)), hall(3,V(0,.12,.2)), 85, "lo_grotto")
# stars54 <time> [amount]: the ceiling during Star Tincture, from four places
func stars54(a) -> void:
	await calm(a[0], "clear"); main.get_node("Hud").hide(); T.begin(by52("star_tincture")); T.skip_stage(); T._process(.01)
	await secs(3.0); var n: String = "_"+a[0]; print("COSMOS ", T.amount(&"cosmos"))
	await cam33(V(0,1.65,2.5), V(0,4.6,-1.5), 80, "st_up"+n); await cam33(V(-3.2,1.65,0), V(2.5,3.2,.6), 80, "st_east"+n); await cam33(V(3.2,1.65,-1), V(-3,3.4,0), 80, "st_west"+n); await cam33(V(-1,1.5,-3), V(1.6,3.6,3), 80, "st_south"+n)
func cook54(a) -> void:
	await calm(a[0], "clear"); main.get_node("Hud").hide(); var k := 277.5 + rad_to_deg(.15/5.3)
	await cam33(P52(k,4.75,3.18), P52(k+.4,5.3,3.10), 45, "ck_front"); await cam33(P52(k-2.5,4.9,3.22), P52(k+.6,5.3,3.08), 50, "ck_left"); await cam33(P52(k+.5,5.05,3.45), P52(k+.6,5.3,3.10), 50, "ck_top")
	await cam33(P52(214.6,4.8,3.12), P52(214.6,5.3,3.06), 45, "ck_naps"); await cam33(V(4.35,1.78,-.62), V(4.9,1.66,-.62), 45, "ck_mantel"); await cam33(V(4.35,1.78,-.2), V(4.9,1.66,-.7), 45, "ck_mantel2")
# build54 <time>: the same view while the night comes down
func build54(a) -> void:
	await calm(a[0], "clear"); main.get_node("Hud").hide(); T.begin(by52("star_tincture")); var k := 0
	for s in [.25,.45,.65,.85]:
		while T.amount(&"cosmos") < s: T._process(.25); await process_frame
		await secs(.2); await cam33(V(0,1.65,2.5), V(0,4.2,-1.5), 85, "bu_%d" % k); k += 1; print("COSMOS ", T.amount(&"cosmos"))
	T.skip_stage(); T._process(.01); await secs(1.0); E.sober_requested.emit(); await secs(4.0); await cam33(V(0,1.65,2.5), V(0,4.2,-1.5), 85, "bu_after")

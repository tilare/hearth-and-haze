extends "shot71.gd"
# Pictures for the readme with others in them: train84 <time>  chess84 <time>  SHOT=shot84 SIZE=1920x1080 bash dev/snap.sh; the others: rooms, evening, outside in shot42, stars54 in shot54, tiny52 in shot52
func P84(a: float, r: float, y: float) -> Vector3: a = deg_to_rad(a); return V(sin(a)*r, y, -cos(a)*r)
func unnamed() -> void:
	for g in stood: for l in g[0].find_children("*", "Label3D", true, false): l.transparency = 1.0; l.visibility_range_end = .001
func train84(a) -> void:
	await calm(a[0], "clear"); main.get_node("Hud").hide(); var o := outfits(); var t = N("Railway"); t.along = t._stop_at(); t._pause = 99; await secs(.3); var z: float = load("res://player/player.gd").TINY_SIZE; pl.global_position = V(0,.02,2)
	for i in 4: guest47("A", o[i%3], t.seats[i].eye.global_position-V(0,.144,0), t.seats[i].facing_yaw(), {"seat": t.seats[i], "walking": false, "size": z, "eyes": t.seats[i].eye.global_position, "pitch": -.05})
	unnamed(); await secs(1.5); var k := 0
	for q in [[5.6,262,4.3,3.35,256,5.1,3.0,45],[3.3,241,4.35,3.36,235,5.15,3.02,48],[5.3,259,4.55,3.25,250,5.2,3.02,52]]:
		t._is_called = false; t.stage = 1; t.stretch = 2; t.along = q[0]; t.speed = .34; t._behind = 0; await secs(1.0); await cam33(P84(q[1],q[2],q[3]), P84(q[4],q[5],q[6]), q[7], "tr84_%d" % k); k += 1
func chess84(a) -> void:
	await calm(a[0], "clear"); main.get_node("Hud").hide(); match71(GAME); var o := outfits(); on48("A", o[0], b._white, -.5); on48("B", o[1], b._black, -.5); guest47("C", o[2], b.global_transform*V(-1.0,0,-.7), b.global_rotation.y+PI*1.25, {"pitch": -.3}); unnamed(); await secs(1.8); var t: Transform3D = b.global_transform
	await cam33(t*V(2.1,1.45,.5), t*V(0,.75,0), 54, "ch84_0"); await cam33(t*V(2.3,1.3,-.4), t*V(-.1,.8,0), 54, "ch84_1"); await cam33(t*V(1.7,1.5,1.5), t*V(0,.75,-.1), 56, "ch84_2")

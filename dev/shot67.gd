extends "shot57.gd"
# Gestures and dances: SHOT=shot67 bash dev/snap.sh; the wheel is in shot66.gd
# dance67 <dance> <robe> [beats [from]]: eight pictures of a dance, evenly over so many beats
func dance67(a) -> void:
	await pre("day"); var f = walker(a[1], V(0,.02,.6), 25); var beats := float(a[2]) if a.size() > 2 else 2.0; var from := float(a[3]) if a.size() > 3 else 4.0
	var now := [from]; mo.dance = StringName(a[0]); mo.music = func(_q): return Vector2(now[0], 1.7)
	for i in 8:
		for k in 60: now[0] += (beats/8.0 if i else 0.0)/60.0; mo.advance(1.0/60.0); f.rotation.y = deg_to_rad(25) + mo.spin
		await cam33(V(0,1.35,-2.9), V(0,1.12,.6), 36, "d_%s_%s_%d" % [a[0],a[1],i])
# act67 <gesture> <robe> [view]: six pictures of a gesture; view back, side or front
func act67(a) -> void:
	await pre("day"); var f = walker(a[1], V(0,.02,.6), 0); var v: String = a[2] if a.size() > 2 else "front"; mo.fresh = true; mo.advance(.016); mo.look = Vector2(.3,-.1) if a[0] == "point" else Vector2.ZERO; mo.act(StringName(a[0])); var L: float = mo.GESTURES[StringName(a[0])]
	for i in 6:
		for k in int(L*60/6.6): mo.advance(1.0/60.0)
		await cam33({"front": V(-.7,1.4,-1.7), "back": V(.35,1.35,2.5), "side": V(1.6,1.2,1.7)}[v], V(0,1.25 if v == "front" else 1.0,.6), 42, "a_%s_%s_%s_%d" % [a[0],a[1],v,i])
# seat67 <dance> <robe>: four pictures of a dance on a chair
func seat67(a) -> void:
	await pre("day"); var f = walker(a[1], V(0,.02,.6), 0); mo.posture = 1; mo.seat_height = .5; mo.dance = StringName(a[0]); var b := MeshInstance3D.new(); b.mesh = BoxMesh.new(); b.mesh.size = V(.7,.5,.7); main.add_child(b); b.global_position = V(0,.27,.73)
	for i in 4:
		for k in 50: mo.advance(1.0/60.0)
		await cam33(V(-1.2,1.3,-1.6), V(0,.95,.5), 42, "q_%s_%s_%d" % [a[0],a[1],i])

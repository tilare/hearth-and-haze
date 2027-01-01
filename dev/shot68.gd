extends "shot67.gd"
# Applause: SHOT=shot68 bash dev/snap.sh
# clap68 <robe> <view> [held]: hands from close up through one clap; view front, side, top, whole, left or seat
func clap68(a) -> void:
	await pre("day"); walker(a[0], V(0,.02,.6), 0); var v: String = a[1]; mo.fresh = true; mo.advance(.016); 
	if a.size() > 2: var it = load("res://items/%s.tscn" % a[2]).instantiate(); main.add_child(it); mo.held.take(it); for k in 40: mo.advance(1.0/60.0)
	if v == "seat": mo.posture = 1; mo.seat_height = .5; var b := MeshInstance3D.new(); b.mesh = BoxMesh.new(); b.mesh.size = V(.7,.5,.7); main.add_child(b); b.global_position = V(0,.27,.73); for k in 60: mo.advance(1.0/60.0)
	mo.act(&"applaud")
	for k in 60: mo.advance(1.0/60.0)
	var beat := func() -> float: return mo._gesture_time * mo.CLAPS
	while fposmod(beat.call(), 1.0) < .95: mo.advance(1.0/240.0)
	for i in 6:
		await cam33({"front": V(-.25,1.3,-.55), "side": V(.95,1.25,.25), "top": V(.05,2.0,.05), "whole": V(-.7,1.4,-1.7), "left": V(1.1,1.2,-1.3), "seat": V(1.0,1.4,-1.3)}[v], V(0,1.15,.24) if v in ["front","side","top"] else V(0,1.2 if v == "whole" else .95,.6), 34, "c_%s_%s%s_%d" % [a[0],v,a[2] if a.size() > 2 else "",i])
		var to: float = beat.call() + 1.0/6.0
		while beat.call() < to: mo.advance(1.0/240.0)
# meet68: how well the palms meet when he claps, measured on the mesh: touching (more is better), sum of what sinks in, deepest, where
var ids := [[],[]]
func gaps(f) -> Array:
	var sk: Skeleton3D = f.skeleton; var now := []; for i in skn.get_bind_count(): now.append(sk.get_bone_global_pose(sk.find_bone(skn.get_bind_name(i)) if skn.get_bind_name(i) else skn.get_bind_bone(i)) * skn.get_bind_pose(i))
	var v := {}
	for side in 2:
		for i in ids[side]:
			var q := Vector3.ZERO; for k in per: if wei[i*per+k] > 0.0: q += (now[bon[i*per+k]] * pts[i]) * wei[i*per+k]
			v[i] = q
	var c := [{},{}]
	for side in 2:
		for i in ids[side]:
			var q: Vector3 = v[i]; var key := Vector2i(roundi(q.y/.009), roundi(q.z/.009)); var x: float = q.x
			if not c[side].has(key): c[side][key] = x
			else: c[side][key] = minf(c[side][key], x) if side == 0 else maxf(c[side][key], x)
	var touch := 0.0; var deep := 0.0; var worst := -1.0; var where := Vector2i.ZERO; var near := 1.0
	for key in c[0]:
		if not c[1].has(key): continue
		var g: float = c[1][key] - c[0][key]; near = minf(near, -g)
		touch += exp(-absf(g)/.005)
		if g > .003: deep += g - .003
		if g > worst: worst = g; where = key
	return [touch, deep, worst, Vector2(where)*.009]
var skn: Skin; var pts; var bon; var wei; var per := 4
func meet68(_a) -> void:
	await pre("day"); var f = walker("Panel", V(0,.02,.6), 0); await process_frame; var m: MeshInstance3D = f.find_child("Body", true, false); var sk: Skeleton3D = f.skeleton; var ar = m.mesh.surface_get_arrays(0); var bo = ar[Mesh.ARRAY_BONES]; var we = ar[Mesh.ARRAY_WEIGHTS]; var n: int = bo.size() / ar[Mesh.ARRAY_VERTEX].size(); var skin: Skin = m.skin
	skn = skin; pts = ar[Mesh.ARRAY_VERTEX]; bon = bo; wei = we; per = n
	var of := {}
	for i in skin.get_bind_count():
		var nm: String = skin.get_bind_name(i); if nm == "": nm = sk.get_bone_name(skin.get_bind_bone(i))
		for q in ["hand","Index","Middle","Ring","Little","Thumb"]:
			if nm.begins_with(q): of[i] = 0 if nm.ends_with(".l") else 1
	for i in ar[Mesh.ARRAY_VERTEX].size():
		for k in n:
			if we[i*n+k] > .5 and of.has(bo[i*n+k]): ids[of[bo[i*n+k]]].append(i)
	print("MEET points ", ids[0].size(), " ", ids[1].size())
	mo.fresh = true; mo.advance(.016); mo.act(&"applaud"); for k in 60: mo.advance(1.0/60.0)
	for q in [.0, .04, .5]: mo._gesture_time = (5.0+q)/mo.CLAPS; mo.advance(0.0); print("MEET %.2f of a clap: " % q, gaps(f))

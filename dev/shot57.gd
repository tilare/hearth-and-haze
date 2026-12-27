extends "shot56.gd"
# The slim wizard, stage 2: SHOT=shot57 SIZE=1000x1000 bash dev/snap.sh. near57 <time>: the places the user found fault with
func near57(a) -> void:
	await pre(a[0]); var f = fig(V(0,.02,.9), 0)
	await cam33(V(.1,1.05,.0), V(0,1.74,.9), 30, "n_under"); await cam33(V(-.75,1.25,.5), V(0,1.74,.9), 30, "n_under2"); await cam33(V(.2,1.2,1.7), V(0,1.7,.9), 32, "n_under3")
	await cam33(V(.25,.95,.0), V(0,.95,.9), 28, "n_belt"); await cam33(V(-.85,.95,.45), V(0,.95,.9), 28, "n_belt2")
	face(f, FACES["happy"]); await cam33(V(0,1.5,-.0), V(0,1.5,.9), 22, "n_grin"); await cam33(V(-.9,1.5,.6), V(0,1.5,.75), 22, "n_grin2"); await cam33(V(-.5,1.3,.2), V(0,1.48,.75), 22, "n_grin3")
	face(f, FACES["surprised"]); await cam33(V(-.6,1.5,.2), V(0,1.5,.75), 22, "n_oh"); await cam33(V(0,1.5,-.0), V(0,1.5,.9), 22, "n_oh2")
	face(f, {}); f.robe = &"Walk"; await cam33(V(.25,.95,.0), V(0,.95,.9), 28, "n_walk"); await cam33(V(-.6,.95,.2), V(0,.95,.9), 28, "n_walk2")
	f.robe = &"Night"; await cam33(V(-.9,.98,.75), V(0,.95,.75), 26, "n_night"); await cam33(V(0,.98,-.1), V(0,.95,.9), 26, "n_night2"); await cam33(V(-.5,1.7,.0), V(0,1.55,.9), 34, "n_ear"); await cam33(V(-.6,1.75,1.7), V(0,1.55,.9), 34, "n_ear2"); await cam33(V(.95,1.6,.7), V(0,1.55,.9), 30, "n_ear3")
	f.robe = &"Coat"; await cam33(V(-.5,1.7,.0), V(0,1.55,.9), 34, "n_coat"); await cam33(V(-.6,1.75,1.7), V(0,1.55,.9), 34, "n_coat2")
func mouth57(a) -> void:
	await pre(a[0]); var f = fig(V(0,.02,.9), 0); var i := 0
	for k in ["calm","happy","surprised","grumpy","stoned","sleepy"]: face(f, FACES[k]); await cam33(V(.05,1.42,-.05), V(0,1.5,.9), 24, "q_%d" % i); await cam33(V(-.55,1.45,.15), V(0,1.48,.72), 24, "r_%d" % i); i += 1
	face(f, {}); await cam33(V(-.22,.9,.2), V(-.11,.87,.75), 17, "q_pouch"); await cam33(V(.3,.9,.2), V(.12,.87,.75), 17, "q_flask"); await cam33(V(.1,1.3,.35), V(0,1.74,.9), 40, "q_hat"); await cam33(V(0,1.35,1.4), V(0,1.74,.9), 40, "q_hat2")
	f.robe = &"Walk"; await cam33(V(-.22,.9,.2), V(-.10,.87,.75), 17, "q_flask2"); await cam33(V(.3,.9,.2), V(.12,.87,.75), 17, "q_pouch2")
# move57 <robe> <what>: pictures of him in motion, one after another in even time; the camera goes along
var mo: Node
var act57 := ""
func walker(robe: String, p: Vector3, yaw: float):
	var f = fig(p, yaw, robe); mo = load("res://player/wizard/wizard_motion.gd").new(); mo.figure = f; f.add_child(mo); mo.restless = false; return f
func film(f, n: String, count: int, gap: int, each: Callable, view: Callable) -> void:
	var hy := []
	for i in count:
		for k in gap: each.call(1.0/60.0); mo.advance(1.0/60.0); hy.append(mo.bones.at[mo._trunk[0]].y)
		var c: Array = view.call(); await cam33(c[0], c[1], 42, "%s_%d" % [n,i])
	print("HIPS %s %.3f to %.3f" % [n, hy.min(), hy.max()])
func move57(a) -> void:
	await pre("day"); var robe: String = a[0]; var f = walker(robe, V(0,.02,0), 90); var tall := func(d: Vector3) -> Callable: return func(): return [f.global_position+V(0,1.1,0)+d, f.global_position+V(0,1.08,0)]
	var runs := {"walk": V(-2.1,0,0), "run": V(-3.5,0,0), "side": V(0,0,-1.8), "back": V(1.6,0,0), "sneak": V(-1.1,0,0)}
	for k in 10: mo.advance(1.0/60.0)
	for w in a.slice(1):
		if w in runs:
			f.global_position = V(1.8,.02,0) if w != "side" else V(0,.02,1.8); if w == "back": f.global_position = V(-1.8,.02,0)
			mo.fresh = true; mo.velocity = runs[w]; mo.crouch = 1.0 if w == "sneak" else 0.0
			for k in 50: f.global_position -= mo.velocity/60.0
			for k in 50: f.global_position += mo.velocity/60.0; mo.advance(1.0/60.0)
			await film(f, "%s_%s" % [w,robe], 8, 6 if w != "run" else 4, func(d): f.global_position += mo.velocity*d, tall.call(V(-.6,.1,-3.0) if w != "side" else V(-3.0,.1,-.6)))
			mo.velocity = V(0,0,0); mo.crouch = 0.0
		elif w in ["dance","talk","tipsy"]:
			f.global_position = V(0,.02,0); mo.fresh = true; mo.set(w, 1.0 if w != "dance" else &"cauldron"); if w == "tipsy": mo.velocity = V(0,0,1.4)
			await film(f, "%s_%s" % [w,robe], 8, 13, func(d): f.global_position += mo.velocity*d; if w == "talk": mo.talk = absf(sin(Time.get_ticks_msec()*.01)), tall.call(V(-2.6,.35,-.7))); mo.set(w, 0.0 if w != "dance" else &""); mo.velocity = V(0,0,0)
		elif w == "jump":
			f.global_position = V(1.2,.02,0); mo.fresh = true; mo.velocity = V(-2.1,3.3,0); mo.on_floor = false
			await film(f, "jump_"+robe, 10, 5, func(d): if not mo.on_floor: mo.velocity.y -= 9.8*d; f.global_position += mo.velocity*d; if f.global_position.y < .02: f.global_position.y = .02; mo.on_floor = true; mo.velocity = V(-2.1,0,0), tall.call(V(-.6,.1,-3.0)))
			mo.velocity = V(0,0,0)
		elif w in ["CHAIR","CROSSED","LYING"]:
			f.global_position = V(0,.02,0); mo.fresh = true; mo.advance(.016); mo.posture = {"CHAIR":1,"CROSSED":2,"LYING":3}[w]; mo.seat_height = .5 if w != "CROSSED" else .12
			var b := MeshInstance3D.new(); b.mesh = BoxMesh.new(); b.mesh.size = V(.7,mo.seat_height,.7) if w != "LYING" else V(2.2,.5,.7); main.add_child(b); b.global_position = V(.13 if w != "LYING" else 0.0,mo.seat_height*.5+.02,0)
			await film(f, "%s_%s" % [w,robe], 4, 18, func(_d): pass, tall.call(V(-.9,.3,-2.6))); for k in 60: mo.advance(1.0/60.0)
			await film(f, "%s_%s_x" % [w,robe], 1, 10, func(_d): pass, tall.call(V(-2.6,.3,-.6))); await film(f, "%s_%s_y" % [w,robe], 1, 10, func(_d): pass, tall.call(V(0,.3,-2.6))); await film(f, "%s_%s_z" % [w,robe], 1, 10, func(_d): pass, tall.call(V(2.2,.6,-1.4))); b.queue_free(); mo.posture = 0
		else:
			f.global_position = V(0,.02,0); mo.fresh = true; mo.act(StringName(w)); await film(f, "%s_%s" % [w,robe], 6, 22, func(_d): pass, tall.call(V(-2.4,.35,-.7)))
# peak57 <robe>: every gesture at its height, near; and the seats
func peak57(a) -> void:
	await pre("day"); var f = walker(a[0], V(0,.02,.9), 0); var n: String = a[0]
	for q in [["beard",1.2],["beard",1.9],["hat",1.1],["yawn",1.9],["heels",1.2],["wave",1.2],["bow",1.3],["laugh",1.6],["shrug",.8]]:
		mo.fresh = true; mo.act(StringName(q[0])); for k in int(q[1]*60): mo.advance(1.0/60.0)
		await cam33(V(-.35,1.35,-.95) if q[0] != "heels" else V(-1.0,1.35,2.3), V(0,1.36 if q[0] != "bow" else 1.1,.8), 46, "g_%s%d_%s" % [q[0],int(q[1]*10),n]); mo.act(&"nod"); for k in 90: mo.advance(1.0/60.0)
	mo.fresh = true; mo.act(&"look"); mo.advance(.016); await cam33(V(-.12,1.5,-.0), V(0,1.5,.9), 26, "g_calm_%s" % n)
	for p in [[1,.45],[2,.02],[3,.6]]:
		f.hide(); f.global_position = V(0,.02,.9); mo.seat_height = p[1]; mo.posture = p[0]; mo.fresh = true; for k in 150: mo.advance(1.0/60.0)
		var b := MeshInstance3D.new(); b.mesh = BoxMesh.new(); b.mesh.size = V(.7,p[1],.4) if p[0] < 3 else V(.7,p[1],2.4); main.add_child(b); b.global_position = V(0,p[1]*.5+.02,.92); f.show()
		await cam33(V(0,1.0,-.9), V(0,.6,.75), 46, "i_%d_%s" % [p[0],n]); await cam33(V(-1.1,1.15,-1.3), V(0,.75,.7), 46, "g_%d_%s" % [p[0],n]); await cam33(V(1.4,1.15,.6), V(0,.75,.75), 46, "h_%d_%s" % [p[0],n]); b.queue_free()
# back57 <robe>: behind and before him while he walks and hurries, near the legs
func back57(a) -> void:
	await pre("day"); var f = walker(a[0], V(0,.02,.9), 0); f.global_position.z = 3.0
	for g in [["w",2.1],["r",3.5]]:
		f.global_position = V(-.6,.02,4.2); mo.fresh = true; mo.velocity = V(0,0,-(g[1] as float)); for k in 60: f.global_position += mo.velocity/60.0; mo.advance(1.0/60.0)
		for i in 5:
			for k in (5 if g[0] == "r" else 7): f.global_position += mo.velocity/60.0; mo.advance(1.0/60.0)
			var o: Vector3 = f.global_position
			await cam33(o+V(-.5,.9,1.6), o+V(0,.55,0), 40, "b_%s%d_%s" % [g[0],i,a[0]]); await cam33(o+V(.6,.9,-1.6), o+V(0,.55,0), 40, "c_%s%d_%s" % [g[0],i,a[0]])

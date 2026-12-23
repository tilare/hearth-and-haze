extends "build25.gd"
# The wingback armchair, the cloth hammock, and larger letters for the revelations.
func _initialize() -> void:
	for f in DirAccess.get_files_at("res://materials"):
		if f.ends_with(".tres"): M[f.get_basename()] = load("res://materials/" + f)
	for step in ["chair26","hammock26","thought26"]:
		if step in OS.get_cmdline_user_args(): call(step)
	print("BUILD26 DONE"); quit()

func sp(x: float, e: float) -> float: return signf(x) * pow(absf(x), e)
# A closed shape from rings: f.call(u, v) with u from end to end and v around. mat is a name or a Callable(u, v).
func solid26(k, mat, nu: int, nv: int, f: Callable, caps := true) -> void:
	var pts := []; var vol := 0.0
	for i in nu + 1:
		for j in nv: pts.append(k.at * (f.call(float(i)/nu, float(j)/nv) as Vector3))
	var tris := []
	for i in nu:
		for j in nv:
			var a := i*nv+j; var b := i*nv+(j+1)%nv; var m = mat if mat is String else mat.call((i+.5)/nu, (j+.5)/nv)
			tris.append([m,pts[a],pts[a+nv],pts[b]]); tris.append([m,pts[b],pts[a+nv],pts[b+nv]])
	if caps:
		for e in [0,1]:
			var mid := Vector3.ZERO; var m = mat if mat is String else mat.call(float(e), 0.0)
			for j in nv: mid += pts[e*nu*nv+j] / nv
			for j in nv:
				var a: Vector3 = pts[e*nu*nv+j]; var b: Vector3 = pts[e*nu*nv+(j+1)%nv]
				tris.append([m,mid,a,b] if e == 0 else [m,mid,b,a])
	for t in tris: vol += (t[1] as Vector3).dot((t[2] as Vector3).cross(t[3]))
	for t in tris:
		var q := [t[1],t[2],t[3]] if vol < 0 else [t[1],t[3],t[2]]; var n: Vector3 = -(q[1]-q[0]).cross(q[2]-q[0])
		if n.length() < 1e-9: continue
		var d: Array = k.slot(t[0])
		for p in q: d[2].append(d[0].size()); d[0].append(p); d[1].append(n.normalized())
# A pillow: a box whose corners have been slept on. e near 1 is a ball, near 0 a box.
func soft(k, mat, size: Vector3, pos := Vector3.ZERO, rot := Vector3.ZERO, e := .35, ey := .6, nu := 12, nv := 28) -> void:
	var t: Transform3D = k.xf(pos, rot)
	solid26(k, mat, nu, nv, func(u, v):
		var la: float = (u-.5)*PI; var lo: float = v*TAU
		return t * (V(sp(cos(la),ey)*sp(cos(lo),e), sp(sin(la),ey), sp(cos(la),ey)*sp(sin(lo),e)) * size*.5), false)
func piping(k, mat: String, size: Vector2, r: float, pos: Vector3, rot := Vector3.ZERO, e := .35) -> void:
	var t: Transform3D = k.xf(pos, rot); var p := []
	for i in 33: var a := i*TAU/32; p.append(t * V(sp(cos(a),e)*size.x*.5, 0, sp(sin(a),e)*size.y*.5))
	k.rope(mat, p, r, 5)

func chair26() -> void:
	var r := edit("props/armchair.tscn"); var v: Node = r.get_node("Visual"); var cu: Node = v.get_node("Cushion")
	for c in v.get_children(): if c.name != "Cushion" and c.name != "TripFace": c.free()
	for c in cu.get_children(): c.free()
	var k = kit()
	# legs, turned in front, raked behind
	for s in [-1,1]:
		k.rod("wood_dark", V(s*.385,.125,.36), V(s*.385,.055,.36), .042, .026, 10); k.ball("wood_dark", .040, V(s*.385,.105,.36), V(1,.7,1), 10, 6); k.cyl("brass", .030, .030, V(s*.385,.030,.36), Vector3.ZERO, .027, 10); k.ball("brass", .021, V(s*.385,.018,.36), V(1,.85,1), 8, 5)
		k.rod("wood_dark", V(s*.35,.14,-.33), V(s*.385,0,-.42), .040, .026, 8)
	soft(k, "wood_dark", V(.94,.075,.86), V(0,.150,-.01), Vector3.ZERO, .16, .3, 6)
	soft(k, "plum_dark", V(.93,.24,.86), V(0,.270,-.01), Vector3.ZERO, .16, .3, 8); piping(k, "amber", Vector2(.945,.875), .007, V(0,.186,-.01), Vector3.ZERO, .16)
	# back: the front is buttoned, the top rises to a crest
	var bk := Transform3D(Basis(V(1,0,0), deg_to_rad(-8)), V(0,.78,-.38)); k.to(bk)
	var top := func(x: float) -> float: return .385 + .115*pow(cos(clampf(x,-1,1)*PI*.5),.8)
	var wide := func(h: float) -> float: return .375 + .035*sin(h*PI*.9)
	var tuft := func(x: float, y: float) -> float:
		var a: float = (x/.115 + y/.125)*.5; var b: float = (x/.115 - y/.125)*.5; return sqrt(absf(sin(a*PI)*sin(b*PI)))
	solid26(k, "plum", 40, 88, func(u, w):
		var front: bool = w < .7; var x: float = (w/.7*2-1) if front else (1-(w-.7)/.3*2); var h: float = u; var y: float = lerpf(-.40, top.call(x), h); var px: float = x*wide.call(h)
		var edge: float = pow(maxf(1-pow(absf(x),5),0),.5) * pow(maxf(1-pow(absf(h*2-1),9),0),.5)
		var puff: float = tuft.call(px,y-.02) * smoothstep(0.0,.18,1-absf(x)) * smoothstep(.0,.10,1-h) * smoothstep(.12,.30,h)
		return V(px, y, (.040+.034*puff+.012*edge)*edge+.0 if front else -.075*edge))
	for i in range(-4,5):
		for j in range(-3,5):
			if (i+j)%2 != 0: continue
			var p := V(i*.115, j*.125+.02, .046)
			if absf(p.x) < .31 and p.y > -.16 and p.y < top.call(p.x/.40)-.07: k.ball("brass", .0115, p, V(1,1,.6), 8, 5)
	var rim := []
	for i in 25: var x := i/12.0-1; rim.append(V(x*.985*wide.call(1.0), top.call(x)+.002, -.010))
	k.rope("amber", rim, .008, 5); k.to(Transform3D.IDENTITY)
	for s in [-1.0,1.0]:
		# wing: comes forward beside the head and sweeps down into the arm
		var fwd := func(h: float) -> float: return lerpf(-.26, -.015, pow(sin(clampf(h*.82+.12,0,1)*PI),.7)) 
		var wing := func(h: float, w: float) -> Vector3:
			var y: float = lerpf(.60,1.215,h); var back: float = -.42-.075*(h-.3); var z0: float = fwd.call(h); var a: float = w*TAU; var mid: float = (z0+back)*.5; var half: float = (z0-back)*.5
			var z: float = mid+half*sp(cos(a),.55); var shut: float = pow(maxf(1-pow(absf(h*2-1),10),0),.5); var on: float = clampf((z-back)/.42,0,1)
			return V(s*(.402+.045*on*on+.036*sp(sin(a),.8)*(.25+.75*shut)), y-(1-shut)*.0, z)
		solid26(k, "plum", 16, 26, wing)
		var seam := []
		for i in 13: seam.append(wing.call(i/12.0,.0)+V(0,0,.003))
		k.rope("amber", seam, .007, 5)
		# arm: a padded side with a fat roll on top, a little wider at the front
		soft(k, "plum", V(.125,.44,.80), V(s*.450,.420,.005), Vector3.ZERO, .22, .35, 10, 28)
		solid26(k, "plum", 14, 20, func(u, w):
			var a: float = w*TAU; var z: float = lerpf(-.36,.425,u); var rr: float = .098+.012*u-.006*sin(u*PI); return V(s*(.452+.022*u*u)+cos(a)*rr, .655+.012*u+sin(a)*rr*.96, z))
		var fc := V(s*.474,.667,.428)
		k.cyl("plum_dark", .100, .014, fc, V(90,0,0), .094, 20); k.ring("amber", .098, .112, fc-V(0,0,.004), V(90,0,0), 22, 5); k.ring("plum", .040, .062, fc+V(0,0,.008), V(90,0,0), 16, 5); k.ball("brass", .020, fc+V(0,0,.012), V(1,1,.6), 10, 6)
		for i in 12: var a := i*TAU/12; k.ball("brass", .0075, fc+V(cos(a)*.081,sin(a)*.081,.009), V(1,1,.6), 6, 4)
		for i in 7: k.ball("brass", .0085, V(s*.452,.555-i*.053,.408), V(1,1,.6), 6, 4)
	node(v, k, "Frame")
	# the seat cushion, which keeps a dent
	k = kit(); soft(k, "plum", V(.745,.175,.78), V(0,.082,.02), Vector3.ZERO, .22, .5, 12, 36); piping(k, "amber", Vector2(.745,.78), .0075, V(0,.105,.02), Vector3.ZERO, .22); piping(k, "amber", Vector2(.745,.78), .0075, V(0,.058,.02), Vector3.ZERO, .22)
	node(cu, k, "Model")
	# a pillow with a star, and a knitted throw over one arm
	k = kit(); var pt := Transform3D(Basis.from_euler(V(-22,8,11)*PI/180), V(.17,.655,-.150)); k.to(pt)
	solid26(k, "amber", 14, 32, func(u, w):
		var a: float = w*TAU; var q: float = u*2.0-1.0; var rr: float = sqrt(maxf(1-q*q,0)); var pinch: float = 1.0+.10*pow(absf(sin(a*2)),3)*rr; return V(sp(cos(a),.42)*sp(rr,.35)*.158*pinch, sp(sin(a),.42)*sp(rr,.35)*.158*pinch, signf(q)*(1-pow(rr,3))*.0+q*.062), false)
	k.star("plum_dark", .062, .0655, Vector2.ZERO, 5); k.star("cream", .044, .0675, Vector2.ZERO, 5)
	for q in [V(-.155,-.155,0),V(.155,-.155,0),V(-.155,.155,0),V(.155,.155,0)]: k.ball("cream", .013, q); k.cyl("cream", .016, .040, q*1.12, V(0,0,rad_to_deg(atan2(q.y,q.x))+90), .006, 7)
	k.to(Transform3D.IDENTITY)
	var path := func(t: float) -> Vector2: # down the inside, over the roll, down the outside
		var c := Vector2(-.457,.659); var rr := .114
		if t < .14: return c+Vector2(rr,-.10*(1-t/.14))
		if t < .52: var a := (t-.14)/.38*PI; return c+Vector2(cos(a)*rr,sin(a)*rr)
		return c+Vector2(-rr-.012*sin((t-.52)*6),-(t-.52)/.48*.36)
	solid26(k, func(u, w): return "cream" if int(u*26)%7 in [2,4] else ("amber" if int(u*26)%7 == 3 else "blanket"), 52, 26, func(u, w):
		var front: bool = w < .5; var x: float = (w*4-1) if front else (3-w*4); var p: Vector2 = path.call(u); var p2: Vector2 = path.call(minf(u+.01,1)); var p1: Vector2 = path.call(maxf(u-.01,0)); var n := (p2-p1).orthogonal().normalized(); if n.dot(p-Vector2(-.457,.60)) < 0: n = -n
		p += n*((.012+.005*sin(x*9+u*4)+.003*sin(u*150)) if front else -.004); return V(p.x, p.y, .10+x*(.165+.010*sin(u*8))+.02*sin(u*3)))
	for i in 13:
		var z := .10+.02*sin(3.0)+(i/6.0-1)*.165; var p: Vector2 = path.call(1.0); k.rod("cream", V(p.x-.005,p.y+.004,z), V(p.x-.004+.004*(i%3),p.y-.052-.008*(i%2),z+.004*((i*7)%3-1)), .0055, .0035, 5)
	node(v, k, "Comforts")
	# the vision about it
	var s := edit("visions/scenes/just_a_chair.tscn"); var ch: Node = s.get_node("Turning/Chair"); for c in ch.get_children(): c.free()
	for n in ["Frame","Comforts"]: add(ch, v.get_node(n).duplicate(), n)
	add(ch, cu.get_node("Model").duplicate(), "Cushion", cu.position); save(s, "visions/scenes/just_a_chair.tscn"); save(r, "props/armchair.tscn")

func hammock26() -> void:
	var r := edit("props/hammock.tscn"); var v: Node = r.get_node("Visual"); var sl: Node = v.get_node("Sling")
	for c in v.get_children(): if c.name != "Sling": c.free()
	for c in sl.get_children(): if c.name != "Eye": c.free()
	# one bent beam from hook to hook, on two feet
	var k = kit(); var arc := func(t: float) -> Vector3: var x := (t*2-1); return V(x*1.36+.05*sp(x,6), .135+1.27*pow(absf(x),2.6), 0)
	solid26(k, func(_u, w): return "wood_light" if w > .20 and w < .30 else "wood", 44, 12, func(u, w):
		var p: Vector3 = arc.call(u); var d: Vector3 = (arc.call(minf(u+.01,1))-arc.call(maxf(u-.01,0))).normalized(); var n := V(-d.y,d.x,0); var a: float = w*TAU; var thin: float = 1-.35*pow(absf(u*2-1),3)
		return p+n*sp(sin(a),.4)*.048*thin+V(0,0,1)*sp(cos(a),.4)*.050*thin)
	for s in [-1.0,1.0]:
		solid26(k, "wood_dark", 20, 10, func(u, w):
			var z: float = (u*2-1)*.50; var a: float = w*TAU; return V(s*.62+sp(cos(a),.45)*.052, .050+.028*(1-pow(absf(z)/.5,2))+sp(sin(a),.45)*(.030+.018*(1-absf(z)/.5)), z))
		for z in [-.46,.46]: k.ball("wood_dark", .040, V(s*.62,.035,z), V(1.35,.85,1), 10, 6)
		for z in [-.056,.056]: k.ball("brass", .014, V(s*.62,.17,z), V(1,1,.5), 8, 5)
		for x in [.86,1.12]:
			var t: float = (s*x/1.36+1)*.5; var p: Vector3 = arc.call(t); var ang: float = rad_to_deg(atan2((arc.call(t+.01)-arc.call(t-.01)).y, (arc.call(t+.01)-arc.call(t-.01)).x)); k.ring("rope", .038, .062, p, V(0,0,ang+90), 14, 5, V(1,1.6,1))
		var e: Vector3 = arc.call((s+1)*.5); k.ball("wood_dark", .050, e, V(.9,1,.9), 10, 6); k.ball("brass", .020, e+V(s*.02,.052,0), Vector3.ONE, 8, 5)
	node(v, k, "Stand")
	# everything below hangs from the hooks and swings with them
	k = kit(); var L := 1.0; var half := func(x: float) -> float: return .365+.055*cos(x*PI*.5)
	var sag := func(x: float) -> float: return -.80+.44*pow(absf(x),2.0)
	var cloth := func(x: float, z: float) -> Vector3: # z from -1 to 1
		var w: float = half.call(x); return V(x*L, sag.call(x)+.13*z*z*(1-.45*x*x)+.006*sin(x*17+z*5)*(1-x*x), z*w*(1-.06*z*z))
	for s in [-1.0,1.0]:
		var hook := V(s*1.31,.0,0); k.ring("brass", .022, .034, hook, V(90,0,0), 14, 5)
		k.rod("wood", V(s*1.015,-.35,-.40), V(s*1.015,-.35,.40), .021, -1.0, 8)
		for z in [-.41,.41]: k.ball("wood_dark", .030, V(s*1.015,-.35,z), Vector3.ONE, 8, 5)
		for i in 9:
			var z := (i/4.0-1)*.34; var a := hook+V(-s*.03,0,z*.05); var b := V(s*1.015,-.335,z); k.rope("cream", [a, a.lerp(b,.5)+V(0,-.012,0), b], .0055, 5); k.ball("cream", .011, b+V(0,-.004,0), Vector3.ONE, 6, 4)
			k.rod("cream", b, cloth.call(s*.985,z/.40), .0055)
		k.ball("rope", .024, hook+V(-s*.05,-.012,0), V(1.4,.9,.9), 8, 5)
	var stripes := ["plum","plum","amber","lilac","lilac","lilac","cream"]
	solid26(k, func(u, w): return stripes[int(absf(u*2-1)*26)%7], 104, 36, func(u, w):
		var front: bool = w < .5; var z: float = (w*4-1) if front else (3-w*4); return cloth.call(u*2-1, z)+V(0,.007 if front else -.009,0))
	for s in [-1.0,1.0]:
		var hem := []
		for i in 41: hem.append(cloth.call(i/20.0-1,s)+V(0,.0,s*.002))
		k.rope("cream", hem, .010, 5)
		# knotted fringe: two threads from neighboring knots meet lower down
		for i in 33:
			var x := (i/16.0-1)*.95; var a: Vector3 = cloth.call(x,s); var m := a+V(.030,-.062,s*.010); var x2 := x+.0594
			k.rod("cream", a, m, .0035, -1.0, 4)
			if i < 32: k.rod("cream", cloth.call(x2,s), m, .0035, -1.0, 4)
			k.ball("cream", .0085, m, Vector3.ONE, 6, 4); k.rod("cream", m, m+V(.003*((i*5)%3-1),-.052,s*.004), .0065, .0035, 5)
	# pillow
	var pp := Transform3D(Basis(V(0,0,1),deg_to_rad(32)), V(.77,-.425,0)); k.to(pp)
	solid26(k, func(u, w): return "cream", 14, 32, func(u, w):
		var a: float = w*TAU; var q: float = u*2-1; var rr: float = sqrt(maxf(1-q*q,0)); return V(sp(cos(a),.45)*sp(rr,.4)*.165, q*.075, sp(sin(a),.45)*sp(rr,.4)*.27), false)
	piping(k, "amber", Vector2(.335,.545), .007, Vector3.ZERO, Vector3.ZERO, .45)
	k.to(pp*Transform3D(Basis(V(1,0,0),-PI/2)*Basis(V(0,0,1),PI/2), V(0,.0,0))); k.to(Transform3D.IDENTITY)
	# a throw across the foot, following the cloth and hanging over the sides
	solid26(k, func(u, w): return ["blanket","blanket","blanket","amber","cream","amber","blanket","blanket"][int((w*2 if w < .5 else 2-w*2)*16)%8], 40, 40, func(u, w):
		var front: bool = w < .5; var x: float = -.84+.34*((w*2) if front else (2-w*2))+.012*sin(u*9); var z: float = (u*2-1)*1.32; var c: Vector3
		if absf(z) <= 1: c = cloth.call(x,z)
		else: c = cloth.call(x,signf(z))+V(0,-(absf(z)-1)*.42,signf(z)*(.022+.012*sin(x*30)))
		var o: float = (.028+.006*sin(x*40+u*8)) if front else .010
		return c+V(0,o*(1.0 if absf(z) < 1 else .3),signf(z)*o*(0.0 if absf(z) < 1 else 1.0)))
	node(sl, k, "Model")
	var b: Node = r.get_node("Body"); for n in ["Shape2","Shape3"]: var bx := BoxShape3D.new(); bx.size = V(.16,1.5,.30); b.get_node(n).shape = bx; b.get_node(n).position.x = signf(b.get_node(n).position.x)*1.24
	save(r, "props/hammock.tscn")

func thought26() -> void:
	var p := edit("player/player.tscn"); var l: Label = p.get_node("%Thought"); var f := FontVariation.new(); f.base_font = load("res://assets/fonts/im_fell_english/IMFellEnglish-Regular.ttf"); f.variation_embolden = .55; f.spacing_glyph = 1
	l.anchor_left = .19; l.anchor_right = .81; l.anchor_top = .54; l.anchor_bottom = .82
	l.add_theme_font_override("font", f); l.add_theme_font_size_override("font_size", 48); l.add_theme_color_override("font_color", Color(1,.97,.90)); l.add_theme_constant_override("shadow_outline_size", 0); l.remove_theme_color_override("font_shadow_color"); l.add_theme_constant_override("line_spacing", 4)
	l.add_theme_constant_override("outline_size", 16); l.add_theme_color_override("font_outline_color", Color(.03,.015,.06,.9)); save(p, "player/player.tscn")

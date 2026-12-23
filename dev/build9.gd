extends "build9_valley.gd"
# Stage 9, part 1: furnishings, daylight, balcony. The valley is in build9_valley.gd.
const STEPS9 := ["mats9","furnish9","candles9","valley9","pines9"]
const COVERS := ["plum","leather","plum_dark","slate","amber","red_cap","lilac","clay","leaf","wood_dark","pine"]
func _initialize() -> void:
	for f in DirAccess.get_files_at("res://materials"):
		if f.ends_with(".tres"): M[f.get_basename()] = load("res://materials/" + f)
	rng.seed = 99
	var only := OS.get_cmdline_user_args()
	for step in STEPS9:
		if only.is_empty() or step in only: call(step)
	print("BUILD9 DONE"); quit()
func mats9() -> void:
	mat("cobweb", "b9b2bd", 1.0); mat("rope", "a08a63"); mat("soot", "2a2228", 1.0); mat("copper", "b5683f", .4, .7); mat("blanket", "7d3f4e"); mat("sage", "8a9a72"); mat("lavender", "8f78b5"); mat("canvas", "4a3b45")
	mat("field_wheat", "b89d55"); mat("field_green", "6c8a55"); mat("field_soil", "7a5c4c"); mat("road", "9a8a78"); mat("meadow", "56705a"); mat("balloon_glow", "b5483f", .9, 0, "ff9a4a", 0.0); mat("balloon_cream", "e2cfa4")
	mat("tree_green", "5f7f52"); mat("tree_gold", "8f8a52"); mat("tree_rust", "8a6a50")
# The frame of a place on the wall: degrees clockwise from north, +Z points into the room.
func wall(deg: float, y := 0.0, r := 5.44) -> Transform3D:
	var a := deg_to_rad(deg); var out := V(sin(a),0,-cos(a))
	return Transform3D(Basis(V(0,1,0).cross(-out), V(0,1,0), -out), out*r + V(0,y,0))
func label(p: Node, text: String, t: Transform3D, px: float, color := "3a2620") -> void:
	var l := Label3D.new(); l.text = text; l.font = load(FELL + "IMFellEnglish-Regular.ttf"); l.font_size = 64; l.pixel_size = px/64.0; l.modulate = Color(color); l.outline_size = 0; l.shaded = true; l.double_sided = false; l.line_spacing = -14
	add(p, l, "Text"); l.transform = t
func solid(p: Node, name: String, size: Vector3, t: Transform3D) -> void:
	var b := StaticBody3D.new(); b.collision_mask = 0; add(p, b, name); b.transform = t; shape(b, size, Vector3.ZERO)
func books(k, x0: float, x1: float, tall := .26) -> void:
	var x := x0
	while x < x1 - .03:
		var w := rng.randf_range(.028,.062); var h := tall*rng.randf_range(.72,1.08); var d := rng.randf_range(.15,.19); var c: String = pick(COVERS)
		if x + w > x1: break
		var lean := 9.0 if x + w > x1 - .07 else 0.0; var cx := x + w/2 + (.02 if lean else 0.0)
		k.box(c, V(w-.004,h,d), V(cx,h/2,0), V(0,rng.randf_range(-2,2),lean))
		if rng.randf() < .6: k.box("brass" if c != "amber" else "plum_dark", V(w-.002,.012,.004), V(cx-(.03 if lean else 0.0),h*.78,d/2), V(0,0,lean))
		x += w
func pile(k, p: Vector3, n: int, big := .24) -> float:
	var y := p.y
	for i in n:
		var h := rng.randf_range(.03,.058); var w := big*rng.randf_range(.78,1.0); var r := V(0,rng.randf_range(-28,28),0)
		k.box(pick(COVERS), V(w,h,w*.74), V(p.x,y+h/2,p.z), r)
		k.box("cream", V(w*.97,h*.66,w*.745), V(p.x,y+h/2,p.z)+Basis.from_euler(r*PI/180)*V(w*.018,0,w*.01), r); y += h
	return y
func jar(k, p: Vector3, r: float, h: float, stuff: String) -> void:
	k.cyl(stuff, r, h, p+V(0,h/2,0), Vector3.ZERO, r*.96); k.cyl(stuff, r*.96, r*.4, p+V(0,h+r*.2,0), Vector3.ZERO, r*.62); k.cyl("rope", r*.70, r*.16, p+V(0,h+r*.44,0)); k.cyl("wood_light", r*.60, r*.5, p+V(0,h+r*.70,0), Vector3.ZERO, r*.68, 8)
	k.box("paper", V(r*1.1,h*.42,.004), p+V(0,h*.48,r*.985))
func candle9(k, p: Vector3, h: float, r := .022) -> void:
	k.cyl("wax", r*1.35, .012, p+V(0,.006,0)); k.cyl("wax", r, h, p+V(0,h/2,0), Vector3.ZERO, r*.9, 8); k.ball("flame_core", r*.62, p+V(0,h+r,0), V(1,1.9,1), 6, 4)
func vine(k, p: Vector3, l: float, sx := 0.0) -> void:
	var a := p
	for i in int(l/.07):
		var b := a + V(sx*.02+rng.randf_range(-.02,.02),-.07,rng.randf_range(-.004,.012)); k.rod("leaf", a, b, .004, -1.0, 4)
		k.ball(pick(["leaf","sage","leaf"]), .026, b+V(rng.randf_range(-.03,.03),0,.012), V(1.1,.35,.8), 5, 3, V(rng.randf_range(-40,40),rng.randf_range(0,180),rng.randf_range(-40,40))); a = b
func potted(k, p: Vector3, r: float) -> void:
	k.cyl("clay", r*.72, r*1.5, p+V(0,r*.75,0), Vector3.ZERO, r, 9); k.cyl("clay", r*1.12, r*.34, p+V(0,r*1.45,0), Vector3.ZERO, r*1.12, 9); k.cyl("ink", r*.95, .01, p+V(0,r*1.63,0))
	for i in 7:
		var g := i*TAU/7; k.ball(pick(["leaf","sage"]), r*.55, p+V(cos(g)*r*.62,r*1.95+rng.randf()*r*.5,sin(g)*r*.62), V(1,.62,1), 6, 4)
func bunch(k, p: Vector3, l: float, m: String) -> void:
	k.cyl("rope", .017, .025, p+V(0,-.01,0))
	for i in 7:
		var g := i*TAU/7+.3; var e := p+V(cos(g)*l*.24,-l*rng.randf_range(.8,1.05),sin(g)*l*.24); k.rod("sage", p, e, .005, .003, 4)
		k.ball(m, l*.11, e, V(.8,1.7,.8), 5, 4); k.ball(m, l*.085, p.lerp(e,.70), V(.8,1.6,.8), 5, 3)
func swaying(p: Node, name: String, at: Vector3, length: float, light: float, build: Callable) -> void:
	var s := Node3D.new(); s.set_script(script_of("room/sway.gd")); add(p, s, name, at); s.set("length", length); s.set("lightness", light)
	var k = kit(); build.call(k); node(s, k, "Model")

func furnish9() -> void:
	var root := Node3D.new(); root.name = "Furnishings"
	gallery(root); walls9(root); ceiling9(root); floor9(root); daylight9(root)
	save(root, "room/furnishings.tscn")
	var p := "res://room/tower_room.tscn"; var s := FileAccess.get_file_as_string(p)
	if not s.contains("furnishings.tscn"):
		s = s.insert(s.find("[ext_resource"), '[ext_resource type="PackedScene" path="res://room/furnishings.tscn" id="90_furn"]\n')
		s += '\n[node name="Furnishings" parent="." instance=ExtResource("90_furn")]\n'
		write(p, s)

func gallery(root: Node) -> void:
	var g: Node = add(root, Node3D.new(), "HighShelf")
	for q in 6:
		var k = kit(); k.to(wall(217.5+15*q, 2.92, 5.30))
		k.box("wood", V(1.40,.045,.30), V(0,-.022,0)); k.box("wood_light", V(1.375,.03,.012), V(0,-.026,.153))
		for x in [-.52,.52]:
			k.box("wood_dark", V(.045,.30,.045), V(x,-.19,-.125)); k.box("wood_dark", V(.040,.045,.27), V(x,-.065,-.01)); k.rod("wood_dark", V(x,-.30,-.11), V(x,-.075,.10), .018)
		match q:
			0:
				books(k,-.66,.02); k.ball("orb_sea",.115,V(.26,.20,.01),Vector3.ONE,12,8); k.ring("brass",.120,.132,V(.26,.20,.01),V(0,0,72),18,4); k.cyl("wood_dark",.07,.03,V(.26,.015,.01)); k.cyl("brass",.012,.08,V(.26,.05,.01)); pile(k,V(.53,0,0),3,.22)
			1:
				potted(k,V(-.50,0,.02),.085); vine(k,V(-.42,.14,.12),.62,1); vine(k,V(-.55,.13,.13),.40,-1); vine(k,V(-.48,.13,.14),.85); books(k,-.33,.34,.28); jar(k,V(.46,0,.02),.062,.15,"fungus_violet"); jar(k,V(.60,0,-.02),.05,.20,"amber")
			2:
				books(k,-.66,-.30); k.box("wood_light",V(.30,.19,.21),V(-.08,.095,0),V(0,6,0)); k.box("wood_dark",V(.31,.03,.22),V(-.08,.20,0),V(0,6,0)); k.box("brass",V(.05,.05,.01),V(-.07,.15,.11),V(0,6,0))
				var t := pile(k,V(.24,0,0),4,.25); k.cyl("cream",.05,.055,V(.24,t+.03,0),Vector3.ZERO,.058); jar(k,V(.52,0,.01),.075,.13,"teal_glow")
			3: # a ship that never left, and rolled maps
				k.ball("wood",.13,V(-.36,.105,0),V(1.35,.5,.55),10,5); k.box("wood_dark",V(.30,.02,.09),V(-.36,.02,0)); k.rod("wood_dark",V(-.36,.12,0),V(-.36,.42,0),.007); k.rod("wood_dark",V(-.25,.12,0),V(-.25,.34,0),.006)
				k.flat("cream",[-.10,0,.0,.02,.0,.24],.01,Vector2(-.37,.15)); k.flat("cream",[0,0,.09,.03,.0,.20],.01,Vector2(-.35,.15)); k.flat("red_cap",[0,0,.07,.02,0,.04],.01,Vector2(-.36,.40))
				for i in 5: k.cyl("paper",.026,.27,V(.02+(i%3)*.056+(.028 if i>2 else 0.0),.027+(.047 if i>2 else 0.0),0),V(90,0,0))
				books(k,.26,.67)
			4:
				candle9(k,V(-.58,0,.03),.10); candle9(k,V(-.50,0,-.02),.16); books(k,-.40,.10,.25); k.ball("iron",.13,V(.36,.13,0),V(1,.86,1),12,7); k.ring("iron",.092,.120,V(.36,.225,0),Vector3.ZERO,14,5); k.cyl("nectar",.095,.01,V(.36,.226,0))
				for a in 3: k.rod("iron",V(.36+cos(a*TAU/3)*.07,.05,sin(a*TAU/3)*.07),V(.36+cos(a*TAU/3)*.10,0,sin(a*TAU/3)*.10),.012)
			5:
				books(k,-.66,-.12,.27); k.cyl("plum",.14,.17,V(.10,.085,0),Vector3.ZERO,.14,16); k.cyl("plum_dark",.148,.05,V(.10,.19,0),Vector3.ZERO,.148,16); k.box("amber",V(.30,.022,.03),V(.10,.217,0)); jar(k,V(.36,0,.03),.05,.12,"red_cap"); potted(k,V(.55,0,.02),.07); vine(k,V(.60,.11,.10),.55,1); vine(k,V(.52,.11,.11),.30,-1)
		node(g, k, "Segment%d" % (q+1))
	var cl := OmniLight3D.new(); cl.set_script(script_of("room/flicker_light.gd")); cl.light_color = Color("ffbe7a"); cl.light_energy = .8; cl.omni_range = 2.4; cl.set("follows_time", true); add(g, cl, "CandleLight", wall(277.5,3.22,5.05)*V(-.5,0,0))
	var l = kit(); l.to(wall(288.5, 0, 5.0)); var foot := V(0,0,.46); var head := V(0,3.18,-.03)
	for x in [-.19,.19]: l.rod("wood_dark", foot+V(x,0,0), head+V(x*.86,0,0), .025, .021)
	for i in 9:
		var u := (i+.75)/9.6; var p := foot.lerp(head,u); l.rod("wood", p+V(-.20+.03*u,0,0), p+V(.20-.03*u,0,0), .016)
	node(root, l, "Ladder")

func tapestry(k, w: float, h: float) -> void:
	k.rod("wood_dark", V(-w/2-.10,h/2+.02,.05), V(w/2+.10,h/2+.02,.05), .022)
	for s in [-1,1]: k.ball("brass", .038, V(s*(w/2+.12),h/2+.02,.05))
	var fold := func(x: float) -> float: return .028 + .014*sin(x*9.0)
	for i in 10:
		var a := -w/2 + w*i/10.0; var b := -w/2 + w*(i+1)/10.0; var za: float = fold.call(a); var zb: float = fold.call(b); var m := "amber" if i == 0 or i == 9 else "plum_dark"
		k.tri(m, V(a,-h/2,za), V(b,-h/2,zb), V(b,h/2,zb)); k.tri(m, V(a,-h/2,za), V(b,h/2,zb), V(a,h/2,za))
		k.rod("amber", V((a+b)/2,-h/2,(za+zb)/2), V((a+b)/2,-h/2-.10,(za+zb)/2+.004), .013, .022, 5)
	k.box("amber", V(w,.05,.012), V(0,h/2-.07,.036)); k.box("amber", V(w,.05,.012), V(0,-h/2+.07,.036))
func walls9(root: Node) -> void:
	# sky tapestry between the new window and the chimney
	var k = kit(); k.to(wall(67.5, 2.82, 5.36)); tapestry(k, 1.36, 2.0); var z := .050
	k.disc("cream", .33, z, Vector2(.02,.36), 18); k.disc("plum_dark", .29, z+.004, Vector2(.15,.43), 18)
	for s in [[-.42,.68,.07],[.44,.72,.055],[.38,.18,.06],[-.45,.18,.045],[.16,.50,.05],[-.30,-.05,.04],[.48,-.12,.04]]: k.star("amber", s[2], z+.006, Vector2(s[0],s[1]), 4 if s[2] < .05 else 5)
	k.flat("plum", [-.54,-.88,.54,-.88,.54,-.42,.30,-.30,.08,-.46,-.16,-.26,-.36,-.40,-.54,-.30], z+.002)
	k.flat("lilac", [-.54,-.88,.54,-.88,.54,-.62,.26,-.56,0,-.66,-.30,-.54,-.54,-.62], z+.005)
	k.flat("cream", [-.07,-.60,.07,-.60,.055,-.28,-.055,-.28], z+.008); k.flat("red_cap", [-.10,-.28,.10,-.28,0,-.10], z+.008); k.box("amber", V(.03,.05,.004), V(0,-.38,z+.010))
	node(root, k, "Tapestry")
	# the previous tenant, above the mantel; soot hides the face
	k = kit(); k.to(Transform3D(Basis(V(0,1,0),-PI/2), V(4.725,2.24,0))*Transform3D(Basis(V(0,0,1),deg_to_rad(-2.2)))); var W := .82; var H := 1.04
	k.box("canvas", V(W-.06,H-.06,.02), V(0,0,.012))
	for s in [-1,1]:
		k.box("brass", V(.075,H+.05,.05), V(s*W/2,0,.025)); k.box("brass", V(W+.05,.075,.05), V(0,s*H/2,.025)); k.box("wood_dark", V(.03,H-.06,.03), V(s*(W/2-.05),0,.03))
		for b in [-1,1]: k.ball("brass", .055, V(s*W/2,b*H/2,.045), V(1,1,.5), 7, 4)
	z = .026
	k.flat("sage", [-.36,-.47,.36,-.47,.36,.47,-.36,.47], z-.002); k.flat("leaf_gold", [-.36,-.10,.36,-.10,.36,.47,-.36,.47], z); k.flat("red_cap", [-.36,.02,-.20,.47,-.36,.47], z+.002); k.flat("red_cap", [.36,.02,.20,.47,.36,.47], z+.002)
	k.flat("plum", [-.35,-.47,.35,-.47,.30,-.16,.17,-.02,-.17,-.02,-.30,-.16], z+.004); k.flat("amber", [-.05,-.47,.05,-.47,.04,-.03,-.04,-.03], z+.006)
	k.disc("toad", .165, z+.006, Vector2(0,.08), 14); k.flat("cream", [-.13,.02,.13,.02,.10,-.16,.02,-.24,-.07,-.17], z+.008)
	k.flat("plum", [-.27,.17,.27,.17,.20,.22,.11,.24,.06,.42,-.03,.37,-.11,.24,-.20,.22], z+.010); k.star("amber", .035, z+.012, Vector2(.01,.29))
	k.flat("soot", [-.17,.0,-.06,-.03,.05,-.01,.16,-.02,.21,.07,.17,.17,.06,.21,-.08,.19,-.19,.15,-.23,.06], z+.014)
	for s in [[-.20,.26,.03],[.24,.0,.025],[.19,.30,.022]]: k.disc("soot", s[2], z+.014, Vector2(s[0],s[1]), 7)
	k.box("brass", V(.50,.085,.012), V(0,-H/2,.056)); node(root, k, "Portrait"); label(root, "The Previous Tenant", k.at*Transform3D(Basis(), V(0,-H/2,.064)), .056)
	var pl := OmniLight3D.new(); pl.set_script(script_of("room/flicker_light.gd")); pl.light_color = Color("ffbe7a"); pl.light_energy = .5; pl.omni_range = 2.0; pl.set("follows_time", true); add(root, pl, "MantelLight", V(4.05,1.95,.35))
	# a clock without ambitions
	k = kit(); k.to(wall(157.5, 2.45, 5.37)); k.cyl("wood_dark", .27, .06, V(0,0,.03), V(90,0,0), -1, 18); k.cyl("cream", .225, .012, V(0,0,.064), V(90,0,0), -1, 18); k.ring("brass", .222, .250, V(0,0,.062), V(90,0,0), 20, 5)
	k.box("ink", V(.018,.15,.008), Basis(V(0,0,1),deg_to_rad(-118))*V(0,.05,0)+V(0,0,.076), V(0,0,-118)); k.ball("brass", .018, V(0,0,.078)); node(root, k, "Clock")
	for t in [["now",0,.155],["later",.10,-.10],["no",-.125,-.085]]: label(root, t[0], k.at*Transform3D(Basis(), V(t[1],t[2],.0725)), .075, "2a1a20")
	# star chart behind the self-turning book
	k = kit(); k.to(wall(217.5, 2.12, 5.38)); k.box("slate", V(1.02,.74,.014), V(0,0,.02))
	for s in [-1,1]: k.rod("wood_light", V(-.56,s*.385,.03), V(.56,s*.385,.03), .02)
	for r in [.10,.19,.29]: k.ring("cream", r-.0035, r+.0035, V(0,0,.030), V(90,0,0), 26, 3)
	for i in 8:
		var g := i*TAU/8+.2; k.box("lilac", V(.30,.004,.003), V(cos(g)*.17,sin(g)*.17,.029), V(0,0,rad_to_deg(g)))
	for i in 26: k.star("amber" if i%5 == 0 else "cream", rng.randf_range(.010,.024), .034, Vector2(rng.randf_range(-.47,.47),rng.randf_range(-.33,.33)), 4)
	k.disc("amber", .035, .036, Vector2.ZERO, 12); node(root, k, "StarChart")
	# phases of the moon above the record player
	k = kit(); k.to(wall(232.5, 2.30, 5.38)); k.box("wood_dark", V(1.08,.05,.03), V(0,.15,.03))
	for i in 5:
		var x := (i-2)*.23; k.rod("rope", V(x,.13,.035), V(x,.075,.035), .004); k.cyl("cream", .078, .018, V(x,0,.035), V(90,0,0), -1, 16)
		if i == 2: continue
		var side := -1.0 if i < 2 else 1.0; var bulge: float = [.55,-.45,0,-.45,.55][i]; var c := []
		for j in 11:
			var a := PI/2 - PI*j/10; c += [cos(a)*.0795*side, sin(a)*.0795]
		for j in range(1,10):
			var a := -PI/2 + PI*j/10; c += [-cos(a)*.0795*side*bulge, sin(a)*.0795]
		k.flat("ink", c, .0465, Vector2(x,0))
	node(root, k, "MoonPhases")
	# the hat and the traveling cloak moved to the mirror (build27)
	# shelves of remedies above the apothecary table
	for q in 2:
		k = kit(); k.to(wall([127.5,142.5][q], 1.78, 5.33)); k.box("wood", V(1.18,.04,.22), V(0,-.02,0))
		for x in [-.45,.45]:
			k.box("wood_dark", V(.04,.17,.04), V(x,-.12,-.08)); k.rod("wood_dark", V(x,-.19,-.07), V(x,-.05,.07), .014)
		var x := -.50
		while x < .50:
			var r := rng.randf_range(.036,.058); jar(k, V(x+r,0,rng.randf_range(-.03,.03)), r, rng.randf_range(.08,.19), pick(["fungus_teal","amber","leaf","fungus_rose","nectar","lavender","clay","bone"])); x += r*2+rng.randf_range(.015,.05)
		k.box("wood_dark", V(1.10,.05,.03), V(0,.62,-.08))
		for i in 5:
			var hx := -.44+i*.22
			if q == 0:
				k.rod("rope", V(hx,.60,-.05), V(hx,.52,-.05), .005); bunch(k, V(hx,.52,-.05), .24, ["sage","lavender","leaf_gold","leaf","red_cap"][i])
			else:
				k.rod("iron", V(hx,.60,-.05), V(hx,.40-.02*i,-.05), .007); k.cyl("copper", .045+.012*i, .045, V(hx,.36-.025*i,-.02), V(78,0,0), .05+.014*i, 12); k.cyl("soot", .04+.012*i, .004, V(hx,.36-.025*i+.005,.005), V(78,0,0))
		node(root, k, "Remedies%d" % (q+1))
	# house rules
	k = kit(); k.to(wall(157.5, 1.62, 5.38)*Transform3D(Basis(V(0,0,1),deg_to_rad(2.5)), Vector3.ZERO)); k.box("wood_light", V(.66,.36,.03), V(0,0,.02))
	for s in [-1,1]: k.box("wood_dark", V(.70,.03,.035), V(0,s*.185,.02))
	node(root, k, "Notice"); label(root, "Please do not\nlick the toad", k.at*Transform3D(Basis(), V(0,0,.038)), .105)
	# a theory of rings beside the pipe stand
	k = kit(); k.to(wall(112.5, 2.18, 5.375)*Transform3D(Basis(V(0,0,1),deg_to_rad(-1.5)), Vector3.ZERO)); k.box("paper", V(.62,.80,.010), V(0,0,.018))
	for i in 3: k.ring("plum", .05+.035*i, .062+.040*i, V(-.12+.10*i,-.16+.19*i,.028), V(90,0,0), 18, 4)
	k.rod("ink", V(-.24,-.28,.026), V(.22,.33,.026), .003); k.flat("ink", [0,0,.05,.01,.02,.045], .028, Vector2(.20,.30))
	for a in [-.27,.27]: k.ball("brass", .014, V(a,.36,.026))
	node(root, k, "RingTheory"); label(root, "fig. 1: patience", k.at*Transform3D(Basis(), V(.02,-.33,.027)), .060)
	# pennants beside the arch
	for d in [-20.5,21.0]:
		k = kit(); k.to(wall(d, 3.05, 5.37)); k.rod("wood_dark", V(-.25,.55,.05), V(.25,.55,.05), .016); k.flat("plum", [-.21,.55,-.21,-.42,0,-.62,.21,-.42,.21,.55], .045); k.flat("amber", [-.21,-.30,0,-.50,.21,-.30,.21,-.42,0,-.62,-.21,-.42], .049); k.star("cream", .12, .050, Vector2(0,.16), 8); k.disc("plum", .035, .053, Vector2(0,.16), 10); node(root, k, "Pennant")
	# cobwebs, where a broom would have to want to go
	for q in [[wall(209,3.12,5.32),.34,1],[wall(301,3.05,5.30),.30,-1],[wall(81,3.9,5.2),.42,1],[wall(172,3.75,5.3),.40,-1]]:
		k = kit(); k.to(q[0]); var pts: Array[Vector3] = []
		for i in 5:
			var g := deg_to_rad(6+i*21); pts.append(V(cos(g)*q[2],sin(g),.02*i)*q[1]); k.rod("cobweb", Vector3.ZERO, pts[i], .0016, -1.0, 3)
		for r in [.3,.52,.74,.93]:
			for i in 4:
				var m: Vector3 = (pts[i]+pts[i+1])*.5*r*.93; k.rod("cobweb", pts[i]*r, m, .0012, -1.0, 3); k.rod("cobweb", m, pts[i+1]*r, .0012, -1.0, 3)
		node(root, k, "Cobweb", Vector3.ZERO, false)

func ceiling9(root: Node) -> void:
	var h: Node = add(root, Node3D.new(), "Hanging"); var i := 0
	for q in [[-4.1,-1.7,"lavender",.34],[-3.45,-1.7,"sage",.42],[-2.9,-1.7,"leaf_gold",.30],[3.3,-1.7,"red_cap",.30],[3.9,-1.7,"sage",.36],[-3.9,1.7,"leaf_orange",.32],[-3.2,1.7,"lavender",.40],[3.0,1.7,"leaf",.40],[4.2,1.7,"lavender",.32]]:
		var drop: float = .16+.07*(i%3); var l: float = q[3]; var m: String = q[2]; i += 1
		swaying(h, "Herbs%d" % i, V(q[0],4.24,q[1]), drop+l*.6, 1.0, func(k):
			k.ring("rope", .018, .026, V(0,-.01,0), V(90,0,0), 8, 4); k.rod("rope", V(0,-.02,0), V(0,-drop,0), .005); bunch(k, V(0,-drop,0), l, m))
	swaying(h, "Garlic", V(3.6,4.24,1.7), .45, .5, func(k):
		k.rod("rope", V(0,0,0), V(0,-.75,0), .009)
		for j in 9:
			var g := j*2.4; k.ball("cream", .044, V(cos(g)*.045,-.24-.058*j,sin(g)*.045), V(1,.95,1), 7, 5); k.cyl("cream", .012, .04, V(cos(g)*.035,-.20-.058*j,sin(g)*.035), Vector3.ZERO, .004, 5))
	# somebody who sleeps upside down
	swaying(h, "Bat", V(-2.2,4.24,1.72), .22, .6, func(k):
		for x in [-1,1]:
			k.rod("ink", V(x*.022,.01,0), V(x*.020,-.06,0), .006); k.ball("raven_sheen", .085, V(x*.045,-.17,.006), V(.62,1.45,.66), 7, 6, V(0,0,x*7)); k.flat("raven", [-.022,0,.022,.01,.0,-.075], .01, Vector2(x*.032,-.325)); k.box("ink", V(.022,.004,.004), V(x*.022,-.300,.060))
		k.ball("raven", .058, V(0,-.17,.03), V(.8,1.5,.7)); k.ball("raven", .052, V(0,-.292,.010)); k.ball("raven_sheen", .016, V(0,-.312,.055), V(1.2,.8,1)))
	# planets under the roof
	var o: Node = add(root, Node3D.new(), "Planets", V(0,4.47,-3.35)); var k = kit(); k.rod("rope", V(0,0,0), V(0,-.95,0), .008); k.ball("amber", .115, V(0,-.62,0), Vector3.ONE, 12, 8)
	for j in 9:
		var g := j*TAU/9; k.cyl("brass", .020, .075, V(cos(g)*.135,-.62,sin(g)*.135), V(0,-rad_to_deg(g),-90), 0.0, 4)
	node(o, k, "Sun"); var t: Node = add(o, Node3D.new(), "Orbits"); t.set_script(script_of("room/slow_turn.gd")); t.set("periods", PackedFloat32Array([38,-67,104,-160]))
	for q in [[.27,-.40,.032,"clay",0],[.40,-.50,.052,"fungus_teal",0],[.56,-.74,.045,"lilac",1],[.72,-.60,.072,"cream",2]]:
		k = kit(); var r: float = q[0]; var y: float = q[1]; var c := V(r,y-.13-q[2],0)
		k.ring("brass", .012, .020, V(0,y,0), Vector3.ZERO, 8, 4); k.rod("brass", V(-r*.32,y,0), V(r,y,0), .006); k.ball("brass", .022, V(-r*.32,y,0)); k.rod("rope", V(r,y,0), V(r,y-.13,0), .003); k.ball(q[3], q[2], c, Vector3.ONE, 10, 7)
		if q[4] == 2: k.ring("amber", q[2]*1.3, q[2]*1.75, c, V(18,0,12), 18, 4, V(1,.25,1))
		if q[4] == 1: k.ball("cream", .014, c+V(.075,.02,0))
		node(t, k, "Planet").rotation.y = rng.randf()*TAU

func floor9(root: Node) -> void:
	# window chest with a folded blanket
	var c := wall(315, 0, 4.78); var k = kit(); k.to(c); k.box("wood", V(1.14,.34,.46), V(0,.19,0)); k.box("wood_light", V(1.18,.07,.50), V(0,.39,0)); k.box("wood_dark", V(1.16,.05,.48), V(0,.03,0))
	for x in [-.40,.40]:
		k.box("iron", V(.055,.36,.475), V(x,.19,0)); k.box("iron", V(.055,.012,.51), V(x,.43,0))
	k.box("brass", V(.10,.12,.02), V(0,.32,.245)); k.box("ink", V(.018,.04,.006), V(0,.31,.257))
	k.box("blanket", V(.44,.05,.40), V(-.30,.452,.0), V(0,3,0)); k.box("lilac", V(.42,.045,.38), V(-.30,.498,.0), V(0,-2,0)); k.ball("amber", .19, V(.33,.50,-.05), V(1.15,.52,.95), 10, 6, V(-22,10,0))
	node(root, k, "WindowChest"); solid(root, "WindowChestBody", V(1.18,.425,.50), c*Transform3D(Basis(), V(0,.2125,0)))
	k = kit(); k.ball("lilac", .27, V(-1.94,.075,-2.70), V(1,.34,1), 12, 6, V(3,20,0)); k.ball("amber", .23, V(-2.72,.065,-1.95), V(1,.34,1), 12, 6); k.ball("plum", .03, V(-1.94,.165,-2.70), V(1,.5,1)); k.ball("plum", .026, V(-2.72,.143,-1.95), V(1,.5,1)); node(root, k, "Cushions")
	k = kit(); k.box("rope", V(.92,.018,.50), V(0,.010,-4.78))
	for s in [-1,1]: k.box("leather", V(.94,.020,.035), V(0,.011,-4.78+s*.235))
	node(root, k, "Doormat"); label(root, "oh. you.", Transform3D(Basis(V(1,0,0),-PI/2), V(0,.0215,-4.79)), .24)
	k = kit()
	for q in [[-1.36,-4.98,20.0],[-1.55,-4.93,42.0]]:
		k.to(Transform3D(Basis(V(0,1,0),deg_to_rad(q[2])), V(q[0],0,q[1]))); k.ball("leather", .062, V(0,.045,.08), V(.95,.72,1.7), 9, 5); k.cyl("leather", .058, .25, V(0,.17,0), V(-3,0,0), .068, 9); k.ring("wood_light", .052, .078, V(0,.295,-.006), Vector3.ZERO, 10, 5); k.box("ink", V(.105,.02,.24), V(0,.010,.055)); k.cyl("ink", .056, .006, V(0,.292,-.006))
	node(root, k, "Boots")

func daylight9(root: Node) -> void:
	var d: Node = add(root, Node3D.new(), "Daylight"); d.set_script(script_of("room/daylight.gd"))
	var a := AreaLight3D.new(); a.area_size = Vector2(2.2,3.0); a.area_range = 9.0; a.light_specular = .3; a.shadow_enabled = true; a.shadow_bias = .06; a.shadow_blur = 2.0; add(d, a, "Arch", V(0,1.9,-6.35), V(-10,180,0))
	var w := AreaLight3D.new(); w.area_size = Vector2(1.4,1.6); w.area_range = 6.5; w.light_specular = .3; add(d, w, "Window"); w.transform = wall(315, 1.95, 5.15)*Transform3D(Basis(V(0,1,0),PI)*Basis(V(1,0,0),deg_to_rad(-14)), Vector3.ZERO)
	d.set("arch", a); var w2 := w.duplicate(); add(d, w2, "Window2"); w2.transform = wall(45, 1.95, 5.15)*Transform3D(Basis(V(0,1,0),PI)*Basis(V(1,0,0),deg_to_rad(-14)), Vector3.ZERO)
	var ws: Array[AreaLight3D] = [w, w2]; d.set("windows", ws)
# The candles of the room follow the time of day.
func candles9() -> void:
	var p := "res://room/tower_room.tscn"; var blocks := FileAccess.get_file_as_string(p).split("\n[")
	for i in blocks.size():
		var bl := blocks[i]
		if bl.contains('type="OmniLight3D"') and (bl.contains("ChandelierLight") or bl.contains("FloatingCandles")) and not bl.contains("follows_time"): blocks[i] = bl.rstrip("\n") + "\nfollows_time = true\n"
	write(p, "\n[".join(blocks))

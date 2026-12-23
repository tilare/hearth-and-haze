extends "build9.gd"
# The covered balcony, its chair and lantern, and the rain that stays off it.
const STEPS10 := ["chair10","lantern10","balcony10","weather10","furnish9"]
const C := Vector3(0,0,-5.9)
const RAIL := 3.1
const SPAN := 101.0
const SIDES := 14
const EAVE := Vector2(3.45,2.75)
const APEX := Vector3(0,4.0,-5.75)
func _initialize() -> void:
	for f in DirAccess.get_files_at("res://materials"):
		if f.ends_with(".tres"): M[f.get_basename()] = load("res://materials/" + f)
	rng.seed = 99
	var only := OS.get_cmdline_user_args()
	for step in STEPS10:
		if only.is_empty() or step in only: call(step)
	print("BUILD10 DONE"); quit()
func at_rim(i: float, r: float, y := 0.0) -> Vector3: return C + polar(-SPAN + i*SPAN*2/SIDES, r, y)

func chair10() -> void:
	var a := start("RockingChair", "props/rocking_chair.gd"); var root: Node = a[0]
	var rk: Node = uniq(add(a[1], Node3D.new(), "Rocker")); var k = kit(); var R := 1.15
	for s in [-1,1]:
		var x: float = s*.27; var pts := []
		for i in 11:
			var g := deg_to_rad(-27+54*i/10.0); pts.append(V(x, R-cos(g)*(R-.022), sin(g)*R))
		k.rope("wood_dark", pts, .022, 6)
		for p in pts: k.ball("wood_dark", .0225, p, Vector3.ONE, 6, 4)
		k.rod("wood", V(x,.05,.21), V(x*.98,.66,.25), .024, .019); k.rod("wood", V(x,.05,-.21), V(x*.92,1.24,-.42), .024, .017)
		k.ball("wood_dark", .034, V(x*.92,1.26,-.425)); k.box("wood_light", V(.075,.028,.60), V(x*1.02,.675,-.02), V(-2,0,0)); k.ball("wood_light", .042, V(x*1.02,.665,.28), V(1,.4,1), 8, 4)
		k.rod("wood", V(x,.22,.22), V(x,.22,-.24), .012)
	k.rod("wood", V(-.27,.20,.22), V(.27,.20,.22), .012); k.rod("wood", V(-.27,.27,-.26), V(.27,.27,-.26), .012)
	k.box("wood", V(.56,.04,.52), V(0,.40,-.02), V(-5,0,0))
	k.box("wood", V(.50,.10,.028), V(0,1.16,-.405), V(-13,0,0)); k.box("wood", V(.50,.05,.026), V(0,.56,-.272), V(-13,0,0)); k.flat("amber", [-.05,0,0,.028,.05,0,0,-.028], -.386, Vector2(0,1.16))
	for i in 5: k.rod("wood_light", V((i-2)*.095,.56,-.272), V((i-2)*.092,1.12,-.398), .011)
	k.ball("plum", .30, V(0,.445,-.01), V(.86,.20,.82), 12, 6, V(-5,0,0)); k.ball("plum_dark", .025, V(0,.503,-.01), V(1,.5,1)); k.ball("lilac", .19, V(.02,.70,-.25), V(1.05,.85,.42), 10, 6, V(-14,0,4))
	# a knitted blanket over one arm
	for i in 5:
		var m: String = ["blanket","cream","sage","blanket","amber"][i]; var z := -.19+i*.075
		k.box(m, V(.10,.016,.075), V(-.28,.700,z)); k.box(m, V(.014,.27+.01*(i%2),.075), V(-.335,.565,z), V(0,0,-2)); k.box(m, V(.014,.15,.075), V(-.226,.63,z), V(0,0,2))
	node(rk, k, "Model"); spot(rk, "CatLap", V(-.02,.52,.16), 40, 1, [], []).set("is_lap", true)
	solids(root, [[V(.60,.46,.62),V(0,.23,0)],[V(.56,.85,.16),V(0,.80,-.36)]])
	var i := area(root, "Interactable", "rocking_chair", "Sit in the rocking chair", V(.74,1.34,1.0), V(0,.67,-.05))
	seat(root, rk, V(0,1.20,-.06), 180, V(-.05,.02,.85), i, 125, -4)
	sound(root, "Creak", "effects/hammock_creak", "Effects", V(0,.2,0), -9.0); root.get_node("Creak").max_db = -6.0
	save(root, "props/rocking_chair.tscn")

func lantern10() -> void:
	var a := start("TableLantern", "props/table_lantern.gd"); var root: Node = a[0]; var v: Node = a[1]; var k = kit(); var T := .62
	k.cyl("wood", .29, .035, V(0,T-.018,0), Vector3.ZERO, .29, 14); k.ring("wood_dark", .272, .298, V(0,T-.02,0), Vector3.ZERO, 14, 5); k.cyl("wood_dark", .038, T-.06, V(0,T/2,0), Vector3.ZERO, .030, 8); k.ball("wood_dark", .055, V(0,.30,0), V(1,.8,1))
	for i in 3:
		var g := i*TAU/3+.5; k.rod("wood_dark", V(0,.17,0), V(cos(g)*.21,.02,sin(g)*.21), .026, .018)
	var L := V(-.02,T,-.05)
	k.cyl("iron", .095, .025, L+V(0,.013,0), Vector3.ZERO, .088, 6); k.cyl("iron", .10, .065, L+V(0,.295,0), Vector3.ZERO, .028, 6); k.cyl("iron", .102, .014, L+V(0,.262,0), Vector3.ZERO, .102, 6); k.cyl("brass", .022, .03, L+V(0,.34,0)); k.ring("brass", .040, .050, L+V(0,.395,0), V(90,0,0), 12, 4)
	for i in 6:
		var g := i*TAU/6; k.rod("iron", L+V(cos(g)*.080,.02,sin(g)*.080), L+V(cos(g)*.080,.262,sin(g)*.080), .0055, -1, 4)
	k.cyl("wax", .030, .075, L+V(0,.062,0), Vector3.ZERO, .027, 8); k.rod("ink", L+V(0,.098,0), L+V(0,.115,0), .003)
	# what somebody left beside it
	k.cyl("clay", .036, .065, V(.17,T+.033,.10), Vector3.ZERO, .041, 9); k.cyl("ink", .035, .003, V(.17,T+.061,.10)); k.ring("clay", .015, .024, V(.217,T+.036,.10), V(90,0,0), 8, 4); k.box("leaf", V(.13,.024,.17), V(-.06,T+.012,.165), V(0,24,0)); k.box("cream", V(.126,.016,.166), V(-.057,T+.012,.166), V(0,24,0))
	node(v, k, "Model")
	var f: Node3D = uniq(add(v, Node3D.new(), "LanternFlame", L+V(0,.125,0))); mi(f, ball(.019,7,5), "flame_core", V(0,.014,0), Vector3.ZERO, V(1,1.9,1), "Model").cast_shadow = 0
	var o := OmniLight3D.new(); o.set_script(script_of("room/flicker_light.gd")); o.light_color = Color("ffb566"); o.light_energy = 1.9; o.omni_range = 5.0; o.set("amount", .10); uniq(add(v, o, "LanternLight", L+V(0,.17,0)))
	parts(v, "LanternSmoke", L+V(0,.36,0), {amount=14, life=1.6, once=true, explode=.6, radius=.012, v=[.10,.22], spread=10.0, gravity=V(0,.10,0), size=.016, glow=false, alpha=true, turb=.4, curve=[[0,.4],[.5,1],[1,1.3]], colors=[Color(.75,.74,.8,.35),Color(.75,.74,.8,0)]})
	solids(root, [[V(.50,T,.50),V(0,T/2,0)]])
	area(root, "Interactable", "table_lantern", "Light the lantern", V(.62,1.10,.62), V(0,.55,0))
	sound(root, "LightSound", "effects/fire_ignite", "Effects", L, -17.0); sound(root, "SnuffSound", "effects/fire_snuff", "Effects", L, -15.0)
	for n in ["LightSound","SnuffSound"]: root.get_node(n).max_db = -9.0; root.get_node(n).pitch_scale = 1.7
	save(root, "props/table_lantern.tscn")

func balcony10() -> void:
	var root := Node3D.new(); root.name = "Balcony"
	var fl := combiner(root, "BalconyFloor"); fl.collision_mask = 0
	csg(fl, ccyl(3.3,.35,false,28), "Slab", "stone", V(0,-.185,-5.9)); csg(fl, ccyl(2.95,.5,false,20), "Corbel", "stone", V(0,-.55,-5.9)); csg(fl, ccyl(2.4,.7,false,20), "Corbel2", "stone", V(0,-1.1,-5.9)); csg(fl, ccyl(1.7,.8,false,20), "Corbel3", "stone", V(0,-1.8,-5.9))
	# railing and the invisible limit
	var k = kit(); var lim := StaticBody3D.new(); add(root, lim, "BalconyLimit"); lim.collision_layer = 8; lim.collision_mask = 0
	var edge: StaticBody3D = add(root, StaticBody3D.new(), "RailBody"); edge.collision_mask = 0
	for i in SIDES:
		var p := at_rim(i,RAIL); var q := at_rim(i+1,RAIL); var l := p.distance_to(q); var turn := V(0,-(-SPAN+(i+.5)*SPAN*2/SIDES),0); var m := (p+q)/2
		k.box("stone_light", V(l+.04,.12,.19), m+V(0,1.0,0), turn); k.box("stone", V(l+.03,.12,.17), m+V(0,.06,0), turn)
		for j in 3: k.cyl("stone", .072, .84, p.lerp(q,j/3.0)+V(0,.52,0), Vector3.ZERO, .048, 7)
		shape(lim, V(l+.12,5,.2), m+V(0,2.5,0), turn); shape(edge, V(l+.04,1.05,.18), m+V(0,.53,0), turn)
	node(root, k, "Railing")
	# the roof; layer 3, so that the telescope can look past it
	var cv: Node = add(root, Node3D.new(), "Cover"); k = kit(); var rows := 6
	var on_roof := func(i: float, u: float, drop: float) -> Vector3:
		return APEX.lerp(at_rim(i,EAVE.x,EAVE.y),u)+V(0,-drop,0)
	for i in SIDES:
		# boards below, three tones of shingle above, each row over the next
		k.tri("wood", on_roof.call(i,0,.05), on_roof.call(i+1,1,.05), on_roof.call(i,1,.05))
		for r in rows:
			var u0 := r/float(rows); var u1 := (r+1)/float(rows)+.025
			for h in 2:
				var c0: float = i+h*.5; var c1 := c0+.5; var m: String = pick(["plum_dark","plum_dark","plum","slate"])
				var p0: Vector3 = on_roof.call(c0,u0,0.0); var p1: Vector3 = on_roof.call(c1,u0,0.0); var q0: Vector3 = on_roof.call(c0,u1,-.035); var q1: Vector3 = on_roof.call(c1,u1,-.035)
				k.tri(m, p0, q1, q0); k.tri(m, p0, p1, q1); k.tri("wood_dark", q0, q1, q1+V(0,-.045,0)); k.tri("wood_dark", q0, q1+V(0,-.045,0), q0+V(0,-.045,0))
		k.rod("wood_dark", on_roof.call(i,1.0,.045), on_roof.call(i+1,1.0,.045), .035)
	for i in range(0,SIDES+1): k.rod("wood_dark", on_roof.call(i,.06,.09), on_roof.call(i,1.0,.075), .030, .036)
	# posts and the beam they carry
	var posts := [0.25,3,11,SIDES-.25]; var high := lerpf(APEX.y,EAVE.y,RAIL/EAVE.x)-.21
	for i in SIDES: k.rod("wood", at_rim(i,RAIL,high), at_rim(i+1,RAIL,high), .055, -1, 6)
	for i in posts:
		var p := at_rim(i,RAIL); k.rod("wood", p+V(0,1.0,0), p+V(0,high,0), .058, .050, 7); k.box("wood_dark", V(.17,.07,.17), p+V(0,1.09,0), V(0,-(-SPAN+i*SPAN*2/SIDES),0)); k.box("wood_dark", V(.16,.06,.16), p+V(0,high-.08,0), V(0,-(-SPAN+i*SPAN*2/SIDES),0))
		if i == 3 or i == 11:
			for s in [-.75,.75]: k.rod("wood", p+V(0,high-.42,0), at_rim(i+s*.75,RAIL,high-.02), .028)
	node(cv, k, "Roof")
	# hanging from the beam
	swaying(cv, "WindChime", at_rim(9.0,2.95,high+.02), .45, 1.4, func(q):
		q.rod("rope", V(0,0,0), V(0,-.12,0), .004); q.cyl("wood_dark", .058, .016, V(0,-.125,0), Vector3.ZERO, .058, 10)
		for i in 5:
			var g := i*TAU/5; var l := .16+.028*i; var e := V(cos(g)*.044,-.17,sin(g)*.044); q.rod("rope", V(e.x,-.13,e.z), e, .002, -1, 3); q.rod("brass", e, e+V(0,-l,0), .008)
		q.rod("rope", V(0,-.13,0), V(0,-.44,0), .002, -1, 3); q.ball("wood_light", .024, V(0,-.27,0), V(1,.6,1)); q.flat("teal_glow", [-.028,0,0,.045,.028,0,0,-.045], 0.0, Vector2(0,-.47)))
	for i in [5.4,12.4]:
		swaying(cv, "HangingFern", at_rim(i,2.95,high+.02), .5, .35, func(q):
			for j in 3:
				var g := j*TAU/3; q.rod("rope", V(0,0,0), V(cos(g)*.12,-.33,sin(g)*.12), .004, -1, 4)
			q.cyl("clay", .075, .13, V(0,-.40,0), Vector3.ZERO, .125, 10); q.cyl("ink", .115, .008, V(0,-.336,0))
			for j in 16:
				var g := j*2.4; var o := V(cos(g),0,sin(g)); var b := V(0,-.33,0); var c := b+o*.10+V(0,.07+.03*(j%3),0); var e := b+o*(.20+.02*(j%4))+V(0,-.06-.05*(j%3),0); var m: String = "sage" if j%3 == 0 else "leaf"
				q.rod(m, b, c, .010, .016, 4); q.rod(m, c, e, .016, .003, 4))
	# washing line, from the wall to a post
	k = kit(); var a := V(-2.50,2.05,-5.95); var e := at_rim(3,RAIL-.06,1.95); k.rod("iron", a+V(0,0,.45), a, .012); k.ring("iron", .055, .068, V(e.x,1.95,e.z)+(at_rim(3,.06)-C), Vector3.ZERO, 10, 4); var pts := []
	var hang := func(u: float) -> Vector3: return a.lerp(e,u)+V(0,-.11*sin(u*PI),0)
	for i in 9: pts.append(hang.call(i/8.0))
	k.rope("rope", pts, .005); node(root, k, "WashingLine")
	for i in 3:
		var c: Array = [["red_cap","cream",1.0],["leaf","amber",1.0],["lilac","plum",.55]][i]; var s: float = c[2]
		swaying(root, "Sock%d" % (i+1), hang.call([.24,.48,.72][i]), .17*s, 1.5, func(q):
			q.cyl(c[0], .042*s, .20*s, V(0,-.12*s,0), Vector3.ZERO, .044*s, 8, V(.45,1,1)); q.ball(c[0], .050*s, V(0,-.235*s,.012*s), V(.45,1,1.05), 8, 5); q.ball(c[0], .046*s, V(0,-.245*s,.085*s), V(.45,.85,1.6), 8, 5); q.cyl(c[1], .046*s, .035*s, V(0,-.035*s,0), Vector3.ZERO, .046*s, 8, V(.5,1,1)); q.ball(c[1], .040*s, V(0,-.245*s,.128*s), V(.48,.85,.8), 7, 4); q.box("wood_light", V(.014,.05,.012), V(0,.008,0)))
	# herbs over the rail
	for i in [4.5,8.5]:
		var out := (at_rim(i,1.0)-C); k = kit(); k.to(Transform3D(Basis(V(0,1,0).cross(out), V(0,1,0), out), V(0,.84,-5.9)+out*3.42)); k.box("wood", V(.78,.20,.22)); k.box("wood_dark", V(.82,.03,.25), V(0,.09,0)); k.box("ink", V(.72,.02,.17), V(0,.10,0))
		for x in [-.28,.28]:
			k.box("iron", V(.03,.03,.32), V(x,.24,-.24)); k.box("iron", V(.03,.18,.03), V(x,.16,-.10))
		for j in 15: k.ball(pick(["leaf","sage","leaf"]), rng.randf_range(.05,.075), V(-.34+j*.048,.13+rng.randf()*.03,rng.randf_range(-.05,.05)), V(1,.7,1), 6, 4, V(0,rng.randf()*90,0))
		for j in 22: k.ball(pick(["lavender","lavender","cream","red_cap"]), .017, V(rng.randf_range(-.35,.35),.17+rng.randf()*.05,rng.randf_range(-.08,.09)), V(1,.7,1), 5, 3)
		vine(k, V(-.25,.06,.12), .35); vine(k, V(.18,.06,.12), .42); node(root, k, "Planter")
	# lemon tree in the corner by the wall
	k = kit(); var tub := V(2.45,0,-6.10); k.cyl("wood", .21, .34, tub+V(0,.17,0), Vector3.ZERO, .25, 12)
	for y in [.07,.28]: k.ring("iron", .20+y*.11, .230+y*.11, tub+V(0,y,0), Vector3.ZERO, 14, 4)
	k.cyl("ink", .235, .01, tub+V(0,.340,0)); k.rod("wood_dark", tub+V(0,.33,0), tub+V(.03,.72,0), .022, .015)
	for i in 11:
		var g := i*2.4; k.ball("sage" if i%3 == 0 else "leaf", .13, tub+V(cos(g)*.13+.03,.80+.032*i,sin(g)*.13), V(1,.8,1), 7, 5)
		if i%2 == 0: k.ball("amber", .034, tub+V(cos(g)*.24+.03,.80+.032*i,sin(g)*.24))
	node(root, k, "LemonTree"); solid(root, "LemonTreeBody", V(.42,.36,.42), Transform3D(Basis(), tub+V(0,.18,0)))
	# a rug for the chair
	k = kit(); k.to(Transform3D(Basis(V(0,1,0),deg_to_rad(-5)), V(1.72,0,-7.0)))
	for i in 9: k.box(["blanket","amber","sage","cream","plum","cream","sage","amber","blanket"][i], V(1.62,.012,.131), V(0,.006,(i-4)*.13))
	for i in 13:
		for s in [-1,1]: k.box("cream", V(.05,.006,.016), V(s*.83,.004,(i-6)*.092))
	node(root, k, "Rug")
	roof_layer(cv); save(root, "room/balcony.tscn")
func roof_layer(n: Node) -> void:
	if n is VisualInstance3D: n.layers = 4
	for c in n.get_children(): roof_layer(c)

func weather10() -> void:
	var r := edit("climate/weather_effects.tscn"); var old := r.get_node_or_null("Splashes")
	if old: r.remove_child(old); old.free()
	for n in ["Drips","Shelter"]:
		if r.has_node(n): var q := r.get_node(n); r.remove_child(q); q.free()
	# water running off the roof
	var drop := box(.010,.10,.010); drop.material = plain(Color(.78,.86,.98,.55), true)
	var d := fall(r, "Drips", 190, .72, V(0,0,0), V(1,1,1), drop, {v=.4, spread=1.0, gravity=V(0,-11,0), curve=[[0,.3],[.2,1],[1,1]]})
	d.transform_align = GPUParticles3D.TRANSFORM_ALIGN_Y_TO_VELOCITY; d.visibility_aabb = AABB(V(-4,-2,-10), V(8,5.5,6))
	var im := Image.create(96, 1, false, Image.FORMAT_RGBF)
	for i in 96:
		var p := at_rim((i+.5)/96.0*SIDES, EAVE.x+.03, EAVE.y-.02); im.set_pixel(i, 0, Color(p.x,p.y,p.z))
	var pm: ParticleProcessMaterial = d.process_material; pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_POINTS; pm.emission_point_texture = ImageTexture.create_from_image(im); pm.emission_point_count = 96
	save(r, "climate/weather_effects.tscn")

extends "build30.gd"
# The universe in a jar, the egg on the hearthstone, and whoever crosses the valley.
func _initialize() -> void:
	for f in DirAccess.get_files_at("res://materials"):
		if f.ends_with(".tres"): M[f.get_basename()] = load("res://materials/" + f)
	rng.seed = 31
	for step in ["sights31","jar31","egg31","passers31","words31"]:
		if step in OS.get_cmdline_user_args(): call(step)
	print("BUILD31 DONE"); quit()
func smooth31(pts: Array, n: int) -> Array:
	var c := Curve2D.new()
	for i in pts.size():
		var a := Vector2(pts[i][0],pts[i][1]); var t := (Vector2(pts[mini(i+1,pts.size()-1)][0],pts[mini(i+1,pts.size()-1)][1])-Vector2(pts[maxi(i-1,0)][0],pts[maxi(i-1,0)][1]))/6
		c.add_point(a, -t, t)
	var out := []
	for i in n+1: var p := c.sample_baked(c.get_baked_length()*i/n, true); out.append([maxf(p.x,.0005),p.y])
	return out
func round_mesh(pts: Array, nv: int) -> ArrayMesh:
	# smooth normals, for shaders that need them
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); st.set_smooth_group(0)
	for i in pts.size()-1:
		for j in nv:
			var q := func(a: int, b: int) -> Vector3: var g := TAU*(b%nv)/nv; return V(cos(g)*pts[a][0],pts[a][1],sin(g)*pts[a][0])
			for v in [q.call(i,j),q.call(i+1,j+1),q.call(i+1,j),q.call(i,j),q.call(i,j+1),q.call(i+1,j+1)]: st.add_vertex(v)
	st.index(); st.generate_normals(); return st.commit()
func smooth_node(p: Node, name: String, mesh: Mesh, m: Material) -> MeshInstance3D:
	var n := MeshInstance3D.new(); n.mesh = mesh; n.material_override = m; uniq(add(p, n, name)); return n
func jar31() -> void:
	var a := start("JarUniverse", "props/jar_universe.gd"); var root: Node = a[0]; var v: Node = a[1]; var k = kit(); var Y := .80
	# the stand: a round top on three legs that cross
	k.cyl("wood_dark", .205, .030, V(0,Y-.015,0), Vector3.ZERO, -1, 20); k.cyl("wood", .190, .012, V(0,Y-.004,0), Vector3.ZERO, -1, 20); k.ring("brass", .196, .212, V(0,Y-.018,0), Vector3.ZERO, 28, 6)
	for i in 3:
		var g := i*TAU/3+.3; var o := func(r: float, y: float, w: float) -> Vector3: return V(cos(g+w)*r,y,sin(g+w)*r)
		k.rope("wood_dark", [o.call(.205,.02,0.0),o.call(.150,.20,.25),o.call(.062,.42,.9),o.call(.120,.62,1.7),o.call(.165,Y-.03,2.0)], .017, 7); k.ball("brass", .024, o.call(.208,.022,0.0), V(1,.8,1), 9, 6)
	k.ring("brass", .055, .085, V(0,.42,0), Vector3.ZERO, 18, 6); node(v, k, "Stand")
	var j := un(v, "Jar", V(0,Y+.002,0))
	var glass := smooth31([[.0,.0],[.120,.0],[.150,.018],[.163,.07],[.165,.17],[.158,.27],[.128,.335],[.094,.362],[.088,.385],[.088,.415]], 44)
	var gm := smooth_node(j, "Glass", round_mesh(glass, 48), shaded("props/jar_universe.gdshader", {})); gm.cast_shadow = 1; gm.gi_mode = 0
	k = kit(); k.ring("brass", .086, .100, V(0,.402,0), Vector3.ZERO, 28, 6); k.cyl("wood_light", .083, .058, V(0,.434,0), Vector3.ZERO, .090, 16); k.ball("red_cap", .070, V(0,.462,0), V(1,.24,1), 14, 6)
	for i in 7: var g := i*TAU/7; k.ball("red_cap", .013, V(cos(g)*.086,.448-.012*(i%3),sin(g)*.086), V(1,1.7,1), 7, 5)
	k.ring("rope", .090, .101, V(0,.374,0), V(4,0,3), 24, 5); node(j, k, "Cork")
	var li := OmniLight3D.new(); li.light_color = Color("a99bff"); li.light_energy = .22; li.omni_range = 1.9; li.omni_attenuation = 1.2; li.light_specular = .2; uniq(add(j, li, "JarLight", V(0,.26,.24)))
	# the label hangs from the string, and says what labels say
	k = kit(); k.box("paper", V(.086,.046,.003), V(0,0,0)); k.rod("rope", V(0,.022,.0), V(-.010,.058,-.012), .0018); var tag := un(j, "Tag", V(.092,.322,.104), V(-30,42,-7)); node(tag, k, "Paper", Vector3.ZERO, false)
	var l := Label3D.new(); l.text = "do not open"; l.font = load("res://assets/fonts/im_fell_english/IMFellEnglishSC-Regular.ttf"); l.font_size = 48; l.pixel_size = .00030; l.modulate = Color("3a2a30"); l.outline_size = 0; l.shaded = true; add(tag, l, "Words", V(0,0,.0024))
	solids(root, [[V(.38,Y,.38),V(0,Y/2,0)],[V(.30,.46,.30),V(0,Y+.23,0)]])
	var i := area(root, "Interactable", "jar_universe", "Look into the jar", V(.42,.56,.42), V(0,Y+.22,0))
	lean(root, V(0,Y+.27,.66), V(0,Y+.185,0), i, "Wheel to look closer     Click to tap the glass     Mouse to turn it     Right mouse to step back"); root.get_node("LeanIn").set("fov", 38.0)
	sound(root, "TapSound", "effects/jar_tap", "Effects", V(0,Y+.2,0), -3.0, 3.0); sound(root, "StarSound", "effects/jar_star", "Effects", V(0,Y+.2,0), -10.0, 3.0)
	for q in ["TapSound","StarSound"]: root.get_node(q).max_db = 1.0
	var s := AudioStreamPlayer.new(); s.stream = load("res://assets/audio/effects/sky_tap.wav"); s.bus = "Outside"; s.volume_db = -11.0; uniq(add(root, s, "SkySound"))
	save(root, "props/jar_universe.tscn")
func egg31() -> void:
	var a := start("MysteriousEgg", "props/mysterious_egg.gd"); var root: Node = a[0]; var v: Node = a[1]; var k = kit()
	# straw, wound around itself, in half a barrel hoop
	k.ring("iron", .172, .186, V(0,.020,0), Vector3.ZERO, 26, 6); k.cyl("rope", .150, .03, V(0,.018,0), Vector3.ZERO, -1, 14)
	for i in 150:
		var g := rng.randf()*TAU; var r := rng.randf_range(.085,.178); var y := .022+.085*pow((r-.06)/.12,1.3)*rng.randf_range(.45,1.0); var w := rng.randf_range(.35,.75); var up := rng.randf_range(-.02,.035)
		var p := V(cos(g)*r,y,sin(g)*r); var q := V(cos(g+w*.5)*r*1.05,y+up*.7,sin(g+w*.5)*r*1.05); var e := V(cos(g+w)*r*1.02,maxf(y+up,.008),sin(g+w)*r*1.02); var m: String = pick(["rope","amber","cream","leaf_gold"])
		k.rod(m, p, q, .0035, -1, 4); k.rod(m, q, e, .0035, .0015, 4)
	node(v, k, "Nest")
	var e := un(v, "Egg", V(0,.030,0), V(5,0,-9)); var pts := []
	for n in 33: var u := n/32.0; pts.append([maxf(.146*pow(sin(PI*u),.94)*(1.0-.17*(1.0-2.0*(1.0-u))),.0004), .20-.20*cos(PI*u)])
	smooth_node(e, "Shell", round_mesh(pts, 56), shaded("props/egg.gdshader", {}))
	var li := OmniLight3D.new(); li.light_color = Color("ff8a3c"); li.light_energy = 0.0; li.omni_range = 1.7; li.omni_attenuation = 1.2; uniq(add(root, li, "EggLight", V(0,.22,0)))
	solids(root, [[V(.34,.10,.34),V(0,.05,0)],[V(.25,.38,.25),V(0,.24,0)]])
	area(root, "Interactable", "mysterious_egg", "Knock on the egg", V(.40,.50,.40), V(0,.25,0))
	for q in [["RockSound","egg_rock",-16.0],["KnockSound","egg_knock",-9.0],["ReplySound","egg_reply",-7.0],["HumSound","egg_hum",-11.0]]: sound(root, q[0], "effects/"+q[1], "Effects", V(0,.2,0), q[2]+6.0, 3.0); root.get_node(q[0]).max_db = {HumSound=-1.0, RockSound=-4.0}.get(q[0], 2.0)
	save(root, "props/mysterious_egg.tscn")
func flying(k, own := .06, o := {}) -> ArrayMesh:
	var m: ArrayMesh = k.mesh()
	for i in m.get_surface_count():
		var from: ShaderMaterial = m.surface_get_material(i); var c: Color = Color(from.get_shader_parameter("albedo")) if from.get_shader_parameter("albedo") != null else Color.GRAY; var v := {tint=c, own_light=own}; v.merge(o)
		if float(from.get_shader_parameter("emission_energy") if from.get_shader_parameter("emission_energy") != null else 0.0) > 0: v.emission = Color(from.get_shader_parameter("emission"))*1.6
		m.surface_set_material(i, shaded("climate/flyer.gdshader", v))
	return m
func far(p: Node, name: String, mesh: Mesh) -> MeshInstance3D:
	var n := MeshInstance3D.new(); n.mesh = mesh; n.cast_shadow = 0; n.gi_mode = 0; n.extra_cull_margin = 6.0; uniq(add(p, n, name)); return n
func passers31() -> void:
	var root := Node3D.new(); root.name = "PassersBy"; root.set_script(script_of("climate/passers_by.gd")); var k = kit(); var d := un(root, "Dragon")
	# the dragon, nose toward -Z: neck, a barrel of a chest, and a great deal of tail
	var line := [[-8.2,1.9,.42],[-7.0,1.75,.46],[-5.6,1.25,.52],[-4.2,.60,.68],[-2.6,.15,1.02],[-.8,.0,1.22],[1.2,.05,1.08],[3.0,.20,.76],[5.0,.32,.52],[7.4,.30,.34],[10.0,.15,.20],[12.6,.0,.07]]
	solid26(k, func(_u, t): return "amber" if t > .66 and t < .86 else "red_cap", 33, 12, func(u, t):
		var x: float = u*(line.size()-1); var i := mini(int(x), line.size()-2); var f := x-i; f = f*f*(3-2*f); var p: Array = line[i]; var q: Array = line[i+1]; var r: float = lerpf(p[2],q[2],f); var g: float = t*TAU
		return V(cos(g)*r*.88, lerpf(p[1],q[1],f)+sin(g)*r, lerpf(p[0],q[0],x-i)))
	k.ball("red_cap", .62, V(0,2.05,-8.7), V(.85,.78,1.15), 9, 6); k.box("red_cap", V(.62,.36,1.35), V(0,2.02,-9.7), V(6,0,0)); k.box("red_cap", V(.50,.15,1.15), V(0,1.70,-9.45), V(16,0,0)); k.ball("amber", .14, V(.40,2.30,-9.0)); k.ball("amber", .14, V(-.40,2.30,-9.0))
	for s in [-1,1]:
		k.rod("cream", V(s*.28,2.40,-8.4), V(s*.62,3.05,-7.3), .13, .02, 5); k.rod("cream", V(s*.36,2.0,-8.2), V(s*.85,2.15,-7.6), .09, .02, 5); k.rod("cream", V(s*.2,2.16,-10.3), V(s*.22,2.36,-10.25), .06, .02, 5)
		# tucked legs
		k.rod("red_cap", V(s*.75,-.55,2.0), V(s*.95,-1.25,3.3), .42, .24); k.rod("red_cap", V(s*.95,-1.25,3.3), V(s*.75,-1.15,4.9), .22, .13); k.rod("red_cap", V(s*.7,-.55,-2.6), V(s*.85,-1.2,-1.8), .30, .18); k.rod("red_cap", V(s*.85,-1.2,-1.8), V(s*.75,-1.35,-.8), .17, .10)
		# a wing: arm, four fingers and the skin between them
		var W := func(x: float, y: float, z: float) -> Vector3: return V(s*x,y,z)
		var hinge: Vector3 = W.call(.75,.65,-2.2); var elbow: Vector3 = W.call(4.0,1.15,-3.5); var wrist: Vector3 = W.call(7.0,1.0,-2.9); var tips := [W.call(13.4,.1,-.2), W.call(11.4,.0,3.6), W.call(8.0,.0,5.4), W.call(4.3,.1,5.0), W.call(.75,.35,3.2)]
		k.rod("red_cap", hinge, elbow, .34, .22); k.rod("red_cap", elbow, wrist, .22, .16); k.rod("cream", wrist, wrist+W.call(.35,.2,-.9), .11, .02, 5)
		for q in 3: k.rod("red_cap", wrist, tips[q], .13, .03, 5)
		k.rod("red_cap", elbow, tips[3], .13, .03, 5)
		var fan := func(o: Vector3, x: Vector3, y: Vector3) -> void:
			# the edge between two fingers hangs in a curve
			var mid := (x+y)*.5+(o-(x+y)*.5)*.20
			k.tri("plum", o, x, mid); k.tri("plum", o, mid, y)
		fan.call(wrist, tips[0], tips[1]); fan.call(wrist, tips[1], tips[2]); fan.call(wrist, tips[2], tips[3]); k.tri("plum", wrist, tips[3], elbow); fan.call(elbow, tips[3], tips[4]); k.tri("plum", elbow, tips[4], hinge)
	for i in 17:
		var z := -7.4+i*1.12; var y := 0.0; var r := .1
		for j in line.size()-1:
			if z >= line[j][0] and z <= line[j+1][0]: var f: float = (z-line[j][0])/(line[j+1][0]-line[j][0]); y = lerpf(line[j][1],line[j+1][1],f); r = lerpf(line[j][2],line[j+1][2],f)
		var h := .30+r*.55; k.tri("cream", V(0,y+r*.9,z-.34), V(0,y+r*.9,z+.40), V(0,y+r+h,z+.42))
	for s in [-1,1]: k.tri("plum", V(0,.02,11.6), V(s*.9,.05,12.9), V(0,.0,13.6))
	far(d, "DragonBody", flying(k, .10, {shoulder=.8, trail=.9, trail_from=2.5, trail_length=8.0}))
	var f := parts(d, "DragonFire", V(0,1.8,-10.6), {amount=60,life=1.3,v=[9.0,14.0],dir=V(0,-.15,-1),spread=9.0,gravity=V(0,2.0,0),damp=6.0,radius=.15,size=.55,curve=[[0,.25],[.5,1],[1,0]],colors=[Color(3.2,1.7,.6),Color(1.6,.25,.06)]}); f.visibility_aabb = AABB(V(-12,-12,-24), V(24,24,30)); f.emitting = false
	# the witch, three times life size, since nobody can tell from here
	var w := un(root, "Witch"); k = kit(); k.to(Transform3D(Basis.from_scale(Vector3.ONE*3.0), Vector3.ZERO))
	k.rod("wood_light", V(0,.02,-1.35), V(0,0,.75), .032, .032); k.rod("wood_light", V(0,.02,-1.35), V(0,.09,-1.62), .032, .024)
	for i in 26: var g := i*2.4; var r := .035+.05*(i%4)/3.0; k.rod(pick(["rope","amber","wood"]), V(cos(g)*.03,sin(g)*.03,.62), V(cos(g)*r*2.6,sin(g)*r*2.3-.02,1.45+.12*(i%3)), .020, .010, 4)
	k.ring("red_cap", .055, .085, V(0,0,.78), V(90,0,0), 10, 5)
	# leaning forward, both hands on the broom
	solid26(k, "plum_dark", 5, 10, func(u, t): var g: float = t*TAU; var r: float = lerpf(.24,.10,pow(u,.8)); return V(cos(g)*r*.85, .02+.62*u, .20-.26*u+sin(g)*r))
	for s in [-1,1]: k.rod("plum_dark", V(s*.11,.55,-.05), V(s*.13,.30,-.32), .062, .070); k.rod("cream", V(s*.13,.30,-.32), V(s*.03,.07,-.50), .034, .032); k.rod("plum_dark", V(s*.12,.06,.16), V(s*.16,-.20,-.10), .095, .070); k.rod("amber" if s > 0 else "cream", V(s*.16,-.20,-.10), V(s*.15,-.46,.10), .042, .036); k.ball("ink", .07, V(s*.15,-.49,.04), V(.8,.7,1.5), 7, 5)
	k.ball("cream", .125, V(0,.77,-.12), V(.95,1,1), 9, 7); k.rod("cream", V(0,.76,-.23), V(0,.73,-.34), .028, .010, 5)
	k.cyl("ink", .27, .022, V(0,.86,-.09), V(-10,0,0), -1, 14); k.cyl("ink", .135, .22, V(0,.96,-.07), V(-6,0,0), .070, 10); k.rod("ink", V(0,1.06,-.06), V(.03,1.24,.10), .070, .012, 7); k.cyl("amber", .140, .045, V(0,.885,-.085), V(-10,0,0), .132, 10)
	# a cat who has done this before
	k.ball("ink", .10, V(0,.13,.52), V(.85,1.25,1.0), 8, 6); k.ball("ink", .075, V(0,.29,.46), Vector3.ONE, 8, 6)
	for s in [-1,1]: k.rod("ink", V(s*.04,.34,.46), V(s*.055,.42,.46), .028, .004, 4)
	# the lantern in front
	k.rod("iron", V(0,.08,-1.60), V(0,-.10,-1.60), .008, -1, 4); k.box("iron", V(.11,.02,.11), V(0,-.10,-1.60)); k.box("window_light", V(.085,.12,.085), V(0,-.17,-1.60)); k.box("iron", V(.11,.02,.11), V(0,-.24,-1.60))
	far(w, "WitchBody", flying(k, .16, {shoulder=50.0}))
	k = kit(); k.to(Transform3D(Basis.from_scale(Vector3.ONE*3.0), Vector3.ZERO))
	for i in 6:
		var x := -.15+.05*i; var y := func(t: float, q: float) -> Vector3: return V(q*(1+t*1.0), .62-.10*t, .04+t*1.15)
		for j in 4: k.tri("red_cap" if i%2 else "plum", y.call(j/4.0,x), y.call((j+1)/4.0,x), y.call(j/4.0,x+.05)); k.tri("red_cap" if i%2 else "plum", y.call((j+1)/4.0,x), y.call((j+1)/4.0,x+.05), y.call(j/4.0,x+.05))
	for i in 7: var x := -.09+.03*i; k.rod("amber", V(x,.80,-.02), V(x*1.8,.60-.02*(i%3),.55+.06*(i%2)), .030, .008, 4)
	for i in 5: k.rod("ink", V(.02*sin(i),.08+.015*i,.60+.12*i), V(.02*sin(i+1),.095+.015*i,.72+.12*i), .020, -1, 4)
	far(w, "WitchCloth", flying(k, .16, {shoulder=50.0, trail=.34, trail_from=.2, trail_length=3.2}))
	var li := OmniLight3D.new(); li.light_color = Color("ffc070"); li.light_energy = 5.0; li.omni_range = 9.0; add(w, li, "Lantern", V(0,-.2,-4.6))
	var sp := parts(w, "WitchSparks", V(0,0,4.6), {amount=90,life=3.4,v=[.2,1.0],dir=V(0,-.3,1),spread=50.0,gravity=V(0,-.7,0),radius=.35,size=.13,smin=.5,smax=1.5,curve=[[0,.6],[.2,1],[1,0]],colors=[Color(2.4,1.7,.7),Color(.9,.4,1.6)]}); sp.visibility_aabb = AABB(V(-8,-14,-4), V(16,20,60)); sp.emitting = false
	for q in [["DragonCall","dragon_call",d,1.0],["WitchLaugh","witch_laugh",w,-4.0]]: sound(root, q[0], "effects/"+q[1], "Outside", Vector3.ZERO, q[3], 50.0); var n: Node = root.get_node(q[0]); n.max_distance = 600.0; n.max_db = -2.0; n.attenuation_filter_db = 0.0; n.reparent(q[2], false); uniq(n)
	save(root, "climate/passers_by.tscn")
func sight(id: String, text: String, needs: String) -> void:
	# the place is set by whoever flies
	var d: Resource = load("res://stars/sight_data.gd").new(); d.id = StringName(id); d.text = text; d.place = V(0,-500,0); d.reach = 4.0; var n: Array[StringName] = [StringName(needs)]; d.needs = n; ResourceSaver.save(d, "res://stars/sights/%s.tres" % id)
func sights31() -> void:
	sight("dragon", "A dragon, on its way somewhere. It does not look down. You feel that it knows.", "passer:dragon")
	sight("witch", "Somebody on a broom, with a lantern and a passenger. The passenger is a cat, and it is steering.", "passer:witch")
func words31() -> void:
	entry_8("jar_universe", 5, 40, "Some Night, Bottled", "Between the bell and the hammock stands a jar. Whatever is in it was not pickled.", "It holds one universe, lightly used. The Wizard tapped on the glass and there was a star more than before. They looked around to see whether anybody had noticed.", "star_made")
	entry_8("sky_tapped", 5, 41, "The Other Side of the Glass", "In the smallest place in the jar somebody is home. It would be polite to knock.", "The Wizard tapped on a very small sky. Shortly afterward, something tapped on theirs. They have been polite to the ceiling ever since.", "sky_tapped")
	entry_8("egg", 5, 42, "Not Breakfast", "Something on the hearthstone has not made up its mind. Knock.", "There is an egg by the fire. The Wizard knocked, and it knocked back. Neither of them has mentioned it to the toad.", "egg_answered")
	entry_8("saw_dragon", 5, 43, "Large, Red, Not Stopping", "In fair weather, by day, keep an eye on the far side of the valley.", "A dragon crossed the valley without looking down. The Wizard waved. It is not certain what they would have done if it had waved back.", "saw:dragon")
	entry_8("saw_witch", 5, 44, "Traffic, After Dark", "At night somebody has a longer way home than you.", "A witch went by on a broom, with a lantern in front and a cat behind. The Wizard has a tower instead, which is slower.", "saw:witch")
	say8("skull", [["star_made","You made a star. I made a coat rack once."],["sky_tapped","Do not answer it. I answered it once, and look at me."],["egg_answered","It knocks better than you do."],["egg_wiggled","The egg moved. I am not saying anything. I am only saying that it moved."],["saw:dragon","A dragon! I used to have a cousin. Same dragon."],["saw:witch","She never stops by. I would not, either, with a face like mine."]])
	say8("toad", [["egg_answered","I was an egg once. One of four thousand. Nobody knocked."],["egg_glowed","That is not indigestion. I know indigestion."],["saw:dragon","Nobody makes signs about not licking that."],["saw:witch","We used to know each other. She had more warts then."],["sky_tapped","If that was for me, I am out."]])
	say8("raven", [["saw:dragon","That one does not carry letters. That one IS the letter."],["saw:witch","No lights at the back. I have reported her twice."]])
	say8("reflection", [["star_made","A new star, and you made it. Try not to look like that about it."],["sky_tapped","It tapped. Stand up straight, somebody is looking in."],["saw:dragon","That is what presence looks like. Take notes."],["egg_answered","It knocked back. You have made a friend who cannot see you. Ideal."],["insult","There is a universe in that jar, and you are still the untidiest thing in here."]])

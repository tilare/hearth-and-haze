extends "build12.gd"
# The magic lantern, the bottled stars, the chessboard, and what the characters and the Grimoire say of them.
const STEPS14 := ["lantern14","stars14","chess14","words14","furnish9","room14","move15"]
const SHEET_AT := Vector3(3.395,3.10,-2.083)   # middle of the roller
const TO_CHAIR := Vector3(-.3907,0,.9205)
const STAND_AT := Vector3(1.0,0,1.70)   # below the tie beam
const CLOTH := Vector2(2.66,1.53)
const PICTURE := Vector2(2.56,1.44)
const PICTURE_TOP := .05
const LENS := Vector3(0,2.05,.30)
func _initialize() -> void:
	for f in DirAccess.get_files_at("res://materials"):
		if f.ends_with(".tres"): M[f.get_basename()] = load("res://materials/" + f)
	rng.seed = 99
	var only := OS.get_cmdline_user_args()
	for step in STEPS14:
		if step in only: call(step)
	print("BUILD14 DONE"); quit()
func sheet_frame() -> Transform3D:
	return Transform3D(Basis(V(0,1,0).cross(TO_CHAIR), V(0,1,0), TO_CHAIR), SHEET_AT)
func stand_frame() -> Transform3D:
	var d := SHEET_AT-STAND_AT; return Transform3D(Basis(V(0,1,0), atan2(d.x,d.z)), STAND_AT)
func shaded(path: String, values := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://"+path)
	for q in values: m.set_shader_parameter(q, values[q])
	return m
func lantern14() -> void:
	var a := start("MagicLantern", "props/magic_lantern.gd"); var root: Node = a[0]; var v: Node = a[1]; var S := stand_frame().affine_inverse()*sheet_frame()
	var middle := S*V(0,-PICTURE_TOP-PICTURE.y/2,0); var aim := (middle-LENS).normalized(); var k = kit(); var T := 1.12
	# hung from the tie beam behind the armchair, so nothing stands on the floor
	var up := 4.23-STAND_AT.y
	for x in [-1,1]: k.rod("brass", V(x*.128,LENS.y,0), V(x*.10,LENS.y+.46,0), .007); k.ball("brass", .016, V(x*.128,LENS.y,0))
	k.rod("brass", V(-.10,LENS.y+.46,0), V(.10,LENS.y+.46,0), .008); k.ring("brass", .020, .030, V(0,LENS.y+.485,0), V(90,0,0), 10, 4)
	k.rope("rope", [V(0,LENS.y+.50,0),V(.006,(LENS.y+.5+up)/2,0),V(0,up+.02,0)], .010)
	# around the beam and tied
	var beam := Transform3D(stand_frame().basis.inverse(), V(0,up+.12,0)); k.to(beam)
	for y in [-.128,.128]: k.rod("rope", V(0,y,-.128), V(0,y,.128), .011)
	for z in [-.128,.128]: k.rod("rope", V(0,-.128,z), V(0,.128,z), .011)
	k.ball("rope", .026, V(0,-.140,0)); k.to(Transform3D())
	# the lantern, tipped up toward the sheet
	var tip := Transform3D(Basis(V(1,0,0), -asin(aim.y)), LENS); k.to(tip)
	k.box("brass", V(.23,.24,.27), V(0,0,-.30)); k.box("copper", V(.25,.022,.29), V(0,.125,-.30)); k.box("copper", V(.25,.022,.29), V(0,-.125,-.30))
	k.cyl("copper", .068, .07, V(0,0,-.135), V(90,0,0), .068, 14); k.cyl("brass", .056, .12, V(0,0,-.06), V(90,0,0), .056, 14); k.ring("copper", .050, .068, V(0,0,-.002), V(90,0,0), 14, 5); k.ring("copper", .055, .066, V(0,0,-.09), V(90,0,0), 14, 5)
	k.cyl("copper", .060, .10, V(0,.185,-.32), Vector3.ZERO, .046, 10); k.cyl("brass", .078, .018, V(0,.250,-.32), Vector3.ZERO, .070, 10); k.cyl("copper", .085, .055, V(0,.292,-.32), Vector3.ZERO, .012, 10); k.ball("brass", .015, V(0,.325,-.32))
	for x in [-1,1]:
		k.ring("copper", .048, .062, V(x*.116,.0,-.30), V(0,0,90), 14, 4)
		k.rod("iron", V(x*.118,-.105,-.40), V(x*.118,.105,-.40), .006); k.ball("brass", .012, V(x*.128,0,-.215))
	k.rod("brass", V(.115,-.05,-.22), V(.170,-.05,-.22), .007); k.ball("wood_dark", .017, V(.178,-.05,-.22)); k.rod("iron", V(0,-.12,-.30), V(0,-.24,-.27), .022)
	node(v, k, "Model")
	k = kit(); k.to(tip)
	for x in [-1,1]: k.cyl("window_light", .050, .006, V(x*.115,0,-.30), V(0,0,90), -1, 14)
	for i in 5: k.box("window_light", V(.012,.05,.004), V(-.05+i*.025,.02,-.437))
	var panes := node(v, k, "Panes", Vector3.ZERO, false); panes.mesh.surface_set_material(0, shaded("materials/flat.gdshader", {albedo=Color("5a3a20"), emission=Color("ffb45a"), emission_energy=1.1, roughness=.4}))
	k = kit(); k.to(tip) # the moth, asleep against the glass
	for x in [-1,1]:
		for s in [-1,1]: k.tri("ink", V(x*.1195,.004,-.30), V(x*.1195,.026,-.30+s*.030), V(x*.1195,-.016,-.30+s*.024))
		k.box("ink", V(.003,.034,.007), V(x*.1195,.002,-.30))
	node(v, k, "Moth", Vector3.ZERO, false)
	uniq(add(v, Marker3D.new(), "Lens", LENS))
	var o := OmniLight3D.new(); o.set_script(script_of("room/flicker_light.gd")); o.light_color = Color("ffb566"); o.light_energy = .8; o.omni_range = 2.4; o.set("amount", .08); uniq(add(v, o, "LampGlow", LENS+V(0,.05,-.62)))
	# ---- what hangs from the beams
	var h: Node3D = add(root, Node3D.new(), "Hanging"); h.transform = S; k = kit()
	k.rod("wood_dark", V(-1.38,.03,-.02), V(1.38,.03,-.02), .038, -1, 9)
	for x in [-1.38,1.38]: k.ball("brass", .052, V(x,.03,-.02), V(1,1,1), 9, 5)
	for q in [[-.99,6.14],[.98,4.23]]: # straight up to the rafter and to the tie beam
		var x: float = q[0]; var y: float = q[1]-SHEET_AT.y; k.ring("rope", .040, .054, V(x,.03,-.02), V(0,0,90), 10, 4); k.rope("rope", [V(x,.07,-.02), V(x+.004,y*.5,-.02), V(x,y+.02,-.02)], .009); k.ball("rope", .024, V(x,y-.012,-.02))
	k.to(Transform3D(sheet_frame().basis.inverse(), V(.98,4.35-SHEET_AT.y,-.02)))
	for y in [-.128,.128]: k.rod("rope", V(0,y,-.128), V(0,y,.128), .010)
	for z in [-.128,.128]: k.rod("rope", V(0,-.128,z), V(0,.128,z), .010)
	k.to(Transform3D())
	for i in 5: k.rod("cream", V(-1.29,.03+.045*cos(i*TAU/5),-.02+.045*sin(i*TAU/5)), V(1.29,.03+.045*cos(i*TAU/5),-.02+.045*sin(i*TAU/5)), .017)
	node(h, k, "Roller")
	var pm := PlaneMesh.new(); pm.size = CLOTH; pm.subdivide_width = 26; pm.subdivide_depth = 20; pm.orientation = PlaneMesh.FACE_Z; pm.center_offset = V(0,-CLOTH.y/2,0)
	var sh := MeshInstance3D.new(); sh.mesh = pm; sh.material_override = shaded("props/lantern_sheet.gdshader", {cloth_size=CLOTH, picture_size=PICTURE, picture_top=PICTURE_TOP}); sh.cast_shadow = 0; sh.gi_mode = 0; sh.custom_aabb = AABB(V(-1.4,-CLOTH.y-.1,-.3),V(2.8,CLOTH.y+.2,.6))
	sh.set_meta("length", CLOTH.y); sh.set_meta("picture_size", PICTURE); sh.set_meta("picture_top", PICTURE_TOP); uniq(add(h, sh, "Sheet"))
	var bar: Node3D = uniq(add(h, Node3D.new(), "Bar")); k = kit(); k.rod("wood", V(-1.33,0,0), V(1.33,0,0), .017, -1, 7)
	for x in [-1.33,1.33]: k.ball("brass", .025, V(x,0,0))
	node(bar, k, "Model")
	var cord: Node3D = uniq(add(h, Node3D.new(), "Cord", V(-1.46,0,.02))); k = kit(); k.rope("rope", [V(.02,.05,-.03),V(0,-.3,0),V(.006,-1.0,0),V(0,-1.75,0)], .007); k.ball("brass", .020, V(0,-1.76,0)); k.cyl("plum", .012, .10, V(0,-1.82,0), Vector3.ZERO, .026, 8, V(1,1,1)); k.ring("brass", .014, .021, V(0,-1.785,0), Vector3.ZERO, 8, 4); node(cord, k, "Model")
	# ---- light
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var c := []; var n := []; var lens_x := S.basis.x
	for q in [[-1,0],[1,0],[1,1],[-1,1]]:
		c.append(S*V(q[0]*PICTURE.x/2,-PICTURE_TOP-q[1]*PICTURE.y,0)); n.append(LENS+lens_x*q[0]*.035+V(0,.035-.07*q[1],0))
	for i in 4:
		var j := (i+1)%4
		for q in [[n[i],0.0],[c[i],1.0],[c[j],1.0],[n[i],0.0],[c[j],1.0],[n[j],0.0]]: st.set_uv(Vector2(q[1],0)); st.add_vertex(q[0])
	var bm := MeshInstance3D.new(); bm.mesh = st.commit(); bm.material_override = shaded("props/lantern_beam.gdshader"); bm.cast_shadow = 0; bm.gi_mode = 0; uniq(add(root, bm, "Beam"))
	var rl := AreaLight3D.new(); rl.area_size = PICTURE; rl.area_range = 7.5; rl.light_specular = .3; rl.light_volumetric_fog_energy = .4; uniq(add(root, rl, "RoomLight")); rl.transform = Transform3D(S.basis*Basis(V(0,1,0),PI), middle+S.basis.z*.12)
	var sp := SpotLight3D.new(); sp.spot_range = 6.5; sp.spot_angle = 17.0; sp.spot_attenuation = .4; sp.light_cull_mask = 16; sp.light_specular = 0; sp.light_volumetric_fog_energy = 0; uniq(add(root, sp, "SmokeLight")); sp.transform = Transform3D(Basis.looking_at(aim), LENS)
	# ---- use
	solids(root, [[V(.26,.42,.46),V(0,LENS.y+.05,0)]])
	area(root, "Interactable", "magic_lantern", "Light the magic lantern", V(.46,.70,.66), V(0,LENS.y+.05,.02))
	var cu := area(root, "CordUse", "sheet_cord", "Pull down the sheet", V(.24,1.1,.24), Vector3.ZERO); cu.transform = S*Transform3D(Basis(), V(-1.46,-1.45,.02)); cu.set("reach", 4.8)
	var su := area(root, "SheetUse", "lantern_sheet", "Choose what to watch", V(PICTURE.x,PICTURE.y,.10), Vector3.ZERO); su.transform = Transform3D(S.basis, middle); su.set("reach", 6.8)
	var le := Node3D.new(); le.set_script(script_of("interaction/lean_in.gd")); add(root, le, "LeanIn"); le.transform = Transform3D(S.basis, middle+S.basis.z*1.5); le.set("interactable", su); le.set("fov", 54.0); le.set("from_seat", true); le.set("hint", "Mouse to point, click and scroll     Keys to type     Alt + Left to go back     Right mouse to sit back")
	var p := Node.new(); p.set_script(script_of("props/lantern_picture.gd")); add(root, p, "Picture"); var fr := SubViewport.new(); fr.render_target_update_mode = SubViewport.UPDATE_DISABLED; fr.disable_3d = true; fr.size = Vector2i(2,2); add(p, fr, "Frame")
	for q in [["DownSound","sheet_down",middle,-8.0],["UpSound","sheet_up",middle,-9.0],["OnSound","lantern_on",LENS,-9.0],["OffSound","lantern_off",LENS,-9.0]]: sound(root, q[0], "effects/"+q[1], "Effects", q[2], q[3]); root.get_node(q[0]).max_db = -6.0
	save(root, "props/magic_lantern.tscn")

# A turned shape from [radius, height] pairs, smooth, closed at the bottom.
func lathe(points: Array, sides := 24) -> ArrayMesh:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); st.set_smooth_group(0); var c := Curve3D.new()
	for q in points: c.add_point(V(q[0],q[1],0))
	for i in points.size()-1:
		for j in sides:
			var g := j*TAU/sides; var h := (j+1)*TAU/sides; var f := func(q: Array, t: float) -> Vector3: return V(cos(t)*q[0],q[1],sin(t)*q[0])
			var A: Vector3 = f.call(points[i],g); var B: Vector3 = f.call(points[i],h); var E: Vector3 = f.call(points[i+1],h); var D: Vector3 = f.call(points[i+1],g)
			for q in [A,B,E,A,E,D]: st.add_vertex(q)
	st.index(); st.generate_normals(); return st.commit()
func stars14() -> void:
	var m := shaded("materials/star_tincture.gdshader"); ResourceSaver.save(m, "res://materials/star_tincture.tres"); m = load("res://materials/star_tincture.tres")
	var small := shaded("materials/star_tincture.gdshader", {level=.066, stars_per_meter=120.0, haze=Color(.12,.35,.8), mist=Color(.1,.65,.7)})
	var root := Node3D.new(); root.name = "StarTincture"; var k = kit()
	var b := MeshInstance3D.new(); b.mesh = lathe([[.0,.002],[.036,.002],[.054,.012],[.067,.032],[.072,.056],[.067,.080],[.052,.102],[.034,.119],[.024,.132],[.021,.150],[.021,.168],[.028,.172],[.028,.178],[.018,.179]]); b.material_override = m; add(root, b, "Flask")
	k.cyl("wood_light", .017, .030, V(0,.190,0), Vector3.ZERO, .021, 9); k.ring("brass", .021, .027, V(0,.146,0), Vector3.ZERO, 14, 4); k.rod("rope", V(.024,.146,.006), V(.040,.112,.052), .0016); k.star("amber", .015, .0, Vector2.ZERO, 5)
	k.data["amber"][0] = moved(k.data["amber"][0], V(.041,.100,.062))
	var at := V(-.098,0,.055); var u := MeshInstance3D.new(); u.mesh = lathe([[.0,.001],[.024,.001],[.028,.008],[.028,.062],[.022,.074],[.014,.082],[.013,.096],[.018,.099],[.012,.101]], 16); u.material_override = small; add(root, u, "Vial", at)
	k.cyl("wood_light", .010, .020, at+V(0,.106,0), Vector3.ZERO, .013, 8); node(root, k, "Fittings")
	var o := OmniLight3D.new(); o.light_color = Color("7f8dff"); o.light_energy = .38; o.omni_range = .75; o.light_specular = .2; add(root, o, "Glow", V(-.02,.11,.13))
	var s := parts(root, "Sparks", V(-.02,.12,0), {amount=9, life=3.2, radius=.075, v=[.01,.04], spread=60.0, gravity=V(0,.012,0), size=.0045, turb=.25, curve=[[0,0],[.3,1],[.7,.7],[1,0]], colors=[Color(.8,.9,1,1),Color(.7,.6,1,0)]}); if s: s.preprocess = 3.0
	save(root, "props/star_tincture.tscn")
	var p := "res://props/apothecary_table.tscn"; var t := FileAccess.get_file_as_string(p); var old := 'path="res://assets/models/quaternius_fantasy_props/Potion_4.gltf"'
	var line := t.find(old)
	if line >= 0:
		var from := t.rfind("[ext_resource", line); var to := t.find("]", line)+1; t = t.substr(0,from)+'[ext_resource type="PackedScene" path="res://props/star_tincture.tscn" id="10_ft0f0"]'+t.substr(to); write(p, t)
func moved(vs: PackedVector3Array, by: Vector3) -> PackedVector3Array:
	for i in vs.size(): vs[i] += by
	return vs

const SQUARE := .047
func piece(k, kind: String, m: String, trim: String) -> void:
	k.cyl(m, .0175, .006, V(0,.003,0), Vector3.ZERO, .0165, 10); k.cyl(m, .015, .005, V(0,.008,0), Vector3.ZERO, .011, 10)
	match kind:
		"p": k.cyl(m, .010, .016, V(0,.018,0), Vector3.ZERO, .006, 8); k.ball(m, .0095, V(0,.031,0), Vector3.ONE, 8, 5)
		"r":
			k.cyl(m, .0115, .026, V(0,.022,0), Vector3.ZERO, .0095, 8); k.cyl(m, .0135, .008, V(0,.038,0), Vector3.ZERO, .0135, 8)
			for i in 4: k.box(m, V(.007,.006,.007), V(cos(i*PI/2)*.0095,.044,sin(i*PI/2)*.0095), V(0,-i*90,0))
		"n":
			k.cyl(m, .011, .012, V(0,.016,0), Vector3.ZERO, .009, 8); k.rod(m, V(0,.018,-.003), V(0,.040,.001), .0095, .0080, 6); k.rod(m, V(0,.042,-.001), V(0,.036,.017), .0085, .0055, 6)
			for x in [-.004,.004]: k.rod(m, V(x,.044,-.003), V(x,.054,-.005), .003, .001, 4)
		"b": # small pointed hats: these are the wizards
			k.cyl(m, .0095, .026, V(0,.023,0), Vector3.ZERO, .006, 8); k.ball(m, .0085, V(0,.038,0), Vector3.ONE, 8, 5); k.cyl(trim, .0135, .002, V(0,.0425,0), Vector3.ZERO, .0135, 10); k.cyl(trim, .008, .022, V(0,.053,0), Vector3.ZERO, .0008, 8)
		"q":
			k.cyl(m, .0115, .036, V(0,.028,0), Vector3.ZERO, .0065, 9); k.cyl(m, .007, .010, V(0,.050,0), Vector3.ZERO, .0125, 9); k.ball(trim, .0055, V(0,.060,0), Vector3.ONE, 7, 5)
			for i in 6: k.ball(trim, .0024, V(cos(i*TAU/6)*.0115,.0565,sin(i*TAU/6)*.0115), Vector3.ONE, 5, 3)
		"k":
			k.cyl(m, .0125, .040, V(0,.030,0), Vector3.ZERO, .0075, 9); k.cyl(m, .008, .011, V(0,.055,0), Vector3.ZERO, .012, 9); k.box(trim, V(.004,.016,.004), V(0,.068,0)); k.box(trim, V(.011,.004,.004), V(0,.069,0))
func chess14() -> void:
	var root := Node3D.new(); root.name = "Chessboard"; root.set_script(script_of("props/chessboard.gd")); var v: Node = add(root, Node3D.new(), "Visual"); var k = kit(); var T := .285
	# a low table, for sitting beside on a cushion
	k.box("wood_dark", V(.50,.030,.50), V(0,T-.030,0)); k.box("wood", V(.44,.020,.44), V(0,T-.007,0))
	for x in [-1,1]:
		for z in [-1,1]: k.rod("wood_dark", V(x*.20,T-.04,z*.20), V(x*.225,.0,z*.225), .023, .016); k.ball("brass", .010, V(x*.232,T-.012,z*.232), Vector3.ONE, 6, 4)
	for i in 4: k.box("wood_dark", V(.42,.045,.016), V(sin(i*PI/2)*.205,T-.065,cos(i*PI/2)*.205), V(0,i*90,0))
	for r in 8:
		for c in 8: k.box("bone" if (r+c)%2==0 else "plum_dark", V(SQUARE,.006,SQUARE), V((c-3.5)*SQUARE,T+.004,(r-3.5)*SQUARE))
	for i in 4: k.box("amber", V(.390,.009,.006), V(sin(i*PI/2)*.192,T+.0045,cos(i*PI/2)*.192), V(0,i*90,0))
	node(v, k, "Table")
	# Anderssen against Kieseritzky, London 1851, after the last move. Black has just noticed.
	var all: Node = uniq(add(v, Node3D.new(), "Pieces")); all.position = V(0,T+.007,0); var meshes := {}; var rows := "r1bk3r/p2pBpNp/n4n2/1p1NP2P/6P1/3P4/P1P1K3/q5b1".split("/"); var count := {}
	var names := {p="Pawn", r="Rook", n="Knight", b="Bishop", q="Queen", k="King"}; var put := []
	for r in 8:
		var c := 0
		for ch in rows[r]:
			if ch.is_valid_int(): c += int(ch); continue
			put.append([ch, V((c-3.5)*SQUARE,0,(r-3.5)*SQUARE), "abcdefgh"[c]+str(8-r)]); c += 1
	for q in [["Q",V(.224,-.010,.03)],["R",V(.224,-.010,.075)],["R",V(.224,-.010,-.075)],["B",V(.224,-.010,-.03)],["p",V(-.224,-.010,-.04)],["p",V(-.224,-.010,.01)],["b",V(-.224,-.010,.06)]]: put.append(q+[""])
	for q in put:
		var white: bool = q[0] == q[0].to_upper(); var kind: String = q[0].to_lower()
		if not meshes.has(q[0]): k = kit(); piece(k, kind, "cream" if white else "leather", "amber" if white else "brass"); meshes[q[0]] = k.mesh()
		var title: String = ("White" if white else "Black")+names[kind]; count[title] = count.get(title,0)+1
		var n := MeshInstance3D.new(); n.mesh = meshes[q[0]]; add(all, n, title+str(count[title]), q[1]+V(rng.randf_range(-.003,.003),0,rng.randf_range(-.003,.003)), V(0,(180 if white else 0)+rng.randf_range(-12,12),0)); n.set_meta("square", q[2])
	solids(root, [[V(.50,.30,.50),V(0,.15,0)]]); area(root, "Interactable", "chessboard", "Consider the position", V(.56,.42,.56), V(0,.21,0))
	save(root, "props/chessboard.tscn")

func words14() -> void:
	for q in [["moving_pictures",20,"The Restless Bedsheet","Behind the armchair waits a lamp that would rather be a window. Pull the cord.","Small people in a bright rectangle did things all evening. The Wizard did none of them, and felt very well informed.","picture"],
		["thrown_stars",21,"Things the Sky No Longer Needs","One of the glass's sands is blue-white and in a hurry. Turn it over, then look north.","Several hundred stars left without notice. The Wizard made one wish, forgot which, and approved of the arrangement.","weather:meteor_shower"]]:
		entry_11(q[0],q[1],q[2],q[3],q[4],q[5]); var e: Resource = load("res://codex/entries/%s.tres" % q[0]); e.section = 5; ResourceSaver.save(e, "res://codex/entries/%s.tres" % q[0])
	for q in [["skull", [["picture","Everyone in it is flat and nobody can touch anything. I feel seen."],["picture","Tell me how it ends. I always miss the end. It is how I got here."],["weather:meteor_shower","Rocks, on fire, falling. Minus points for repetition. Plus points for commitment."],["used:chessboard","Mate, in one, a hundred and some years ago. Black still wants a second opinion."],["chat","The sheet has been talking for a while now. I was told I talk too much.","picture"]]],
		["toad", [["picture","The sheet has learned to speak. I give it a week."],["used:chessboard","I sacrificed both rooks and the queen. Or somebody did. I was sitting right here."],["weather:meteor_shower","One of those used to be somewhere. Think about that. Or do not."],["chat","I play the bishops. They have the better hats."]]],
		["raven", [["weather:meteor_shower","Shiny! Falling! All of it! And I have only the one beak!"],["picture","There is a tiny raven in the sheet and it owes me money."]]]]:
		var p := "res://characters/data/%s.tres" % q[0]; var c: Resource = load(p); var lines: Array[SpokenLine] = []; var had := {}
		for l in c.lines: lines.append(l); had[l.text] = 1
		for w in q[1]:
			if had.has(w[1]): continue
			var l: Resource = load("res://characters/spoken_line.gd").new(); l.topic = StringName(w[0]); l.text = w[1]
			var n: Array[StringName] = []
			for x in w.slice(2): n.append(StringName(x))
			l.needs = n; lines.append(l)
		c.lines = lines; print(q[0], " ", ResourceSaver.save(c, p))

# Puts both props into the room, as text, because of the MultiMeshes there.
func room14() -> void:
	var p := "res://room/tower_room.tscn"; var s := FileAccess.get_file_as_string(p)
	for q in [["MagicLantern","magic_lantern",stand_frame()],["Chessboard","chessboard",Transform3D(Basis(V(0,1,0),deg_to_rad(139)),V(-2.33,0,-2.33))]]:
		if s.contains(q[1]+".tscn"): continue
		s = s.insert(s.find("[ext_resource"), '[ext_resource type="PackedScene" path="res://props/%s.tscn" id="%s_14"]\n' % [q[1],q[1]])
		var t: Transform3D = q[2]; var b := t.basis
		s = s.strip_edges(false)+'\n\n[node name="%s" parent="Props" instance=ExtResource("%s_14")]\ntransform = Transform3D(%s)\n' % [q[0],q[1], ", ".join([b.x.x,b.y.x,b.z.x,b.x.y,b.y.y,b.z.y,b.x.z,b.y.z,b.z.z,t.origin.x,t.origin.y,t.origin.z].map(func(x): return str(snappedf(x,.00001))))]
	if not s.contains('&"picture"'): s = s.replace('likes = Array[StringName]([&"buzz:joint", &"tripping"])', 'likes = Array[StringName]([&"buzz:joint", &"tripping", &"picture"])')
	write(p, s)

# Puts everything back where the constants say, also when it is in the room already.
func move15() -> void:
	var p := "res://room/tower_room.tscn"; var s := FileAccess.get_file_as_string(p)
	for q in [["MagicLantern",stand_frame()],["Chessboard",Transform3D(Basis(V(0,1,0),deg_to_rad(139)),V(-2.33,0,-2.33))]]:
		var t: Transform3D = q[1]; var b := t.basis; var from := s.find('transform = ', s.find('[node name="%s" parent="Props"' % q[0])); var to := s.find("\n", from)
		s = s.substr(0,from)+"transform = Transform3D(%s)" % ", ".join([b.x.x,b.y.x,b.z.x,b.x.y,b.y.y,b.z.y,b.x.z,b.y.z,b.z.z,t.origin.x,t.origin.y,t.origin.z].map(func(x): return str(snappedf(x,.00001))))+s.substr(to)
	write(p, s)

extends "build10.gd"
# The kitchen: stove, kettle, tins, cabinet and teacup; what tea does; Grimoire entries.
const STEPS11 := ["teas11","entries11","lines11","cup11","kitchen11","mood11","furnish9"]
const HOME := 255.0
func _initialize() -> void:
	for f in DirAccess.get_files_at("res://materials"):
		if f.ends_with(".tres"): M[f.get_basename()] = load("res://materials/" + f)
	rng.seed = 99
	var only := OS.get_cmdline_user_args()
	for step in STEPS11:
		if only.is_empty() or step in only: call(step)
	print("BUILD11 DONE"); quit()
# A frame against the wall, seen from the kitchen's own origin.
func part(deg: float, r: float) -> Transform3D: return wall(HOME,0,5.0).affine_inverse() * wall(deg,0,r)
func lit_mat(col: Color, rough := .35) -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.albedo_color = col; m.roughness = rough; m.resource_local_to_scene = true; return m

func teas11() -> void:
	for q in [
		["dusk_chamomile",0,"Dusk Chamomile","Picked at the hour when flowers stop pretending to be busy.","The cup is empty, and so, pleasantly, are you.","a8812f","d9cfee","a48be0",.12,0.0],
		["hearthroot",1,"Hearthroot","It grows under chimneys, and only in families that argue politely.","Warm to the toes. The windows have given up being cold at you.","8a3216","f3cfae","ff9a4a",0.0,0.0],
		["starflower",2,"Starflower","Opens at night, closes when complimented.","A few of them did not dissolve. They are going around you now.","2f4f9a","bcd2ff","5f86ff",1.0,0.0],
		["thunderleaf",3,"Thunderleaf","Steep briefly. It is already in a hurry.","You have finished your tea, and possibly next week's.","4f7a1f","dff0a8","c8f04a",0.0,1.0]]:
		var d: Resource = load("res://tea/tea_data.gd").new(); d.id = StringName(q[0]); d.order = q[1]; d.title = q[2]; d.remark = q[3]; d.finished = q[4]; d.liquid = Color(q[5]); d.steam = Color(q[6]); d.tint = Color(q[7]); d.motes = q[8]; d.vigor = q[9]
		ResourceSaver.save(d, "res://tea/leaves/%s.tres" % q[0])
func tea(id: String) -> Resource: return load("res://tea/leaves/%s.tres" % id)
func entries11() -> void:
	entry_11("dusk_chamomile", 8, "Dusk Chamomile", "One tin smells of evening. Drink it all, and see who else gets sleepy.", "The candles lowered themselves. The Wizard sat very still, and the cat took this as an invitation.", "tea:dusk_chamomile")
	entry_11("hearthroot", 9, "Hearthroot", "A red tea for those whose windows have gone white.", "The frost left without being asked. The Wizard gave off a gentle heat, like a brick with hobbies.", "tea:hearthroot")
	entry_11("starflower", 10, "Starflower", "Blue leaves, best taken after dark, though they bring their own.", "Small lights kept The Wizard company as far as the balcony. They did not say what they wanted. Nobody asked.", "tea:starflower")
	entry_11("thunderleaf", 11, "Thunderleaf", "The tin hums. Finish the cup, then try to walk slowly.", "The Wizard crossed the room in record time, having nowhere to be. The floor is still a little charged.", "tea:thunderleaf")
	entry_11("every_leaf", 12, "The Whole Shelf", "Four tins stand in the kitchen. Be fair to all of them.", "Every tin has been opened and every cup finished. The kettle now hums when The Wizard walks past.", "every_leaf")
func entry_11(id: String, order: int, title: String, riddle: String, text: String, trigger: String) -> void:
	var d: Resource = load("res://codex/codex_entry.gd").new(); d.id = StringName(id); d.section = 2; d.order = order; d.title = title; d.riddle = riddle; d.text = text; d.trigger = StringName(trigger)
	ResourceSaver.save(d, "res://codex/entries/%s.tres" % id)
func lines11() -> void:
	for q in [["skull", [["kettle_sang","It screams, and everybody comes running. I tried that for years."],["tea:thunderleaf","Slow down. Some of us are watching, and have no neck."],["every_leaf","Four teas. I can smell none of them. Describe them. Slowly."],["chat","Is that chamomile? I used to have a nose for these things. I used to have a nose.","tea:dusk_chamomile"]]],
		["toad", [["kettle_sang","B flat. Slightly under. I say nothing."],["tea:dusk_chamomile","Now you are breathing properly. I was going to mention it."],["tea:hearthroot","You are warm. Do not sit on me."],["chat","I take mine cold, with a fly. I have stopped offering."]]],
		["raven", [["kettle_sang","Is somebody being murdered? No? Carry on."],["tea:starflower","You are covered in stars. On me they would be stolen property."]]]]:
		var p := "res://characters/data/%s.tres" % q[0]; var c: Resource = load(p); var lines: Array[SpokenLine] = []; var had := {}
		for l in c.lines: lines.append(l); had[l.text] = 1
		for w in q[1]:
			if had.has(w[1]): continue
			var l: Resource = load("res://characters/spoken_line.gd").new(); l.topic = StringName(w[0]); l.text = w[1]
			var n: Array[StringName] = []
			for k in w.slice(2): n.append(StringName(k))
			l.needs = n; lines.append(l)
		c.lines = lines; ResourceSaver.save(c, p)

func cup11() -> void:
	var t := item("Teacup", "items/teacup.gd", {hint="Hold left mouse to sip     Right mouse to put away", rest_position=V(.225,-.27,-.47), rest_degrees=V(4,8,0), mouth_position=V(0,-.125,-.19), mouth_degrees=V(38,6,0), raise_seconds=.45})
	var k = kit()
	k.cyl("cream", .044, .012, V(0,.006,0), Vector3.ZERO, .050, 14); k.cyl("slate", .052, .034, V(0,.029,0), Vector3.ZERO, .056, 14)
	for i in 14: # an open wall, so the tea shows
		var a := i*TAU/14; var b := (i+1)*TAU/14; var p := func(g: float, r: float, y: float) -> Vector3: return V(cos(g)*r,y,sin(g)*r)
		for q in [[.056,.046,.055,.098,"slate"],[.047,.046,.046,.098,"cream"],[.055,.098,.046,.098,"cream"]]:
			var A: Vector3 = p.call(a,q[0],q[1]); var B: Vector3 = p.call(b,q[0],q[1]); var D: Vector3 = p.call(a,q[2],q[3]); var E: Vector3 = p.call(b,q[2],q[3])
			k.tri(q[4],A,B,E); k.tri(q[4],A,E,D)
	k.cyl("cream", .047, .004, V(0,.012,0), Vector3.ZERO, .047, 14); k.ring("amber", .0535, .0575, V(0,.074,0), Vector3.ZERO, 14, 4)
	var pts := []
	for i in 9:
		var g := deg_to_rad(-72+144*i/8.0); pts.append(V(.056+cos(g)*.040-.010,.052+sin(g)*.032,0))
	k.rope("slate", pts, .0075, 6)
	for p in pts: k.ball("slate", .0076, p, Vector3.ONE, 6, 4)
	node(t, k, "Cup")
	var s := mi(t, cyl(.046,.004,-1,14), "beer", V(0,.05,0)); s.name = "Tea"; s.material_override = lit_mat(Color("a8812f"), .12); uniq(s)
	k = kit()
	for i in 6: k.ball("ink", .006, V(cos(i*1.9)*.024,.017,sin(i*1.9)*.020), V(1.4,.5,.8), 5, 3)
	uniq(node(t, k, "Dregs"))
	var st := parts(t, "CupSteam", V(0,.10,0), {amount=16, life=1.7, radius=.022, v=[.05,.10], spread=14.0, gravity=V(0,.05,0), size=.011, glow=false, alpha=true, turb=.35, curve=[[0,.3],[.45,1],[1,1.6]], colors=[Color(1,1,1,.20),Color(1,1,1,0)]}); st.process_material.resource_local_to_scene = true
	sound(t, "SipSound", "effects/tea_sip", "Effects", Vector3.ZERO, -7.0); t.get_node("SipSound").max_db = -6.0
	var mug: Node = load("res://items/tankard.tscn").instantiate(); var h: Node3D = mug.get_node("Hand"); mug.remove_child(h); un_own(h); add(t, h, "Hand", V(.094,.052,-.002))
	save(t, "items/teacup.tscn"); mug.free()
func un_own(n: Node) -> void:
	n.owner = null
	for c in n.get_children(): un_own(c)

func kitchen11() -> void:
	var a := start("Kitchen", "props/kitchen.gd"); var root: Node = a[0]; var v: Node = a[1]; var S := part(247.5,5.05); var B := part(262.5,5.10)
	# ---- the stove
	var k = kit(); k.to(S)
	k.box("iron", V(.86,.60,.56), V(0,.47,0)); k.box("soot", V(.80,.05,.50), V(0,.155,0)); k.box("iron", V(.94,.045,.64), V(0,.795,0)); k.box("copper", V(.95,.018,.65), V(0,.768,0))
	for x in [-.37,.37]:
		for z in [-.22,.22]: k.rod("iron", V(x,.16,z), V(x*1.10,.0,z*1.12), .036, .026)
	for x in [-.20,.20]:
		k.ring("soot", .098, .122, V(x,.819,.02), Vector3.ZERO, 16, 4); k.cyl("soot", .094, .008, V(x,.819,.02), Vector3.ZERO, -1, 16)
	k.box("soot", V(.40,.30,.03), V(-.20,.50,.285)); k.box("iron", V(.34,.24,.03), V(-.20,.50,.298)); k.box("soot", V(.34,.34,.03), V(.22,.48,.285)); k.box("iron", V(.29,.29,.03), V(.22,.48,.298))
	for i in 4: k.box("ember", V(.045,.13,.012), V(-.30+i*.066,.50,.309))
	for x in [-.045,.09]: k.ball("brass", .020, V(x,.50,.325))
	k.flat("copper", [0,.07,.035,0,0,-.07,-.035,0], .3155, Vector2(.23,.48)); k.rod("brass", V(-.40,.735,.36), V(.40,.735,.36), .012)
	for x in [-.38,.38]: k.rod("brass", V(x,.735,.30), V(x,.735,.365), .010)
	# a cloth over the rail
	for i in 4: k.box(["cream","sage","cream","sage"][i], V(.05,.24+.01*(i%2),.010), V(.16+i*.05,.615,.374)); k.box(["cream","sage","cream","sage"][i], V(.05,.15,.010), V(.16+i*.05,.66,.346))
	# flue, up and into the wall
	var f := V(-.24,.81,-.19); k.cyl("iron", .085, .05, f+V(0,.02,0), Vector3.ZERO, .072, 12); k.cyl("soot", .062, 1.42, f+V(0,.73,0), Vector3.ZERO, -1, 12); k.ball("soot", .066, f+V(0,1.44,0), Vector3.ONE, 12, 6); k.rod("soot", f+V(0,1.44,0), f+V(0,1.52,-.26), .061, -1, 12)
	for y in [.45,1.05]: k.ring("iron", .058, .074, f+V(0,y,0), Vector3.ZERO, 12, 4)
	k.ring("iron", .060, .095, f+V(0,1.50,-.185), V(73,0,0), 12, 4)
	# an iron pot that has been simmering at nothing since before anyone moved in
	k.ball("iron", .118, V(-.20,.905,.05), V(1,.74,1), 14, 7); k.ring("iron", .094, .116, V(-.20,.972,.05), Vector3.ZERO, 14, 4); k.cyl("copper", .100, .014, V(-.20,.983,.05), Vector3.ZERO, .085, 14); k.ball("brass", .016, V(-.20,1.0,.05))
	node(v, k, "Stove")
	# ---- counter
	k = kit(); k.to(B)
	k.box("wood", V(1.20,.72,.48), V(0,.46,0)); k.box("wood_dark", V(1.12,.10,.42), V(0,.05,-.01)); k.box("wood_light", V(1.28,.05,.56), V(0,.845,.0)); k.box("wood_dark", V(1.24,.018,.52), V(0,.812,0))
	for x in [-.29,.29]:
		k.box("wood_dark", V(.52,.42,.018), V(x,.34,.245)); k.box("wood", V(.42,.32,.018), V(x,.34,.254)); k.box("wood_dark", V(.52,.13,.018), V(x,.68,.245)); k.box("wood_light", V(.47,.085,.018), V(x,.68,.254)); k.ball("brass", .017, V(x,.68,.272)); k.ball("brass", .017, V(x*.30,.40,.272))
	k.box("wood_dark", V(.84,.075,.17), V(.115,.907,-.165)) # step for the tins
	k.cyl("clay", .050, .12, V(.54,.93,.02), Vector3.ZERO, .060, 10)
	for i in 4:
		var g := i*1.7; k.rod(["wood_light","copper","wood","brass"][i], V(.54+cos(g)*.02,.94,.02+sin(g)*.02), V(.54+cos(g)*.055,1.13+.02*i,.02+sin(g)*.05), .006); k.ball(["wood_light","copper","wood","brass"][i], .022, V(.54+cos(g)*.057,1.14+.02*i,.02+sin(g)*.052), V(1,1.35,.4), 7, 4)
	k.cyl("wood_light", .085, .014, V(-.42,.877,.10), Vector3.ZERO, .09, 14) # saucer
	k.box("wood", V(.34,.020,.22), V(.24,.880,.12), V(0,-9,0)); k.cyl("wood_dark", .014, .022, V(.375,.881,.10)) # board
	candle9(k, V(-.56,.87,-.14), .12, .024); k.cyl("brass", .045, .010, V(-.56,.875,-.14), Vector3.ZERO, .052, 10)
	# rail with ladles under the cabinet
	k.rod("iron", V(-.50,1.43,-.27), V(.50,1.43,-.27), .008)
	for i in 5:
		var x := -.40+i*.2; k.rod("iron" if i%2 else "copper", V(x,1.43,-.262), V(x,1.24-.015*i,-.262), .005); k.ball("iron" if i%2 else "copper", .030+.004*(i%3), V(x,1.215-.015*i,-.25), V(1,1,.5), 9, 5)
	node(v, k, "Counter")
	var cl := OmniLight3D.new(); cl.set_script(script_of("room/flicker_light.gd")); cl.light_color = Color("ffbe7a"); cl.light_energy = .75; cl.omni_range = 2.6; cl.set("follows_time", true); add(v, cl, "CounterLight", B*V(-.50,1.12,.04))
	var sl := OmniLight3D.new(); sl.set_script(script_of("room/flicker_light.gd")); sl.light_color = Color("ff8a45"); sl.light_energy = 1.1; sl.omni_range = 2.6; uniq(add(v, sl, "StoveLight", S*V(-.18,.46,.52)))
	# ---- cabinet
	k = kit(); var cz := -.15; k.to(B)
	k.box("wood_dark", V(1.14,.70,.02), V(0,1.88,cz-.13))
	for y in [1.52,1.88,2.24]: k.box("wood", V(1.14,.025,.27), V(0,y,cz))
	for x in [-.565,.565]: k.box("wood", V(.025,.745,.28), V(x,1.88,cz))
	k.box("wood_light", V(1.24,.045,.34), V(0,2.265,cz+.01)); k.box("wood_dark", V(1.18,.03,.30), V(0,1.50,cz))
	for i in 3: k.cyl("cream", .098-.004*i, .014, V(-.33,1.54+.016*i,cz+.0), Vector3.ZERO, .108-.004*i, 14)
	for q in [[-.40,"clay"],[-.26,"slate"]]: k.cyl(q[1], .040, .070, V(q[0],1.928,cz+.02), Vector3.ZERO, .047, 10)
	jar(k, V(.36,1.893,cz), .055, .14, "glass"); k.cyl("copper", .085, .045, V(.10,1.555,cz), Vector3.ZERO, .105, 12)
	for i in 5:
		var g := deg_to_rad(182+i*22); k.rod("cobweb", V(.545,2.225,cz+.02), V(.545,2.225,cz+.02)+V(cos(g),sin(g),.1)*.17, .0012, -1, 3)
	k.ball("amber", .008, V(.24,1.540,cz+.06), Vector3.ONE, 5, 3) # one crumb
	node(v, k, "Cabinet")
	for s in [-1,1]:
		var d: Node3D = add(v, Node3D.new(), "LeftDoor" if s < 0 else "RightDoor"); uniq(d); var piv := Node3D.new()
		# The hinge keeps the angle of the wall; the door turns inside it.
		v.remove_child(d); add(v, piv, "LeftHinge" if s < 0 else "RightHinge"); piv.transform = B*Transform3D(Basis(), V(s*.575,1.88,cz+.145)); add(piv, d, "LeftDoor" if s < 0 else "RightDoor")
		k = kit(); var w := .57; k.box("wood_light", V(w,.72,.022), V(-s*w/2,0,.011)); k.box("wood", V(w-.12,.60,.010), V(-s*w/2,0,.024)); k.star("amber", .075, .031, Vector2(-s*w/2,.10), 8); k.flat("amber", [-.09,0,0,-.05,.09,0,0,-.03], .031, Vector2(-s*w/2,-.12)); k.ball("brass", .017, V(-s*(w-.05),-.10,.036)); node(d, k, "Panel")
	# ---- tins
	var tins: Node = uniq(add(v, Node3D.new(), "Tins")); var ids := ["dusk_chamomile","hearthroot","starflower","thunderleaf"]; var looks := ["lilac","red_cap","slate","leaf"]; var list: Array[TeaData] = []
	for i in 4:
		var q := tea(ids[i]); list.append(q); var at := B*Transform3D(Basis(V(0,1,0),deg_to_rad([-6,4,-3,8][i])), V(-.17+i*.19,.945,-.165)); var slotn := Node3D.new(); add(tins, slotn, "Tin%d" % (i+1)); slotn.transform = Transform3D(at.basis, V(at.origin.x,0,at.origin.z))
		k = kit(); k.to(Transform3D(Basis(), V(0,at.origin.y,0))); k.cyl(looks[i], .058, .125, V(0,.0625,0), Vector3.ZERO, -1, 14); k.cyl("brass", .0605, .026, V(0,.134,0), Vector3.ZERO, .057, 14); k.ball("brass", .012, V(0,.152,0)); k.ring("brass", .056, .0605, V(0,.008,0), Vector3.ZERO, 14, 4); k.box("cream", V(.070,.058,.004), V(0,.066,.0575))
		match i:
			0: k.disc("amber", .013, .0605, Vector2(0,.066+at.origin.y), 8)
			1: k.flat("red_cap", [-.014,.052+at.origin.y,.014,.052+at.origin.y,0,.084+at.origin.y], .0605)
			2: k.star("slate", .020, .0605, Vector2(0,.066+at.origin.y), 5)
			3: k.flat("leaf", [.006,.090+at.origin.y,-.012,.064+at.origin.y,.0,.064+at.origin.y,-.006,.042+at.origin.y,.012,.068+at.origin.y,.0,.068+at.origin.y], .0605)
		node(slotn, k, "Model")
	root.set("teas", list)
	# ---- kettle
	var home_t := S*Transform3D(Basis(V(0,1,0),deg_to_rad(8)), V(.20,.824,.02)); var pot: Node3D = uniq(add(v, Node3D.new(), "Kettle")); pot.transform = home_t
	k = kit(); k.ball("copper", .118, V(0,.092,0), V(1,.80,1), 16, 8); k.cyl("copper", .098, .03, V(0,.015,0), Vector3.ZERO, .110, 16); k.ring("brass", .060, .072, V(0,.180,0), Vector3.ZERO, 14, 4)
	var sp := [V(.095,.075,0),V(.135,.095,0),V(.158,.135,0),V(.182,.168,0)]
	for i in 3: k.rod("copper", sp[i], sp[i+1], .026-.005*i, .021-.004*i, 9); k.ball("copper", .021-.004*i, sp[i+1], Vector3.ONE, 9, 5)
	var hp := []
	for i in 9:
		var g := PI*i/8.0; hp.append(V(cos(g)*.092,.165+sin(g)*.125,0))
	k.rope("iron", hp, .008, 6); k.rod("wood_dark", hp[3]+V(0,.002,0), hp[5]+V(0,.002,0), .015, -1, 8); node(pot, k, "Model")
	var lid: Node3D = uniq(add(pot, Node3D.new(), "KettleLid", V(0,.182,0))); k = kit(); k.cyl("copper", .062, .016, V(0,.006,0), Vector3.ZERO, .040, 14); k.ball("brass", .013, V(0,.026,0)); node(lid, k, "Model")
	var ks := parts(pot, "KettleSteam", V(.188,.180,0), {amount=40, life=1.6, radius=.012, v=[.22,.42], spread=13.0, dir=V(.55,1,0), gravity=V(0,.12,0), size=.026, glow=false, alpha=true, turb=.5, curve=[[0,.25],[.4,1],[1,1.9]], colors=[Color(.95,.95,1,.42),Color(.95,.95,1,0)]}); ks.emitting = false
	# ---- cup, where it is filled, and the stream
	var cup_at := B*Transform3D(Basis(V(0,1,0),deg_to_rad(-20)), V(-.42,.884,.10)); add(root, Node3D.new(), "Placeholder").free()
	var cu := area(root, "CupUse", "tea_cup", "Take the teacup", V(.20,.17,.18), Vector3.ZERO); cu.transform = B*Transform3D(Basis(), V(-.40,.955,.10))
	home(v, "CupHome", "teacup", cup_at.origin, V(0,rad_to_deg(cup_at.basis.get_euler().y),0), cu)
	var tilt := deg_to_rad(-38); var face := Basis(V(0,1,0), S.basis.get_euler().y + deg_to_rad(8)); var tip := face*Basis(V(0,0,1),tilt)*V(.182,.168,0); var spot9 := Marker3D.new(); uniq(add(v, spot9, "PourSpot")); spot9.transform = Transform3D(face*Basis(V(0,0,1),tilt), cup_at.origin + V(0,.215,0) - tip)
	var str := mi(v, cyl(.0045,.19,.0075,8), "beer", cup_at.origin + V(0,.118,0)); str.name = "TeaStream"; str.material_override = lit_mat(Color("a8812f"), .1); str.cast_shadow = 0; uniq(str)
	var pi9: Node3D = uniq(add(v, Node3D.new(), "Pinch", V(0,1.2,0))); var pm := lit_mat(Color("a8812f"), .9)
	for i in 7: mi(pi9, ball(.009,5,3), "leaf", V(cos(i*2.1)*.022,(i%3)*.012,sin(i*2.1)*.022), V(i*40,i*70,0), V(1.5,.4,.8), "Bit").material_override = pm
	# ---- solids and what can be used
	solids(root, []); var body: Node = root.get_node("Body")
	for q in [[S,V(.92,.82,.60),V(0,.41,0)],[B,V(1.26,.87,.54),V(0,.435,0)],[B,V(1.14,.76,.28),V(0,1.88,cz)]]:
		var cs := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = q[1]; cs.shape = bx; add(body, cs, "Shape"); cs.transform = q[0]*Transform3D(Basis(), q[2])
	for q in [["KettleUse","kettle","Put the kettle on",S,V(.34,.36,.30),V(.21,1.0,.02)],["CabinetUse","kitchen_cabinet","Open the cabinet",B,V(1.20,.80,.36),V(0,1.88,cz+.02)]]:
		area(root, q[0], q[1], q[2], q[4], Vector3.ZERO).transform = q[3]*Transform3D(Basis(), q[5])
	for i in 4: area(root, "Tin%d" % (i+1), "tea_"+ids[i], "Brew %s" % tea(ids[i]).title, V(.175,.21,.20), Vector3.ZERO).transform = B*Transform3D(Basis(), V(-.17+i*.19,1.02,-.155))
	for q in [["Whistle","kettle_whistle",-60.0,S*V(.2,1.0,0)],["Simmer","kettle_simmer",-60.0,S*V(.2,.9,0)],["PourSound","water_pour",-10.0,B*V(-.42,.95,.1)],["TinSound","tea_tin",-6.0,B*V(.1,1.0,-.1)],["DoorSound","cabinet_door",-6.0,B*V(0,1.9,0)]]:
		sound(root, q[0], "effects/"+q[1], "Effects", q[3], q[2], 3.0); root.get_node(q[0]).max_db = -8.0
	save(root, "props/kitchen.tscn")

func mood11() -> void:
	var p := edit("player/player.tscn")
	if p.has_node("TeaMood"): var o := p.get_node("TeaMood"); p.remove_child(o); o.free()
	var t := CanvasLayer.new(); t.layer = 0; t.set_script(script_of("player/tea_mood.gd")); add(p, t, "TeaMood"); t.set("player", p)
	var r := ColorRect.new(); add(t, r, "MoodView"); uniq(r); r.set_anchors_preset(Control.PRESET_FULL_RECT); r.mouse_filter = Control.MOUSE_FILTER_IGNORE; var m := ShaderMaterial.new(); m.shader = load("res://player/tea_mood.gdshader"); r.material = m
	var mo := parts(t, "Motes", Vector3.ZERO, {amount=110, life=6.0, radius=1.6, v=[.03,.10], spread=180.0, gravity=V(0,.012,0), size=.013, turb=.30, curve=[[0,0],[.2,1],[.5,.45],[.75,1],[1,0]], colors=[Color(1.5,1.9,3.4),Color(3.0,2.5,1.3)]}); mo.emitting = false; mo.process_material.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE_SURFACE; mo.visibility_aabb = AABB(V(-4,-4,-4), V(8,8,8))
	parts(t, "Sparks", Vector3.ZERO, {amount=12, life=.5, once=true, explode=.95, radius=.10, v=[.5,1.3], spread=75.0, gravity=V(0,-3.5,0), size=.007, colors=[Color(3.0,3.6,1.0),Color(1.2,1.8,.3)]})
	save(p, "player/player.tscn")

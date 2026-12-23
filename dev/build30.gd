extends "build27.gd"
# The wardrobe, what arrives for it, and what is said about it. The garments are written by garments30.py.
const CLOTHES := 3
const WW := .74
const WH := 1.86
const WD := .50
func _initialize() -> void:
	for f in DirAccess.get_files_at("res://materials"):
		if f.ends_with(".tres"): M[f.get_basename()] = load("res://materials/" + f)
	rng.seed = 30
	for step in ["wardrobe30","clothes30","parcels30","words30"]:
		if step in OS.get_cmdline_user_args(): call(step)
	print("BUILD30 DONE"); quit()
func door30(k, s: float) -> void:
	# hinge at the origin, the door goes to s
	var w := WW/2-.022; var h := 1.60; var x := s*w/2
	k.box("wood", V(w-.004,h,.022), V(x,0,0))
	for y in [-1,1]: k.box("wood_dark", V(w-.004,.07,.034), V(x,y*(h/2-.035),.002))
	for q in [.035,w-.037]: k.box("wood_dark", V(.062,h,.034), V(s*q,0,.002))
	k.box("wood_dark", V(w-.004,.055,.034), V(x,-.14,.002))
	for q in [[.33,.70],[-.46,.50]]: k.box("wood_light", V(w-.15,q[1]*.82,.010), V(x,q[0],.012))
	k.box("lilac", V(w-.03,h-.03,.004), V(x,0,-.013))
	# the left door has a moon, the right one stars, and below grows a mushroom each
	if s > 0:
		var c := []
		for i in 13: var g := PI/2+PI*i/12; c += [cos(g)*.080,sin(g)*.080]
		for i in range(1,12): var g := -PI/2-PI*i/12; c += [cos(g)*.040,sin(g)*.080]
		k.flat("brass", c, .020, Vector2(x+.028,.36))
	else:
		for q in [[0,.38,.052],[-.055,.24,.026],[.058,.50,.022],[.05,.22,.016]]: k.star("brass", q[2], .020, Vector2(x+q[0],q[1]))
	k.flat("red_cap", [-.060,.0,.060,.0,.050,.040,.024,.066,-.024,.066,-.050,.040], .020, Vector2(x,-.47)); k.flat("cream", [-.016,-.095,.016,-.095,.012,.0,-.012,.0], .020, Vector2(x,-.47))
	for q in [[-.022,.030,.009],[.020,.040,.008],[.030,.014,.006]]: k.disc("cream", q[2], .0215, Vector2(x+q[0],-.47+q[1]), 8)
	k.ball("brass", .017, V(s*(w-.037),-.02,.036), Vector3.ONE, 10, 6); k.cyl("brass", .024, .006, V(s*(w-.037),-.02,.021), V(90,0,0), -1, 12)
	for y in [-.62,.62]: k.cyl("brass", .009, .09, V(0,y,.012), Vector3.ZERO, -1, 8)
func wardrobe30() -> void:
	var a := start("Wardrobe", "props/wardrobe.gd"); var root: Node = a[0]; var v: Node = a[1]; var k = kit(); var F := WD/2
	k.box("wood", V(WW,WH-.14,.024), V(0,(WH+.10)/2-.02,-F+.012)); k.box("lilac", V(WW-.05,WH-.24,.004), V(0,WH/2+.03,-F+.027))
	for s in [-1,1]:
		k.box("wood", V(.026,WH-.16,WD-.03), V(s*(WW/2-.013),WH/2+.02,-.012)); k.box("wood_dark", V(.034,WH-.16,.030), V(s*(WW/2-.013),WH/2+.02,F-.042))
		for z in [-F+.05,F-.06]: k.ball("wood_dark", .045, V(s*(WW/2-.05),.042,z), V(1,.95,1), 10, 7)
	k.box("wood_dark", V(WW+.02,.05,WD), V(0,.105,-.002)); k.box("wood", V(WW-.05,.012,WD-.06), V(0,.136,-.01))
	k.box("wood_dark", V(WW+.02,.045,WD), V(0,WH-.075,-.002)); k.box("wood", V(WW+.055,.030,WD+.030), V(0,WH-.037,.004)); k.box("wood_dark", V(WW+.03,.022,WD+.012), V(0,WH-.011,.002)); k.box("brass", V(WW+.024,.007,.006), V(0,WH-.056,F))
	node(v, k, "Case")
	# everything else, on a rail behind
	k = kit(); k.rod("brass", V(-WW/2+.02,1.66,-.165), V(WW/2-.02,1.66,-.165), .008)
	var cols := ["plum","pine","slate","red_cap","sage","lavender","amber","plum_dark"]
	for i in 8:
		var x := -.295+.084*i; var l := .62+.13*absf(sin(i*2.3)); k.rope("brass", [V(x,1.672,-.165),V(x+.006,1.64,-.165),V(x,1.612,-.165)], .003, 4)
		k.cyl(cols[i], .052+.012*sin(i*1.7), l, V(x,1.61-l/2,-.170), V(0,i*21,0), .030, 9, V(.62,1,1))
	node(v, k, "Others", Vector3.ZERO, false)
	for s in [1,-1]:
		var d := un(v, "LeftDoor" if s > 0 else "RightDoor", V(-s*(WW/2-.018),.93,F-.012)); uniq(d); k = kit(); door30(k, s); node(d, k, "Leaf")
	var n: Node3D = load("res://player/wizard/wizard_body.tscn").instantiate(); n.is_empty = true; n.layers = 1; n.scale = Vector3.ONE*.60; uniq(add(v, n, "Nobody", V(0,.142,.015), V(0,180,0))); n.scale = Vector3.ONE*.60; n.visible = false
	var li := OmniLight3D.new(); li.light_color = Color("ffdca8"); li.light_energy = 1.1; li.omni_range = 1.45; li.omni_attenuation = .8; li.light_specular = .3; uniq(add(root, li, "Light", V(.10,1.30,.50))); li.visible = false
	var g := parts(root, "Motes", V(0,.95,.12), {amount=46,life=1.5,once=true,explode=.85,v=[.12,.4],dir=V(0,1,0),spread=180.0,gravity=V(0,.12,0),radius=.30,damp=.3,smin=.5,smax=1.2,size=.012,curve=[[0,0],[.15,1],[1,0]],colors=[Color("ffe6a8"),Color("c9a4ff")]}); uniq(g); g.emitting = false
	solids(root, [[V(WW+.03,WH,WD),V(0,WH/2,0)]])
	area(root, "Interactable", "wardrobe", "Open the wardrobe", V(WW+.05,WH-.04,WD+.12), V(0,WH/2,.02))
	var l := Node3D.new(); l.set_script(script_of("interaction/lean_in.gd")); add(root, l, "LeanIn", V(0,.95,1.30), V(-6,0,0)); l.interactable = root.get_node("Interactable"); l.fov = 60.0; l.hint = "A and D choose a piece     Wheel to go through them     Click to wear it     Mouse to turn it around     Space to step back"
	sound(root, "DoorSound", "effects/cabinet_door", "Effects", V(0,1,.25), -13.0, 3.0); sound(root, "FlipSound", "effects/letter", "Effects", V(0,1,.2), -20.0, 3.0); sound(root, "WearSound", "effects/sheet_down", "Effects", V(0,1,.2), -13.0, 3.0)
	save(root, "props/wardrobe.tscn")
func clothes30() -> void:
	catch27("river_robe", "Somebody's robe", "Good cloth, one careful owner, and an eel in the sleeve. The eel has left. The robe goes in the wardrobe.", CLOTHES, func(k):
		k.rod("wood", V(-.13,-.06,0), V(.13,-.06,0), .009); k.rope("brass", [V(0,-.06,0),V(0,-.02,0),V(.014,-.006,0),V(0,.0,0)], .003)
		for i in 9: var x := -.12+.03*i; k.rod("weed_teal" if i%2 else "slate", V(x*.75,-.07,.016*(i%2)), V(x*1.35,-.56-.03*sin(i*2.1),.024*(i%2)), .024, .030, 6)
		for s in [-1,1]: k.rod("weed_teal", V(s*.10,-.09,0), V(s*.21,-.33,.01), .030, .042, 7))
	catch27("sewing_box", "A sewing box", "Needle, orange thread, and a pattern for a row of fish. Unfinished. You carry it to the wardrobe.", CLOTHES, func(k):
		k.rope("rope", [V(-.08,-.14,0),V(-.04,-.03,0),V(0,0,0),V(.04,-.03,0),V(.08,-.14,0)], .005); k.box("wood_light", V(.20,.10,.13), V(0,-.19,0)); k.box("wood_dark", V(.21,.022,.14), V(0,-.135,0)); k.box("brass", V(.024,.03,.008), V(0,-.155,.070)); k.cyl("amber", .024, .05, V(.05,-.10,.0), V(0,0,90), -1, 10); k.rod("iron", V(.0,-.12,.03), V(-.05,-.07,.03), .0025))
	catch27("straw_hat", "A straw hat", "Still warm. Somebody down there is getting a sunburn. It goes in the wardrobe.", CLOTHES, func(k):
		k.cyl("amber", .155, .012, V(0,-.13,0), V(5,0,8), -1, 16); k.cyl("leaf_gold", .082, .095, V(.004,-.075,0), V(5,0,8), .062, 14); k.ring("red_cap", .076, .090, V(.003,-.112,0), V(5,0,8), 14, 5))
	catch27("waders", "A pair of waders", "Standing upright, and full of river. You pour the river back and keep the rest.", CLOTHES, func(k):
		for s in [-1,1]: k.cyl("pine_light", .042, .34, V(s*.062,-.22,0), V(0,0,-s*4), .055, 10); k.ball("pine_light", .050, V(s*.074,-.40,.045), V(.95,.75,1.7), 9, 5); k.box("amber", V(.095,.018,.18), V(s*.074,-.435,.045)); k.ring("amber", .050, .062, V(s*.050,-.052,0), Vector3.ZERO, 10, 5))
func parcels30() -> void:
	var root := Node3D.new(); root.name = "Parcel"; var k = kit(); k.box("paper", V(.19,.085,.14), V(0,.043,0)); k.box("rope", V(.194,.089,.010), V(0,.043,0)); k.box("rope", V(.010,.089,.144), V(0,.043,0))
	for s in [-1,1]: k.ring("rope", .010, .020, V(s*.018,.094,0), V(0,0,s*28), 9, 4)
	k.ball("red_cap", .013, V(0,.091,.0), V(1,.6,1), 8, 5); node(root, k, "Model"); save(root, "trinkets/scenes/parcel.tscn")
	var n := 0
	for q in [["black_parcel","A black parcel","Inside is a robe in raven black, and a hat. There is a note about the shoulders, and it is not flattering. Both go in the wardrobe."],
		["feather_parcel","A parcel of feathers","Sorted by size, with a needle. It seems to think that you would look better. They go in the wardrobe."],
		["sock_parcel","A parcel with two stockings","One is amber and one is teal. The raven insists that they are a pair. They go in the wardrobe."]]:
		n += 1; var d: Resource = load("res://trinkets/trinket_data.gd").new(); d.id = StringName(q[0]); d.order = n; d.title = q[1]; d.text = q[2]; d.scene = load("res://trinkets/scenes/parcel.tscn"); d.wearable = true; ResourceSaver.save(d, "res://trinkets/parcels/%s.tres" % q[0])
func words30() -> void:
	entry_8("dressed", 5, 30, "A Change of Robes", "There are clothes standing in a cupboard with nobody inside. Do them a favor.", "The Wizard put on something else. The tower took a moment to recognize them, and then pretended that it had known all along.", "dressed")
	entry_8("wardrobe_full", 5, 31, "Nothing to Wear", "The river has some of it, the raven has some of it, and the rest is waiting on the other side of a trip.", "Every hook is taken. The Wizard stood before the open doors for a long time, and then put on the plum one.", "wardrobe_full")
	say8("skull", [["dressed","New clothes. I remember clothes. Mostly the pockets."],["dressed","Turn around. No, all the way. Yes. That was better."],["dressed","I would wear that. I would wear anything."]])
	say8("toad", [["dressed","That is a color. I will say no more."],["dressed","I have worn the same skin for ages. Nobody writes about that."]])
	say8("raven", [["dressed","The shoulders are wrong. The shoulders are always wrong."]])
	say8("reflection", [["dressed","Finally. I have been wearing that old thing for your sake."],["dressed","We look like somebody who had a plan this morning."],["dressed","Oh, so we are doing this now. Very well. Hold still, it suits me."],["insult","New clothes, same contents."],["insult","You changed the robe. Noted. It was not the robe."]])

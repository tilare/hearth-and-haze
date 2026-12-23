extends "build7_data.gd"
# Stage 7: cat, skull, toad, raven, plant, watering can, letters and the trinket shelf.
const STEPS7 := ["cast","letters","trinkets","codex7","talker","cat7","skull7","toad7","raven7","plant7","can7","letter7","shelf7","water7","spots7"]
func _initialize() -> void:
	for f in DirAccess.get_files_at("res://materials"):
		if f.ends_with(".tres"):
			M[f.get_basename()] = load("res://materials/" + f)
	var only := OS.get_cmdline_user_args()
	for step in STEPS7:
		if only.is_empty() or step in only: call(step)
	print("BUILD7 DONE")
	quit()
func un(parent: Node, name: String, pos := Vector3.ZERO, rot := Vector3.ZERO) -> Node3D:
	return uniq(add(parent, Node3D.new(), name, pos, rot))
func voice_of(root: Node, id: String, pos: Vector3, idle := Vector2(120,280)) -> Node3D:
	var t: Node3D = load("res://characters/talker.tscn").instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	add(root, t, "Talker", pos)
	t.set("character", load("res://characters/data/%s.tres" % id)); t.set("idle_gap", idle)
	return t
func waterable(root: Node, pos: Vector3, refuses := false) -> void:
	if root.has_node("Waterable"): root.get_node("Waterable").free()
	var w := Node3D.new(); w.set_script(script_of("interaction/waterable.gd")); add(root, w, "Waterable", pos); w.set("refuses", refuses)

func talker() -> void:
	var t := Node3D.new(); t.name = "Talker"; t.set_script(script_of("characters/talker.gd"))
	var l := Label3D.new()
	l.font = load(FELL + "IMFellEnglish-Regular.ttf"); l.font_size = 52; l.outline_size = 18; l.pixel_size = .001; l.outline_modulate = Color(.08,.04,.10,1)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT; l.vertical_alignment = VERTICAL_ALIGNMENT_TOP; l.no_depth_test = true; l.render_priority = 20; l.outline_render_priority = 19; l.shaded = false; l.double_sided = false; l.line_spacing = -6; l.cast_shadow = 0
	add(t, l, "Label")
	var a := AudioStreamPlayer3D.new(); a.bus = "Voices"; a.unit_size = 4.0; a.max_db = 0.0; a.max_polyphony = 3; add(t, a, "Voice")
	save(t, "characters/talker.tscn")

# ---------- the cat
func cat7() -> void:
	var a := start("Cat", "props/cat.gd"); var root: Node = a[0]; var v: Node = a[1]
	var t := un(v, "Torso")
	sk(t, "cat", "Body", func(s):
		s.ellipsoid(V(0,.160,-.04), V(.215,.165,.28)); s.ellipsoid(V(0,.165,.13), V(.155,.140,.13))
		for x in [-1,1]: s.ellipsoid(V(x*.135,.105,-.13), V(.115,.105,.16)))
	sk(t, "cream", "Bib", func(s): s.ellipsoid(V(0,.135,.205), V(.105,.095,.075)))
	sk(t, "cat_stripe", "Stripes", func(s):
		for z in [-.225,-.145,-.06,.025]:
			var k := sqrt(1.0 - pow((z+.04)/.28, 2)); var p := []
			for i in 7:
				var g := deg_to_rad(-66 + i*22); p.append(V(sin(g)*.215*k, .16+cos(g)*.165*k, z - .012*absf(i-3)))
			loft(s, p, [RR(.004,.004),RR(.017,.007),RR(.020,.007),RR(.017,.007),RR(.004,.004)], V(0,0,1), 14, 6))
	var h := un(v, "Head", V(0,.165,.25))
	sk(h, "cat", "Skull", func(s): s.ellipsoid(V(0,.005,0), V(.122,.100,.100)))
	sk(h, "cream", "Muzzle", func(s):
		for x in [-1,1]: s.ellipsoid(V(x*.034,-.034,.076), V(.044,.034,.036))
		s.ellipsoid(V(0,-.058,.066), V(.032,.022,.030)))
	sk(h, "skin", "Nose", func(s): s.ellipsoid(V(0,-.012,.109), V(.013,.009,.009)))
	for x in [-1,1]:
		mi(h, cyl(.050,.085,0,4), "cat", V(x*.070,.110,-.008), V(-8,45,x*-16), V(1,1,.7), "Ear"); mi(h, cyl(.030,.056,0,4), "skin", V(x*.069,.104,.010), V(-8,45,x*-16), V(1,1,.5), "InnerEar")
		for i in 3: mi(h, box(.105,.0022,.0022), "cream", V(x*.112,-.030-.010*i,.084), V(0,x*22,x*(9-9*i)), Vector3.ONE, "Whisker")
	sk(h, "cat_stripe", "Brow", func(s):
		for x in [-.034,0,.034]: loft(s, [V(x,.063,.077),V(x*1.1,.088,.050),V(x*1.2,.103,.012)], [RR(.004,.003),RR(.0095,.005),RR(.004,.004)], V(1,0,0), 8, 6)
		for x in [-1,1]: loft(s, [V(x*.098,-.002,.054),V(x*.119,-.006,.018),V(x*.120,-.004,-.02)], [RR(.003),RR(.008,.005),RR(.003)], V(0,1,0), 8, 6))
	var eyes := un(h, "OpenEyes", V(0,.018,0))
	for x in [-1,1]:
		var e: Node = add(eyes, Node3D.new(), "LeftEye" if x < 0 else "RightEye", V(x*.047,0,.083), V(0,x*20,0))
		mi(e, ball(.0235,12,8), "amber", V(0,0,0), Vector3.ZERO, V(1,1,.55), "Iris")
		var p := un(e, "LeftPupil" if x < 0 else "RightPupil", V(0,0,.0105)); mi(p, ball(.0165,8,6), "ink", V(0,0,0), Vector3.ZERO, V(.32,1.05,.3), "Slit"); mi(e, ball(.004,5,3), "cream", V(.006,.009,.014), Vector3.ZERO, Vector3.ONE, "Glint")
	var shut := un(h, "ShutEyes", V(0,.012,0))
	sk(shut, "ink", "Lashes", func(s):
		for x in [-1,1]: loft(s, [V(x*.070,.006,.079),V(x*.047,-.005,.095),V(x*.025,.004,.101)], [RR(.0028),RR(.0044),RR(.0028)], V(0,1,0), 8, 5))
	sk(v, "cream", "TuckedPaw", func(s): s.ellipsoid(V(-.072,.034,.245), V(.044,.034,.066)))
	sk(v, "cat", "TuckedLeg", func(s): s.ellipsoid(V(-.082,.050,.170), V(.056,.050,.085)))
	var paw := un(v, "Paw", V(.072,.034,.245)); sk(paw, "cream", "Toes", func(s): s.ellipsoid(Vector3.ZERO, V(.044,.034,.066))); sk(paw, "cat", "Leg", func(s): s.ellipsoid(V(.010,.016,-.075), V(.056,.050,.085)))
	var tail := un(v, "Tail", V(.04,.045,-.27))
	var tp := [V(0,.01,0),V(.13,.005,-.035),V(.235,0,.07),V(.262,-.002,.24),V(.215,-.004,.40),V(.12,-.004,.475)]
	sk(tail, "cat", "Fur", func(s): loft(s, tp, [RR(.045),RR(.043),RR(.042),RR(.041),RR(.040),RR(.034)], V(0,1,0), 24, 9))
	sk(tail, "cat_stripe", "Rings", func(s):
		for u in [.30,.46,.62,.78,.93]: loft(s, [spline(tp,u-.03),spline(tp,u),spline(tp,u+.03)], [RR(.036),RR(.0455-.004*u),RR(.036)], V(0,1,0), 6, 9))
	# the player's left hand, palm down, fingers along -Z; the origin lies on the fur
	var hand := un(root, "Hand")
	var arm := V(-.62,.20,.76).normalized(); var w := V(-.004,.030,.070)
	skin(hand, func(s):
		loft(s, [V(0,.016,-.040),V(0,.020,-.012),V(0,.024,.026),w,w+arm*.03,w+arm*.07], [RR(.043,.013),RR(.047,.018),RR(.042,.022),RR(.034,.025),RR(.031,.026),RR(.031,.026)], V(1,0,0), 16, 10)
		for i in 4:
			var x := -.0345+i*.0230; var k: float = [.84,.97,1.0,.92][i]
			loft(s, [V(x*.95,.018,-.026),V(x*1.02,.017,-.062*k),V(x*1.06,.008,-.096*k),V(x*1.08,-.004,-.120*k)], [RR(.0125*k),RR(.0120*k),RR(.0110*k),RR(.0088*k)], V(1,0,0), 12)
		loft(s, [V(.030,.018,.030),V(.050,.013,.008),V(.062,.006,-.022),V(.066,-.002,-.046)], [RR(.0165),RR(.0145),RR(.0120),RR(.0092)], V(0,1,0), 12))
	sleeve(hand, w + arm*.03, arm, 1.3)
	var b: StaticBody3D = add(root, StaticBody3D.new(), "Body"); b.collision_mask = 0; shape(b, V(.44,.28,.62), V(0,.14,0))
	var i := area(root, "Interactable", "cat", "Pet the cat", V(.62,.46,.80), V(0,.22,.03)); area(root, "LapInteractable", "cat_lap", "Pet the cat", V(.62,.46,.80), V(0,.22,.03))
	lean(root, V(.10,.74,.96), V(0,.16,.02), i, "[Left mouse]  Stroke        [Right mouse]  Leave it in peace")
	waterable(root, V(0,.25,0), true)
	sound(root, "Purr", "voices/cat_purr", "Voices", V(0,.15,0), -50.0, 2.0); sound(root, "Voice", "voices/cat_meow", "Voices", V(0,.25,.25), -6.0, 3.0); sound(root, "PawSound", "effects/cat_paw", "Effects", V(0,.2,.3), -4.0, 3.0); sound(root, "LandSound", "effects/cat_land", "Effects", V(0,0,0), -3.0, 3.0)
	root.get_node("Purr").max_db = -4.0
	root.set("meow", load("res://assets/audio/voices/cat_meow.wav")); root.set("chirp", load("res://assets/audio/voices/cat_chirp.wav"))
	save(root, "props/cat.tscn")

# ---------- the skull, on a book, with a candle stub and a slate
func skull7() -> void:
	mat("slate", "2c3038", .85)
	var a := start("Skull", "props/skull.gd"); var root: Node = a[0]; var v: Node = a[1]
	mi(v, box(.21,.008,.25), "plum_dark", V(0,.004,.01), V(0,6,0), Vector3.ONE, "BookBack"); mi(v, box(.195,.030,.235), "cream", V(.003,.022,.01), V(0,6,0), Vector3.ONE, "BookPages"); mi(v, box(.21,.008,.25), "plum_dark", V(0,.040,.01), V(0,6,0), Vector3.ONE, "BookCover")
	var h := un(v, "Head", V(0,.112,0))
	sk(h, "bone", "Cranium", func(s):
		s.ellipsoid(V(0,.100,-.025), V(.098,.092,.120)); s.ellipsoid(V(0,.030,.045), V(.058,.050,.060))
		for x in [-1,1]:
			loft(s, [V(x*.084,.055,.010),V(x*.076,.036,.052),V(x*.040,.024,.090)], [RR(.011,.013),RR(.017,.015),RR(.013,.012)], V(0,1,0), 8, 7)
			loft(s, [V(x*.080,.088,.050),V(x*.046,.108,.088),V(x*.008,.092,.101)], [RR(.012,.010),RR(.014,.012),RR(.010,.010)], V(0,1,0), 8, 7)
		loft(s, [V(0,.098,.092),V(0,.074,.104),V(0,.060,.112)], [RR(.012,.010),RR(.010,.009),RR(.009,.006)], V(1,0,0), 6, 6))
	sk(h, "ink", "Sockets", func(s):
		for x in [-1,1]: s.ellipsoid(V(x*.040,.071,.073), V(.028,.026,.027))
		loft(s, [V(0,.056,.098),V(0,.042,.101),V(0,.034,.100)], [RR(.004,.004),RR(.010,.006),RR(.013,.005)], V(1,0,0), 6, 6))
	var eyes := un(h, "Eyes")
	for x in [-1,1]: mi(eyes, ball(.0095,8,5), "teal_glow", V(x*.040,.071,.095), Vector3.ZERO, Vector3.ONE, "Light")
	for i in 7:
		var g := deg_to_rad(-54+i*18); mi(h, box(.0125,.019,.009), "cream", V(sin(g)*.046,.004,.056+cos(g)*.044), V(4,rad_to_deg(g),0), Vector3.ONE, "Tooth")
	var j := un(h, "Jaw", V(0,.022,-.012))
	sk(j, "bone", "Mandible", func(s): loft(s, [V(-.066,.018,0),V(-.064,-.030,.018),V(-.044,-.042,.074),V(0,-.044,.106),V(.044,-.042,.074),V(.064,-.030,.018),V(.066,.018,0)], [RR(.010,.013),RR(.014,.014),RR(.016,.011),RR(.018,.013),RR(.016,.011),RR(.014,.014),RR(.010,.013)], V(0,1,0), 26, 8))
	for i in 6:
		var g := deg_to_rad(-45+i*18); mi(j, box(.011,.015,.008), "cream", V(sin(g)*.044,-.023,.060+cos(g)*.040), V(-4,rad_to_deg(g),0), Vector3.ONE, "Tooth")
	mi(h, cyl(.024,.042,.021,9), "wax", V(.012,.208,-.02), V(0,0,-4), Vector3.ONE, "Candle"); mi(h, cyl(.0025,.014,-1,5), "ink", V(.014,.235,-.02), Vector3.ZERO, Vector3.ONE, "Wick")
	sk(h, "wax", "Drips", func(s):
		s.ellipsoid(V(.012,.191,-.02), V(.034,.009,.034))
		for q in [[.045,.02,.135],[-.03,.045,.150],[.03,-.066,.150]]: loft(s, [V(.012,.196,-.02),V(.012+q[0]*.7,.186,-.02+q[1]*.7),V(.012+q[0]*1.15,q[2]+.006,-.02+q[1]*1.15)], [RR(.010,.006),RR(.009,.006),RR(.007,.007)], V(0,1,.01), 8, 6))
	var sl: Node = add(v, Node3D.new(), "Slate", V(.205,.0,.075), V(-14,-10,0))
	mi(sl, box(.145,.125,.008), "wood", V(0,.0625,0), Vector3.ZERO, Vector3.ONE, "Frame"); mi(sl, box(.125,.105,.004), "slate", V(0,.0625,.004), Vector3.ZERO, Vector3.ONE, "Board")
	var l := Label3D.new(); l.text = "best\n-"; l.font = load(FELL + "IMFellEnglish-Italic.ttf"); l.font_size = 64; l.pixel_size = .00066; l.modulate = Color("e9e4d6"); l.outline_size = 0; l.line_spacing = -16; l.double_sided = false; l.shaded = true; l.alpha_cut = Label3D.ALPHA_CUT_OPAQUE_PREPASS; l.cast_shadow = 0
	uniq(add(sl, l, "SlateText", V(0,.064,.0068)))
	mi(sl, cyl(.0035,.03,-1,6), "cream", V(.045,.004,.022), V(0,20,90), Vector3.ONE, "Chalk")
	area(root, "Interactable", "skull", "Address the skull", V(.30,.36,.32), V(0,.17,.01))
	voice_of(root, "skull", V(0,.44,0)); sound(root, "Chalk", "effects/chalk", "Effects", V(.2,.06,.08), -8.0, 3.0)
	save(root, "props/skull.tscn")

# ---------- the toad
func toad7() -> void:
	var a := start("Toad", "props/toad.gd"); var root: Node = a[0]; var v: Node = a[1]
	mi(v, cyl(.27,.34,.23,9), "wood", V(0,.17,0), Vector3.ZERO, Vector3.ONE, "Stool"); mi(v, cyl(.29,.07,.25,9), "plum", V(0,.37,0), Vector3.ZERO, Vector3.ONE, "Cushion")
	var t := un(v, "Torso", V(0,.395,0))
	sk(t, "toad", "Body", func(s):
		s.ellipsoid(V(0,.150,-.03), V(.245,.165,.205)); s.ellipsoid(V(0,.200,.05), V(.185,.120,.140))
		for x in [-1,1]:
			s.ellipsoid(V(x*.190,.065,-.01), V(.085,.070,.140)); loft(s, [V(x*.205,.030,.08),V(x*.225,.016,.15),V(x*.215,.010,.20)], [RR(.040,.018),RR(.044,.014),RR(.040,.009)], V(1,0,0), 8, 7)
			loft(s, [V(x*.130,.150,.110),V(x*.165,.085,.165),V(x*.120,.022,.205),V(x*.105,.010,.245)], [RR(.036),RR(.031),RR(.026,.022),RR(.036,.009)], V(1,0,0), 12, 8))
	sk(t, "toad_belly", "Belly", func(s): s.ellipsoid(V(0,.115,.062), V(.165,.110,.145)))
	sk(t, "leaf", "Warts", func(s):
		for q in [[.10,.290,-.07,.020],[-.06,.312,-.05,.016],[.02,.312,-.10,.022],[-.13,.265,-.09,.018],[.17,.225,-.06,.017],[-.18,.205,-.03,.020],[.07,.265,-.16,.018],[-.05,.260,-.17,.016]]: s.ellipsoid(V(q[0],q[1],q[2]), V(q[3],q[3]*.75,q[3])))
	var h := un(v, "Head", V(0,.625,.06))
	sk(h, "toad", "Skull", func(s):
		s.ellipsoid(V(0,.022,.020), V(.172,.085,.142)); s.ellipsoid(V(0,-.018,.018), V(.158,.055,.135))
		for x in [-1,1]: s.ellipsoid(V(x*.092,.088,.045), V(.052,.050,.050)))
	sk(h, "toad_belly", "Chin", func(s): s.ellipsoid(V(0,-.034,.024), V(.146,.048,.134)))
	var lip := un(h, "Lip", V(0,-.004,0)); sk(lip, "ink", "Line", func(s): loft(s, [V(-.150,0,.052),V(-.090,0,.128),V(0,0,.161),V(.090,0,.128),V(.150,0,.052)], [RR(.003,.004),RR(.0034,.006),RR(.0036,.006),RR(.0034,.006),RR(.003,.004)], V(0,1,0), 18, 6))
	for x in [-1,1]:
		mi(h, ball(.042,12,8), "amber", V(x*.096,.097,.063), Vector3.ZERO, Vector3.ONE, "Eye"); mi(h, ball(.020,10,6), "ink", V(x*.100,.097,.098), V(0,x*12,0), V(1.35,.52,.45), "Pupil"); mi(h, ball(.004,5,3), "cream", V(x*.100+.010,.106,.107), Vector3.ZERO, Vector3.ONE, "Glint")
		var lid := un(h, "LeftLid" if x < 0 else "RightLid", V(x*.096,.097,.063), V(-37,0,0))
		sk(lid, "toad", "Skin", func(s): s.grid(12, 5, func(u,w): return [V(cos(u*TAU)*sin(w*PI*.5), cos(w*PI*.5), sin(u*TAU)*sin(w*PI*.5))*.0475, Color.BLACK], func(_u,_w): return Vector3.ZERO))
		mi(h, ball(.0055,5,3), "ink", V(x*.022,.030,.156), Vector3.ZERO, Vector3.ONE, "Nostril")
	var sac := un(h, "Sac", V(0,-.052,.070)); sk(sac, "toad_belly", "Throat", func(s): s.ellipsoid(V(0,-.012,.020), V(.108,.080,.088)))
	un(h, "Mouth", V(0,-.004,.150))
	# the coincidence with a brim
	var hat: Node = add(v, Node3D.new(), "Hat", V(-.34,.030,-.17), V(16,30,20))
	mi(hat, cyl(.155,.014,.150,12), "plum", V(0,0,0), Vector3.ZERO, Vector3.ONE, "Brim"); sk(hat, "plum", "Cone", func(s): loft(s, [V(0,-.01,0),V(0,.10,.0),V(.03,.20,.01),V(.10,.255,.02)], [RR(.092),RR(.072),RR(.044),RR(.012)], V(0,0,1), 12, 9)); mi(hat, cyl(.095,.022,.090,10), "amber", V(0,.022,0), Vector3.ZERO, Vector3.ONE, "Band")
	var fly := un(root, "Fly"); mi(fly, ball(.009,6,4), "ink", V(0,0,0), Vector3.ZERO, V(.8,.8,1.3), "Bug")
	for x in [-1,1]: mi(fly, box(.016,.001,.009), "cream", V(x*.010,.006,-.002), V(0,x*20,x*24), Vector3.ONE, "Wing")
	var tg := un(root, "Tongue"); mi(tg, box(.022,.010,1), "red_cap", V(0,0,-.5), Vector3.ZERO, Vector3.ONE, "Strip")
	for n in [fly, tg]:
		for c in n.get_children(): c.cast_shadow = 0
	solids(root, [[V(.5,.4,.5),V(0,.2,0)]])
	area(root, "Interactable", "toad", "Consult the toad", V(.60,.86,.60), V(0,.43,0))
	waterable(root, V(0,.65,0)); voice_of(root, "toad", V(0,.93,0)); sound(root, "Croak", "voices/toad_croak", "Voices", V(0,.6,.1), -10.0, 3.5)
	save(root, "props/toad.tscn")

# ---------- the raven and its perch
func raven7() -> void:
	mat("raven_sheen", "3a3550", .45)
	var a := start("RavenPerch", "props/raven_perch.gd"); var root: Node = a[0]; var v: Node = a[1]
	mi(v, cyl(.2,.08,.16), "stone_dark", V(0,.04,0), Vector3.ZERO, Vector3.ONE, "Foot"); mi(v, cyl(.035,1.4,.03,6), "wood", V(0,.75,0), Vector3.ZERO, Vector3.ONE, "Post"); mi(v, cyl(.028,.65,-1,6), "wood_dark", V(0,1.45,0), V(0,0,90), Vector3.ONE, "Bar")
	mi(v, box(.025,.025,.17), "wood_dark", V(0,1.300,.095), V(8,0,0), Vector3.ONE, "Arm"); mi(v, cyl(.055,.05,.090,10), "brass", V(0,1.322,.205), Vector3.ZERO, Vector3.ONE, "Bowl"); mi(v, cyl(.080,.004,-1,10), "iron", V(0,1.344,.205), Vector3.ZERO, Vector3.ONE, "BowlInside")
	mi(v, box(.035,.008,.2), "raven", V(-.22,1.485,.03), V(8,-35,0), Vector3.ONE, "Feather")
	var cr := un(v, "Crumbs", V(0,1.347,.205))
	for q in [[0,.008,0,.016],[.030,.006,.012,.012],[-.028,.006,.018,.013],[.010,.006,-.032,.012],[-.026,.006,-.020,.011],[.042,.005,-.018,.009],[.004,.016,.012,.010],[-.008,.005,.044,.010]]: mi(cr, box(q[3]*1.3,q[3],q[3]*1.1), "wood_light" if q[3] > .011 else "cream", V(q[0],q[1],q[2]), V(q[0]*900,q[2]*1400,20), Vector3.ONE, "Crumb")
	mi(v, box(.27,.016,.21), "wood", V(0,1.000,.125), Vector3.ZERO, Vector3.ONE, "TrayBoard"); mi(v, box(.27,.03,.012), "wood_dark", V(0,1.016,.226), Vector3.ZERO, Vector3.ONE, "TrayLip"); mi(v, box(.024,.13,.024), "wood_dark", V(0,.945,.085), V(-42,0,0), Vector3.ONE, "TrayBrace")
	var en := un(v, "Envelope", V(0,1.012,.135), V(0,-12,0)); mi(en, box(.17,.010,.115), "cream", V(0,.005,0), Vector3.ZERO, Vector3.ONE, "Paper"); mi(en, cyl(.015,.005,-1,9), "red_cap", V(0,.0125,.006), Vector3.ZERO, Vector3.ONE, "Seal")
	for x in [-1,1]: mi(en, box(.098,.0012,.003), "wood_light", V(x*.043,.0104,-.026), V(0,x*34,0), Vector3.ONE, "Fold")
	var po := un(v, "Pouch", V(0,1.008,.135)); sk(po, "leather", "Sack", func(s): loft(s, [V(0,0,0),V(0,.022,0),V(0,.052,0),V(0,.070,0),V(0,.090,0)], [RR(.036),RR(.044),RR(.030),RR(.013),RR(.026)], V(1,0,0), 14, 9)); mi(po, torus(.011,.019,10), "amber", V(0,.069,0), Vector3.ZERO, Vector3.ONE, "Tie")
	raven_bird(root)
	solids(root, [[V(.3,1.5,.3),V(0,.75,0)]])
	var i := area(root, "Interactable", "raven", "Leave crumbs for the raven", V(.75,.74,.62), V(0,1.58,.06)); shape(i, V(.38,1.22,.38), V(0,.60,0))
	area(root, "Tray", "raven_parcel", "Take the letter", V(.36,.24,.46), V(0,1.075,.08))
	sound(root, "Caw", "voices/raven_caw", "Voices", V(0,1.7,0), -1.0, 9.0); sound(root, "CrumbSound", "effects/crumbs", "Effects", V(0,1.35,.2), -6.0, 3.0)
	save(root, "props/raven_perch.tscn")
func raven_bird(root: Node) -> void:
	var r := Node3D.new(); r.set_script(script_of("characters/raven.gd")); add(root, r, "Raven", V(0,1.478,0))
	var m := un(r, "Model")
	sk(m, "raven", "Body", func(s):
		loft(s, [V(0,.090,-.170),V(0,.118,-.090),V(0,.150,.000),V(0,.205,.062),V(0,.250,.080)], [RR(.030,.022),RR(.068,.060),RR(.082,.082),RR(.062,.062),RR(.042,.044)], V(1,0,0), 18, 10)
		for x in [-1,1]: loft(s, [V(x*.034,.110,.000),V(x*.034,.075,.006),V(x*.033,.050,.004)], [RR(.026),RR(.021),RR(.010)], V(1,0,0), 8, 7))
	sk(m, "raven_sheen", "Hackles", func(s):
		for x in [-1,0,1]: loft(s, [V(x*.026,.232,.108),V(x*.032,.196,.124),V(x*.034,.160,.110)], [RR(.012,.006),RR(.015,.008),RR(.004,.004)], V(1,0,0), 8, 6))
	for x in [-1,1]:
		mi(m, cyl(.0055,.055,-1,5), "iron", V(x*.033,.028,.004), Vector3.ZERO, Vector3.ONE, "Leg")
		for g in [-26,0,26]: mi(m, box(.008,.007,.040), "iron", V(x*.033+sin(deg_to_rad(g))*.018,.002,.016), V(18,g,0), Vector3.ONE, "Toe")
	for g in [-16,-8,0,8,16]: mi(m, box(.030,.005,.150), "raven" if g % 16 == 0 else "raven_sheen", V(sin(deg_to_rad(g))*-.075,.082+absf(g)*-.0003,-.235), V(-10,g,0), Vector3.ONE, "TailFeather")
	var fo := un(m, "FoldedWings")
	for x in [-1,1]:
		sk(fo, "raven", "Shoulder", func(s): loft(s, [V(x*.060,.200,.046),V(x*.084,.165,-.020),V(x*.066,.125,-.110),V(x*.034,.098,-.205)], [RR(.030,.012),RR(.056,.016),RR(.040,.013),RR(.010,.007)], V(0,1,0), 14, 8))
		sk(fo, "raven_sheen", "Feathers", func(s):
			for k in 3: loft(s, [V(x*.092,.165-k*.022,-.020-k*.012),V(x*.080,.140-k*.019,-.090-k*.010),V(x*.052,.112-k*.010,-.165-k*.014)], [RR(.009,.005),RR(.012,.005),RR(.005,.004)], V(0,1,0), 8, 6))
	for x in [-1,1]:
		var w := un(m, "LeftWing" if x < 0 else "RightWing", V(x*.052,.185,.020))
		sk(w, "raven", "Span", func(s): s.sheet(14, 3, func(u, t):
			var back: float = .165 + .05*sin(u*PI) - .05*u*u; var jag: float = (.030 if int(roundf(u*14)) % 2 == 0 else 0.0)*smoothstep(.15,.5,u)
			return [V(x*u*.50, sin(u*PI)*.030 - t*.008, .062 + .035*sin(u*PI) - .085*u*u - t*(back + jag)), Color.BLACK]))
		w.hide()
	var h := un(m, "Head", V(0,.262,.085))
	sk(h, "raven", "Skull", func(s): s.ellipsoid(V(0,.014,.012), V(.046,.043,.056)))
	sk(h, "iron", "UpperBeak", func(s): loft(s, [V(0,.016,.048),V(0,.018,.088),V(0,.008,.124),V(0,-.008,.140)], [RR(.020,.017),RR(.015,.014),RR(.010,.010),RR(.004,.004)], V(1,0,0), 12, 7))
	var lb := un(h, "LowerBeak", V(0,.002,.046)); sk(lb, "iron", "Mandible", func(s): loft(s, [V(0,0,0),V(0,.001,.045),V(0,.001,.080)], [RR(.015,.009),RR(.011,.007),RR(.004,.004)], V(1,0,0), 8, 7))
	for x in [-1,1]: mi(h, ball(.0085,8,5), "amber", V(x*.037,.022,.036), Vector3.ZERO, V(.7,1,1), "Eye"); mi(h, ball(.0052,6,4), "ink", V(x*.0405,.022,.038), Vector3.ZERO, Vector3.ONE, "Pupil")
	voice_of(r, "raven", V(0,.44,0), Vector2(18,40)); sound(r, "Flap", "effects/wing_flap", "Effects", V(0,.15,0), -6.0, 5.0); sound(r, "Peck", "effects/raven_peck", "Effects", V(0,0,.2), -8.0, 3.0)
	r.hide()

# ---------- the plant
func plant7() -> void:
	var a := start("MoodyPlant", "props/moody_plant.gd"); var root: Node = a[0]; var v: Node = a[1]
	mi(v, cyl(.18,.38,.26,9), "clay", V(0,.19,0), Vector3.ZERO, Vector3.ONE, "Pot"); mi(v, cyl(.28,.07,-1,9), "clay", V(0,.39,0), Vector3.ZERO, Vector3.ONE, "Rim"); mi(v, cyl(.22,.025,-1,9), "clay", V(0,.0125,0), Vector3.ZERO, Vector3.ONE, "Saucer")
	uniq(mi(v, cyl(.24,.02,-1,9), "wood_dark", V(0,.422,0), Vector3.ZERO, Vector3.ONE, "Soil"))
	var c := un(v, "Crown", V(0,.425,0)); var ls := un(c, "Leaves")
	for i in 13:
		var ring: int = 0 if i < 6 else (1 if i < 10 else 2)
		var yaw: float = [i*60.0, 30.0+(i-6)*90.0, 75.0+(i-10)*120.0][ring]; var ln: float = [.50,.46,.38][ring]; var tilt: float = [1.02,.66,.34][ring]
		var l: Node = add(ls, Node3D.new(), "Leaf", Vector3.ZERO, V(0,yaw,0)); var b: Node = add(l, Node3D.new(), "Blade", V(0,0,.030-.008*ring)); b.set_meta("tilt", tilt); b.rotation.x = tilt
		sk(b, "leaf" if (i+ring) % 3 else "pine_light", "Surface", func(s): s.sheet(9, 4, func(u, t):
			var wd: float = .122*sin(PI*pow(u,.62)*.96+.04); var side: float = t-.5
			return [V(side*wd, u*ln*(1.0-.10*u), u*u*.15*ln + absf(side)*wd*.55 - .02*sin(u*PI)), Color.BLACK]))
	var st := un(c, "Stem"); sk(st, "leaf", "Stalk", func(s): loft(s, [V(0,-.01,0),V(.018,.18,.006),V(-.006,.36,.012),V(0,.52,.022)], [RR(.013),RR(.011),RR(.009),RR(.008)], V(1,0,0), 14, 7))
	var f := un(st, "Flower", V(0,.52,.022), V(16,0,0)); var ps := un(f, "Petals")
	for i in 12:
		var p: Node = add(ps, Node3D.new(), "Petal", V(0,.004*(i%2),0), V(0,i*30,0)); var b: Node = add(p, Node3D.new(), "Blade", V(0,0,.010)); var k := .92 if i % 2 else 1.08
		var q := Sculpt.new(); q.sheet(6, 4, func(u, t):
			var wd: float = .075*k*sin(PI*pow(u,.8)*.93+.07); var side: float = t-.5
			return [V(side*wd, u*.125*k, .030*u*u - .022*sin(u*PI) + side*side*wd*1.2), Color.BLACK])
		q.st.generate_normals(); q.st.index(); mi(b, q.st.commit(), "lilac", V(0,0,0), Vector3.ZERO, Vector3.ONE, "Surface")
	# the petal script turns the blade, whose only child is the mesh
	mi(f, ball(.021,9,6), "amber", V(0,.018,0), Vector3.ZERO, V(1,.8,1), "Heart"); mi(f, cyl(.008,.03,.020,7), "leaf", V(0,-.008,0), Vector3.ZERO, Vector3.ONE, "Cup")
	var g := OmniLight3D.new(); g.omni_range = 1.5; g.light_energy = 0; g.shadow_enabled = false; uniq(add(f, g, "FlowerGlow", V(0,.10,0)))
	parts(f, "Pollen", V(0,.06,0), {amount=9, life=4.0, radius=.05, dir=V(0,1,0), spread=60.0, gravity=V(0,.012,0), v=[.02,.06], colors=[Color(1.6,1.2,.6,1),Color(1.2,.8,.5,1)], size=.0032, turb=.08, curve=[[0,0],[.25,1],[1,0]]})
	var face: Node3D = load("res://trips/trip_face.tscn").instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE); add(v, face, "TripFace", V(0,.21,.225), V(-10,0,0)); face.scale = Vector3.ONE*1.05; face.set("part", 4); face.set("wakes_at", .6)
	solids(root, [[V(.5,.44,.5),V(0,.22,0)]])
	area(root, "Interactable", "plant", "Check on the plant", V(.72,1.15,.72), V(0,.575,0))
	waterable(root, V(0,.52,0)); sound(root, "BloomSound", "effects/plant_bloom", "Effects", V(0,.9,0), -2.0, 5.0)
	if ResourceLoader.exists("res://items/watering_can.tscn"):
		var i := area(root, "CanUse", "watering_can", "Take the watering can", V(.36,.34,.44), V(.50,.17,.24)); home(root, "CanHome", "watering_can", V(.50,0,.24), V(0,28,0), i)
	save(root, "props/moody_plant.tscn")
func can7() -> void:
	var r := item("WateringCan", "items/watering_can.gd", {hint="[Left mouse]  Hold to pour        [Right mouse]  Put away", rest_position=V(.27,-.36,-.52), rest_degrees=V(6,10,0), mouth_position=V(.15,-.25,-.56), mouth_degrees=V(-38,14,0), raise_seconds=.4})
	sk(r, "brass", "Can", func(s): loft(s, [V(0,.0,0),V(0,.03,0),V(0,.10,0),V(0,.150,0)], [RR(.080),RR(.084),RR(.078),RR(.056)], V(1,0,0), 14, 12))
	mi(r, cyl(.086,.012,-1,12), "iron", V(0,.028,0), Vector3.ZERO, Vector3.ONE, "Hoop"); mi(r, cyl(.050,.004,-1,12), "ink", V(0,.150,0), Vector3.ZERO, Vector3.ONE, "Opening")
	sk(r, "brass", "Spout", func(s): loft(s, [V(0,.035,-.060),V(0,.070,-.130),V(0,.140,-.190),V(0,.172,-.215)], [RR(.020),RR(.014),RR(.011),RR(.011)], V(1,0,0), 12, 8)); mi(r, cyl(.012,.030,.032,10), "brass", V(0,.182,-.226), V(-42,0,0), Vector3.ONE, "Rose")
	sk(r, "iron", "Handle", func(s): loft(s, [V(0,.142,.045),V(0,.176,.095),V(0,.130,.138),V(0,.070,.128),V(0,.040,.080)], [RR(.009,.007),RR(.011,.008),RR(.011,.009),RR(.011,.008),RR(.009,.007)], V(1,0,0), 18, 7))
	hand6(r, V(.004,.106,.134), V(-6,0,4), V(.42,-.9,.6))
	parts(r, "Water", V(0,.196,-.240), {amount=130, life=.62, radius=.016, dir=V(0,.35,-1), spread=2.5, gravity=V(0,-7.5,0), v=[.55,.8], colors=[Color(.62,.82,1.0,.85),Color(.7,.88,1.0,.5)], size=.0095, alpha=true, glow=false, curve=[[0,.8],[1,1]]}); r.get_node("Water").emitting = false; r.get_node("Water").local_coords = false
	sound(r, "PourSound", "effects/water_pour", "Effects", V(0,.2,-.24), -50.0, 3.0)
	save(r, "items/watering_can.tscn"); plant7()

# ---------- letters and the shelf
func letter7() -> void:
	mat("paper", "ecdcb6", .95, 0.0, "e2c48c", .16)
	var r := item("Letter", "items/letter.gd", {hint="[Left mouse]  Hold closer or lower        [Wheel]  Other letters        [Right mouse]  Put away", rest_position=V(.17,-.20,-.42), rest_degrees=V(-24,-14,-4), mouth_position=V(0,-.012,-.27), mouth_degrees=V(-3,0,0), raise_seconds=.45})
	sk(r, "paper", "Sheet", func(s): s.sheet(5, 8, func(u, t): return [V((u-.5)*.205, (t-.5)*.285, -.006*absf(sin(t*PI*3)) - .010*pow(u-.5,2)*4), Color.BLACK]))
	var l := Label3D.new(); l.font = load(FELL + "IMFellEnglish-Regular.ttf"); l.font_size = 52; l.pixel_size = .000222; l.width = 800; l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.outline_size = 0; l.modulate = Color("33202b"); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT; l.vertical_alignment = VERTICAL_ALIGNMENT_TOP; l.line_spacing = -2; l.double_sided = false; l.alpha_cut = Label3D.ALPHA_CUT_OPAQUE_PREPASS; l.cast_shadow = 0
	uniq(add(r, l, "Text", V(-.0888,.122,.0025)))
	var sm: ShaderMaterial = M["red_cap"].duplicate(); var seal := mi(r, cyl(.015,.005,.0135,10), "red_cap", V(.070,-.112,.002), V(90,0,0), Vector3.ONE, "Seal"); seal.material_override = sm; uniq(seal)
	pinch(r); var h: Node3D = r.get_node("Hand"); h.position = V(.082,-.142,-.002); h.rotation_degrees = V(0,0,-10)
	sound(r, "Rustle", "effects/letter", "Effects", V(0,0,0), -8.0, 3.0)
	save(r, "items/letter.tscn")
func shelf7() -> void:
	var a := start("TrinketShelf", "props/trinket_shelf.gd"); var root: Node = a[0]; var v: Node = a[1]
	for y in [0.0,.48]:
		mi(v, box(1.3,.05,.26), "wood", V(0,y,.13), Vector3.ZERO, Vector3.ONE, "Board")
		for x in [-.55,.55]: mi(v, box(.05,.14,.18), "wood_dark", V(x,y-.09,.09), Vector3.ZERO, Vector3.ONE, "Bracket")
	mi(v, cyl(.05,.12,.07), "clay", V(-.48,.085,.13), Vector3.ZERO, Vector3.ONE, "Cup"); mi(v, cyl(.058,.004,-1,8), "ink", V(-.48,.128,.13), Vector3.ZERO, Vector3.ONE, "CupInside")
	mi(v, ball(.05,5,3), "teal_glow", V(.24,.07,.14), Vector3.ZERO, Vector3.ONE, "Crystal"); mi(v, box(.09,.13,.07), "brass", V(.06,.57,.13), V(0,20,0), Vector3.ONE, "Box")
	var bt := un(v, "Buttons", V(-.48,.131,.13)); var cols := ["cream","red_cap","brass","orb","plum","bone","leaf","amber","lilac","iron"]
	for i in 10: var g := i*2.4; mi(bt, cyl(.015,.005,-1,9), cols[i], V(cos(g)*.030*sqrt(i/9.0),.003+i*.0045,sin(g)*.030*sqrt(i/9.0)), V(sin(g)*16,0,cos(g)*16), Vector3.ONE, "Button")
	var sl := un(v, "Slots")
	for q in [[-.30,.025],[-.33,.505],[-.13,.025],[.27,.505],[.05,.025],[-.53,.505],[.48,.505],[-.13,.505]]: add(sl, Marker3D.new(), "Slot", V(q[0],q[1],.15))
	# letter rack
	for z in [.045,.135,.215]: mi(v, box(.21,.09 if z > .1 else .15,.010), "wood_dark", V(.50,.025+(.045 if z > .1 else .075),z), Vector3.ZERO, Vector3.ONE, "Rack")
	mi(v, box(.21,.012,.18), "wood_dark", V(.50,.031,.13), Vector3.ZERO, Vector3.ONE, "RackBase")
	var ev := un(v, "Envelopes")
	for i in 8:
		var z := .062+i*.019 + (.012 if i > 3 else 0.0); var e: Node = add(ev, Node3D.new(), "Envelope", V(.50+.008*sin(i*2.1),.037,z), V(-7,sin(i*1.7)*3,sin(i*2.9)*3)); mi(e, box(.165,.118-.008*(i%3),.006), "cream" if i % 2 else "bone", V(0,.058,0), Vector3.ZERO, Vector3.ONE, "Paper")
	var lt := OmniLight3D.new(); lt.omni_range = .5; lt.light_energy = .5; lt.light_color = Color("ffd9a0"); lt.shadow_enabled = false; uniq(add(root, lt, "Highlight", V(0,.3,.3)))
	var face: Node3D = load("res://trips/trip_face.tscn").instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE); add(v, face, "TripFace", V(-.48,.09,.20)); face.scale = Vector3.ONE*.45; face.set("part", 4); face.set("wakes_at", .7)
	solids(root, [[V(1.3,.06,.26),V(0,0,.13)],[V(1.3,.06,.26),V(0,.48,.13)]])
	var i := area(root, "Interactable", "trinket_shelf", "Admire the trinket shelf", V(1.36,.95,.34), V(0,.32,.15)); var rk := area(root, "Rack", "letter_rack", "Read the letters", V(.25,.24,.40), V(.50,.12,.17))
	lean(root, V(0,.44,1.22), V(0,.19,.1), i, "[Wheel] or [A] [D]  Look along the shelf        [Right mouse]  Step back")
	home(root, "LetterHome", "letter", V(.50,.12,.15), V(0,0,0), null)
	sound(root, "TrinketSound", "effects/trinket", "Effects", V(0,.3,.2), -6.0, 6.0)
	save(root, "props/trinket_shelf.tscn")

# ---------- edits to existing scenes
func water7() -> void:
	var f := edit("props/fireplace.tscn"); waterable(f, V(0,.35,-.15)); save(f, "props/fireplace.tscn")
	var c := edit("props/armchair.tscn")
	if c.has_node("CatLap"): c.get_node("CatLap").free()
	spot(c, "CatLap", V(-.03,.455,.20), 58, 1, [], []).set("is_lap", true); save(c, "props/armchair.tscn")
func spot(p: Node, name: String, pos: Vector3, yaw: float, charm: float, likes: Array, hates: Array) -> Node:
	var m := Marker3D.new(); m.set_script(script_of("characters/cat_spot.gd")); add(p, m, name, pos, V(0,yaw,0)); m.set("charm", charm); m.gizmo_extents = .3
	var a: Array[StringName] = []; var b: Array[StringName] = []
	for k in likes: a.append(StringName(k))
	for k in hates: b.append(StringName(k))
	m.set("likes", a); m.set("hates", b)
	return m
func spots7() -> void:
	var t := edit("room/tower_room.tscn")
	if t.has_node("CatSpots"): t.get_node("CatSpots").free()
	var n: Node = add(t, Node3D.new(), "CatSpots")
	spot(n, "Hearth", V(3.60,.03,-.62), -60, 1.2, ["fire_lit","weather:snowfall","weather:blizzard"], [])
	spot(n, "WindowSill", V(-3.80,1.097,-3.80), 100, 1, ["weather:rain","weather:snowfall","time:morning"], [])
	spot(n, "Stool", V(1.60,.42,3.0), -150, .8, ["buzz:beer"], [])
	spot(n, "Crate", V(-4.90,.45,.43), 95, .8, ["music"], [])
	spot(n, "Rug", V(-.55,.035,-.75), 25, .9, ["buzz:joint","tripping"], [])
	spot(n, "OrbAlcove", V(-1.50,.01,3.75), 155, .6, ["time:night","tripping"], [])
	spot(n, "Arch", V(.75,.01,-4.35), 10, .9, ["time:day","time:morning","raven_here"], ["weather:rain","weather:thunderstorm","weather:blizzard","weather:snowfall"])
	save(t, "room/tower_room.tscn")

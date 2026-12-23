extends "build7.gd"
# Stage 8: lute, telescope, constellations, the small door and the watcher in the village.
const STEPS8 := ["figures","sights","entries8","lines8","lute8","telescope8","door8","watcher8","sounds8","room8"]
func _initialize() -> void:
	for f in DirAccess.get_files_at("res://materials"):
		if f.ends_with(".tres"):
			M[f.get_basename()] = load("res://materials/" + f)
	var only := OS.get_cmdline_user_args()
	for step in STEPS8:
		if only.is_empty() or step in only: call(step)
	print("BUILD8 DONE"); quit()
func P2(a: Array, c := Vector2.ZERO, k := 1.0, deg := 0.0) -> PackedVector2Array:
	var o := PackedVector2Array()
	for i in range(0, a.size(), 2): o.append(c + (Vector2(a[i], a[i+1])*k).rotated(deg_to_rad(deg)))
	return o
func figure(id: String, title: String, remark: String, c: Vector2, k: float, deg: float, stars: Array, sizes: Array, links: Array, strokes: Array, warm := -1) -> void:
	var d: Resource = load("res://stars/constellation_data.gd").new()
	d.id = StringName(id); d.title = title; d.remark = remark; d.stars = P2(stars, c, k, deg); d.sizes = PackedFloat32Array(sizes); d.links = PackedInt32Array(links); d.warm_star = warm
	var st: Array[PackedVector2Array] = []
	for s in strokes: st.append(P2(s, c, k, deg))
	d.strokes = st
	ResourceSaver.save(d, "res://stars/constellations/%s.tres" % id)
func figures() -> void:
	figure("the_idle_king", "The Idle King", "Seated since the beginning, and in no hurry to see how it ends.", Vector2(-33,7), 1.0, 0,
		[0,10.5, 0,5.5, -.5,0, -1,-5, 6,-5.2, 6.5,-11, -6.5,6], [1.0,.8,.85,1.0,.9,.85,.95], [0,1, 1,2, 2,3, 3,4, 4,5, 3,6],
		[[-2.6,8,-3.2,12,-1.4,10,0,13,1.4,10,3.2,12,2.6,8],[-2.6,8,-2.4,4.5,0,3.2,2.4,4.5,2.6,8],[-2.4,4,-3.6,0,-3.8,-7],[2.4,4,3.4,0,3.2,-3.4,8,-3.8,8.6,-11.5],[-7,9,-7,-12],[-7,-7.4,4.4,-7.4,4.6,-12]])
	figure("the_tipped_tankard", "The Tipped Tankard", "Still pouring. Nobody up there has thought to stand it upright, or wanted to.", Vector2(33,7), 1.0, -112,
		[-4,-5, 4,-5, 5,5.5, -5,5.5, 8.6,3.2, 8.2,-2.8, -2.5,12.5], [.95,.9,1.0,1.0,.8,.8,.9], [0,1, 1,2, 2,3, 3,0, 2,4, 4,5, 5,1, 3,6],
		[[-3,5.5,-3.6,8.5,-2.2,11,-3.2,14,-2,16],[-.5,5.5,-1.2,8,-.2,10.5],[2.4,5.5,2,7.2,2.8,8.6],[-4.6,2.6,4.6,2.6],[-4.3,-2.6,4.2,-2.6]])
	figure("the_unmoved_cat", "The Unmoved Cat", "Everything goes around it. It has decided not to make a thing of that.", Vector2(0,0), 1.0, 0,
		[-8,5.4, -3.4,5.8, 2.5,3.6, 8,-1.6, 3.5,-5.2, -5.2,-5.2, -5.8,.4], [.9,.9,.85,.9,.8,.8,1.0], [0,1, 1,2, 2,3, 3,4, 4,5, 5,6, 6,0],
		[[-8.8,1.5,-8.6,5,-8,6.4,-6.9,4.6,-4.6,4.7,-3.4,6.6,-2.7,4.6,-2.6,1.6,-4,-.8,-5.8,-1.3,-7.8,-.6,-8.8,1.5],[-2.6,2.8,2,4.6,6.6,3,8.8,-1.2,8,-4.6,4,-5.9,-5.6,-5.9,-7,-4.4,-6.6,-1.2],[-7.2,2,-6.6,1.5,-6,2],[-5,2,-4.4,1.5,-3.8,2],[4,-4.4,7.4,-3.4,9.8,-5.4,7,-7.2,2.6,-7]])
	figure("the_long_pipe", "The Long Pipe", "The warm one is lit. It has always been lit. You raise yours, a little.", Vector2(-27,-20), 1.0, 0,
		[-10,5.2, -5.4,2.2, -.6,.2, 4.2,-1, 8.6,-1.6, 10,3], [.75,.7,.75,.8,.85,1.0], [0,1, 1,2, 2,3, 3,4, 4,5],
		[[-10.8,5.4,-5.4,1.6,-.6,-.5,4.2,-1.7,7,-2.4,9.6,-2.6,11.6,-.6,11.8,3.2,8.2,3.2,7.8,.2,4.2,-.3,-.6,.9,-5.4,2.8,-10.4,6],[10,4.8,11.2,7,9.4,9,10.8,11.4,9.8,13]], 5)
	figure("the_ascending_toad", "The Ascending Toad", "Wide, low and enormously high. It appears to be wearing a hat.", Vector2(7,27), .92, 0,
		[-4.6,5.2, 4.6,5.2, 0,2.6, -10,-1.6, 10,-1.6, -6.6,-6.6, 6.6,-6.6, 0,-7.2], [1.0,1.0,.75,.85,.85,.8,.8,.85], [0,2, 2,1, 0,3, 3,5, 5,7, 7,6, 6,4, 4,1],
		[[-6.4,4,-6,6.6,-4.4,7.4,-2.8,6.4,-2,4.6,0,4.2,2,4.6,2.8,6.4,4.4,7.4,6,6.6,6.4,4],[-6,2,-3,.2,0,-.3,3,.2,6,2],[-6.4,4,-10.4,.6,-11.4,-3.4,-10.4,-7.2,-7,-8,0,-8.4,7,-8,10.4,-7.2,11.4,-3.4,10.4,.6,6.4,4],[-7.4,8.2,-1.6,8.6],[-6.6,8.4,-5.4,11,-2.6,14.2,-3,11,-2.4,8.6]])
func sight(id: String, text: String, place: Vector3, reach: float, needs := [], moon := false) -> void:
	var d: Resource = load("res://stars/sight_data.gd").new(); d.id = StringName(id); d.text = text; d.place = place; d.reach = reach; d.is_moon = moon
	var n: Array[StringName] = []
	for k in needs: n.append(StringName(k))
	d.needs = n; ResourceSaver.save(d, "res://stars/sights/%s.tres" % id)
func sights() -> void:
	sight("watcher", "Somebody small, on a small tower, with a small telescope. They are waving.", WATCH + V(0,10.6,0), 1.7, ["time:night"])
	sight("watcher_by_day", "A small tower, with a small telescope on it. It is pointed at you.", WATCH + V(0,10.6,0), 1.7)
	sight("village", "The village. Everybody down there is getting something done. You wish them well.", V(-47,-51,-190), 5.0)
	sight("village_night", "Warm windows. Behind one of them, somebody is telling the one about the wizard.", V(-47,-51,-190), 5.0, ["time:night"])
	sight("moon", "The moon. It has the look of somebody who has also been meaning to tidy up.", V(0,0,0), 3.2, ["time:night","weather:clear"], true)
	sight("raven", "That is a feather. That is also a feather. You may be too close to the raven.", V(-1.3,1.62,-7.3), 13.0, ["raven_here"])
	sight("mountain", "A mountain. It has been practicing sitting still for much longer than you have.", PEAK, 4.0)
	sight("mountain_winter", "Somebody has written \"hello\" in the snow up there. Or \"help\". It is a long way.", PEAK, 4.0, ["weather:snowfall"])
const WATCH := Vector3(-16,-55,-179)
const PEAK := Vector3(-69,112,-624)
func entry_8(id: String, section: int, order: int, title: String, riddle: String, text: String, trigger: String, needs := []) -> void:
	var d: Resource = load("res://codex/codex_entry.gd").new(); d.id = StringName(id); d.section = section; d.order = order; d.title = title; d.riddle = riddle; d.text = text; d.trigger = StringName(trigger)
	var n: Array[StringName] = []
	for k in needs: n.append(StringName(k))
	d.needs = n; ResourceSaver.save(d, "res://codex/entries/%s.tres" % id)
func entries8() -> void:
	entry_8("own_constellation", 3, 5, "A Constellation of One's Own", "Introduce five stars to each other, then step back and let them talk.", "It resembles nothing. The Wizard named it at once. I have checked, and it was there all along.", "constellation:own")
	entry_8("small_door", 5, 16, "The Downstairs Neighbor", "Under the shelf there is a door for somebody. Become somebody.", "The neighbor is very small, very polite, and has been keeping a list. The Wizard has promised to stomp less.", "small_door")
	entry_8("watcher", 5, 17, "Mutual Observation", "At night, look for whoever is looking. They are down there, being up late.", "They have a tower, a telescope and nothing to do. The Wizard waved for some time. It was like a mirror, but shorter.", "sight:watcher")
	entry_8("recital", 5, 18, "An Evening of Song", "Play the lute everything it knows, and do not put it down in between.", "The complete works, in one sitting. There was applause from inside the wall. I am choosing to find that charming.", "recital")
	entry_8("jam", 5, 19, "Session Musician", "When the horn is singing, sit in. Nobody will ask for your papers.", "The Wizard joined the record halfway through, and left before the end. I am told that this is called jazz.", "jam")
func say8(id: String, said: Array) -> void:
	var p := "res://characters/data/%s.tres" % id; var c: Resource = load(p); var lines: Array[SpokenLine] = []; var had := {}
	for l in c.lines: lines.append(l); had[l.text] = 1
	for q in said:
		if had.has(q[1]): continue
		var l: Resource = load("res://characters/spoken_line.gd").new(); l.topic = StringName(q[0]); l.text = q[1]
		var n: Array[StringName] = []
		for k in q.slice(2): n.append(StringName(k))
		l.needs = n; lines.append(l)
	c.lines = lines; ResourceSaver.save(c, p)
func lines8() -> void:
	say8("skull", [["melody:lullaby","You have put the fire to sleep. I have been trying to sleep for ninety years. Play it at me."], ["melody:lullaby","It snores. Listen. Fires snore."],
		["melody:unfinished_nap","You were gone for an hour. I counted. It is what I do."], ["melody:toads_waltz","He says that he does not dance. Watch him in the tankard."], ["melody:ravens_complaint","Do not call it. It will come. Oh, now you have done it."],
		["recital","I would clap. I want you to know that I would clap."], ["jam","You are half a beat behind the record. So was I, in life."], ["used:lute","Oh, it is one of those evenings."],
		["chat","You have been out there with the stars again. Did they ask about me?","found:sky/the_idle_king"], ["chat","I hear small footsteps in the wall. Either somebody lives there, or it is my conscience.","found:codex/small_door"]])
	say8("toad", [["melody:toads_waltz","That is a slow three. I have a slow three somewhere. I am not using it."], ["melody:lullaby","Good. It was talking too much."], ["recital","I have sat through worse. I have given worse. I am told."],
		["chat","So. You looked up. We will not speak of it. It is a good likeness, though.","found:sky/the_ascending_toad"], ["chat","There is a figure in the north sky, wearing a hat. Many figures wear hats.","found:sky/the_ascending_toad"], ["used:lute","Something slow, if you please. In three, if you must."]])
	say8("raven", [["melody:ravens_complaint","That was my grandmother's voice. Never do it again. Do it again."], ["chat","I have been up there. The stars. They are mostly gravel.","found:sky/the_long_pipe"], ["chat","The one in the village asks after you. I told them you were asleep. You were.","found:codex/watcher"], ["recital","I did not hate it. Tell anyone, and I will have your buttons."]])

func neck_basis() -> Basis:
	var y := V(-.93,.27,-.25).normalized(); var z := V(.16,.70,.70); z = (z - y*z.dot(y)).normalized(); return Basis(y.cross(z), y, z)
func lute8() -> void:
	var b := neck_basis(); var e := b.get_euler() * (180.0/PI); var hole := V(0,.24,.05)
	var r := item("Lute", "items/lute.gd", {hint="[1] to [8]  Play        [Left mouse]  Strum        [Right mouse]  Put away", rest_position=V(.15,-.33,-.50)-b*hole, rest_degrees=e, mouth_position=V(.13,-.235,-.46)-b*hole, mouth_degrees=e+V(3,0,0), raise_seconds=.45})
	var v := un(r, "Visual")
	sk(v, "wood_light", "Bowl", func(s): loft(s, [V(0,.0,-.012),V(0,.09,-.045),V(0,.19,-.052),V(0,.31,-.030),V(0,.44,.008)], [RR(.105,.040),RR(.165,.080),RR(.172,.088),RR(.108,.060),RR(.030,.024)], V(1,0,0), 20, 14))
	for x in [-.62,-.22,.22,.62]: sk(v, "wood_dark", "Rib", func(s): loft(s, [V(x*.10,.005,-.045),V(x*.15,.09,-.120+.030*x*x*2),V(x*.155,.19,-.135+.030*x*x*2),V(x*.10,.31,-.086+.02*x*x*2),V(x*.02,.43,-.012)], [RR(.003),RR(.0045),RR(.0045),RR(.004),RR(.003)], V(1,0,0), 14, 6))
	sk(v, "wood", "Board", func(s): loft(s, [V(0,-.016,.036),V(0,.09,.036),V(0,.19,.036),V(0,.31,.036),V(0,.45,.036)], [RR(.100,.008),RR(.166,.009),RR(.174,.009),RR(.110,.009),RR(.028,.008)], V(1,0,0), 22, 14))
	mi(v, cyl(.047,.004,-1,16), "ink", V(0,.24,.0445), V(90,0,0), Vector3.ONE, "Hole"); mi(v, torus(.044,.054,18), "amber", V(0,.24,.0450), V(90,0,0), V(1,.45,1), "Rosette")
	mi(v, torus(.018,.022,12), "wood_light", V(0,.24,.0460), V(90,0,0), V(1,.4,1), "RosetteInner")
	for i in 3: mi(v, box(.088,.0035,.003), "wood_light", V(0,.24,.0460), V(0,0,i*60), Vector3.ONE, "RosetteBar")
	mi(v, box(.115,.014,.014), "wood_dark", V(0,.085,.049), Vector3.ZERO, Vector3.ONE, "Bridge")
	mi(v, box(.050,.36,.026), "wood_dark", V(0,.60,.030), Vector3.ZERO, Vector3.ONE, "Neck"); mi(v, box(.052,.40,.006), "ink", V(0,.58,.0455), Vector3.ZERO, Vector3.ONE, "Fingerboard")
	for i in 7: mi(v, box(.052,.0028,.0025), "brass", V(0,.735-.043*i,.0495), Vector3.ZERO, Vector3.ONE, "Fret")
	mi(v, box(.054,.008,.012), "cream", V(0,.778,.047), Vector3.ZERO, Vector3.ONE, "Nut")
	var pb: Node = add(v, Node3D.new(), "Pegbox", V(0,.782,.032), V(-62,0,0)); mi(pb, box(.050,.17,.026), "wood_dark", V(0,.08,0), Vector3.ZERO, Vector3.ONE, "Box"); mi(pb, ball(.020,8,5), "amber", V(0,.170,0), Vector3.ZERO, Vector3.ONE, "Knob")
	for i in 8: var s := -1 if i % 2 else 1; mi(pb, cyl(.0045,.045,.0045,6), "wood_light", V(s*.040,.025+.016*i,0), V(0,0,90), Vector3.ONE, "Peg"); mi(pb, box(.004,.020,.012), "wood_light", V(s*.064,.025+.016*i,0), Vector3.ZERO, Vector3.ONE, "PegHead")
	var st := un(v, "Strings")
	for i in 8: mi(st, box(.0021-.00012*i,.692,.0016), "cream", V(-.0203+i*.0058,.432,.0545), Vector3.ZERO, Vector3.ONE, "String")
	for c in st.get_children(): c.cast_shadow = 0
	var h: Node = add(r, Node3D.new(), "Hand")
	# the right hand, floating above the strings with curled fingers
	var d := V(.80,.60,0).normalized(); var hb := Basis(V(0,0,1).cross(-d), V(0,0,1), -d)
	var rh := un(h, "RightHand"); rh.basis = hb; rh.position = V(-.012,.150,.066)
	var arm := (hb.inverse() * (b.inverse() * V(.62,-.60,.50))).normalized()
	var w := V(.004,.040,.072)
	skin(rh, func(s):
		loft(s, [V(0,.030,-.036),V(0,.035,-.010),V(0,.037,.028),w,w+arm*.03,w+arm*.07], [RR(.040,.013),RR(.045,.018),RR(.041,.022),RR(.034,.025),RR(.031,.026),RR(.031,.026)], V(1,0,0), 16, 10)
		for i in 4:
			var x := .0345-i*.0230; var k: float = [.90,1.0,.97,.84][i]
			loft(s, [V(x*.95,.032,-.022),V(x*1.02,.036,-.056*k),V(x*1.03,.022,-.082*k),V(x*1.0,-.001,-.080*k)], [RR(.0125*k),RR(.0120*k),RR(.0110*k),RR(.0086*k)], V(1,0,0), 14)
		loft(s, [V(-.028,.030,.030),V(-.052,.022,.006),V(-.056,.012,-.024),V(-.048,.000,-.046)], [RR(.0165),RR(.0145),RR(.0120),RR(.0090)], V(0,1,0), 12))
	sleeve(rh, w + arm*.03, arm, 1.3)
	# the left hand, around the neck from below
	var lh := un(h, "LeftHand"); lh.basis = Basis(V(0,0,-1), V(0,-1,0), V(-1,0,0)); lh.position = V(0,.700,.036)
	var la: Vector3 = (lh.basis.inverse() * (b.inverse() * V(-.30,-.80,.42))).normalized()
	hand6(lh, Vector3.ZERO, Vector3.ZERO, la)
	var a := AudioStreamPlayer3D.new(); var poly := AudioStreamPolyphonic.new(); poly.polyphony = 24; a.stream = poly; a.bus = "Effects"; a.unit_size = 4.0; a.volume_db = -4.0; a.max_db = -1.0; uniq(add(r, a, "Sound", V(0,.24,.06)))
	var ns: Array[AudioStream] = []
	for i in 8: ns.append(load("res://assets/audio/effects/lute_%d.wav" % (i+1)))
	r.set("notes", ns)
	var mo := MultiMeshInstance3D.new(); mo.set_script(script_of("lute/note_motes.gd")); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.mesh = ball(.0062,7,4); mm.custom_aabb = AABB(V(-15,-5,-15),V(30,20,30)); mo.multimesh = mm; mo.custom_aabb = mm.custom_aabb
	var sh := Shader.new(); sh.code = "shader_type spatial;\nrender_mode unshaded, shadows_disabled;\n// A small colored light.\nvoid fragment() {\n\tALBEDO = COLOR.rgb * COLOR.rgb * 2.6 + 0.12;\n}\n"; ResourceSaver.save(sh, "res://lute/note_mote.gdshader"); var mmat := ShaderMaterial.new(); mmat.shader = load("res://lute/note_mote.gdshader"); mo.material_override = mmat; mo.cast_shadow = 0; mo.gi_mode = 0; mo.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; uniq(add(r, mo, "Motes"))
	face_on(v, V(0,.33,.075), V(0,0,0), .62, 3, .65)
	save(r, "items/lute.tscn")
	# the stand
	var root := Node3D.new(); root.name = "Lute"; var sv: Node = add(root, Node3D.new(), "Visual")
	for s in [-1,1]: mi(sv, box(.045,.36,.045), "wood_dark", V(s*.13,.17,.05), V(-12,0,s*14), Vector3.ONE, "FrontLeg"); mi(sv, box(.035,.05,.13), "leather", V(s*.10,.245,.11), Vector3.ZERO, Vector3.ONE, "Cradle")
	mi(sv, box(.045,.80,.045), "wood_dark", V(0,.38,-.115), V(12,0,0), Vector3.ONE, "BackLeg"); mi(sv, box(.27,.04,.04), "wood_dark", V(0,.21,.045), Vector3.ZERO, Vector3.ONE, "Bar"); mi(sv, box(.13,.035,.03), "wood_dark", V(0,.76,-.035), Vector3.ZERO, Vector3.ONE, "Rest")
	for s in [-1,1]: mi(sv, box(.022,.035,.07), "leather", V(s*.052,.76,-.012), Vector3.ZERO, Vector3.ONE, "RestPad")
	solids(root, [[V(.4,.3,.35),V(0,.15,0)]])
	var i := area(root, "Interactable", "lute", "Take the lute", V(.56,1.25,.56), V(0,.62,0))
	home(sv, "Home", "lute", V(0,.275,.115), V(-13,0,0), i)
	save(root, "props/lute.tscn")
func face_on(p: Node, pos: Vector3, rot: Vector3, k: float, part: int, wakes: float) -> void:
	var f: Node3D = load("res://trips/trip_face.tscn").instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE); add(p, f, "TripFace", pos, rot); f.scale = Vector3.ONE*k; f.set("part", part); f.set("wakes_at", wakes)

func ring(p: Node, r: float, w: float, z: float, m := "brass") -> void: mi(p, cyl(r,w,-1,16), m, V(0,0,z), V(90,0,0), Vector3.ONE, "Ring")
func tube(p: Node, r0: float, r1: float, z0: float, z1: float, m: String) -> void: mi(p, cyl(r0,z1-z0,r1,16), m, V(0,0,(z0+z1)*.5), V(90,0,0), Vector3.ONE, "Tube")
func telescope8() -> void:
	var a := start("Telescope", "props/telescope.gd"); var root: Node = a[0]; var v: Node = a[1]
	for i in 3:
		var g := i*TAU/3; beam(v, V(sin(g)*.40,0,cos(g)*.40), V(sin(g)*.05,1.06,cos(g)*.05), .045, "wood", "Leg"); mi(v, ball(.032,7,4), "brass", V(sin(g)*.40,.02,cos(g)*.40), Vector3.ZERO, V(1,.7,1), "Foot"); beam(v, V(0,.52,0), V(sin(g)*.225,.50,cos(g)*.225), .022, "brass", "Brace")
	mi(v, cyl(.085,.07,.065,10), "brass", V(0,1.08,0), Vector3.ZERO, Vector3.ONE, "Head"); mi(v, cyl(.028,.10,-1,8), "brass", V(0,1.15,0), Vector3.ZERO, Vector3.ONE, "Post")
	var b := un(v, "Barrel", V(0,1.27,0)); mi(b, ball(.05,8,6), "brass", V(0,-.07,0), Vector3.ZERO, Vector3.ONE, "Joint")
	tube(b, .026, .026, -.62, -.40, "brass"); ring(b, .040, .035, -.62, "ink"); tube(b, .042, .042, -.42, -.12, "wood_dark"); ring(b, .050, .03, -.41); tube(b, .058, .062, -.14, .24, "plum"); ring(b, .068, .035, -.13); ring(b, .070, .05, 0.0); tube(b, .074, .084, .22, .74, "plum"); ring(b, .086, .035, .23); ring(b, .097, .06, .74); ring(b, .080, .004, .772, "ink"); ring(b, .090, .02, .50)
	mi(b, cyl(.016,.24,.020,8), "brass", V(.066,.075,-.02), V(90,0,0), Vector3.ONE, "Finder"); mi(b, cyl(.022,.03,-1,8), "brass", V(-.07,.0,-.30), V(0,0,90), Vector3.ONE, "Knob")
	for k in [[.30,.34,.050],[.38,-.6,.030],[.60,.9,.038]]: mi(b, box(k[2]*.32,k[2]*.32,.004), "amber", V(sin(k[1])*.0835,cos(k[1])*.0835,k[0]), V(-90,0,45), Vector3.ONE, "Star")
	face_on(b, V(0,0,.80), Vector3.ZERO, .75, 2, .7)
	solids(root, [[V(.5,1.2,.5),V(0,.6,0)]])
	var i := area(root, "Interactable", "telescope", "Look through the telescope", V(.95,1.75,.95), V(0,.88,0))
	lean(root, V(0,1.4,1.3), V(0,1.5,2.3), i, "[Mouse]  Look around     [Wheel]  Zoom     [Left mouse]  Join stars     [Space]  Wipe the lens     [Right mouse]  Step back"); root.get_node("LeanIn").set("fov", 26.0)
	var cl := CanvasLayer.new(); cl.layer = 0; uniq(add(root, cl, "Eyepiece")); var c := ColorRect.new(); c.anchor_right = 1; c.anchor_bottom = 1; c.mouse_filter = Control.MOUSE_FILTER_IGNORE; var sm := ShaderMaterial.new(); sm.shader = load("res://stars/eyepiece.gdshader"); c.material = sm; uniq(add(cl, c, "Glass")); cl.visible = false
	for q in [["Chime","star_chime",-9.0],["FoundSound","constellation",-5.0],["SlideSound","telescope_slide",-8.0]]: flat_sound(root, q[0], q[1], q[2])
	for n in ["Chime","FoundSound","SlideSound"]: uniq(root.get_node(n))
	root.get_node("Chime").max_polyphony = 4
	save(root, "props/telescope.tscn")

func door8() -> void:
	var a := start("SmallDoor", "props/small_door.gd"); var root: Node = a[0]; var v: Node = a[1]
	# front wall with a doorway at x -.11 to .03 and a window at .09
	mi(v, box(.07,.25,.03), "stone_light", V(-.145,.125,.135), Vector3.ZERO, Vector3.ONE, "Wall"); mi(v, box(.15,.25,.03), "stone_light", V(.105,.125,.135), Vector3.ZERO, Vector3.ONE, "Wall"); mi(v, box(.36,.07,.03), "stone_light", V(0,.265,.135), Vector3.ZERO, Vector3.ONE, "Wall")
	for x in [-.17,.17]: mi(v, box(.02,.30,.13), "stone_dark", V(x,.15,.065), Vector3.ZERO, Vector3.ONE, "Side")
	mi(v, box(.34,.006,.15), "floor_wood", V(0,.003,.075), Vector3.ZERO, Vector3.ONE, "Floor"); mi(v, box(.34,.30,.006), "wood", V(0,.15,.006), Vector3.ZERO, Vector3.ONE, "Back"); mi(v, box(.10,.008,.06), "stone", V(-.04,.004,.18), Vector3.ZERO, Vector3.ONE, "Doorstep")
	for s in [-1,1]: mi(v, box(.225,.016,.19), "plum_dark", V(s*.098,.342,.090), V(0,0,-s*24), Vector3.ONE, "Roof")
	mi(v, cyl(.19,.085,0,3), "stone_light", V(0,.339,.134), V(-90,0,0), V(1,.06,.45), "Gable"); mi(v, box(.035,.09,.035), "stone_dark", V(.10,.385,.07), Vector3.ZERO, Vector3.ONE, "Chimney"); mi(v, cyl(.012,.03,-1,6), "clay", V(.10,.44,.07), Vector3.ZERO, Vector3.ONE, "Pot")
	for x in [-.115,.035]: mi(v, box(.012,.232,.036), "wood_dark", V(x,.116,.137), Vector3.ZERO, Vector3.ONE, "Post")
	mi(v, box(.166,.012,.036), "wood_dark", V(-.04,.232,.137), Vector3.ZERO, Vector3.ONE, "Lintel")
	var wm: ShaderMaterial = M["window_light"].duplicate(); var wd := mi(v, box(.056,.066,.006), "window_light", V(.106,.150,.150), Vector3.ZERO, Vector3.ONE, "SmallWindow"); wd.material_override = wm; uniq(wd)
	mi(v, box(.004,.070,.006), "wood_dark", V(.106,.150,.1535), Vector3.ZERO, Vector3.ONE, "Bar"); mi(v, box(.060,.004,.006), "wood_dark", V(.106,.150,.1535), Vector3.ZERO, Vector3.ONE, "Bar"); mi(v, box(.072,.012,.022), "wood", V(.106,.110,.160), Vector3.ZERO, Vector3.ONE, "WindowBox")
	for i in 4: mi(v, ball(.008,5,3), ["lilac","red_cap","amber","lilac"][i], V(.082+i*.016,.122,.163), Vector3.ZERO, Vector3.ONE, "Blossom")
	# the hall: a chair, a fire and a rug
	mi(v, box(.050,.055,.012), "stone_dark", V(-.075,.034,.014), Vector3.ZERO, Vector3.ONE, "Hearth"); mi(v, box(.026,.026,.006), "flame_core", V(-.075,.024,.021), Vector3.ZERO, Vector3.ONE, "Fire"); mi(v, box(.030,.035,.004), "plum", V(-.02,.15,.010), Vector3.ZERO, Vector3.ONE, "Portrait"); mi(v, cyl(.05,.003,-1,10), "plum", V(-.04,.007,.08), Vector3.ZERO, Vector3.ONE, "Rug")
	var w := wizard(v, V(-.036,.008,.075), 0, .125, "red_cap"); w.name = "SmallWizard"; uniq(w)
	var d := un(v, "Door", V(-.108,.006,.150)); mi(d, box(.136,.218,.010), "wood", V(.068,.110,0), Vector3.ZERO, Vector3.ONE, "Panel")
	for y in [.05,.17]: mi(d, box(.10,.012,.013), "iron", V(.052,y,0), Vector3.ZERO, Vector3.ONE, "Hinge")
	mi(d, ball(.008,7,5), "brass", V(.118,.105,.010), Vector3.ZERO, Vector3.ONE, "Handle"); mi(d, torus(.009,.013,9), "brass", V(.068,.165,.008), V(90,0,0), Vector3.ONE, "Knocker")
	var l := OmniLight3D.new(); l.omni_range = .9; l.light_color = Color("ffb868"); l.shadow_enabled = false; l.light_energy = 0; uniq(add(v, l, "HallLight", V(-.04,.15,.10)))
	for n in v.find_children("*", "MeshInstance3D", true, false): n.gi_mode = 0
	solids(root, [[V(.36,.36,.15),V(0,.18,.075)]])
	area(root, "Interactable", "small_door", "Knock on the small door", V(.46,.52,.34), V(0,.25,.12))
	sound(root, "Knock", "effects/small_knock", "Effects", V(0,.15,.15), -3.0, 3.0); sound(root, "DoorSound", "effects/small_door", "Effects", V(0,.15,.15), -7.0, 3.0); sound(root, "Applause", "effects/small_applause", "Effects", V(0,.15,.15), -3.0, 6.0)
	save(root, "props/small_door.tscn")

func watcher8() -> void:
	var root := Node3D.new(); root.name = "Watcher"; root.set_script(script_of("stars/watcher.gd"))
	mi(root, cyl(2.4,9.0,1.9,10), "stone", V(0,4.5,0), Vector3.ZERO, Vector3.ONE, "Turret"); mi(root, cyl(2.0,.7,2.7,10), "stone_dark", V(0,8.9,0), Vector3.ZERO, Vector3.ONE, "Platform"); mi(root, box(.7,1.2,.3), "window_light", V(0,5.8,2.0), Vector3.ZERO, Vector3.ONE, "Window"); mi(root, box(1.1,2.0,.3), "wood_dark", V(0,1.0,2.25), Vector3.ZERO, Vector3.ONE, "Door")
	for i in 10: var g := i*TAU/10 + .314; mi(root, box(.7,.55,.35), "stone_dark", V(sin(g)*2.45,9.5,cos(g)*2.45), V(0,rad_to_deg(g),0), Vector3.ONE, "Merlon")
	var w := wizard(root, V(-.7,9.2,.5), 0, 1.55, "leaf")
	var arm := un(root, "Arm", V(-1.0,10.55,.5)); mi(arm, box(.17,.95,.17), "leaf", V(0,-.45,0), Vector3.ZERO, Vector3.ONE, "Sleeve"); mi(arm, ball(.14,7,5), "skin", V(0,-.98,0), Vector3.ZERO, Vector3.ONE, "Hand")
	var lm: ShaderMaterial = M["window_light"].duplicate(); var ln := mi(root, box(.42,.55,.42), "window_light", V(-2.1,10.9,.9), Vector3.ZERO, Vector3.ONE, "Lantern"); ln.material_override = lm; uniq(ln); mi(root, cyl(.05,2.2,-1,5), "iron", V(-2.1,9.9,.9), Vector3.ZERO, Vector3.ONE, "Pole"); mi(root, cyl(.36,.25,.08,6), "iron", V(-2.1,11.3,.9), Vector3.ZERO, Vector3.ONE, "Cap")
	var gl := OmniLight3D.new(); gl.omni_range = 9; gl.light_color = Color("ffc070"); gl.shadow_enabled = false; uniq(add(root, gl, "LanternLight", V(-1.6,11.4,2.0)))
	for i in 3: var g := i*TAU/3; beam(root, V(.9+sin(g)*.5,9.2,.7+cos(g)*.5), V(.9,10.4,.7), .08, "wood", "Leg")
	beam(root, V(.9,10.25,.0), V(.9,10.75,1.7), .26, "plum", "Tube"); beam(root, V(.9,10.72,1.6), V(.9,10.82,1.95), .34, "brass", "Rim")
	for n in root.find_children("*", "MeshInstance3D", true, false): n.cast_shadow = 0; n.gi_mode = 0
	save(root, "stars/watcher.tscn")

func sounds8() -> void:
	var f := edit("props/fireplace.tscn")
	if not f.has_node("YawnSound"): sound(f, "YawnSound", "effects/fire_yawn", "Effects", V(0,.5,.2), -3.0, 5.0)
	save(f, "props/fireplace.tscn")
	var t := edit("props/toad.tscn")
	if not t.has_node("WaltzMusic"): sound(t, "WaltzMusic", "effects/toads_waltz", "Music", V(0,.7,0), -7.0, 7.0)
	save(t, "props/toad.tscn")
func room8() -> void:
	var t := edit("room/tower_room.tscn"); var pr := t.get_node("Props")
	if not pr.has_node("SmallDoor"): place(pr, "small_door", polar(277.5,5.445), -277.5)
	save(t, "room/tower_room.tscn")

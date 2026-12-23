extends "build5.gd"
# Stage 6: the tankard hand, trips and orb visions.
const STEPS := ["mug","pipe","mats6","trip_data","face","trip_room","table6","toad6","orb6","visions","faces","rug","ui6","player6","main6"]
func _initialize() -> void:
	for f in DirAccess.get_files_at("res://materials"):
		if f.ends_with(".tres"):
			M[f.get_basename()] = load("res://materials/" + f)
	var only := OS.get_cmdline_user_args()
	for step in STEPS:
		if only.is_empty() or step in only: call(step)
	print("BUILD6 DONE")
	quit()
func edit(path: String) -> Node: return load("res://" + path).instantiate(PackedScene.GEN_EDIT_STATE_MAIN)

# ---------- a compact fist through the tankard's handle, thumb resting on top
func mug() -> void:
	var t := edit("items/tankard.tscn")
	t.get_node("Hand").free()
	t.set("rest_position", V(.235,-.315,-.5)); t.set("rest_degrees", V(4,8,0))
	var h: Node = add(t, Node3D.new(), "Hand", V(.099,.094,-.002))
	var up := V(0,1,0)
	var a := V(.42,-.42,.80).normalized()
	var w := V(.039,-.010,.036)
	skin(h, func(s):
		# back of the hand into a short, sturdy wrist
		loft(s, [V(.022,.000,-.034),V(.036,.000,-.014),V(.040,-.002,.014),w,w+a*.030,w+a*.060], [RR(.040,.014),RR(.046,.020),RR(.046,.025),RR(.041,.028),RR(.036,.029),RR(.035,.029)], up, 18, 12)
		# palm, closed around the handle
		loft(s, [V(.016,-.040,-.016),V(.017,-.015,-.016),V(.017,.015,-.016),V(.016,.041,-.014)], [RR(.020,.022),RR(.022,.024),RR(.022,.024),RR(.019,.021)], V(1,0,0), 8, 10)
		# heel of the thumb fills the space behind the handle
		loft(s, [V(.036,-.010,.040),V(.024,.006,.032),V(.014,.026,.022),V(.010,.040,.012)], [RR(.024,.020),RR(.024,.019),RR(.020,.017),RR(.015,.014)], up, 12, 10)
		for i in 4:
			var y := -.0345+i*.0225; var k: float = [.90,.98,1.0,.95][i]
			loft(s, [V(.034,y,-.020),V(.024,y,-.043*k),V(.000,y,-.046*k),V(-.0205,y,-.030*k),V(-.0195,y-.001,-.006)], [RR(.0125*k),RR(.0128*k),RR(.0122*k),RR(.0114*k),RR(.0098*k)], up, 14)
		loft(s, [V(.030,.020,.034),V(.020,.040,.022),V(.004,.0535,.004),V(-.010,.0550,-.016)], [RR(.0175),RR(.0155),RR(.0130),RR(.0108)], up, 14))
	sleeve(h, w + a*.014, a, 1.2)
	save(t, "items/tankard.tscn")

func pipe() -> void:
	var p := edit("items/long_pipe.tscn")
	p.get_node("Hand").free()
	hand6(p, V(.006,-.085,-.5), V(8,14,24), V(.42,-.5,.8))
	save(p, "items/long_pipe.tscn")
## As hand() in stage 5, with a sturdier wrist and the cuff close behind it.
func hand6(root: Node, pos: Vector3, rot: Vector3, arm: Vector3) -> void:
	var h: Node = add(root, Node3D.new(), "Hand", pos, rot)
	var up := V(0,1,0); var a := arm.normalized(); var w := V(.034,-.010,.040)
	skin(h, func(s):
		loft(s, [V(.026,.000,-.034),V(.036,.000,-.008),V(.036,-.003,.018),w,w+a*.03,w+a*.06], [RR(.040,.013),RR(.044,.019),RR(.042,.023),RR(.036,.026),RR(.032,.026),RR(.031,.026)], up, 16, 10)
		for i in 4:
			var y := -.0335+i*.0222; var k: float = [.90,.98,1.0,.94][i]
			loft(s, [V(.037,y,-.022),V(.026,y,-.052*k),V(.000,y,-.056*k),V(-.021,y,-.038*k),V(-.020,y-.001,-.012)], [RR(.0122*k),RR(.0122*k),RR(.0118*k),RR(.0110*k),RR(.0092*k)], up, 14))
	sleeve(h, w + a*.016, a, 1.15)

func mats6() -> void:
	mat("fungus_teal", "3f8f94", .6, 0.0, "35e0d0", 0.0); mat("fungus_violet", "6d4fa8", .6, 0.0, "9a5cff", 0.0); mat("fungus_rose", "a8506f", .6, 0.0, "ff6a9a", 0.0)
	mat("nectar", "8fae3a", .3, 0.0, "a8e04a", .7); mat("star_white", "ffffff", 1.0, 0.0, "e8ecff", 3.0); mat("orb_sea", "3b4a78", .4)

func trip(id: String, title: String, fx: Dictionary, tint: Color, db: float, taken: String, lines: Array, end: String, no: Array) -> void:
	var t: Resource = load("res://trips/trip_data.gd").new()
	t.id = id; t.title = title; t.tint = tint; t.sound = load("res://assets/audio/ambience/trip_%s.wav" % id); t.sound_db = db
	var e: Dictionary[StringName, float] = {}
	for k in fx: e[StringName(k)] = fx[k]
	t.effects = e; t.taken_line = taken; t.end_line = end
	t.lines.assign(lines); t.refusals.assign(no)
	ResourceSaver.save(t, "res://trips/data/%s.tres" % id)
func trip_data() -> void:
	trip("moon_caps", "Moon Caps", {shrink=1.0, fungi=1.0, echo=.75, sway=.35, softness=.3}, Color(.84,.98,1.10), -13.0,
		"It tastes like a cellar with ambitions.",
		["The ceiling has left without moving. The Wizard has not grown a day.", "The footstool is a landmark now. Somebody ought to draw a map.", "Small wizards fall slowly. It is worth a jump.", "The fungi are discussing you. Mostly favorably.", "The furniture is coming back down to a reasonable opinion of itself."],
		"The room is exactly the right size again. Suspiciously so.",
		["You are already several sizes. Pick one and stay in it.", "The Moon Caps decline. There is a queue in there."])
	trip("star_tincture", "Star Tincture", {cosmos=1.0, stardust=1.0, echo=.55, warble=.2, sway=.45, softness=.35}, Color(.92,.93,1.12), -14.0,
		"Three drops. The third one was still twinkling.",
		["The roof has resigned. It leaves behind a good view.", "Something with rings is passing overhead, in no hurry whatsoever.", "Try the hammock. The sky has the late shift.", "One of those stars is looking at a small lit tower, thinking the same thing.", "The rafters are returning, one by one, like embarrassed guests."],
		"The ceiling is back. It does not want to talk about where it was.",
		["One universe at a time. It is a small room.", "The dropper refuses. It has seen what is already in there."])
	trip("toad_nectar", "Toad Nectar", {breathing=1.0, faces=1.0, warp=.25, warble=.25, echo=.25, sway=.5, softness=.2}, Color(1.07,1.05,.88), -20.0,
		"It tastes green, and slightly like being forgiven.",
		["The walls are breathing. They were always breathing. You were being rude about it.", "The armchair is a baritone. This explains the armchair.", "They are in harmony. They have been rehearsing while you slept.", "The fireplace knows a verse about you. It is choosing not to sing it.", "One by one, they remember that they are furniture."],
		"Nobody in the room has a face, apart from the usual ones.",
		["\"No,\" says the vial, in the toad's voice. \"Finish what is on your plate.\"", "The furniture would need to be introduced. Come back when you are one person."])
	trip("prism_tabs", "Prism Tabs", {geometry=1.0, trails=1.0, flow=1.0, ripples=1.0, color_shift=.8, warp=.35, warble=.5, sway=.35}, Color(1.05,1.0,1.07), -14.0,
		"It dissolves politely. The tin hums a slightly smugger color.",
		["The stone has been hiding its homework. It is all hexagons.", "A record would look very good on you right now.", "The rug is at high tide. No lifeguard is on duty.", "Turn your head slowly past a candle. It signs its name.", "The corners are putting their edges back where they found them."],
		"The walls are plain stone again, and quite proud of how well they kept it together.",
		["The tin will not open. It says you are full of shapes already.", "Two at once is not a trip. It is a commute."])

# ---------- faces
func face() -> void:
	var f := Node3D.new()
	f.name = "TripFace"; f.set_script(script_of("trips/trip_face.gd"))
	for s in [-1,1]:
		var e: Node = add(f, Node3D.new(), "LeftEye" if s < 0 else "RightEye", V(s*.075,.06,0))
		mi(e, ball(.05,12,8), "cream", V(0,0,0), Vector3.ZERO, V(1,1.12,.55), "White")
		var p: Node = add(e, Node3D.new(), "Pupil", V(0,0,.024))
		mi(p, ball(.024,10,6), "ink", V(0,0,0), Vector3.ZERO, V(1,1,.45), "Dark"); mi(p, ball(.007,6,4), "cream", V(.008,.009,.010), Vector3.ZERO, V(1,1,.5), "Glint")
	var m: Node = add(f, Node3D.new(), "Mouth", V(0,-.065,0))
	mi(m, ball(.052,12,8), "ink", V(0,0,-.004), Vector3.ZERO, V(1,.75,.35), "Inside"); mi(m, ball(.03,10,6), "red_cap", V(0,-.016,.002), Vector3.ZERO, V(1,.5,.5), "Tongue")
	mi(m, torus(.044,.062,16), "clay", V(0,0,.004), V(90,0,0), V(1,.7,.78), "Lips")
	for n in f.find_children("*","MeshInstance3D",true,false): n.cast_shadow = 0
	sound(f, "Hum", "voices/hum", "Voices", Vector3.ZERO, -60.0, 3.0)
	f.get_node("Hum").unique_name_in_owner = false
	save(f, "trips/trip_face.tscn")
## file, position, rotation, size, part, wakes at
func faces() -> void:
	for q in [["armchair",V(0,.93,-.262),V(-8,0,0),1.7,1,.15],["fireplace",V(0,2.28,-.125),V(0,0,0),3.4,0,.3],["pipe_stand",V(0,.60,.200),V(0,0,0),1.5,2,.4],["record_player",V(.24,.42,.27),V(0,0,0),1.5,3,.5],
			["apothecary_table",V(-.8,1.07,.19),V(0,0,0),1.05,1,.55],["hourglass",V(0,.42,.155),V(0,0,0),1.05,4,.45],["moody_plant",V(0,.21,.225),V(-10,0,0),1.05,4,.6],["lute",V(0,.44,.16),V(-14,0,0),.8,3,.65],
			["telescope",V(0,1.445,.70),V(-20,0,0),.75,2,.7],["trinket_shelf",V(-.42,.09,.20),V(0,0,0),.45,4,.7],["self_turning_book",V(0,.42,.066),V(0,0,0),.65,4,.65]]:
		var p := edit("props/%s.tscn" % q[0]); var v: Node = p.get_node("Visual")
		if v.has_node("TripFace"): v.get_node("TripFace").free()
		var f: Node = load("res://trips/trip_face.tscn").instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
		add(v, f, "TripFace", q[1], q[2]); f.scale = Vector3.ONE*q[3]; f.set("part", q[4]); f.set("wakes_at", q[5])
		save(p, "props/%s.tscn" % q[0])

# ---------- fungi, stardust, ripples, sound
func fungus(parent: Node, pos: Vector3, h: float, m: String, tilt: Vector3) -> void:
	var f: Node = add(parent, Node3D.new(), "Fungus", pos, tilt)
	var w := h*rng.randf_range(.34,.55)
	mi(f, cyl(h*.09,h,h*.06,7), "bone", V(0,h/2,0), Vector3.ZERO, Vector3.ONE, "Stem").cast_shadow = 0
	var dome := ball(w,10,5); dome.is_hemisphere = true; dome.height = w
	mi(f, dome, m, V(0,h*.90,0), Vector3.ZERO, V(1,.70,1), "Cap").cast_shadow = 0
	for i in 3:
		var a := i*2.1 + rng.randf()
		mi(f, ball(w*.13,5,3), "cream", V(cos(a)*w*.62,h*.90+w*.52,sin(a)*w*.62), Vector3.ZERO, V(1,.5,1), "Spot").cast_shadow = 0
func trip_room() -> void:
	rng.seed = 21
	var r := Node3D.new()
	r.name = "TripRoom"; r.set_script(script_of("trips/trip_room.gd"))
	var mats := ["fungus_teal","fungus_violet","fungus_rose"]
	var fm: Array[ShaderMaterial] = []
	for m in mats: fm.append(M[m])
	r.set("fungus_materials", fm)
	var fs: Node = uniq(add(r, Node3D.new(), "Fungi"))
	var spots := []
	# clusters at the foot of the wall, clear of the arch (north)
	for i in 17:
		var a := deg_to_rad(24 + i*19.5)
		for k in 3:
			var b := a + rng.randf_range(-.06,.06); var rad := rng.randf_range(4.75,5.2)
			spots.append([V(sin(b)*rad,0,-cos(b)*rad), [1.0,.55,.3][k]*rng.randf_range(.55,1.25), mats[(i+k)%3]])
	# small ones between the boards
	for i in 24:
		var a := rng.randf()*TAU; var rad := rng.randf_range(2.2,4.2)
		if absf(sin(a)*rad) > 1.0 or cos(a) < 0: spots.append([V(sin(a)*rad,0,-cos(a)*rad), rng.randf_range(.07,.22), mats[i%3]])
	# on the mantel and the ring beams
	for i in 5: spots.append([V(4.95+rng.randf()*.12,1.58,-1.15+i*.5), rng.randf_range(.10,.24), mats[i%3]])
	for i in 12:
		var a := i*TAU/12 + .26
		spots.append([V(sin(a)*5.05,4.33,-cos(a)*5.05), rng.randf_range(.35,.7), mats[i%3]])
	for s in spots: fungus(fs, s[0], s[1], s[2], V(rng.randf_range(-9,9), rng.randf()*360, rng.randf_range(-9,9)))
	for i in fs.get_child_count(): fs.move_child(fs.get_child(rng.randi()%fs.get_child_count()), i)
	var ls: Node = uniq(add(r, Node3D.new(), "FungusLights"))
	for q in [[V(-3.6,1.1,-2.6),"4fe0d0"],[V(3.4,1.0,-3.0),"a06cff"],[V(-3.2,1.1,2.8),"ff7aa8"],[V(2.4,1.2,3.2),"4fe0d0"]]:
		light(ls, "Light", q[0], q[1], 0.0, 4.6, false).light_specular = .3
	var sp := parts(r, "Spores", V(0,1.4,0), {amount=170, life=9.0, radius=4.2, v=[.02,.08], spread=180.0, gravity=V(0,.012,0), size=.011, curve=[[0,0],[.2,1],[.8,1],[1,0]], colors=[Color(.8,3.2,2.8),Color(2.4,1.2,3.6)], turb=.25})
	var sd := parts(r, "Stardust", V(0,3.6,0), {amount=260, life=11.0, radius=4.6, v=[.02,.10], spread=180.0, gravity=V(0,-.035,0), size=.010, curve=[[0,0],[.15,1],[.7,1],[1,0]], colors=[Color(2.6,2.7,4.4),Color(3.6,2.4,3.2)], turb=.12})
	for g in [sp,sd]: g.visibility_aabb = AABB(V(-6,-5,-6),V(12,10,12)); g.emitting = false
	uniq(light(r, "Starlight", V(0,3.9,0), "93a4ff", 0.0, 8.0, false))
	var rp := Node.new(); rp.set_script(script_of("trips/ripples.gd")); uniq(add(r, rp, "Ripples"))
	var ts := Node.new(); ts.set_script(script_of("trips/trip_sound.gd")); add(r, ts, "TripSound")
	var d := AudioStreamPlayer.new(); d.bus = "Ambience"; add(ts, d, "Drone")
	save(r, "trips/trip_room.tscn")

# ---------- what is swallowed, and the toad
func dose(root: Node, id: String, inter: Node, m: Node3D, pos: Vector3, rests: bool) -> void:
	var d := Node3D.new()
	d.set_script(script_of("trips/dose.gd"))
	add(root, d, id.to_pascal_case() + "Dose", pos)
	add(d, m, "Morsel"); d.set("morsel", m); d.set("trip", load("res://trips/data/%s.tres" % id)); d.set("interactable", inter); d.set("shows_at_rest", rests)
	var a := AudioStreamPlayer.new()
	a.stream = load("res://assets/audio/effects/trip_%s.wav" % id); a.bus = "Effects"; a.volume_db = -6.0
	add(d, a, "Sound")
func table6() -> void:
	var t := edit("props/apothecary_table.tscn"); var v: Node = t.get_node("Visual")
	for n in ["MoonCapsDose","StarTinctureDose","PrismTabsDose","ToadNectarDose","ToadNectar","Visual/NectarVial"]:
		if t.has_node(n): t.get_node(n).free()
	# one Moon Cap comes loose
	if v.has_node("MoonCap4"): v.get_node("MoonCap4").free(); v.get_node("MoonCapStem4").free()
	var cap := Node3D.new()
	mi(cap, cyl(.017,.1,.013,6), "cream", V(0,.05,0), Vector3.ZERO, Vector3.ONE, "Stem"); mi(cap, cyl(.052,.047,.012), "teal_glow", V(0,.108,0), Vector3.ZERO, Vector3.ONE, "Cap")
	dose(t, "moon_caps", t.get_node("MoonCaps"), cap, V(.075,.82,-.15), true)
	t.get_node("MoonCaps").prompt = "Eat a Moon Cap"
	var drop := Node3D.new(); mi(drop, ball(.016,8,5), "teal_glow", V(0,0,0), Vector3.ZERO, V(1,1.35,1), "Drop"); mi(drop, ball(.007,6,4), "flame_core", V(0,0,0), Vector3.ZERO, V(1,3.4,1), "Star"); mi(drop, ball(.007,6,4), "flame_core", V(0,0,0), Vector3.ZERO, V(3.4,1,1), "Star")
	dose(t, "star_tincture", t.get_node("StarTincture"), drop, V(.4,1.07,-.2), false)
	t.get_node("StarTincture").prompt = "Take three drops of Star Tincture"
	var tab := Node3D.new()
	for i in 4: mi(tab, box(.016,.003,.016), ["amber","teal_glow","lilac","red_cap"][i], V((i%2-.5)*.017,0,(i/2-.5)*.017), Vector3.ZERO, Vector3.ONE, "Quarter")
	dose(t, "prism_tabs", t.get_node("PrismTabs"), tab, V(.5,.875,.2), false)
	t.get_node("PrismTabs").prompt = "Take a Prism Tab"
	# the toad's gift stands at the front edge once given
	var at := V(.74,.82,.16)
	var vi: Node = uniq(add(v, Node3D.new(), "NectarVial", at))
	mi(vi, cyl(.034,.075,-1,8), "glass", V(0,.0375,0), Vector3.ZERO, Vector3.ONE, "Glass").cast_shadow = 0
	mi(vi, cyl(.028,.05,-1,8), "nectar", V(0,.028,0), Vector3.ZERO, Vector3.ONE, "Nectar"); mi(vi, cyl(.034,.03,.014,8), "glass", V(0,.09,0), Vector3.ZERO, Vector3.ONE, "Shoulder").cast_shadow = 0
	mi(vi, cyl(.013,.035,.016,7), "wood_light", V(0,.118,0), Vector3.ZERO, Vector3.ONE, "Cork"); mi(vi, box(.03,.022,.003), "cream", V(0,.035,.034), Vector3.ZERO, Vector3.ONE, "Label")
	var ar := area(t, "ToadNectar", "toad_nectar", "Take one drop of Toad Nectar", V(.18,.2,.2), at + V(0,.07,0))
	var nd := Node3D.new(); mi(nd, ball(.015,8,5), "nectar", V(0,0,0), Vector3.ZERO, V(1,1.4,1), "Drop")
	dose(t, "toad_nectar", ar, nd, at + V(0,.14,0), false)
	save(t, "props/apothecary_table.tscn")
func toad6() -> void:
	var t := edit("props/toad.tscn")
	t.set_script(script_of("props/toad.gd"))
	if not t.has_node("Visual/Mouth"): uniq(add(t.get_node("Visual"), Node3D.new(), "Mouth", V(0,.64,.24)))
	save(t, "props/toad.tscn")

# ---------- rug, menus, player, main
func rug() -> void:
	var t := edit("room/tower_room.tscn"); var d: Node = t.get_node("Decor")
	for i in [2,3,4,5]:
		if d.has_node("Rug%d" % i): d.get_node("Rug%d" % i).free()
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var na := 54; var nr := 17
	var at := func(i: int, j: int) -> Vector3:
		var a := float(i)/na*TAU; var sl := TAU/18
		var rad: float = 2.0*cos(sl/2)/cos(fposmod(a, sl) - sl/2)
		if j > nr: return V(sin(a)*rad,-.014,cos(a)*rad)
		return V(sin(a)*rad*j/nr,0,cos(a)*rad*j/nr)
	for i in na:
		for j in nr+1:
			var q := [at.call(i,j),at.call(i,j+1),at.call(i+1,j+1),at.call(i+1,j)]
			for k in ([0,2,1,0,3,2] if j > 0 else [0,2,1]): st.set_normal(V(0,1,0)); st.add_vertex(q[k])
	st.index()
	var m := st.commit(); m.custom_aabb = AABB(V(-2,-.05,-2),V(4,.5,4))
	var n: MeshInstance3D = d.get_node("Rug"); n.mesh = m; n.position = V(.3,.026,.1)
	var sm := ShaderMaterial.new(); sm.shader = load("res://trips/rug.gdshader")
	for q in [["rim_color","plum"],["color_1","lilac"],["color_2","plum_dark"],["color_3","amber"],["color_4","plum"]]: sm.set_shader_parameter(q[0], M[q[1]].get_shader_parameter("albedo"))
	n.material_override = sm
	save(t, "room/tower_room.tscn")
func ui6() -> void:
	var p := edit("ui/pause_menu.tscn"); var c: Node = p.get_node("Center/Panel/Menu/Columns/ViewAndComfort")
	if not c.has_node("TripIntensityRow"):
		slider(c, "TripIntensity", "Trip intensity", .2, 1)
		c.move_child(c.get_node("TripIntensityRow"), c.get_node("FlashingRow").get_index() + 1)
	save(p, "ui/pause_menu.tscn")
func player6() -> void:
	var p := edit("player/player.tscn")
	if p.has_node("TripLens"): p.get_node("TripLens").free()
	var l := CanvasLayer.new()
	l.layer = -1; l.set_script(script_of("trips/trip_lens.gd")); add(p, l, "TripLens"); l.set("camera", p.get_node("Head/Camera"))
	var c := ColorRect.new(); var sm := ShaderMaterial.new(); sm.shader = load("res://trips/trip_lens.gdshader"); c.material = sm; c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	anchor(c, [0,0,1,1]); uniq(add(l, c, "TripFilter")); p.get_node("Buzz/Filter").unique_name_in_owner = true
	# the buzz needs a fresh copy of the screen, after the lens
	var b: Node = p.get_node("Buzz")
	if not b.has_node("Copy"):
		var bb := BackBufferCopy.new(); bb.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT; uniq(add(b, bb, "Copy")); b.move_child(bb, 0)
	save(p, "player/player.tscn")
func main6() -> void:
	var m := edit("main.tscn")
	if m.has_node("TripRoom"): m.get_node("TripRoom").free()
	var t: Node = load("res://trips/trip_room.tscn").instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	add(m, t, "TripRoom"); m.move_child(t, m.get_node("TowerRoom").get_index() + 1)
	t.set("props", m.get_node("TowerRoom/Props")); t.set("record_player", m.get_node("TowerRoom/Props/RecordPlayer"))
	save(m, "main.tscn")

# ---------- the orb and what it shows
func orb6() -> void:
	var o := edit("props/orb_alcove.tscn"); var v: Node = o.get_node("Visual")
	o.set_script(script_of("props/orb_alcove.gd"))
	for n in ["LeanIn","View","OwnView","LiveView","Hum","ShiftSound"]:
		if o.has_node(n): o.get_node(n).free()
	var b: MeshInstance3D = uniq(v.get_node("Orb")); b.mesh = ball(.17,64,32); b.cast_shadow = 0
	var sm := ShaderMaterial.new(); sm.shader = load("res://visions/orb.gdshader"); b.material_override = sm
	uniq(v.get_node("OrbLight"))
	lean(o, V(0,1.125,.50), V(0,1.085,0), o.get_node("Interactable"), "Click   Look deeper          Right mouse   Step back")
	for live in [false,true]:
		var vp := SubViewport.new(); vp.size = Vector2i(768,768); vp.own_world_3d = not live; vp.msaa_3d = Viewport.MSAA_4X; vp.render_target_update_mode = SubViewport.UPDATE_DISABLED; vp.gui_disable_input = true; vp.positional_shadow_atlas_size = 1024
		uniq(add(o, vp, "LiveView" if live else "OwnView"))
	sound(o, "Hum", "ambience/orb_hum", "Ambience", V(0,1.1,.1), -20.0, 1.6); o.get_node("Hum").autoplay = true; o.get_node("Hum").max_distance = 7.0
	sound(o, "ShiftSound", "effects/vision_shift", "Effects", V(0,1.1,.1), -6.0)
	save(o, "props/orb_alcove.tscn")

## A prop's looks without its behavior.
func visual(file: String) -> Node3D:
	var p: Node = load("res://props/%s.tscn" % file).instantiate(); var v: Node3D = p.get_node("Visual")
	p.remove_child(v); v.owner = null
	for n in ["TripFace","NectarVial"]:
		if v.has_node(n): v.get_node(n).free()
	for c in v.find_children("*","",true,false):
		c.owner = null; c.unique_name_in_owner = false
		if c.get_script(): c.set_script(null)
	p.free()
	return v
func wizard(parent: Node, pos: Vector3, yaw := 0.0, scl := 1.0, robe := "plum") -> Node3D:
	var w: Node = add(parent, Node3D.new(), "Wizard", pos, V(0,yaw,0)); w.scale = Vector3.ONE*scl
	mi(w, cyl(.30,.95,.12,9), robe, V(0,.475,0)); mi(w, ball(.14,9,6), "skin", V(0,1.04,.01)); mi(w, cyl(.13,.34,.03,8), "bone", V(0,.88,.10), V(-14,0,0), V(1,1,.45))
	mi(w, cyl(.27,.03,-1,10), robe, V(0,1.12,0)); mi(w, cyl(.17,.50,0,9), robe, V(0,1.37,-.02), V(-9,0,0)); mi(w, cyl(.175,.05,.16,9), "amber", V(0,1.16,0))
	for s in [-1,1]: beam(w, V(s*.17,.74,0), V(s*.12,.62,.26), .1, robe, "Arm"); mi(w, ball(.055,6,4), "skin", V(s*.12,.61,.30))
	return w
## A small world: background, light from the side, a camera, and whatever build adds.
func vision(id: String, text: String, needs: Array, any: Array, o: Dictionary, build: Callable) -> void:
	rng.seed = hash(id)
	var s := Node3D.new()
	s.name = id.to_pascal_case(); s.set_script(script_of("visions/vision_scene.gd"))
	var live: bool = o.get("live", false)
	if not live:
		var we := WorldEnvironment.new(); var e := Environment.new()
		e.background_mode = Environment.BG_COLOR; e.background_color = Color(o.sky); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(o.get("ambient", o.sky)); e.ambient_light_energy = o.get("fill", .9)
		e.tonemap_mode = Environment.TONE_MAPPER_FILMIC; e.glow_enabled = true; e.glow_intensity = .8; e.glow_hdr_threshold = 1.1
		if o.has("fog"): e.fog_enabled = true; e.fog_light_color = Color(o.sky); e.fog_density = o.fog
		we.environment = e; add(s, we, "World")
		var d := DirectionalLight3D.new(); d.light_color = Color(o.get("sun","ffd9a8")); d.light_energy = o.get("power",1.6); d.shadow_enabled = true; d.directional_shadow_max_distance = 30.0
		add(s, d, "Sun", Vector3.ZERO, o.get("angle", V(-40,-50,0)))
	var c := Camera3D.new()
	add(s, c, "Camera", o.eye); c.basis = Basis.looking_at(o.at - o.eye); c.fov = o.get("fov", 45.0); c.current = true
	for k in ["turning","hopping","drifting"]:
		if o.has(k): var g: Node = add(s, Node3D.new(), k.capitalize()); s.set(k, g)
	for k in ["turn_speed","hop_height","hop_speed","drift","drift_span","camera_sway"]:
		if o.has(k): s.set(k, o[k])
	build.call(s)
	save(s, "visions/scenes/%s.tscn" % id)
	var v: Resource = load("res://visions/vision_data.gd").new()
	v.id = id; v.text = text; v.live = live; v.needs.assign(needs.map(func(x): return StringName(x))); v.any_of.assign(any.map(func(x): return StringName(x)))
	v.scene = load("res://visions/scenes/%s.tscn" % id)
	ResourceSaver.save(v, "res://visions/data/%s.tres" % id)
func ground(s: Node, m: String, r := 9.0, y := 0.0) -> void: mi(s, cyl(r,.2,-1,20), m, V(0,y-.1,0), Vector3.ZERO, Vector3.ONE, "Ground")
func pine(s: Node, p: Vector3, k := 1.0, m := "pine") -> void:
	mi(s, cyl(.05*k,.3*k,-1,5), "wood_dark", p+V(0,.15*k,0)); mi(s, cyl(.34*k,.6*k,0,6), m, p+V(0,.5*k,0)); mi(s, cyl(.24*k,.5*k,0,6), m, p+V(0,.85*k,0))
func hut(s: Node, p: Vector3, yaw: float, k := 1.0) -> void:
	var h: Node = add(s, Node3D.new(), "Hut", p, V(0,yaw,0)); h.scale = Vector3.ONE*k
	mi(h, box(.5,.35,.4), "cream", V(0,.175,0)); mi(h, cyl(.42,.32,0,4), "red_cap", V(0,.5,0), V(0,45,0), V(1,1,.85)); mi(h, box(.09,.11,.02), "window_light", V(.1,.2,.205)); mi(h, box(.1,.2,.02), "wood_dark", V(-.1,.1,.205))

func visions() -> void:
	vision("empty_room", "This room, right now, seen from the rafters.\nThere is nobody at the orb. You wave. Nobody waves.", [], [], {live=true, eye=V(1.3,3.35,-1.6), at=V(-.45,.95,4.2), fov=52.0, camera_sway=V(.12,.05,0)}, func(_s): pass)
	vision("great_cat", "A village lives in the shadow of a large orange hill.\nTwice a day the hill is fed. The harvests have been excellent.", [], [], {sky="e8a878", ambient="c99ac0", eye=V(0,2.0,6.6), at=V(0,.95,0), fov=45.0, fog=.008, hopping=1, hop_height=.03, hop_speed=.7}, v_cat)
	vision("toad_professor", "A lecture hall. Someone stout and green stands at the lectern.\nThey look up, see you, and the orb changes the subject.", [], [], {sky="2b1d33", ambient="8a6f9a", fill=.8, eye=V(0,1.75,3.9), at=V(0,.85,0), fov=42.0, hopping=1, hop_height=.03, hop_speed=1.6}, v_toad)
	vision("smaller_wizard", "A very small wizard is pondering a very small orb.\nYou decide not to make any sudden movements.", [], [], {sky="1a1230", ambient="6a5a9a", eye=V(1.5,1.55,2.5), at=V(0,.95,.3), fov=40.0, sun="8a78ff", power=.8}, v_small)
	vision("cold_truth", "No fire, so no reflections to hide behind.\nA wizard stands on a hill of ash and is, on the whole, fine.", ["fire_out"], [], {sky="1c2436", ambient="4a5a80", fill=.8, sun="a8c0ff", power=1.0, eye=V(.9,1.0,4.2), at=V(0,.9,0), fov=44.0, fog=.03, drifting=1, drift=V(0,-.18,0), drift_span=2.0}, v_cold)
	vision("storm_ship", "Somewhere, a ship of smoke is taking the weather personally.\nThe crew is singing. It is mostly vowels.", [], ["weather:thunderstorm","weather:rain"], {sky="2a3148", ambient="55618a", sun="b8c4ff", power=1.1, eye=V(0,1.0,4.6), at=V(0,.75,0), fov=44.0, fog=.05, hopping=1, hop_height=.22, hop_speed=.9, drifting=1, drift=V(.5,0,0), drift_span=4.0, camera_sway=V(.1,.12,0)}, v_ship)
	vision("snow_globe", "The tower, in a snow globe, on somebody's shelf.\nThey pick it up. Outside, it begins to snow.", [], ["weather:snowfall","weather:blizzard"], {sky="3a2a30", ambient="b89a90", eye=V(0,1.0,3.3), at=V(0,.75,0), fov=42.0, turning=1, turn_speed=.25, drifting=1, drift=V(.02,-.16,0), drift_span=.42}, v_globe)
	vision("jellyfish_river", "The northern jellyfish are going south for the winter.\nThey are above the clouds and beyond criticism.", ["weather:aurora"], [], {sky="10243a", ambient="3a8a90", sun="8affd8", power=.9, eye=V(0,.6,5.0), at=V(0,.8,0), fov=46.0, fog=.03, drifting=1, drift=V(.28,.05,0), drift_span=3.4}, v_jelly)
	vision("idle_king", "The stars pull themselves together into a king doing nothing.\nIt seems to be a formal position. The telescope may know more.", ["time:night"], [], {sky="070616", ambient="3a3a6a", eye=V(0,0,4.6), at=V(0,0,0), fov=42.0}, v_king)
	vision("tankard_parade", "A parade of tankards, all of them full, marching toward you.\nThey never arrive. This is what the orb does instead of jokes.", ["buzz:beer"], [], {sky="e2a45a", ambient="b0708a", eye=V(1.6,1.35,2.7), at=V(0,.25,0), fov=42.0, hopping=1, hop_height=.10, hop_speed=5.0}, v_mugs)
	vision("many_doors", "A field of doors. Each one leads to a slightly different door.\nYou respect the commitment.", ["buzz:joint"], [], {sky="a78fc8", ambient="7a68a8", eye=V(0,1.7,4.8), at=V(0,.8,-1.5), fov=46.0, fog=.05, hopping=1, hop_height=.05, hop_speed=.8}, v_doors)
	vision("just_a_chair", "The orb takes one look at you and shows a chair. Just a chair.\n\"Start there,\" it seems to be saying.", ["tripping"], [], {sky="4a3a52", ambient="a08aa8", eye=V(0,1.15,3.2), at=V(0,.6,0), fov=40.0, turning=1, turn_speed=.35}, v_chair)
	vision("dancing_stools", "Somewhere, the furniture is dancing to this very record.\nIt stops whenever anyone looks. You do not seem to count.", ["music"], [], {sky="5a2f56", ambient="c08ab0", eye=V(0,1.7,3.9), at=V(0,.45,0), fov=42.0, hopping=1, hop_height=.22, hop_speed=3.6, turning=1, turn_speed=.6}, v_stools)
	vision("raven_post", "An older raven is reading your mail, with corrections.\nOne letter is set aside, marked \"too honest\".", ["time:morning"], [], {sky="f0c49a", ambient="b89ac8", eye=V(.7,1.0,2.6), at=V(0,.62,0), fov=42.0, hopping=1, hop_height=.035, hop_speed=1.4}, v_raven)

func v_cat(s: Node) -> void:
	ground(s, "leaf"); var c := visual("cat"); add(s.get_node("Hopping"), c, "Cat", V(0,0,-1.2), V(0,-18,0)); c.scale = Vector3.ONE*5.2
	for q in [[-1.9,1.6,30],[-1.1,2.3,10],[1.5,2.1,-20],[2.2,1.4,-35],[.3,2.6,0]]: hut(s, V(q[0],0,q[1]), q[2], .55)
	for i in 9: pine(s, V(-3.2+i*.8+.2*(i%2),0,-3.2-.4*(i%3)), 1.3, "pine_light")
func v_toad(s: Node) -> void:
	ground(s, "wood_dark"); mi(s, box(6,4,.1), "plum_dark", V(0,2,-1.5)); mi(s, box(2.6,1.1,.06), "pine", V(0,1.75,-1.42)); mi(s, box(2.7,.06,.08), "wood", V(0,1.17,-1.4))
	for q in [[-.8,1.95,.5,20],[-.5,1.7,.35,-30],[.1,1.9,.6,0],[.75,1.7,.45,70],[.85,1.95,.3,10]]: mi(s, box(q[2],.018,.01), "cream", V(q[0],q[1],-1.38), V(0,0,q[3]))
	var t := visual("toad"); add(s, t, "Toad", V(0,.35,-.55)); t.scale = Vector3.ONE*1.35
	mi(s, box(.75,.55,.35), "wood", V(0,.27,-.1)); mi(s, box(.85,.05,.45), "wood_light", V(0,.57,-.08), V(14,0,0)); mi(s, box(.36,.03,.26), "cream", V(0,.62,-.06), V(14,0,0))
	for i in 9:
		var r: int = i/5; var p := visual("toad")
		add(s.get_node("Hopping"), p, "Student", V(-1.2+(i%5)*.6+r*.3,-.12,.75+r*.5), V(0,180,0)); p.scale = Vector3.ONE*.62
	light(s, "Lamp", V(0,2.1,.4), "ffc27a", 3.0, 4.0, false)
func v_small(s: Node) -> void:
	ground(s, "stone_dark")
	for i in 9: mi(s, box(.55,3.4,.1), "plum" if i%2 else "plum_dark", V(-2.2+i*.55,1.7,-1.0+absf(i-4)*.09))
	mi(s, cyl(.26,.8,.18,8), "stone", V(0,.4,-.25)); mi(s, cyl(.17,.08,.13,9), "plum", V(0,.84,-.25)); mi(s, ball(.17,20,12), "orb", V(0,1.03,-.25)); wizard(s, V(0,0,.75), 180)
	light(s, "Glow", V(0,1.15,.05), "9a88ff", 1.1, 3.0, true)
func v_cold(s: Node) -> void:
	mi(s, ball(4.0,18,9), "ash", V(0,-3.55,0)); wizard(s, V(0,.28,0), 24, .85)
	mi(s, cyl(.16,.35,-1,7), "wood_dark", V(-.75,.48,.35), V(0,20,82)); mi(s, cyl(.13,.5,-1,7), "wood_dark", V(-.8,.42,.25), V(0,-40,90))
	mi(s, ball(.045,6,4), "ember", V(-.72,.56,.42)); light(s, "LastEmber", V(-.7,.75,.5), "ff7a3a", .7, 1.4, false)
	for i in 26: mi(s.get_node("Drifting"), ball(.018,5,3), "ash", V(rng.randf_range(-2,2),rng.randf_range(-2,2),rng.randf_range(-1.5,1.5)), Vector3.ZERO, Vector3.ONE, "Flake")
	s.get_node("Drifting").position = V(0,1,0)
func v_ship(s: Node) -> void:
	var sh: Mesh = load("res://smoke/meshes/ship.res"); var bb := sh.get_aabb(); var k := 2.0/bb.get_longest_axis_size()
	var n: Node = add(s.get_node("Hopping"), Node3D.new(), "Ship", V(0,.55,0), V(0,70,0)); mi(n, sh, "lilac", -bb.get_center()*k, Vector3.ZERO, Vector3.ONE*k, "Hull")
	for i in 6:
		for j in 9: mi(s.get_node("Drifting"), cyl(.75,.55,0,5), "mountain" if (i+j)%2 else "orb_sea", V(-4+j*.9+.4*(i%2),-.18-.03*i,1.7-i*.75), V(0,j*40,0), V(1.3,.8,1), "Wave")
func v_globe(s: Node) -> void:
	mi(s, box(8,.2,3), "wood", V(0,-.1,0)); mi(s, box(8,5,.1), "wood_dark", V(0,2,-1.3))
	for i in 5: mi(s, box(.18,.8+.1*(i%3),.5), ["plum","leaf","amber","red_cap","lilac"][i], V(1.15+i*.2,.45,-.7), V(0,0,-3))
	mi(s, cyl(.55,.28,.48,12), "wood_light", V(0,.14,0)); mi(s, ball(.62,24,14), "glass", V(0,.80,0), Vector3.ZERO, Vector3.ONE, "Globe").cast_shadow = 0
	var t: Node = s.get_node("Turning"); mi(t, cyl(.5,.12,.44,14), "snow", V(0,.36,0)); mi(t, cyl(.12,.5,.1,9), "stone", V(0,.62,0)); mi(t, cyl(.17,.26,0,9), "plum", V(0,1.0,0)); mi(t, box(.04,.07,.02), "window_light", V(0,.7,.11)); mi(t, box(.03,.05,.02), "window_light", V(.05,.55,.10))
	for q in [[-.26,.1],[.24,-.12],[.1,.28]]: pine(t, V(q[0],.40,q[1]), .22, "pine")
	var d: Node = s.get_node("Drifting"); d.position = V(0,.82,0)
	for i in 34: var a := rng.randf()*TAU; var rr := rng.randf()*.34; mi(d, ball(.010,5,3), "snow", V(cos(a)*rr,rng.randf_range(-.4,.4),sin(a)*rr), Vector3.ZERO, Vector3.ONE, "Flake").cast_shadow = 0
func v_jelly(s: Node) -> void:
	var j: Mesh = load("res://smoke/meshes/jellyfish.res"); var k := 1.1/j.get_aabb().get_longest_axis_size()
	for i in 9: mi(s.get_node("Drifting"), j, "teal_glow" if i%2 else "orb", V(-3.2+i*.78,.2+fmod(i*.53,1.6),-fmod(i*1.3,2.4)), V(0,i*50,-10), Vector3.ONE*k*(.7+.12*(i%4)), "Jellyfish")
	for i in 14: mi(s, ball(.7,8,5), "mountain_far", V(-4.5+i*.7,-1.2-.15*(i%3),-.8-.5*(i%2)), Vector3.ZERO, V(1.2,.6,1), "Cloud")
func v_king(s: Node) -> void:
	var p := [V(-.55,.95,0),V(-.35,1.2,0),V(-.2,1.0,0),V(0,1.28,0),V(.2,1.0,0),V(.35,1.2,0),V(.55,.95,0),V(0,.62,0),V(-.5,.15,0),V(.55,.2,0),V(-.35,-.5,0),V(.45,-.45,0),V(1.15,-.6,0),V(1.45,-1.0,0),V(-.95,-.2,0)]
	for l in [[0,1],[1,2],[2,3],[3,4],[4,5],[5,6],[6,0],[7,8],[7,9],[8,10],[9,11],[10,11],[11,12],[12,13],[8,14]]: beam(s, p[l[0]], p[l[1]], .009, "orb", "Line")
	for q in p: mi(s, ball(.045,6,4), "star_white", q, Vector3.ZERO, Vector3.ONE, "Star")
	for i in 70: mi(s, ball(rng.randf_range(.006,.014),5,3), "star_white", V(rng.randf_range(-2.4,2.4),rng.randf_range(-2.2,2.2),-1.0), Vector3.ZERO, Vector3.ONE, "Far")
func v_mugs(s: Node) -> void:
	ground(s, "wood_light")
	for i in 18:
		var w: Node = add(s.get_node("Hopping"), Node3D.new(), "Tankard", V(-1.0+(i%3)*.5,0,-3.4+(i/3)*.85), V(0,-70,0)); w.scale = Vector3.ONE*2.4
		gltf(w, "Mug", Vector3.ZERO, Vector3.ZERO, 1.0, "Mug"); mi(w, cyl(.064,.03,.05,10), "foam", V(0,.165,0), Vector3.ZERO, Vector3.ONE, "Foam")
func v_doors(s: Node) -> void:
	ground(s, "leaf", 14)
	for i in 23:
		var r: int = i/5; var d: Node = add(s.get_node("Hopping"), Node3D.new(), "Door", V(-2.4+(i%5)*1.2+.6*(r%2),0,1.4-r*1.7), V(0,(i*37)%50-25,0))
		mi(d, box(.62,1.3,.06), ["red_cap","amber","leaf","plum","teal_glow","lilac","wood"][i%7], V(0,.65,0)); mi(d, box(.74,.08,.1), "cream", V(0,1.34,0)); mi(d, box(.07,1.36,.1), "cream", V(-.34,.68,0)); mi(d, box(.07,1.36,.1), "cream", V(.34,.68,0)); mi(d, ball(.035,6,4), "brass", V(.22,.62,.05))
func v_chair(s: Node) -> void:
	ground(s, "plum_dark", 9.0); mi(s, cyl(1.1,.04,-1,20), "amber", V(0,.02,0)); add(s.get_node("Turning"), visual("armchair"), "Chair", V(0,.04,0))
func v_stools(s: Node) -> void:
	ground(s, "wood"); mi(s, cyl(1.6,.03,-1,18), "plum", V(0,.015,0)); mi(s, cyl(1.35,.03,-1,18), "amber", V(0,.02,0))
	for i in 6:
		var a := i*TAU/6; var st: Node = add(s.get_node("Hopping"), Node3D.new(), "Stool", V(cos(a)*1.0,0,sin(a)*.85)); mi(st, cyl(.24,.08,-1,9), ["amber","lilac","leaf","red_cap","cream","teal_glow"][i], V(0,.5,0))
		for k in 3: beam(st, V(cos(k*TAU/3)*.2,0,sin(k*TAU/3)*.2), V(cos(k*TAU/3)*.12,.47,sin(k*TAU/3)*.12), .05, "wood_dark", "Leg")
	var l := visual("lute"); add(s.get_node("Turning"), l, "Lute", V(0,.05,0)); l.scale = Vector3.ONE*1.1
func v_raven(s: Node) -> void:
	mi(s, box(4,.1,1.6), "wood", V(0,-.05,0)); var r: Node = add(s.get_node("Hopping"), Node3D.new(), "Raven", V(-.1,0,-.1), V(0,25,0))
	mi(r, ball(.32,10,7), "raven", V(0,.48,0), V(35,0,0), V(.85,1.25,.9)); mi(r, ball(.19,9,6), "raven", V(0,.95,.12)); mi(r, cyl(.07,.26,0,6), "ink", V(0,.93,.36), V(98,0,0)); mi(r, box(.22,.05,.5), "raven", V(0,.28,-.42), V(-28,0,0))
	for x in [-1,1]: mi(r, ball(.03,7,4), "amber", V(x*.105,1.0,.25)); mi(r, torus(.045,.055,12), "brass", V(x*.10,1.0,.275), V(80,x*20,0)); mi(r, cyl(.015,.2,-1,5), "ink", V(x*.09,.1,.02)); mi(r, box(.09,.5,.34), "raven", V(x*.27,.5,-.04), V(25,0,x*-8))
	mi(s, box(.42,.012,.3), "cream", V(.35,.30,.34), V(62,-12,0))
	for i in 6: mi(s, box(.36,.012,.26), "cream" if i%3 else "bone", V(.95-.03*(i%2),.01+i*.014,-.15), V(0,i*17,0))
	mi(s, cyl(.035,.02,-1,8), "red_cap", V(.95,.10,-.15))

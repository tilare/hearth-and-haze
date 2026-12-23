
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
			["telescope",V(0,1.12,.10),V(0,0,0),.7,2,.7],["trinket_shelf",V(-.42,.09,.20),V(0,0,0),.45,4,.7],["self_turning_book",V(0,.42,.066),V(0,0,0),.65,4,.65]]:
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
	anchor(c, [0,0,1,1]); uniq(add(l, c, "Filter"))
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

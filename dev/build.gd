extends SceneTree
const R := "res://"
var M := {}
var rng := RandomNumberGenerator.new()

func _initialize() -> void:
	rng.seed = 7
	materials(); props(); tower(); exterior(); ui(); player(); main()
	print("BUILD DONE")
	quit()

# ---------- helpers
func own(n: Node, root: Node) -> void:
	for c in n.get_children():
		c.owner = root
		if c.scene_file_path == "":
			own(c, root)
func save(root: Node, path: String) -> void:
	own(root, root)
	var p := PackedScene.new()
	var e := p.pack(root)
	if e == OK:
		e = ResourceSaver.save(p, R + path)
	if e != OK:
		printerr("FAILED ", path, " ", error_string(e))
	root.free()
func add(parent: Node, n: Node, name := "", pos := Vector3.ZERO, rot := Vector3.ZERO) -> Node:
	if name != "":
		n.name = name
	parent.add_child(n, true)
	if n is Node3D:
		n.position = pos
		n.rotation_degrees = rot
	return n
func box(x: float, y: float, z: float) -> BoxMesh:
	var m := BoxMesh.new()
	m.size = Vector3(x, y, z)
	return m
func cyl(r: float, h: float, top := -1.0, sides := 8) -> CylinderMesh:
	var m := CylinderMesh.new()
	m.bottom_radius = r
	m.top_radius = r if top < 0 else top
	m.height = h
	m.radial_segments = sides
	m.rings = 0
	return m
func ball(r: float, sides := 8, rings := 5) -> SphereMesh:
	var m := SphereMesh.new()
	m.radius = r
	m.height = r * 2
	m.radial_segments = sides
	m.rings = rings
	return m
func torus(i: float, o: float, seg := 12) -> TorusMesh:
	var m := TorusMesh.new()
	m.inner_radius = i
	m.outer_radius = o
	m.rings = seg
	m.ring_segments = 6
	return m
func mi(parent: Node, mesh: Mesh, mat_name: String, pos: Vector3, rot := Vector3.ZERO, scl := Vector3.ONE, name := "Part") -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = mesh
	n.material_override = M[mat_name]
	add(parent, n, name, pos, rot)
	n.scale = scl
	return n
func shape(parent: Node, size: Vector3, pos: Vector3, rot := Vector3.ZERO) -> void:
	var c := CollisionShape3D.new()
	var b := BoxShape3D.new()
	b.size = size
	c.shape = b
	add(parent, c, "Shape", pos, rot)
func script_of(p: String) -> Script:
	return load(R + p)
func V(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)

# ---------- materials
func mat(name: String, hex: String, rough := 0.9, metal := 0.0, em := "", en := 0.0) -> void:
	var m := ShaderMaterial.new()
	m.shader = load("res://materials/flat.gdshader")
	m.set_shader_parameter("albedo", Color(hex))
	m.set_shader_parameter("roughness", rough)
	m.set_shader_parameter("metallic", metal)
	if em != "":
		m.set_shader_parameter("emission", Color(em))
		m.set_shader_parameter("emission_energy", en)
	ResourceSaver.save(m, "res://materials/%s.tres" % name)
	M[name] = load("res://materials/%s.tres" % name)
func materials() -> void:
	mat("stone", "8a7f86"); mat("stone_dark", "675d69"); mat("stone_light", "a3969a")
	mat("floor_wood", "6f4a33", 0.75); mat("wood", "7d5236"); mat("wood_dark", "4a3029"); mat("wood_light", "a8764a")
	mat("plum", "6b3560"); mat("plum_dark", "432343"); mat("lilac", "a57ba8"); mat("amber", "d9943f")
	mat("cream", "ead9b8"); mat("leather", "7a3f2b"); mat("brass", "c99a45", 0.35, 0.8); mat("iron", "35323a", 0.6, 0.4)
	mat("leaf", "5e8c57"); mat("clay", "b0643f"); mat("toad", "7c8a48"); mat("toad_belly", "c4bd7c"); mat("bone", "ddd2b6")
	mat("cat", "dd7f2e"); mat("cat_stripe", "a9531d"); mat("raven", "25242f", 0.5); mat("ink", "17141c"); mat("red_cap", "b6403c")
	mat("teal_glow", "2f9f97", 0.4, 0.0, "4fe0d0", 1.4); mat("orb", "39407e", 0.1, 0.0, "7d6cff", 0.9)
	mat("flame", "ff9a3c", 1.0, 0.0, "ff7a1e", 5.0); mat("flame_core", "ffd98a", 1.0, 0.0, "ffc25a", 7.0); mat("ember", "5a2418", 1.0, 0.0, "ff4a14", 1.5)
	mat("wax", "f0e2c4", 0.6, 0.0, "ffb765", 0.25)
	mat("pine", "2f4a4c"); mat("pine_light", "3f5d57"); mat("valley", "4d5f5a"); mat("mountain", "67668d"); mat("mountain_far", "8583a8"); mat("snow", "d5d3e6")
	mat("village", "6a5560"); mat("window_light", "ffcf7a", 1.0, 0.0, "ffb84d", 4.0)
	var g := StandardMaterial3D.new()
	g.albedo_color = Color(0.75, 0.85, 0.95, 0.12)
	g.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	g.roughness = 0.08
	g.cull_mode = BaseMaterial3D.CULL_DISABLED
	ResourceSaver.save(g, "res://materials/glass.tres")
	M["glass"] = load("res://materials/glass.tres")

# ---------- props: solids and area are [size, center]
func prop(file: String, id: String, prompt: String, remark: String, solids: Array, area: Array, build: Callable) -> void:
	var root := Node3D.new()
	root.name = file.to_pascal_case()
	root.set_script(script_of("props/placeholder_prop.gd"))
	root.set("remark", remark)
	var v: Node = add(root, Node3D.new(), "Visual")
	build.call(v)
	if solids.size() > 0:
		var b: StaticBody3D = add(root, StaticBody3D.new(), "Body")
		b.collision_mask = 0
		for s in solids:
			shape(b, s[0], s[1])
	var a := Area3D.new()
	a.set_script(script_of("interaction/interactable.gd"))
	a.set("id", StringName(id))
	a.set("prompt", prompt)
	a.collision_layer = 2
	a.collision_mask = 0
	a.monitoring = false
	add(root, a, "Interactable")
	shape(a, area[0], area[1])
	save(root, "props/%s.tscn" % file)
func light(parent: Node, name: String, pos: Vector3, col: String, energy: float, rng_m: float, shadow: bool, flick := 0.0) -> OmniLight3D:
	var l := OmniLight3D.new()
	if flick > 0:
		l.set_script(script_of("room/flicker_light.gd"))
		l.set("amount", flick)
	l.light_color = Color(col)
	l.light_energy = energy
	l.omni_range = rng_m
	l.shadow_enabled = shadow
	l.light_size = 0.08 if shadow else 0.0
	l.shadow_bias = 0.04
	l.omni_attenuation = 1.2
	add(parent, l, name, pos)
	return l

func props() -> void:
	prop("armchair", "armchair", "Sit in the armchair", "The armchair sighs. It has been waiting for you, specifically.",
		[[V(.95,.42,.9),V(0,.21,0)],[V(.95,1.15,.22),V(0,.6,-.4)],[V(.18,.68,.8),V(-.45,.34,.02)],[V(.18,.68,.8),V(.45,.34,.02)]], [V(1.14,1.24,1.06),V(0,.61,-.02)], armchair)
	prop("hammock", "hammock", "Lie in the hammock", "The hammock sways a little, inviting you to achieve nothing.",
		[[V(2.0,.3,.7),V(0,.62,0)],[V(.14,1.5,.14),V(-1.3,.75,0)],[V(.14,1.5,.14),V(1.3,.75,0)]], [V(2.1,.55,.8),V(0,.66,0)], hammock)
	prop("fireplace", "fireplace", "Tend the fire", "The fire has things under control. It resents the implication.",
		[[V(.5,1.4,.9),V(-1.0,.7,-.45)],[V(.5,1.4,.9),V(1.0,.7,-.45)],[V(2.7,.24,1.0),V(0,1.48,-.42)],[V(1.9,2.8,.7),V(0,3,-.5)],[V(1.6,1.4,.2),V(0,.7,-.85)],[V(1.6,.3,.7),V(0,.15,-.4)]], [V(2.75,1.65,.75),V(0,.82,-.25)], fireplace)
	prop("cat", "cat", "Pet the cat", "The cat permits this. It will be mentioned in the invoice.", [], [V(.8,.42,.7),V(0,.2,0)], cat)
	prop("apothecary_table", "apothecary_table", "Browse the apothecary table", "Beer, herbs, mushrooms. The four food groups. You have miscounted.",
		[[V(2.2,.82,.8),V(0,.41,0)]], [V(1.76,1.15,.9),V(-.25,.6,0)], table)
	prop("skull", "skull", "Address the skull", "\"Oh good,\" says the skull. \"Company.\" It does not mean it.", [], [V(.28,.3,.3),V(0,.14,0)], skull)
	prop("toad", "toad", "Consult the toad", "The toad regards you with the weary patience of someone who once had tenure.",
		[[V(.5,.4,.5),V(0,.2,0)]], [V(.58,.9,.58),V(0,.45,0)], toad)
	prop("pipe_stand", "pipe_stand", "Choose a pipeweed", "Four jars, four colors, one excellent evening.",
		[[V(.8,1.0,.42),V(0,.5,0)]], [V(.9,1.7,.5),V(0,.85,0)], pipe_stand)
	prop("orb_alcove", "orb", "Ponder the orb", "You ponder the orb. The orb, professionally, ponders back.",
		[[V(.7,.9,.6),V(0,.45,-.05)]], [V(.78,1.5,.7),V(0,.75,-.03)], orb)
	prop("telescope", "telescope", "Look through the telescope", "The stars are not on duty yet. The telescope suggests patience.",
		[[V(.5,1.2,.5),V(0,.6,0)]], [V(.7,1.7,1.2),V(0,.88,0)], telescope)
	prop("raven_perch", "raven", "Inspect the raven perch", "No raven at present. One feather, left like a business card.",
		[[V(.3,1.5,.3),V(0,.75,0)]], [V(.75,1.75,.45),V(0,.87,0)], perch)
	prop("record_player", "record_player", "Fiddle with the record player", "It hums expectantly. It has opinions about tempo.",
		[[V(1.0,.8,.5),V(0,.4,0)]], [V(1.06,1.65,.6),V(0,.82,0)], record_player)
	prop("self_turning_book", "self_turning_book", "Read the self-turning book", "It turns the page just before the good part. Every time.",
		[[V(.5,1.05,.45),V(0,.52,0)]], [V(.66,1.35,.58),V(0,.68,0)], book)
	prop("moody_plant", "plant", "Check on the plant", "It leans away from you. Only slightly. Enough.",
		[[V(.5,.5,.5),V(0,.25,0)]], [V(.75,1.2,.75),V(0,.6,0)], plant)
	prop("trinket_shelf", "trinket_shelf", "Admire the trinket shelf", "Mostly empty. The raven has noticed, and is taking requests.",
		[[V(1.3,.06,.26),V(0,0,.13)],[V(1.3,.06,.26),V(0,.48,.13)]], [V(1.36,.95,.34),V(0,.32,.15)], shelf)
	prop("hourglass", "hourglass", "Examine the enchanted hourglass", "The sand falls sideways when it thinks nobody is looking.",
		[[V(.42,.8,.42),V(0,.4,0)]], [V(.5,1.55,.5),V(0,.77,0)], hourglass)
	prop("lute", "lute", "Pick up the lute", "Slightly out of tune, which is to say, in character.",
		[[V(.4,.3,.35),V(0,.15,0)]], [V(.52,1.2,.5),V(0,.6,0)], lute)
	prop("brass_bell", "sober_bell", "Ring the brass bell", "One clear note. Regrettably, you were already sober.", [], [V(.4,.6,.5),V(0,-.08,.2)], bell)

func armchair(v: Node) -> void:
	mi(v, box(.95,.28,.85), "plum_dark", V(0,.24,0)); mi(v, box(.68,.14,.7), "plum", V(0,.42,.05))
	mi(v, box(.86,.85,.2), "plum", V(0,.78,-.38), V(-8,0,0)); mi(v, box(.6,.22,.24), "plum", V(0,1.13,-.42), V(-8,0,0))
	for s in [-1,1]:
		mi(v, box(.19,.44,.8), "plum", V(.45*s,.42,.02)); mi(v, cyl(.115,.82), "plum_dark", V(.45*s,.65,.02), V(90,0,0))
		for z in [-.33,.33]:
			mi(v, cyl(.04,.12,.055,6), "wood_dark", V(.38*s,.06,z))
	mi(v, box(.34,.34,.12), "amber", V(.14,.64,-.2), V(-20,0,14))
func hammock(v: Node) -> void:
	for s in [-1,1]:
		mi(v, cyl(.07,1.5,.055,6), "wood", V(1.3*s,.75,0)); mi(v, box(.12,.1,.9), "wood_dark", V(1.3*s,.05,0))
		beam(v, V(1.0*s,1.0,0), V(1.3*s,1.35,0), .03, "cream", "Rope")
	mi(v, box(2.6,.08,.1), "wood_dark", V(0,.05,0))
	for i in 9:
		var x := -1.0 + i * .25
		mi(v, box(.29,.045,.78 - absf(x) * .3), "lilac" if i % 2 else "plum", V(x,.55 + x*x*.44,0), V(0,0,rad_to_deg(atan(.88 * x))))
	mi(v, box(.34,.13,.5), "cream", V(-.72,.86,0), V(0,0,-32))
func fireplace(v: Node) -> void:
	for s in [-1,1]:
		for i in 4:
			mi(v, box(.5 + (i%2)*.06,.34,.88+(i%2)*.05), "stone_dark" if i%2 else "stone", V(1.0*s,.17+i*.345,-.45))
	mi(v, box(1.6,1.4,.12), "ink", V(0,.7,-.86)); mi(v, box(1.5,.08,.75), "stone_dark", V(0,.04,-.45))
	mi(v, box(2.7,.2,1.02), "wood_dark", V(0,1.48,-.42)); mi(v, box(2.1,1.2,.74), "stone", V(0,2.18,-.5)); mi(v, box(1.7,1.7,.62), "stone_dark", V(0,3.6,-.54))
	mi(v, box(2.4,.06,.5), "stone_light", V(0,.03,.24))
	for r in [[-.12,.16,-.36,8],[.14,.16,-.5,-14],[0,.3,-.43,30]]:
		mi(v, cyl(.085,.85,.075,7), "wood_dark", V(r[0],r[1],r[2]), V(0,r[3],90))
	mi(v, cyl(.4,.06,.3), "ember", V(0,.1,-.43))
	var f: Node = add(v, Node3D.new(), "Flames", V(0,.22,-.43))
	f.set_script(script_of("room/flames.gd"))
	for p in [[0,.0,.17,.62],[-.2,.05,.12,.42],[.2,-.04,.13,.46],[.07,.1,.09,.32]]:
		var h: Node = add(f, Node3D.new(), "Flame", V(p[0],0,p[1]))
		mi(h, cyl(p[2],p[3],0,6), "flame", V(0,p[3]/2,0)).cast_shadow = 0
	var c: Node = add(f, Node3D.new(), "Core")
	mi(c, cyl(.1,.36,0,6), "flame_core", V(0,.18,.14)).cast_shadow = 0
	for i in 3:
		mi(v, box(.1,.2+.05*i,.16), ["plum","amber","leaf"][i], V(-.95+i*.115,1.68+.025*i,-.42))
	mi(v, cyl(.05,.2,.05,7), "wax", V(.9,1.68,-.4)); mi(v, cyl(.022,.08,0,5), "flame_core", V(.9,1.82,-.4))
	light(v, "FireLight", V(0,.7,.12), "ffa062", 4.6, 9.5, true, .25)
func cat(v: Node) -> void:
	mi(v, ball(.26,9,6), "cat", V(0,.17,0), Vector3.ZERO, V(1.2,.72,.95), "Torso"); mi(v, ball(.14), "cat", V(.27,.17,.13), V(0,0,-8), V(1,.9,1), "Head")
	for s in [-1,1]:
		mi(v, cyl(.05,.09,0,4), "cat_stripe", V(.27+s*.07,.3,.12)); mi(v, box(.035,.008,.01), "ink", V(.27+s*.05,.185,.267))
	for i in 3:
		mi(v, box(.05,.03,.3), "cat_stripe", V(-.16+i*.12,.335-absf(i-1)*.025,0), V(0,0,12-i*12))
	for i in 14:
		var a := 2.9 - i * .15
		mi(v, ball(.055,6,4), "cat_stripe" if i%4 == 3 else "cat", V(cos(a)*.33,.06,sin(a)*.3))
func table(v: Node) -> void:
	mi(v, box(2.2,.09,.8), "wood", V(0,.775,0)); mi(v, box(2.0,.05,.62), "wood_dark", V(0,.25,0))
	for x in [-1,1]:
		for z in [-.3,.3]:
			mi(v, box(.11,.73,.11), "wood_dark", V(x*.98,.365,z))
	mi(v, cyl(.19,.42,-1,10), "wood_light", V(-.8,1.05,-.05), V(90,0,0), Vector3.ONE, "Keg")
	for z in [-.2,.1]:
		mi(v, cyl(.198,.035,-1,10), "iron", V(-.8,1.05,z), V(90,0,0))
	mi(v, box(.4,.07,.3), "wood_dark", V(-.8,.85,-.05)); mi(v, cyl(.02,.1,-1,6), "brass", V(-.8,.95,.2), V(90,0,0))
	mi(v, cyl(.065,.15,.055), "wood_light", V(-.48,.895,.18), Vector3.ZERO, Vector3.ONE, "Tankard"); mi(v, torus(.03,.05,8), "iron", V(-.41,.9,.18), V(90,0,0)); mi(v, cyl(.058,.03,.045), "cream", V(-.48,.975,.18))
	mi(v, box(.34,.025,.24), "brass", V(-.12,.832,.16), V(0,8,0), Vector3.ONE, "RollingTray"); mi(v, cyl(.012,.13,.007,6), "cream", V(-.1,.855,.14), V(90,60,0)); mi(v, ball(.03,6,3), "leaf", V(-.2,.86,.2))
	for m in [[-.15,-.2,.16],[-.04,-.25,.11],[-.25,-.24,.09]]:
		mi(v, cyl(.018,m[2],.014,6), "cream", V(m[0],.82+m[2]/2,m[1])); mi(v, cyl(.055,.05,.012), "teal_glow", V(m[0],.83+m[2],m[1]))
	for i in 3:
		mi(v, cyl(.038,.13+i*.02,.03), ["orb","amber","red_cap"][i], V(.16+i*.12,.89,-.2)); mi(v, cyl(.014,.05,-1,6), "wood_light", V(.16+i*.12,.985+i*.01,-.2))
	mi(v, box(.13,.04,.09), "lilac", V(.26,.84,.18), V(0,-15,0), Vector3.ONE, "TabTin")
func skull(v: Node) -> void:
	mi(v, ball(.115,9,6), "bone", V(0,.17,-.02), Vector3.ZERO, V(1,.95,1.15)); mi(v, box(.12,.08,.1), "bone", V(0,.075,.05)); mi(v, box(.1,.03,.09), "bone", V(0,.018,.045), V(6,0,0))
	for s in [-1,1]:
		mi(v, ball(.03,7,4), "ink", V(s*.045,.165,.092)); mi(v, ball(.008,5,3), "teal_glow", V(s*.045,.165,.122))
	mi(v, box(.018,.026,.02), "ink", V(0,.115,.1))
func toad(v: Node) -> void:
	mi(v, cyl(.27,.34,.23,9), "wood", V(0,.17,0)); mi(v, cyl(.29,.07,.25,9), "plum", V(0,.37,0))
	mi(v, ball(.22,9,6), "toad", V(0,.54,-.02), Vector3.ZERO, V(1.1,.75,1)); mi(v, ball(.17), "toad_belly", V(0,.5,.09), Vector3.ZERO, V(1,.7,.8)); mi(v, ball(.14), "toad", V(0,.65,.09), Vector3.ZERO, V(1.2,.65,.95))
	for s in [-1,1]:
		mi(v, ball(.045,7,4), "amber", V(s*.09,.74,.12)); mi(v, box(.05,.012,.012), "ink", V(s*.09,.742,.163)); mi(v, ball(.07,6,4), "toad", V(s*.2,.44,.1), Vector3.ZERO, V(1,.6,1.4))
	for w in [[.1,.68,-.1],[-.12,.66,-.08],[.0,.71,-.06]]:
		mi(v, ball(.022,5,3), "leaf", V(w[0],w[1],w[2]))
func pipe_stand(v: Node) -> void:
	mi(v, box(.8,.07,.42), "wood", V(0,.965,0)); mi(v, box(.72,.9,.34), "wood_dark", V(0,.48,0)); mi(v, box(.3,.5,.03), "wood", V(-.17,.5,.18)); mi(v, box(.3,.5,.03), "wood", V(.17,.5,.18))
	for i in 4:
		mi(v, cyl(.065,.15,-1,8), ["teal_glow","plum","amber","leaf"][i], V(-.28+i*.187,1.08,-.08)); mi(v, cyl(.055,.04,-1,8), "wood_light", V(-.28+i*.187,1.175,-.08))
	for s in [-1,1]:
		mi(v, cyl(.015,.35,-1,6), "brass", V(s*.3,1.17,.1))
	mi(v, cyl(.014,.72,.01,6), "wood_light", V(.02,1.36,.1), V(0,0,86), Vector3.ONE, "PipeStem"); mi(v, cyl(.035,.1,.05), "leather", V(-.34,1.37,.1))
func orb(v: Node) -> void:
	mi(v, cyl(.3,.12,.26), "stone_dark", V(0,.06,0)); mi(v, cyl(.14,.7,.11), "stone", V(0,.45,0)); mi(v, cyl(.2,.1,.27), "stone_dark", V(0,.84,0)); mi(v, cyl(.19,.08,.12,9), "plum", V(0,.93,0))
	mi(v, ball(.17,14,9), "orb", V(0,1.1,0), Vector3.ZERO, Vector3.ONE, "Orb")
	for i in 7:
		var x := -.75 + i*.25
		mi(v, box(.28,2.6,.1), "plum_dark" if i%2 else "plum", V(x,1.35,-.42 + absf(x)*.12), V(0,-25*x,0), Vector3.ONE, "Drape")
	for s in [-1,1]:
		mi(v, box(.24,2.6,.3), "plum", V(s*.9,1.35,-.15)); mi(v, box(.27,.08,.33), "brass", V(s*.9,1.2,-.15))
	mi(v, box(2.1,.3,.6), "plum_dark", V(0,2.68,-.2)); mi(v, box(2.14,.06,.64), "brass", V(0,2.53,-.2))
	light(v, "OrbLight", V(0,1.2,.35), "8a78ff", .9, 2.8, false, .12)
func telescope(v: Node) -> void:
	for i in 3:
		var a := i*TAU/3
		beam(v, V(sin(a)*.36,0,cos(a)*.36), V(0,1.1,0), .05, "wood", "Leg")
	mi(v, ball(.07), "brass", V(0,1.1,0))
	beam(v, V(0,1.02,-.5), V(0,1.2,0), .1, "brass", "Eyepiece"); beam(v, V(0,1.2,0), V(0,1.42,.6), .16, "plum", "Tube"); beam(v, V(0,1.41,.57), V(0,1.44,.65), .19, "brass", "Rim")
func perch(v: Node) -> void:
	mi(v, cyl(.2,.08,.16), "stone_dark", V(0,.04,0)); mi(v, cyl(.035,1.4,.03,6), "wood", V(0,.75,0)); mi(v, cyl(.028,.65,-1,6), "wood_dark", V(0,1.45,0), V(0,0,90))
	mi(v, cyl(.07,.05,.1), "brass", V(.24,1.33,0)); mi(v, box(.035,.008,.2), "raven", V(-.16,1.485,.03), V(8,35,0))
func record_player(v: Node) -> void:
	mi(v, box(1.0,.07,.5), "wood", V(0,.765,0)); mi(v, box(.94,.7,.44), "wood_dark", V(0,.38,0))
	for i in 8:
		mi(v, box(.03,.34,.32), ["plum","amber","cream","leaf","red_cap"][i%5], V(-.36+i*.05,.36,.09), V(0,0,-4))
	mi(v, box(.42,.14,.38), "wood_light", V(.18,.87,0)); mi(v, cyl(.165,.02,-1,14), "ink", V(.18,.955,0)); mi(v, cyl(.05,.025,-1,8), "amber", V(.18,.957,0))
	beam(v, V(.36,.94,-.16), V(.3,1.32,-.12), .035, "brass", "HornNeck"); mi(v, cyl(.03,.38,.22,9), "brass", V(.24,1.42,.02), V(58,-20,0)); mi(v, box(.015,.015,.2), "brass", V(.32,.985,.02), V(0,30,0))
func book(v: Node) -> void:
	mi(v, box(.46,.07,.4), "wood_dark", V(0,.035,0)); mi(v, box(.12,.95,.12), "wood", V(0,.5,0)); mi(v, box(.6,.04,.44), "wood", V(0,1.02,0), V(22,0,0))
	for s in [-1,1]:
		mi(v, box(.26,.03,.35), "plum", V(s*.13,1.055,.0), V(22,0,s*5)); mi(v, box(.24,.03,.32), "cream", V(s*.125,1.082,.0), V(22,0,s*5))
	mi(v, box(.23,.006,.31), "cream", V(.05,1.17,.0), V(22,0,62), Vector3.ONE, "TurningPage")
func plant(v: Node) -> void:
	mi(v, cyl(.18,.38,.26,9), "clay", V(0,.19,0)); mi(v, cyl(.28,.07,-1,9), "clay", V(0,.39,0)); mi(v, cyl(.24,.02,-1,9), "wood_dark", V(0,.43,0))
	for i in 9:
		var t := 28.0 + (i%3)*14
		var h := .5 + (i%2)*.14
		var piv: Node = add(v, Node3D.new(), "Leaf", V(0,.43,0), V(0,i*40.0,0))
		mi(piv, box(.11,h,.02), "leaf", V(0,h/2,0).rotated(Vector3.RIGHT, deg_to_rad(t)), V(t,0,0))
	mi(v, cyl(.014,.5,.01,5), "leaf", V(0,.67,0), V(0,0,-6)); mi(v, ball(.05,6,4), "plum", V(.03,.94,0), Vector3.ZERO, V(1,1.4,1), "Bud")
func shelf(v: Node) -> void:
	for y in [0.0,.48]:
		mi(v, box(1.3,.05,.26), "wood", V(0,y,.13))
		for x in [-.55,.55]:
			mi(v, box(.05,.14,.18), "wood_dark", V(x,y-.09,.09))
	mi(v, cyl(.05,.12,.07), "clay", V(-.42,.085,.13)); mi(v, ball(.05,5,3), "teal_glow", V(.3,.07,.14)); mi(v, box(.09,.13,.07), "brass", V(.1,.57,.13), V(0,20,0))
func hourglass(v: Node) -> void:
	mi(v, box(.42,.08,.42), "stone_dark", V(0,.04,0)); mi(v, box(.3,.66,.3), "stone", V(0,.4,0)); mi(v, box(.42,.08,.42), "stone_dark", V(0,.76,0))
	for y in [.83,1.4]:
		mi(v, cyl(.17,.045,-1,8), "brass", V(0,y,0))
	for i in 3:
		mi(v, cyl(.013,.55,-1,5), "brass", V(sin(i*TAU/3)*.145,1.115,cos(i*TAU/3)*.145))
	mi(v, cyl(.115,.26,.018,10), "glass", V(0,.985,0)); mi(v, cyl(.018,.26,.115,10), "glass", V(0,1.245,0))
	mi(v, cyl(.1,.12,.045,10), "amber", V(0,.918,0)); mi(v, cyl(.018,.13,.065,10), "amber", V(0,1.185,0))
func lute(v: Node) -> void:
	for s in [-1,1]:
		mi(v, box(.05,.34,.3), "wood_dark", V(s*.14,.17,.02), V(0,0,s*12))
	var l: Node = add(v, Node3D.new(), "Lute", V(0,.24,.06), V(-14,0,0))
	mi(l, ball(.2,10,6), "wood_light", V(0,.2,-.02), Vector3.ZERO, V(.9,1.15,.5)); mi(l, cyl(.165,.02,-1,10), "wood", V(0,.2,.075), V(90,0,0), V(1,1,1.15)); mi(l, cyl(.045,.012,-1,8), "ink", V(0,.25,.087), V(90,0,0))
	mi(l, box(.05,.46,.035), "wood_dark", V(0,.62,.05)); mi(l, box(.07,.16,.03), "wood_dark", V(0,.88,.0), V(45,0,0))
	for i in 4:
		mi(l, box(.003,.68,.003), "cream", V(-.015+i*.01,.48,.09))
func bell(v: Node) -> void:
	mi(v, box(.1,.32,.04), "wood_dark", V(0,.05,.02)); mi(v, box(.04,.04,.34), "iron", V(0,.16,.17)); mi(v, cyl(.012,.08,-1,5), "iron", V(0,.11,.28))
	mi(v, cyl(.115,.06,.095,9), "brass", V(0,-.1,.28)); mi(v, cyl(.095,.14,.045,9), "brass", V(0,0,.28)); mi(v, ball(.025,6,4), "iron", V(0,-.14,.28)); mi(v, cyl(.006,.18,-1,4), "plum", V(0,-.24,.28))

# ---------- tower
func polar(deg: float, r: float, y := 0.0) -> Vector3:
	return Vector3(sin(deg_to_rad(deg))*r, y, -cos(deg_to_rad(deg))*r)
func place(parent: Node, file: String, pos: Vector3, yaw: float) -> void:
	add(parent, load("res://props/%s.tscn" % file).instantiate(), file.to_pascal_case(), pos, Vector3(0,yaw,0))
func csg(parent: Node, n: CSGPrimitive3D, name: String, m: String, pos: Vector3, op := 0, rot := Vector3.ZERO) -> void:
	n.set("material", M[m])
	n.operation = op
	add(parent, n, name, pos, rot)
func combiner(root: Node, name: String) -> CSGCombiner3D:
	var c := CSGCombiner3D.new()
	c.use_collision = true
	c.collision_mask = 0
	add(root, c, name)
	return c
func ccyl(r: float, h: float, cone := false, sides := 24) -> CSGCylinder3D:
	var c := CSGCylinder3D.new()
	c.radius = r
	c.height = h
	c.sides = sides
	c.cone = cone
	c.smooth_faces = false
	return c
func cbox(x: float, y: float, z: float) -> CSGBox3D:
	var c := CSGBox3D.new()
	c.size = V(x,y,z)
	return c
func beam(parent: Node, a: Vector3, b: Vector3, w: float, m: String, name := "Beam") -> void:
	var n := mi(parent, box(w, w, a.distance_to(b)), m, (a+b)/2, Vector3.ZERO, Vector3.ONE, name)
	var d := (b-a).normalized()
	n.basis = Basis.looking_at(d, Vector3.RIGHT if absf(d.y) > .98 else Vector3.UP)

func tower() -> void:
	var root := Node3D.new()
	root.name = "TowerRoom"
	var sh := combiner(root, "Shell")
	csg(sh, ccyl(6.1,4.7), "Outer", "stone", V(0,1.85,0)); csg(sh, ccyl(5.5,4.4), "Inner", "stone", V(0,2.15,0), 2)
	csg(sh, cbox(2.4,2.2,2.0), "ArchCut", "stone_light", V(0,1.1,-5.8), 2); csg(sh, ccyl(1.2,2.0,false,16), "ArchTop", "stone_light", V(0,2.2,-5.8), 2, V(90,0,0))
	csg(sh, cbox(1.5,1.7,2.0), "WindowCut", "stone_light", polar(-45,5.8,1.95), 2, V(0,45,0))
	var rf := combiner(root, "Roof")
	csg(rf, ccyl(6.7,7.2,true), "Outer", "plum_dark", V(0,7.7,0)); csg(rf, ccyl(5.75,6.3,true), "Inner", "wood_dark", V(0,7.2,0), 2)
	csg(combiner(root, "Floor"), ccyl(5.5,.1), "Boards", "floor_wood", V(0,-.05,0))
	var bf := combiner(root, "BalconyFloor")
	csg(bf, ccyl(2.7,.35,false,20), "Slab", "stone_dark", V(0,-.185,-5.9)); csg(bf, ccyl(2.4,1.8,false,20), "Corbel", "stone_dark", V(0,-1.2,-5.9))

	var d: Node = add(root, Node3D.new(), "Structure")
	for i in 21:
		var x := -5.0 + i*.5
		mi(d, box(.018,.006,sqrt(5.4*5.4 - x*x)*2), "wood_dark", V(x,.001,0), Vector3.ZERO, Vector3.ONE, "Seam")
	for i in 12:
		var a := i*30.0 + 15
		beam(d, polar(a,5.35,4.25), polar(a,.35,9.75), .17, "wood", "Rafter")
		beam(d, polar(a,5.38,4.2), polar(a+30,5.38,4.2), .24, "wood_dark", "RingBeam")
		beam(d, polar(a,2.9,6.9), polar(a+30,2.9,6.9), .13, "wood_dark", "CollarBeam")
	for z in [-1.7,1.7]:
		beam(d, V(-5.0,4.35,z), V(5.0,4.35,z), .24, "wood", "TieBeam")
	beam(d, V(0,4.58,-5.1), V(0,4.58,5.1), .22, "wood", "TieBeam")
	for i in 9:
		var t := deg_to_rad(i*22.5)
		mi(d, box(.34,.4,.22), "stone_light" if i%2 else "stone_dark", V(cos(t)*1.36,2.2+sin(t)*1.36,-5.36), V(0,0,rad_to_deg(t)), Vector3.ONE, "ArchStone")
	for s in [-1,1]:
		for i in 6:
			mi(d, box(.3+(i%2)*.08,.35,.22), "stone_light" if i%2 else "stone_dark", V(s*1.37,.18+i*.36,-5.34), Vector3.ZERO, Vector3.ONE, "ArchStone")
	# window
	var w: Node = add(root, Node3D.new(), "Window", polar(-45,5.6,1.95), V(0,45,0))
	mi(w, box(1.5,1.7,.02), "glass", V(0,0,0), Vector3.ZERO, Vector3.ONE, "Glass").cast_shadow = 0
	for x in [-.75,0,.75]:
		mi(w, box(.07,1.74,.08), "wood_dark", V(x,0,0), Vector3.ZERO, Vector3.ONE, "Frame")
	for y in [-.85,.2,.85]:
		mi(w, box(1.56,.07,.08), "wood_dark", V(0,y,0), Vector3.ZERO, Vector3.ONE, "Frame")
	mi(w, box(1.8,.09,.42), "wood", V(0,-.9,.2), Vector3.ZERO, Vector3.ONE, "Sill")
	var wb: StaticBody3D = add(w, StaticBody3D.new(), "Body")
	wb.collision_mask = 0
	shape(wb, V(1.6,1.8,.1), V(0,0,0))
	# loose wall stones
	var stones := []
	for i in 420:
		var a := rng.randf()*360.0
		var y := .2 + rng.randi_range(0,12)*.31
		if absf(wrapf(a,-180,180)) < 20 and y < 3.95: continue
		if absf(wrapf(a+45,-180,180)) < 14 and y > .75 and y < 3.1: continue
		if absf(wrapf(a-90,-180,180)) < 13: continue
		stones.append([a,y])
	for k in 2:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = box(1,1,1)
		var sel := stones.filter(func(s): return stones.find(s) % 2 == k)
		mm.instance_count = sel.size()
		for i in sel.size():
			var s: Array = sel[i]
			var fa: float = floorf(s[0]/15.0)*15.0+7.5
			var ap := 5.5*cos(deg_to_rad(7.5))
			var p := polar(fa, ap, s[1]) + V(cos(deg_to_rad(fa)),0,sin(deg_to_rad(fa))) * clampf(tan(deg_to_rad(s[0]-fa))*ap,-.42,.42)
			mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, deg_to_rad(-fa)).scaled_local(V(rng.randf_range(.3,.55),.26,rng.randf_range(.04,.1))), p))
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.material_override = M[["stone_dark","stone_light"][k]]
		add(root, mmi, "WallStones%d" % (k+1))
	# balcony rail and invisible limit
	var rail: Node = add(root, Node3D.new(), "Railing")
	var lim: StaticBody3D = add(root, StaticBody3D.new(), "BalconyLimit")
	lim.collision_mask = 0
	var c := V(0,0,-5.9)
	for i in 14:
		var a0 := -98.0 + i*14
		var p0 := c + polar(a0,2.5)
		var p1 := c + polar(a0+14,2.5)
		var ex := (p1-p0).normalized()*.014
		beam(rail, p0-ex+V(0,1,0), p1+ex+V(0,1,0), .17, "stone_light", "Rail"); beam(rail, p0+V(0,.06,0), p1+V(0,.06,0), .15, "stone", "Curb")
		for q in [p0, (p0+p1)/2]:
			mi(rail, cyl(.075,.9,.05,6), "stone", q+V(0,.5,0), Vector3.ZERO, Vector3.ONE, "Baluster")
		shape(lim, V(.75,5,.2), (p0+p1)/2+V(0,2.5,0), V(0,-(a0+7),0))
	# soft furnishings and climbables
	var de: Node = add(root, Node3D.new(), "Decor")
	var rings := [[2.0,18,"plum"],[1.7,18,"lilac"],[1.58,18,"plum_dark"],[.7,8,"amber"],[.58,8,"plum"]]
	for i in rings.size():
		mi(de, cyl(rings[i][0],.02,-1,rings[i][1]), rings[i][2], V(.3,.012+i*.004,.1), Vector3.ZERO, Vector3.ONE, "Rug")
	mi(de, box(1.1,.025,1.5), "leather", V(3.65,.014,-.45), Vector3.ZERO, Vector3.ONE, "HearthRug")
	var st: StaticBody3D = add(de, StaticBody3D.new(), "Stool", V(1.6,0,3.0))
	st.collision_mask = 0
	shape(st, V(.42,.42,.42), V(0,.21,0)); mi(st, cyl(.23,.07,-1,9), "wood_light", V(0,.385,0))
	for i in 3:
		mi(st, cyl(.03,.36,-1,6), "wood_dark", V(sin(i*TAU/3)*.14,.18,cos(i*TAU/3)*.14))
	var cr: StaticBody3D = add(de, StaticBody3D.new(), "Crate", polar(265,4.95), V(0,-265,0))
	cr.collision_mask = 0
	shape(cr, V(.5,.45,.5), V(0,.225,0)); mi(cr, box(.48,.42,.48), "wood", V(0,.22,0))
	for y in [.05,.4]:
		mi(cr, box(.52,.07,.52), "wood_dark", V(0,y,0))
	# props
	var pr: Node = add(root, Node3D.new(), "Props")
	place(pr, "fireplace", polar(90,4.6), -90); place(pr, "armchair", V(2.0,0,1.25), rad_to_deg(atan2(2.6,-1.3))); place(pr, "cat", V(3.65,.03,-.6), -60)
	place(pr, "pipe_stand", polar(114,4.95), -114); place(pr, "hammock", polar(50,4.1), -50)
	place(pr, "apothecary_table", polar(140,4.5), -140); place(pr, "skull", polar(140,4.5,.82) + V(.85,0,0).rotated(Vector3.UP, deg_to_rad(-140)), -150)
	place(pr, "toad", polar(164,4.9), -164); place(pr, "orb_alcove", polar(187,4.75), -187)
	place(pr, "self_turning_book", polar(210,4.7), -210); place(pr, "record_player", polar(233,4.95), -233); place(pr, "lute", polar(251,5.0), -251)
	place(pr, "trinket_shelf", polar(277.5,5.4,1.35), -277.5); place(pr, "moody_plant", polar(296,4.9), -296); place(pr, "hourglass", polar(337.5,4.85), -337.5)
	place(pr, "brass_bell", polar(22.5,5.4,1.75), -22.5); place(pr, "telescope", V(1.0,-.01,-7.2), 160); place(pr, "raven_perch", V(-1.3,-.01,-7.3), 20)
	# candles
	var cn: Node = add(root, Node3D.new(), "FloatingCandles")
	var cp := [V(-1.6,2.7,1.4),V(1.0,3.1,2.6),V(-3.0,2.5,-1.6),V(2.6,3.0,-1.8),V(-3.4,2.8,2.4),V(.2,3.5,-.6),V(-.9,2.6,-3.2),V(-2.2,3.4,.2),V(.4,2.5,3.8)]
	for i in cp.size():
		var f: Node3D = add(cn, Node3D.new(), "Candle", cp[i])
		f.set_script(script_of("room/floating_candle.gd"))
		var hh := .16 + (i%3)*.05
		mi(f, cyl(.04,hh,-1,7), "wax", V(0,0,0)); mi(f, cyl(.05,.02,-1,7), "brass", V(0,-hh/2,0)); mi(f, cyl(.018,.075,0,5), "flame_core", V(0,hh/2+.045,0)).cast_shadow = 0
		if i in [0,2,4,8]:
			light(f, "Light", V(0,hh/2+.1,0), "ffc080", 1.5, 5.0, false, .12)
	save(root, "room/tower_room.tscn")

# ---------- exterior and environment
func exterior() -> void:
	var root := Node3D.new()
	root.name = "RoomEnvironment"
	root.set_script(script_of("room/room_environment.gd"))
	var we := WorldEnvironment.new()
	var e := Environment.new()
	we.environment = e
	add(root, we, "WorldEnvironment")
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color("35407a"); sm.sky_horizon_color = Color("f0a377"); sm.sky_curve = .18
	sm.ground_bottom_color = Color("3a3a5c"); sm.ground_horizon_color = Color("c98d8a"); sm.sun_angle_max = 12; sm.sun_curve = .08
	var sky := Sky.new()
	sky.sky_material = sm
	e.background_mode = Environment.BG_SKY; e.sky = sky
	e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY; e.ambient_light_sky_contribution = .6; e.ambient_light_color = Color("7a64a4"); e.ambient_light_energy = .9
	e.tonemap_mode = Environment.TONE_MAPPER_AGX; e.tonemap_exposure = 1.15
	e.glow_enabled = true; e.glow_intensity = .7; e.glow_bloom = .04; e.glow_hdr_threshold = 1.1
	e.ssao_enabled = true; e.ssao_radius = .7; e.ssao_intensity = 1.6
	e.sdfgi_enabled = true; e.sdfgi_cascades = 4; e.sdfgi_min_cell_size = .1; e.sdfgi_use_occlusion = true; e.sdfgi_energy = 1.4; e.sdfgi_bounce_feedback = .4
	e.fog_enabled = true; e.fog_light_color = Color("8f7fae"); e.fog_density = .0006; e.fog_sky_affect = 0; e.fog_aerial_perspective = .3; e.fog_sun_scatter = .04
	e.volumetric_fog_enabled = true; e.volumetric_fog_density = .0008; e.volumetric_fog_albedo = Color("f2dcd0"); e.volumetric_fog_length = 24; e.volumetric_fog_anisotropy = .45; e.volumetric_fog_sky_affect = 0; e.volumetric_fog_ambient_inject = .1
	var sun := DirectionalLight3D.new()
	sun.light_color = Color("ffb27a"); sun.light_energy = 2.2; sun.shadow_enabled = true; sun.light_angular_distance = .6; sun.directional_shadow_max_distance = 70; sun.light_volumetric_fog_energy = 2.0
	add(root, sun, "Sun")
	sun.basis = Basis.looking_at(-(polar(-24,1.0,tan(deg_to_rad(13)))).normalized())
	# haze that stays inside the room, so the valley remains clear
	var fv := FogVolume.new()
	fv.shape = RenderingServer.FOG_VOLUME_SHAPE_CYLINDER; fv.size = V(12.4,10.5,12.4)
	var fm := FogMaterial.new()
	fm.density = .014; fm.albedo = Color("f2dcd0"); fm.edge_fade = .05
	fv.material = fm
	add(root, fv, "RoomHaze", V(0,5.0,0))
	# dust
	var g := GPUParticles3D.new()
	g.amount = 260; g.lifetime = 14; g.preprocess = 14; g.visibility_aabb = AABB(V(-6,-3,-6),V(12,8,12))
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX; pm.emission_box_extents = V(4.6,2.2,4.6); pm.gravity = V(0,.004,0)
	pm.direction = V(0,1,0); pm.spread = 180; pm.initial_velocity_min = .01; pm.initial_velocity_max = .05
	pm.turbulence_enabled = true; pm.turbulence_noise_strength = .12; pm.turbulence_noise_scale = 2.0; pm.scale_min = .5; pm.scale_max = 1.3
	var cg := Gradient.new()
	cg.offsets = PackedFloat32Array([0,.2,.8,1]); cg.colors = PackedColorArray([Color(1,1,1,0),Color(1,1,1,1),Color(1,1,1,1),Color(1,1,1,0)])
	var gt := GradientTexture1D.new()
	gt.gradient = cg
	pm.color_ramp = gt
	g.process_material = pm
	var q := QuadMesh.new()
	q.size = Vector2(.014,.014)
	var dm := StandardMaterial3D.new()
	dm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; dm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; dm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	dm.vertex_color_use_as_albedo = true; dm.albedo_color = Color(1,.82,.6,.6)
	dm.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA; dm.distance_fade_min_distance = .4; dm.distance_fade_max_distance = 1.3
	var dg := Gradient.new()
	dg.colors = PackedColorArray([Color(1,1,1,1),Color(1,1,1,0)])
	var dt := GradientTexture2D.new()
	dt.gradient = dg; dt.fill = GradientTexture2D.FILL_RADIAL; dt.fill_from = Vector2(.5,.5); dt.fill_to = Vector2(1,.5); dt.width = 32; dt.height = 32
	dm.albedo_texture = dt
	q.material = dm
	g.draw_pass_1 = q; g.cast_shadow = 0
	add(root, g, "DustMotes", V(0,2.3,0))
	# landscape
	var ex: Node = add(root, Node3D.new(), "Landscape", V(0,-70,0))
	var parts := []
	parts.append(mi(ex, cyl(900,2,-1,24), "valley", V(0,-1,0), Vector3.ZERO, Vector3.ONE, "Valley")); parts.append(mi(ex, cyl(9.5,69,6.0,14), "stone_dark", V(0,34.4,0), Vector3.ZERO, Vector3.ONE, "TowerBase")); parts.append(mi(ex, cyl(60,22,12,10), "valley", V(0,8,0), Vector3.ZERO, Vector3.ONE, "TowerHill"))
	for i in 46:
		var far := i%2 == 1
		var a := -112.0 + i*5.0 + rng.randf_range(-2,2)
		var r := (640.0 if far else 430.0) + rng.randf_range(-40,40)
		var h := rng.randf_range(150,250) if far else rng.randf_range(75,150)
		var p := polar(a,r,h/2-4)
		var yaw := rng.randf()*90
		parts.append(mi(ex, cyl(h*.85,h,0,6), "mountain_far" if far else "mountain", p, V(0,yaw,0), Vector3.ONE, "Mountain"))
		if h > 110:
			parts.append(mi(ex, cyl(h*.85*.27,h*.27,0,6), "snow", V(p.x,h-4-h*.135+.8,p.z), V(0,yaw,0), V(1.03,1,1.03), "Snowcap"))
	for k in 2:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = cyl(1,1,0,6); mm.instance_count = 1700
		for i in 1700:
			var p := V(-45,0,-190)
			while p.distance_to(V(-45,0,-190)) < 34:
				p = polar(rng.randf_range(-110,110), sqrt(rng.randf_range(65*65,360*360)))
			var h := rng.randf_range(9,19)
			mm.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(V(h*.27,h,h*.27)), p+V(0,h/2,0)))
		var n := MultiMeshInstance3D.new()
		n.multimesh = mm
		n.material_override = M[["pine","pine_light"][k]]
		add(ex, n, "Pines%d" % (k+1))
		parts.append(n)
	var vi: Node = add(ex, Node3D.new(), "Village", V(-45,0,-190))
	for i in 16:
		var hs: Node = add(vi, Node3D.new(), "House", polar(rng.randf()*360, sqrt(rng.randf())*27), V(0,rng.randf_range(-35,35),0))
		var s := rng.randf_range(4,6.5)
		parts.append(mi(hs, box(s,s*.8,s), "village", V(0,s*.4,0))); parts.append(mi(hs, cyl(s*.85,s*.7,0,4), "plum_dark", V(0,s*1.13,0), V(0,45,0)))
		for x in [-1,1]:
			parts.append(mi(hs, box(s*.2,s*.26,.2), "window_light", V(x*s*.24,s*.42,s*.5)))
	for n in parts:
		n.gi_mode = 0
		n.cast_shadow = 0
	save(root, "room/environment.tscn")

# ---------- ui, player, main
func lab(parent: Node, name: String, size: int, uniq := true) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", size); l.add_theme_color_override("font_color", Color("f6e6c8")); l.add_theme_color_override("font_outline_color", Color(.1,.05,.12,.8)); l.add_theme_constant_override("outline_size", 6)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add(parent, l, name)
	l.unique_name_in_owner = uniq
	return l
func anchor(c: Control, r: Array) -> void:
	c.anchor_left = r[0]; c.anchor_top = r[1]; c.anchor_right = r[2]; c.anchor_bottom = r[3]
	c.offset_left = 0; c.offset_top = 0; c.offset_right = 0; c.offset_bottom = 0
func ui() -> void:
	var h := CanvasLayer.new()
	h.name = "Hud"
	h.set_script(script_of("ui/hud.gd"))
	var ch := lab(h,"Crosshair",22)
	ch.text = "•"
	anchor(ch, [.45,.45,.55,.55])
	anchor(lab(h,"Prompt",24), [.2,.54,.8,.6])
	var r := lab(h,"Remark",28)
	anchor(r, [.2,.8,.8,.92])
	r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	save(h, "ui/hud.tscn")
	var p := CanvasLayer.new()
	p.name = "PauseMenu"; p.layer = 10; p.process_mode = Node.PROCESS_MODE_ALWAYS
	p.set_script(script_of("ui/pause_menu.gd"))
	var dim: ColorRect = add(p, ColorRect.new(), "Dim")
	dim.color = Color(.09,.05,.13,.62)
	anchor(dim,[0,0,1,1])
	var ce: CenterContainer = add(p, CenterContainer.new(), "Center")
	anchor(ce,[0,0,1,1])
	var vb: VBoxContainer = add(ce, VBoxContainer.new(), "Menu")
	vb.custom_minimum_size = Vector2(420,0)
	vb.add_theme_constant_override("separation", 16)
	lab(vb,"Title",44,false).text = "Chilling, Paused"
	for b in [["Resume","Resume",Button.new()],["HeadBob","Head bob",CheckButton.new()],["Quality","",OptionButton.new()],["Quit","Quit",Button.new()]]:
		var n = b[2]
		n.add_theme_font_size_override("font_size", 24)
		if b[0] == "Quality":
			n.add_item("Quality: High"); n.add_item("Quality: Max Beauty")
		else:
			n.text = b[1]
		add(vb, n, b[0])
		n.unique_name_in_owner = true
	save(p, "ui/pause_menu.tscn")
	var k := CanvasLayer.new()
	k.name = "DebugKeys"; k.layer = 20
	k.set_script(script_of("debug/debug_keys.gd"))
	var l := lab(k,"Label",22,false)
	l.position = Vector2(16,10)
	save(k, "debug/debug_keys.tscn")
func player() -> void:
	var b := CharacterBody3D.new()
	b.name = "Player"; b.set_script(script_of("player/player.gd")); b.collision_layer = 4; b.collision_mask = 1
	var c := CollisionShape3D.new()
	var s := CapsuleShape3D.new()
	s.radius = .28; s.height = 1.7
	c.shape = s
	add(b, c, "Collider", V(0,.85,0))
	var h: Node = add(b, Node3D.new(), "Head", V(0,1.6,0))
	var cam := Camera3D.new()
	cam.fov = 75; cam.near = .04; cam.far = 1500
	add(h, cam, "Camera")
	var r := RayCast3D.new()
	r.set_script(script_of("player/interactor.gd")); r.target_position = V(0,0,-2.2); r.collision_mask = 3; r.collide_with_areas = true
	add(cam, r, "Interactor")
	save(b, "player/player.tscn")
func main() -> void:
	var m := Node3D.new()
	m.name = "Main"
	add(m, load("res://room/environment.tscn").instantiate(), "RoomEnvironment"); add(m, load("res://room/tower_room.tscn").instantiate(), "TowerRoom")
	var p: Node = add(m, load("res://player/player.tscn").instantiate(), "Player", V(-1.1,.02,2.9), V(0,-20,0))
	add(m, load("res://ui/hud.tscn").instantiate(), "Hud"); add(m, load("res://ui/pause_menu.tscn").instantiate(), "PauseMenu")
	add(m, load("res://debug/debug_keys.tscn").instantiate(), "DebugKeys").set("player", p)
	save(m, "main.tscn")

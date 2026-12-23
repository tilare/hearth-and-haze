
# ---------- the orb and what it shows
func orb6() -> void:
	var o := edit("props/orb_alcove.tscn"); var v: Node = o.get_node("Visual")
	o.set_script(script_of("props/orb_alcove.gd"))
	for n in ["LeanIn","View","Hum","ShiftSound"]:
		if o.has_node(n): o.get_node(n).free()
	var b: MeshInstance3D = uniq(v.get_node("Orb")); b.mesh = ball(.17,40,20); b.cast_shadow = 0
	var sm := ShaderMaterial.new(); sm.shader = load("res://visions/orb.gdshader"); b.material_override = sm
	uniq(v.get_node("OrbLight"))
	lean(o, V(0,1.125,.50), V(0,1.085,0), o.get_node("Interactable"), "Click   Look deeper          Right mouse   Step back")
	var vp := SubViewport.new(); vp.size = Vector2i(768,768); vp.own_world_3d = true; vp.msaa_3d = Viewport.MSAA_4X; vp.render_target_update_mode = SubViewport.UPDATE_DISABLED; vp.gui_disable_input = true; vp.positional_shadow_atlas_size = 1024
	uniq(add(o, vp, "View"))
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
	vision("great_cat", "A village lives in the shadow of a large orange hill.\nTwice a day the hill is fed. The harvests have been excellent.", [], [], {sky="e8a878", ambient="c99ac0", eye=V(0,1.5,5.4), at=V(0,1.0,0), fov=40.0, fog=.012, hopping=1, hop_height=.03, hop_speed=.7}, v_cat)
	vision("toad_professor", "A lecture hall. Someone stout and green stands at the lectern.\nThey look up, see you, and the orb changes the subject.", [], [], {sky="2b1d33", ambient="8a6f9a", fill=.8, eye=V(0,1.75,3.9), at=V(0,.85,0), fov=42.0, hopping=1, hop_height=.03, hop_speed=1.6}, v_toad)
	vision("smaller_wizard", "A very small wizard is pondering a very small orb.\nYou decide not to make any sudden movements.", [], [], {sky="1a1230", ambient="6a5a9a", eye=V(1.5,1.55,2.5), at=V(0,.95,.3), fov=40.0, sun="8a78ff", power=.8}, v_small)
	vision("cold_truth", "No fire, so no reflections to hide behind.\nA wizard sits on a hill of ash and is, on the whole, fine.", ["fire_out"], [], {sky="1c2436", ambient="4a5a80", fill=.8, sun="a8c0ff", power=1.0, eye=V(.9,1.0,4.2), at=V(0,.9,0), fov=44.0, fog=.03, drifting=1, drift=V(0,-.18,0), drift_span=2.0}, v_cold)
	vision("storm_ship", "Somewhere, a ship of smoke is taking the weather personally.\nThe crew is singing. It is mostly vowels.", [], ["weather:thunderstorm","weather:rain"], {sky="2a3148", ambient="55618a", sun="b8c4ff", power=1.1, eye=V(0,1.0,4.6), at=V(0,.75,0), fov=44.0, fog=.05, hopping=1, hop_height=.22, hop_speed=.9, drifting=1, drift=V(.5,0,0), drift_span=4.0, camera_sway=V(.1,.12,0)}, v_ship)
	vision("snow_globe", "The tower, in a snow globe, on somebody's shelf.\nThey pick it up. Outside, it begins to snow.", [], ["weather:snowfall","weather:blizzard"], {sky="3a2a30", ambient="b89a90", eye=V(0,1.0,3.3), at=V(0,.75,0), fov=42.0, turning=1, turn_speed=.25, drifting=1, drift=V(.02,-.16,0), drift_span=.42}, v_globe)
	vision("jellyfish_river", "The northern jellyfish are going south for the winter.\nThey are above the clouds and beyond criticism.", ["weather:aurora"], [], {sky="10243a", ambient="3a8a90", sun="8affd8", power=.9, eye=V(0,.6,5.0), at=V(0,.8,0), fov=46.0, fog=.03, drifting=1, drift=V(.28,.05,0), drift_span=3.4}, v_jelly)
	vision("idle_king", "The stars pull themselves together into a king doing nothing.\nIt seems to be a formal position. The telescope may know more.", ["time:night"], [], {sky="070616", ambient="3a3a6a", eye=V(0,0,4.6), at=V(0,0,0), fov=42.0}, v_king)
	vision("tankard_parade", "A parade of tankards, all of them full, marching toward you.\nThey never arrive. This is what the orb does instead of jokes.", ["buzz:beer"], [], {sky="e2a45a", ambient="b0708a", eye=V(1.6,.95,2.7), at=V(0,.25,0), fov=42.0, hopping=1, hop_height=.10, hop_speed=5.0}, v_mugs)
	vision("many_doors", "A field of doors. Each one leads to a slightly different door.\nYou respect the commitment.", ["buzz:joint"], [], {sky="c9b7dd", ambient="9a86c0", eye=V(0,1.7,4.8), at=V(0,.8,-1.5), fov=46.0, fog=.05, hopping=1, hop_height=.05, hop_speed=.8}, v_doors)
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
		add(s.get_node("Hopping"), p, "Student", V(-1.2+(i%5)*.6+r*.3,-.32,1.0+r*.6), V(0,180,0)); p.scale = Vector3.ONE*.62
	light(s, "Lamp", V(0,2.1,.4), "ffc27a", 3.0, 4.0, false)
func v_small(s: Node) -> void:
	ground(s, "stone_dark")
	for i in 9: mi(s, box(.55,3.4,.1), "plum" if i%2 else "plum_dark", V(-2.2+i*.55,1.7,-1.0+absf(i-4)*.09))
	mi(s, cyl(.26,.8,.18,8), "stone", V(0,.4,-.25)); mi(s, cyl(.17,.08,.13,9), "plum", V(0,.84,-.25)); mi(s, ball(.17,20,12), "orb", V(0,1.03,-.25)); wizard(s, V(0,0,.75), 180)
	light(s, "Glow", V(0,1.15,.05), "9a88ff", 3.2, 3.0, true)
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
		var m := gltf(s.get_node("Hopping"), "Mug", V(-1.0+(i%3)*.5,0,-3.4+(i/3)*.85), V(0,-70,0), 2.4, "Mug%d" % i)
		mi(s.get_node("Hopping/Mug%d" % i), cyl(.058,.03,.05,10), "foam", V(0,.15,0), Vector3.ZERO, Vector3.ONE, "Foam")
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

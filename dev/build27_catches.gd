extends "build26.gd"
# Everything that may be on the end of the line.
const FISH := 2
const KEEP := 1
func catch27(id: String, title: String, text: String, kind: int, build: Callable, o := {}) -> void:
	var root := Node3D.new(); root.name = id.to_pascal_case(); var k = kit(); var path := "res://fishing/models/%s.tscn" % id
	build.call(k)
	var m := node(root, k, "Model")
	if kind == FISH:
		# nose up on the hook
		var nose: float = -m.mesh.get_aabb().position.z; m.transform = Transform3D(Basis(V(1,0,0), PI/2), V(0,-nose-.02,0))
	if o.has("more"): o.more.call(root)
	save(root, path.trim_prefix("res://"))
	var d: Resource = load("res://fishing/catch_data.gd").new(); d.id = StringName(id); d.title = title; d.text = text; d.kind = kind; d.scene = load(path)
	for q in ["needs","any_of"]:
		var a: Array[StringName] = []
		for s in o.get(q, []): a.append(StringName(s))
		d.set(q, a)
	d.effect = StringName(o.get("effect","")); d.most = o.get("most",1); d.swimming_size = o.get("size",.42); d.pace = o.get("pace",.09)
	ResourceSaver.save(d, "res://fishing/catches/%s.tres" % id)
func fishmat(name: String, hex: String, wave := .22, glow := "", energy := 0.0, metal := .0) -> void:
	var m := shaded("fishing/fish.gdshader", {albedo=Color(hex), wave=wave, metallic=metal, roughness=.35 if metal > 0 else .5})
	if glow: m.set_shader_parameter("emission", Color(glow)); m.set_shader_parameter("emission_energy", energy)
	var p := "res://materials/fish_%s.tres" % name; ResourceSaver.save(m, p); M["fish_"+name] = load(p)
func mats27() -> void:
	for q in [["ordinary","7f8a86"],["ordinary_belly","c9c6b4"],["gold","e8842c"],["gold_belly","f6c56a"],["mud","7a5a48"],["mud_belly","b08f6c"],["koi","c23b2a"],["koi_belly","f0dcc0"],["eye","f4efe2"],["pupil","1d1622"],["frost","a9cfe2"],["frost_belly","e6f3f8"],["ray","a9a3bd"],["ray_belly","d8d3e2"]]: fishmat(q[0], q[1])
	fishmat("star","4c5aa8",.22,"6f8cff",.5); fishmat("star_belly","ffe9a0",.22,"ffe28a",1.8); fishmat("moon","e9e4cf",.14,"fff2c4",.55); fishmat("moon_dark","b9b39d",.14,"fff2c4",.25)
	fishmat("eel","2f3d5c",.55); fishmat("eel_belly","ffe45e",.55,"ffe45e",2.2); fishmat("ember","ff8a3a",.22,"ff6a1e",1.6)
	fishmat("odd_a","ff3fa8",.18,"ff3fa8",.35); fishmat("odd_b","22d6c4",.18,"22d6c4",.35); fishmat("odd_c","ffd23a",.18,"ffd23a",.35)
# A fish along Z, nose at -Z, middle at the origin. L long, H high, W wide.
func fish27(k, skin: String, belly: String, fin: String, L: float, H: float, W: float, o := {}) -> void:
	var full: float = o.get("full",.38); var body: float = o.get("body",.74)
	var h := func(u: float) -> float: return maxf(sin(pow(u,log(.5)/log(full))*PI),0.0)**.75*.5 + .075*u + .012
	solid26(k, func(u, v): return belly if sin(v*TAU) < o.get("line",-.30) else ("%s" % (o.stripe if o.has("stripe") and fposmod(u*o.get("stripes",4),1) < .35 and u > .15 else skin)), 13, 10, func(u, v):
		var a: float = v*TAU; var r: float = h.call(u); return V(cos(a)*W*r, sin(a)*H*r, -L*.5+u*L*body))
	var e := -L*.5+L*body; var q: float = o.get("tail",.55)*H; var fk: float = o.get("fork",.45)
	# a forked tail, a fin on top and below, and one at each side
	k.tri(fin, V(0,0,e-.03*L), V(0,q,L*.5), V(0,.0,L*.5-(L*.5-e)*fk)); k.tri(fin, V(0,0,e-.03*L), V(0,-q,L*.5), V(0,.0,L*.5-(L*.5-e)*fk))
	var t: float = o.get("fin",.34)*H
	k.tri(fin, V(0,H*.40,-L*.14), V(0,H*.42+t,L*.05), V(0,H*.22,L*.15)); k.tri(fin, V(0,H*.42+t,L*.05), V(0,H*.30+t*.55,L*.17), V(0,H*.22,L*.15)); k.tri(fin, V(0,-H*.38,L*.0), V(0,-H*.36-t*.7,L*.12), V(0,-H*.2,L*.15))
	for s in [-1,1]:
		k.tri(fin, V(s*W*.44,-H*.08,-L*.16), V(s*(W*.5+t*.8),-H*.26,-L*.02), V(s*W*.42,-H*.24,-L*.11))
		var r: float = h.call(.13); var er: float = o.get("eye",.10)*H; var at := V(s*W*r*.86,H*.10,-L*.5+.13*L*body)
		k.ball("fish_eye", er, at, V(.6,1,1), 8, 6); k.ball("fish_pupil", er*.58, at+V(s*er*.42,0,-er*.12), V(.6,1,1), 7, 5)

# Like the pair by the arch, hung up.
func boot27(k, col := "leather") -> void:
	k.to(Transform3D(Basis(), V(0,-.315,0))); k.ball(col, .062, V(0,.045,.08), V(.95,.72,1.7), 9, 5); k.cyl(col, .058, .25, V(0,.17,0), V(-3,0,0), .068, 9); k.ring("wood_light", .052, .078, V(0,.295,-.006), Vector3.ZERO, 10, 5); k.box("ink", V(.105,.02,.24), V(0,.010,.055)); k.cyl("ink", .056, .006, V(0,.292,-.006)); k.to(Transform3D.IDENTITY)
func paper27(k, size: Vector2, at: Vector3, rot: Vector3, lines := 6) -> void:
	k.box("paper", V(size.x,size.y,.004), at, rot); var t: Transform3D = k.xf(at, rot)
	for i in lines:
		var y := size.y*(.36-.11*i); var w: float = size.x*(.36 if i % 3 else .28); k.rod("ink", t*V(-size.x*.38,y,.003), t*V(-size.x*.38+w*2,y,.003), .0022, -1.0, 4)
func fish_catches27() -> void:
	catch27("ordinary_fish", "An ordinary fish", "It is a fish. Nobody is more surprised than the fish.", FISH, func(k): fish27(k, "fish_ordinary","fish_ordinary_belly","fish_ordinary",.30,.12,.075), {most=3,pace=.08})
	catch27("goldfish", "A goldfish", "It has forgotten how it got up here. Give it a moment and it will forget you as well.", FISH, func(k): fish27(k, "fish_gold","fish_gold_belly","fish_gold_belly",.24,.14,.10,{tail=.85,fork=.25,full=.42,eye=.11}), {most=3,pace=.07})
	catch27("puddle_minnow", "A puddle minnow", "Raised in a puddle. It thinks that the globe is the sea.", FISH, func(k): fish27(k, "fish_mud","fish_mud_belly","fish_mud",.17,.055,.038,{eye=.17}), {most=3,pace=.15,size=.46})
	catch27("star_sprat", "A star sprat", "Fell down with the others and learned to swim on the way.", FISH, func(k): fish27(k, "fish_star","fish_star_belly","fish_star_belly",.19,.06,.042,{eye=.16,stripe="fish_star_belly",stripes=5}), {most=3,pace=.14,size=.46,any_of=["weather:meteor_shower","weather:aurora"]})
	catch27("moonfish", "A moonfish", "Round, pale and up all night. It has questions about the tides, and they are all complaints.", FISH, func(k):
		fish27(k, "fish_moon","fish_moon","fish_moon_dark",.30,.27,.075,{full=.46,body=.86,tail=.30,fin=.24,eye=.055})
		for q in [[.03,.05,.028],[-.03,-.05,.02],[.07,-.02,.016]]:
			for s in [-1,1]: k.ball("fish_moon_dark", q[2], V(s*.030,q[1],q[0]), V(.35,1,1), 8, 5), {needs=["time:night"],pace=.05,size=.5})
	catch27("frost_char", "A frost char", "Do not tap it. It chips.", FISH, func(k):
		fish27(k, "fish_frost","fish_frost_belly","fish_frost_belly",.32,.115,.07,{tail=.7,fork=.7,fin=.5})
		for i in 5: k.cyl("fish_frost_belly", .011, .05, V(0,.055-.004*i,-.07+.035*i), V(20,0,0), .001, 4), {any_of=["weather:snowfall","weather:blizzard"],pace=.08})
	catch27("storm_eel", "A storm eel", "It bit the line, the line bit back, and somewhere a barn lit up.", FISH, func(k):
		solid26(k, func(u, v): return "fish_eel_belly" if fposmod(u*9,1) < .22 or sin(v*TAU) < -.75 else "fish_eel", 40, 8, func(u, v):
			var a: float = v*TAU; var r: float = .5*pow(sin(clampf(u*1.02+.05,0,1)*PI),.38)*(1-.62*u); return V(cos(a)*.040*r+.022*sin(u*9.0)*u, sin(a)*.052*r, -.24+u*.50))
		for i in 14: var z := -.12+i*.026; var u := (z+.24)/.5; k.tri("fish_eel", V(.022*sin(u*9)*u,.02*(1-.6*u),z), V(.022*sin(u*9)*u,.040*(1-.4*u),z+.02), V(.022*sin((u+.05)*9)*u,.018*(1-.6*u),z+.026))
		for s in [-1,1]: k.ball("fish_eel_belly", .0065, V(s*.0135,.009,-.215), V(.6,1,1), 7, 5), {needs=["weather:thunderstorm"],pace=.12,size=.55})
	catch27("mist_ray", "A mist ray", "It does not live in the water. It was passing the hole, minding its own weather.", FISH, func(k):
		solid26(k, func(u, v): return "fish_ray_belly" if sin(v*TAU) < -.1 else "fish_ray", 14, 14, func(u, v):
			var a: float = v*TAU; var w: float = pow(sin(clampf(u,0.0,1.0)*PI),.8); var x := sp(cos(a),1.0)*w*.17; return V(x, sin(a)*.024*w*(1-.55*absf(cos(a)))+x*x*.7, -.13+u*.21))
		k.rod("fish_ray", V(0,.004,.07), V(0,.0,.24), .008, .0015); for s in [-1,1]: k.ball("fish_eye", .008, V(s*.035,.022,-.075), Vector3.ONE, 7, 5); k.ball("fish_pupil", .005, V(s*.036,.026,-.080), Vector3.ONE, 6, 4), {needs=["weather:mist"],pace=.06,size=.5})
	catch27("ember_koi", "An ember koi", "The sunset dropped it. It is still warm, and the globe is now slightly tea.", FISH, func(k):
		fish27(k, "fish_koi","fish_koi_belly","fish_ember",.34,.12,.085,{tail=.75,fork=.35,stripe="fish_koi_belly",stripes=3})
		for s in [-1,1]: k.rod("fish_ember", V(s*.012,-.012,-.165), V(s*.032,-.045,-.185), .003, .0008, 4), {needs=["time:sunset"],pace=.07})
	catch27("impossible_fish", "An impossible fish", "It has three sides and two of them are the front. It looked at you as if you were the strange one.", FISH, func(k):
		var c := ["fish_odd_a","fish_odd_b","fish_odd_c"]; var r := .085
		for i in 3:
			var a := PI/2+i*TAU/3; var b := a+TAU/3; var p := V(cos(a)*r*.6,sin(a)*r,-.02); var q := V(cos(b)*r*.6,sin(b)*r,-.02)
			k.tri(c[i], V(0,0,-.15), p, q); k.tri(c[(i+1)%3], V(0,0,.09), p, q); k.tri(c[(i+2)%3], V(0,0,.07), V(cos(a)*r*1.3,sin(a)*r*1.3,.17), V(cos(a+.5)*r*.8,sin(a+.5)*r*.8,.13))
			k.ball("fish_eye", .017, V(cos(a+TAU/6)*r*.34,sin(a+TAU/6)*r*.55,-.07), Vector3.ONE, 8, 6); k.ball("fish_pupil", .010, V(cos(a+TAU/6)*r*.48,sin(a+TAU/6)*r*.70,-.078), Vector3.ONE, 7, 5), {effect="geometry",pace=.10,size=.55})

func keepsakes27() -> void:
	catch27("third_boot", "A third boot", "It matches the pair by the arch exactly. You decide not to think about who that means.", KEEP, func(k): boot27(k))
	catch27("small_cloud", "A small cloud", "Unclaimed, and slightly damp. It followed the line up by itself.", KEEP, func(_k): pass, {more=func(root):
		root.set_script(script_of("fishing/small_cloud.gd")); root.get_node("Model").free(); var v := un(root, "Puffs"); var k = kit()
		for q in [[0,-.10,0,.085],[.085,-.115,.01,.065],[-.09,-.112,.0,.068],[.035,-.075,-.04,.06],[-.04,-.07,.035,.062],[.14,-.128,-.005,.040],[-.145,-.126,.005,.042],[.02,-.125,.06,.055],[-.02,-.13,-.06,.055]]: k.ball("snow", q[3], V(q[0],q[1],q[2]), V(1,.82,1), 10, 7)
		node(v, k, "Model")
		var g := parts(root, "Rain", V(0,-.15,0), {amount=36,life=.62,v=[.15,.3],dir=V(0,-1,0),spread=2.0,gravity=V(0,-3.2,0),radius=.09,smin=.7,smax=1.0,size=.01,curve=[[0,1],[1,1]],colors=[Color.WHITE,Color.WHITE]}); uniq(g)
		var b := BoxMesh.new(); b.size = V(.0035,.022,.0035); var w := StandardMaterial3D.new(); w.shading_mode = 0; w.albedo_color = Color("9fd2e8"); b.material = w; g.draw_pass_1 = b; g.process_material.angle_max = 0; g.emitting = false})
	catch27("spare_sock", "A very small sock", "The other one. The washing line has been waiting for this.", KEEP, func(k): sock27(k, "lilac", "plum"))
	catch27("weathervane", "A weathervane", "Somebody's roof has lost its opinion. It can have your railing.", KEEP, func(k):
		k.rod("iron", V(0,-.02,0), V(0,-.46,0), .009, .012, 8); k.ball("brass", .020, V(0,-.44,0), V(1,.7,1)); 
		for q in [[1,0],[-1,0],[0,1],[0,-1]]: k.rod("iron", V(0,-.36,0), V(q[0]*.10,-.36,q[1]*.10), .005); k.ball("brass", .010, V(q[0]*.10,-.36,q[1]*.10)), {more=func(root):
		root.set_script(script_of("fishing/weathervane.gd")); var t: Node3D = add(root, Node3D.new(), "Turning", V(0,-.17,0)); root.set("turning", t); var k = kit()
		k.rod("brass", V(0,-.03,.21), V(0,-.03,-.22), .007); k.cyl("brass", .024, .06, V(0,-.03,-.245), V(-90,0,0), .001, 4); k.tri("brass", V(0,-.03,.12), V(0,.03,.23), V(0,-.03,.20)); k.tri("brass", V(0,-.03,.12), V(0,-.09,.23), V(0,-.03,.20))
		# a cat on top, naturally
		k.ball("copper", .036, V(0,.012,.03), V(.45,.85,1.5), 9, 6); k.ball("copper", .024, V(0,.052,-.035), V(.6,1,1), 9, 6); k.rope("copper", [V(0,.02,.075),V(0,.05,.11),V(0,.095,.105),V(0,.11,.085)], .006)
		for s in [-1,1]: k.cyl("copper", .007, .020, V(s*.007,.078,-.036), Vector3.ZERO, .001, 4)
		node(t, k, "Arrow")})
	catch27("signpost", "A signpost", "It pointed somewhere once. Now it points at a wizard, which is no less accurate.", KEEP, func(k):
		k.rod("wood_dark", V(0,0,0), V(.01,-.95,0), .022, .026, 7); k.cyl("wood", .034, .03, V(0,-.005,0), Vector3.ZERO, .012, 7)
		for q in [[-.13,14,1,"wood_light"],[-.27,-22,-1,"wood"],[-.41,48,1,"wood_light"]]:
			k.to(Transform3D(Basis(V(0,1,0), deg_to_rad(q[1])), V(0,q[0],0))); var s: float = q[2]; k.flat(q[3], [-.10*s,-.045,.20*s,-.045,.27*s,0,.20*s,.045,-.10*s,.045], .028); k.flat(q[3], [-.10*s,-.045,.20*s,-.045,.27*s,0,.20*s,.045,-.10*s,.045], .042)
			k.box(q[3], V(.30,.088,.012), V(.05*s,0,.035)); k.to(Transform3D.IDENTITY), {more=func(root):
		for q in [[-.13,14,1,"AWAY"],[-.27,-22,-1,"BACK"],[-.41,48,1,"DO NOT"]]: label(root, q[3], Transform3D(Basis(V(0,1,0), deg_to_rad(q[1])), V(0,q[0],0))*Transform3D(Basis(), V(.055*q[2],0,.0425)), .052)})
	catch27("pub_sign", "A pub sign", "The Drowned Duck. So that is where it went. They will want it back.", KEEP, func(k):
		for s in [-1,1]: k.rod("iron", V(s*.12,0,0), V(s*.12,-.06,0), .004)
		k.box("wood_dark", V(.36,.30,.030), V(0,-.21,0)); k.box("sage", V(.32,.26,.036), V(0,-.21,0))
		for z in [-.020,.020]: k.disc("cream", .062, z, Vector2(-.01,-.205)); k.disc("cream", .034, z*1.05, Vector2(.055,-.15)); k.flat("amber", [.085,-.142,.122,-.150,.085,-.163], z*1.05); k.disc("ink", .006, z*1.1, Vector2(.064,-.142), 7); k.flat("slate", [-.13,-.235,.13,-.235,.13,-.31,-.13,-.31], z*1.1); k.flat("cream", [-.075,-.19,-.11,-.155,-.05,-.17], z))
	catch27("bottled_message", "A message in a bottle", "It says: \"Please send no more boots.\" It is signed by an entire ocean.", KEEP, func(k):
		k.cyl("wood_light", .014, .035, V(0,-.025,0), Vector3.ZERO, .016, 8); k.cyl("paper", .020, .135, V(.004,-.20,0), V(0,0,7), -1, 9); k.ring("red_cap", .018, .025, V(.004,-.20,0), V(0,0,7), 10, 4), {more=func(root):
		var g := MeshInstance3D.new(); g.mesh = lathe([[0,-.290],[.044,-.290],[.050,-.280],[.050,-.150],[.042,-.118],[.019,-.090],[.017,-.045],[.022,-.040],[.022,-.030],[.016,-.030]]); var m := StandardMaterial3D.new(); m.transparency = 1; m.albedo_color = Color(.45,.72,.55,.30); m.roughness = .08; m.metallic_specular = .8; g.material_override = m; g.cast_shadow = 0; add(root, g, "Glass")})
	catch27("gnome", "A garden gnome", "It let go of the line by itself, dusted off its hat and asked where the small door was.", KEEP, func(k):
		k.cyl("red_cap", .058, .15, V(0,-.095,0), V(-4,0,3), .004, 11); k.ring("red_cap", .046, .068, V(0,-.165,0), Vector3.ZERO, 12, 5); k.ball("skin", .050, V(0,-.180,0), V(1,.95,1), 10, 7); k.ball("skin", .014, V(0,-.186,.052), Vector3.ONE, 7, 5)
		k.ball("snow", .046, V(0,-.222,.026), V(.95,1.25,.62), 9, 6); k.ball("snow", .020, V(0,-.255,.044), V(.8,1.5,.6), 7, 5); k.cyl("pine", .072, .11, V(0,-.27,0), Vector3.ZERO, .044, 11); k.ring("leather", .058, .076, V(0,-.285,0), Vector3.ZERO, 12, 4); k.box("brass", V(.022,.018,.008), V(0,-.285,.075))
		for s in [-1,1]: k.ball("ink", .0058, V(s*.017,-.172,.047), Vector3.ONE, 6, 4); k.ball("wood_dark", .034, V(s*.032,-.338,.016), V(.9,.6,1.3), 8, 5); k.rod("pine", V(s*.045,-.235,.01), V(s*.068,-.285,.035), .017, .015); k.ball("skin", .015, V(s*.068,-.293,.04), Vector3.ONE, 7, 5)
		k.rod("wood", V(.075,-.17,.045), V(.075,-.352,.045), .005))
# Like the small one on the washing line.
func sock27(q, a: String, b: String, s := .55) -> void:
	q.cyl(a, .042*s, .20*s, V(0,-.12*s,0), Vector3.ZERO, .044*s, 8, V(.45,1,1)); q.ball(a, .050*s, V(0,-.235*s,.012*s), V(.45,1,1.05), 8, 5); q.ball(a, .046*s, V(0,-.245*s,.085*s), V(.45,.85,1.6), 8, 5); q.cyl(b, .046*s, .035*s, V(0,-.035*s,0), Vector3.ZERO, .046*s, 8, V(.5,1,1)); q.ball(b, .040*s, V(0,-.245*s,.128*s), V(.48,.85,.8), 7, 4); q.box("wood_light", V(.014,.05,.012), V(0,.008,0))

func odd27() -> void:
	catch27("left_boot", "A left boot", "Tradition has been observed. The fishing can begin.", 0, func(k): boot27(k, "slate"))
	catch27("homework", "Somebody's homework", "\"What I did on my holiday.\" It gets very dark around the third line.", 0, func(k): paper27(k, Vector2(.22,.30), V(0,-.17,0), V(0,0,4), 7); k.disc("red_cap", .022, .006, Vector2(.075,-.055), 9); k.rod("iron", V(0,0,0), V(0,-.03,0), .003))
	catch27("umbrella", "An umbrella", "Broken, and very wet for something with one job.", 0, func(k):
		for i in 8:
			var a := i*TAU/8; var b := (i+1)*TAU/8; var r := .23 if i != 2 else .15; var q := .23 if i != 1 else .15
			k.tri("slate" if i%2 else "plum", V(0,-.06,0), V(cos(a)*r,-.15-(.10 if i==2 else 0.0),sin(a)*r), V(cos(b)*q,-.15-(.10 if i==1 else 0.0),sin(b)*q)); k.rod("iron", V(0,-.062,0), V(cos(a)*r,-.152-(.10 if i==2 else 0.0),sin(a)*r), .003)
		k.rod("wood", V(0,-.02,0), V(0,-.42,0), .007); k.rope("wood", [V(0,-.42,0),V(.01,-.45,0),V(.035,-.46,0),V(.055,-.445,0),V(.057,-.425,0)], .008))
	catch27("teapot", "A teapot", "Still full. Still hot. You do not want to know, and it does not want to say.", 0, func(k):
		k.ball("lilac", .105, V(0,-.17,0), V(1,.85,1), 12, 8); k.cyl("lilac", .048, .02, V(0,-.080,0), Vector3.ZERO, .035, 11); k.ball("amber", .016, V(0,-.058,0)); k.ring("amber", .098, .112, V(0,-.17,0), Vector3.ZERO, 16, 5); k.cyl("lilac", .05, .02, V(0,-.262,0), Vector3.ZERO, .06, 11)
		k.rope("lilac", [V(.09,-.19,0),V(.135,-.165,0),V(.155,-.12,0),V(.178,-.10,0)], .017, 7); k.rope("lilac", [V(-.09,-.12,0),V(-.15,-.115,0),V(-.165,-.17,0),V(-.13,-.215,0),V(-.09,-.21,0)], .011, 6))
	catch27("cabbage", "A cabbage", "Not a water plant. It has adapted, and it would like you to know that it was not easy.", 0, func(k):
		k.ball("leaf", .10, V(0,-.15,0), Vector3.ONE, 10, 7)
		for i in 9: var a := i*2.4; var y := -.17+.012*i; k.ball("pine_light" if i%2 else "leaf", .075, V(cos(a)*.062,y,sin(a)*.062), V(.95,1.1,.95), 7, 5)
		k.cyl("cream", .024, .04, V(0,-.265,0), Vector3.ZERO, .03, 7))
	catch27("doorknob", "A doorknob", "Polished by many hands. On the other side, a family is having an evening in.", 0, func(k): k.cyl("brass", .055, .012, V(0,-.10,-.04), V(90,0,0), -1, 14); k.cyl("brass", .018, .06, V(0,-.10,-.01), V(90,0,0), .024, 9); k.ball("brass", .046, V(0,-.10,.045), V(1,1,.78), 14, 9); k.ring("iron", .010, .015, V(0,-.035,-.04), V(90,0,0), 9, 4); k.box("iron", V(.012,.012,.10), V(0,-.10,-.10)))
	catch27("horseshoe", "A horseshoe", "Said to bring luck. The horse was not consulted, and has only three now.", 0, func(k):
		var p := []
		for i in 13: var a := deg_to_rad(-62+304*i/12.0); p.append(V(cos(a)*.085,-.12+sin(a)*.10,0))
		k.rope("iron", p, .017, 6)
		for i in [2,4,8,10]: k.ball("soot", .006, p[i]+V(0,0,.015), Vector3.ONE, 6, 4)
		k.rod("rope", V(0,0,0), V(0,-.02,0), .003))
	catch27("kite", "A kite", "It was already on the way out. You merely helped.", 0, func(k):
		for q in [["red_cap",[0,0,-.13,-.13,0,-.13]],["amber",[0,0,.13,-.13,0,-.13]],["amber",[-.13,-.13,0,-.34,0,-.13]],["red_cap",[.13,-.13,0,-.34,0,-.13]]]: k.flat(q[0], q[1], .0)
		k.rod("wood_light", V(0,0,-.005), V(0,-.34,-.005), .004); k.rod("wood_light", V(-.13,-.13,-.005), V(.13,-.13,-.005), .004); k.rope("rope", [V(0,-.34,0),V(.03,-.41,0),V(-.02,-.48,0),V(.02,-.56,0)], .002)
		for q in [[.03,-.41,"plum"],[-.02,-.48,"teal"],[.02,-.555,"plum"]]:
			var c: String = "sage" if q[2] == "teal" else q[2]; k.flat(c, [q[0],q[1],q[0]-.035,q[1]+.018,q[0]-.035,q[1]-.018], .0); k.flat(c, [q[0],q[1],q[0]+.035,q[1]+.018,q[0]+.035,q[1]-.018], .0))
	catch27("bucket", "A bucket", "Full of water, from a place that is nothing else. It hardly noticed.", 0, func(k):
		var p := []
		for i in 9: var a := PI*i/8; p.append(V(cos(a)*.095,-.115+sin(a)*.10,0))
		k.rope("iron", p, .005); k.cyl("wood", .075, .17, V(0,-.21,0), Vector3.ZERO, .100, 12); k.cyl("lilac", .092, .004, V(0,-.124,0), Vector3.ZERO, -1, 12)
		for q in [[-.15,.094],[-.26,.079]]: k.ring("iron", q[1], q[1]+.014, V(0,q[0],0), Vector3.ZERO, 14, 4))
	catch27("alarm_clock", "An alarm clock", "Set for six in the morning. It fell into the water at one minute past.", 0, func(k):
		k.cyl("copper", .085, .06, V(0,-.17,0), V(90,0,0), -1, 16); k.disc("cream", .074, .032, Vector2(0,-.17), 16); k.flat("ink", [-.005,-.17,.005,-.17,.003,-.115,-.003,-.115], .034); k.flat("ink", [0,-.166,.038,-.186,.036,-.192,0,-.174], .035)
		for i in 12: k.ball("ink", .004, V(cos(i*TAU/12)*.062,-.17+sin(i*TAU/12)*.062,.032), Vector3.ONE, 5, 3)
		for s in [-1,1]: k.ball("brass", .035, V(s*.048,-.085,0), V(1,.8,1), 9, 6); k.rod("copper", V(s*.05,-.24,0), V(s*.075,-.275,0), .009)
		k.rope("brass", [V(-.04,-.055,0),V(-.02,-.02,0),V(.02,-.02,0),V(.04,-.055,0)], .005))
	catch27("cartwheel", "A cartwheel", "Somewhere on the bottom of something, a cart is going around in circles.", 0, func(k):
		k.ring("wood", .165, .195, V(0,-.20,0), V(90,0,0), 20, 6); k.ring("iron", .190, .200, V(0,-.20,0), V(90,0,0), 20, 4); k.cyl("wood_dark", .034, .06, V(0,-.20,0), V(90,0,0), -1, 9)
		for i in 8: if i != 5: k.rod("wood_light", V(0,-.20,0), V(cos(i*TAU/8)*.17,-.20+sin(i*TAU/8)*.17,0), .010))
	catch27("wig", "A judge's wig", "The court will be in recess for some time.", 0, func(k):
		k.ball("cream", .085, V(0,-.09,0), V(1,.85,1.1), 10, 7)
		for s in [-1,1]:
			for r in 4: for c in 2: k.cyl("cream", .022, .055, V(s*(.078+.006*r),-.10-.042*r,-.035+.06*c), V(90,0,0), -1, 8)
		for i in 5: k.cyl("cream", .018, .13, V(0,-.05-.03*i,-.088+.006*absf(i-2)), V(0,0,90), -1, 8))
	catch27("ladle", "A ladle", "There is soup in it. Somebody in there is staring at the ceiling.", 0, func(k): k.rope("iron", [V(.02,-.03,0),V(.008,-.012,0),V(-.008,-.02,0),V(0,-.05,0),V(0,-.30,.0),V(.0,-.33,.01)], .007, 6); k.ball("iron", .055, V(0,-.345,.055), V(1,.75,1), 11, 7); k.cyl("amber", .049, .008, V(0,-.312,.055), Vector3.ZERO, -1, 11); k.ball("leaf", .010, V(.015,-.307,.06)))
	catch27("candle", "A candle", "Still lit. Out of one world, through all that water, on a hook. You respect it.", 0, func(k): k.cyl("wax", .026, .13, V(0,-.17,0), Vector3.ZERO, .022, 9); k.cyl("brass", .06, .012, V(0,-.24,0), Vector3.ZERO, .07, 13); k.rod("ink", V(0,-.105,0), V(.002,-.085,0), .003); k.ball("flame_core", .013, V(0,-.068,0), V(.8,1.8,.8), 7, 6); k.rope("brass", [V(.065,-.24,0),V(.10,-.225,0),V(.10,-.20,0),V(.07,-.21,0)], .006); k.rod("rope", V(-.02,0,0), V(-.022,-.12,.01), .002))
	catch27("tiny_rod", "A very small fishing rod", "Its line runs back down. You feel a gentle tug.", 0, func(k): k.rod("wood_light", V(-.10,-.20,0), V(.10,-.03,0), .007, .002); k.cyl("brass", .014, .012, V(-.065,-.178,.0), V(90,0,0), -1, 9); k.rod("cream", V(.10,-.03,0), V(.11,-.42,0), .0010, -1.0, 4); k.rod("rope", V(0,0,0), V(0,-.11,0), .002))
	catch27("trousers", "A pair of trousers", "Good ones. Belted. You look into the portal, and the portal does not look back.", 0, func(k):
		k.box("blanket", V(.17,.08,.06), V(0,-.07,0)); k.box("leather", V(.178,.024,.066), V(0,-.036,0)); k.box("brass", V(.028,.028,.008), V(0,-.036,.035))
		for s in [-1,1]: k.cyl("blanket", .036, .24, V(s*.052,-.21,0), V(0,0,s*4), .046, 8); k.box("sage", V(.034,.034,.006), V(.055,-.21,.042), V(0,0,12)))

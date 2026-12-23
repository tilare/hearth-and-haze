extends "build27_words.gd"
# Fishing, the aquarium and the mirror.
const HOLDER_DEG := 40.0
const GLOBE_AT := Vector3(-3.1,0,.65)
func _initialize() -> void:
	for f in DirAccess.get_files_at("res://materials"):
		if f.ends_with(".tres"): M[f.get_basename()] = load("res://materials/" + f)
	rng.seed = 27
	for step in ["mats27","catches27","rod27","spot27","keep27","globe27","mirror27","hands27","person27","words27"]:
		if step in OS.get_cmdline_user_args(): call(step)
	print("BUILD27 DONE"); quit()
func catches27() -> void:
	odd27(); keepsakes27(); fish_catches27()
func roof_layer(n: Node, layers := 4) -> void:
	for m in n.find_children("*", "VisualInstance3D", true, false): m.layers = layers

func rod27() -> void:
	var r := item("FishingRod", "items/fishing_rod.gd", {hint="Hold left mouse to swing back, release to cast     Right mouse to put away", rest_position=V(.27,-.46,-.30), rest_degrees=V(-52,-3,0), mouth_position=V(.30,-.30,-.16), mouth_degrees=V(24,-6,-10), raise_seconds=.6, show_position=V(.30,-.62,.28), show_degrees=V(-60,8,0)})
	var k = kit(); var n := 14
	k.cyl("wood_light", .015, .34, V(0,.19,0), Vector3.ZERO, .0135, 9); k.ball("wood_dark", .019, V(0,.012,0), V(1,.8,1), 9, 6); k.ring("brass", .012, .018, V(0,.36,0), Vector3.ZERO, 10, 5); k.ring("brass", .012, .018, V(0,.055,0), Vector3.ZERO, 10, 5)
	for i in n: k.rod("wood", V(0,.36+1.54*i/n,0), V(0,.36+1.54*(i+1)/n,0), lerpf(.0115,.0028,float(i)/n), lerpf(.0115,.0028,float(i+1)/n), 7)
	for y in [.62,.95,1.27,1.57,1.88]: k.ring("brass", .006, .0085, V(0,y,.012), V(80,0,0), 8, 4); k.ring("red_cap", .004, lerpf(.013,.005,y/1.9), V(0,y,0), Vector3.ZERO, 8, 4)
	# the reel, on the upper side
	k.cyl("brass", .036, .008, V(-.022,.43,.050), V(0,0,90), -1, 14); k.cyl("brass", .036, .008, V(.022,.43,.050), V(0,0,90), -1, 14); k.cyl("cream", .028, .040, V(0,.43,.050), V(0,0,90), -1, 12); k.box("brass", V(.014,.07,.022), V(0,.43,.016))
	var th := [V(0,.43,.078)]
	for i in 9: th.append(V(0,.62+1.27*i/8.0,.012))
	k.rope("cream", th, .0009, 4)
	var rod := node(r, k, "Rod"); uniq(rod)
	for i in rod.mesh.get_surface_count():
		var m: ShaderMaterial = rod.mesh.surface_get_material(i); rod.set_surface_override_material(i, shaded("fishing/rod.gdshader", {albedo=m.get_shader_parameter("albedo"), roughness=m.get_shader_parameter("roughness"), metallic=m.get_shader_parameter("metallic")}))
	rod.custom_aabb = AABB(V(-.6,-.1,-.6), V(1.2,2.1,1.2))
	var c := un(r, "Crank", V(.030,.43,.050)); k = kit(); k.rod("brass", V(0,0,0), V(.012,0,0), .005); k.rod("brass", V(.012,-.014,0), V(.012,.036,0), .0045); k.rod("wood_dark", V(.012,.034,0), V(.040,.034,0), .0075, .009); node(c, k, "Handle")
	# a ribbon that the shader lays out
	var am := ArrayMesh.new(); var a := []; a.resize(Mesh.ARRAY_MAX); var vs := PackedVector3Array(); var uv := PackedVector2Array(); var ix := PackedInt32Array(); var S := 72
	for i in S+1:
		for s in 2: vs.append(V(float(i)/S,s,0)); uv.append(Vector2(float(i)/S,s))
		if i < S: ix.append_array([i*2,i*2+1,i*2+2,i*2+1,i*2+3,i*2+2])
	a[Mesh.ARRAY_VERTEX] = vs; a[Mesh.ARRAY_TEX_UV] = uv; a[Mesh.ARRAY_INDEX] = ix; am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	var l := MeshInstance3D.new(); l.mesh = am; l.material_override = shaded("fishing/line.gdshader"); l.cast_shadow = 0; l.gi_mode = 0; l.custom_aabb = AABB(V(-60,-90,-60), V(120,120,120)); uniq(add(r, l, "Line"))
	var u := un(r, "Lure"); k = kit(); k.ball("cream", .016, V(0,-.016,0), Vector3.ONE, 9, 6); k.ball("red_cap", .0165, V(0,-.012,0), V(1,.8,1), 9, 6); k.rope("iron", [V(0,-.03,0),V(0,-.055,0),V(.006,-.066,0),V(.014,-.062,0),V(.015,-.052,0)], .0016, 4); node(u, k, "Float", Vector3.ZERO, false)
	var b := MeshInstance3D.new(); b.mesh = ball(.0085,8,5); b.material_override = hot18(3.5); b.cast_shadow = 0; add(u, b, "Bead", V(0,.006,0))
	hand(r, V(0,.215,0), V(0,0,0), V(.30,-.50,.62))
	for q in [["CastSound","rod_cast",-7.0],["ReelSound","rod_reel",-60.0],["BiteSound","rod_bite",-3.0],["LandSound","catch_land",-6.0],["ThrowSound","catch_thrown",-8.0]]:
		sound(r, q[0], "effects/"+q[1], "Effects", V(0,.45,0), q[2], 5.0); r.get_node(q[0]).max_db = -3.0
	for q in ["Rod","Crank","Line","Lure"]:
		if r.get_node(q) is VisualInstance3D: r.get_node(q).layers = 4
		roof_layer(r.get_node(q))
	save(r, "items/fishing_rod.tscn")
func spot27() -> void:
	var a := start("FishingSpot", "props/fishing_spot.gd"); var root: Node = a[0]; var k = kit(); var tilt := V(-33,0,0); var foot := V(0,.86,.285)
	# a brass tube, clamped to the railing
	var t := Transform3D(Basis.from_euler(tilt*PI/180), foot); k.to(t); k.cyl("brass", .024, .20, V(0,.13,0), Vector3.ZERO, .027, 11); k.ball("brass", .024, V(0,.03,0), V(1,.6,1)); k.ring("copper", .024, .032, V(0,.225,0), Vector3.ZERO, 12, 5); k.ring("copper", .022, .030, V(0,.06,0), Vector3.ZERO, 12, 5)
	# hooked over the rail, and held off its inner face: neither tube nor rod may touch the stone
	k.to(Transform3D.IDENTITY); k.box("iron", V(.055,.010,.215), V(0,1.066,0)); k.box("iron", V(.055,.060,.010), V(0,1.040,-.103)); k.box("iron", V(.055,.150,.010), V(0,.996,.103)); k.rod("iron", V(0,.985,.105), V(0,.985,.185), .013); k.ball("brass", .011, V(0,1.035,.110)); node(a[1], k, "Holder"); roof_layer(a[1])
	var i := area(root, "Interactable", "fishing_rod", "Take the fishing rod", V(.42,1.15,.66), V(0,1.27,.03)); i.set("reach", 2.6)
	home(root, "RodHome", "fishing_rod", foot, tilt, i); save(root, "props/fishing_spot.tscn")

func keep27() -> void:
	var root := Node3D.new(); root.name = "Keepsakes"; var A := V(-2.50,2.05,-5.95); var E := at_rim(3,3.04,1.95)
	var hang := func(u: float) -> Vector3: return A.lerp(E,u)+V(0,-.11*sin(u*PI),0)
	var by := func(deg: float, r: float, y: float) -> Vector3: return C + polar(deg,r,y)
	for q in [["third_boot",V(-1.18,.315,-5.04),6,1.0],["small_cloud",GLOBE_AT+V(0,2.28,0),20,1.7],["spare_sock",hang.call(.84),0,1.0],["weathervane",by.call(73,3.1,1.47),0,1.0],["signpost",V(-1.72,1.42,-6.52),-28,1.5],["pub_sign",polar(120,5.0,2.72),-88,1.15],["bottled_message",V(3.47,1.392,-4.03),30,1.0],["gnome",V(-5.02,.365,-.28),96,1.0]]:
		var n := Node3D.new(); n.set_script(script_of("fishing/keepsake.gd")); add(root, n, q[0].to_pascal_case(), q[1], V(0,q[2],0)); n.set("data", load("res://fishing/catches/%s.tres" % q[0]))
		var m: Node3D = load("res://fishing/models/%s.tscn" % q[0]).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE); add(n, m, "Thing"); m.scale = Vector3.ONE*q[3]
	# a bracket on the wall, waiting for a sign
	var k = kit(); k.to(wall(120, 2.72, 5.44)); k.box("iron", V(.05,.20,.03), V(0,.02,.03)); k.rod("iron", V(0,.012,.03), V(0,.012,.70), .010, .008); k.rope("iron", [V(0,-.07,.04),V(0,-.05,.16),V(0,.0,.27)], .007); k.ball("iron", .016, V(0,.012,.71)); node(root, k, "Bracket")
	save(root, "fishing/keepsakes.tscn")

func globe27() -> void:
	mat("sand", "c9ab7c", 1.0)
	for q in [["weed_green","4f8a4f"],["weed_red","a8495a"],["weed_teal","3f9a8c"]]:
		ResourceSaver.save(shaded("fishing/weed.gdshader", {albedo=Color(q[1])}), "res://materials/%s.tres" % q[0]); M[q[0]] = load("res://materials/%s.tres" % q[0])
	var a := start("Aquarium", "props/aquarium.gd"); var root: Node = a[0]; var v: Node = a[1]; var k = kit(); var Y := 1.13; var R := .5
	# three bent legs, a cradle, a collar around the open top
	for i in 3:
		var g := PI/6+i*TAU/3; var o := func(r: float, y: float) -> Vector3: return V(cos(g)*r,y,sin(g)*r)
		k.rope("brass", [o.call(.40,.03),o.call(.30,.10),o.call(.17,.30),o.call(.15,.45),o.call(.25,.62),o.call(.385,.785)], .021, 8); k.ball("brass", .042, o.call(.41,.032), V(1,.75,1), 9, 6); k.ball("copper", .028, o.call(.15,.45)); k.ball("brass", .030, o.call(.39,.80))
	k.ring("brass", .372, .405, V(0,.795,0), Vector3.ZERO, 26, 6); k.ring("copper", .14, .17, V(0,.45,0), Vector3.ZERO, 18, 6); k.ball("plum", .055, V(0,.45,0), V(1,.6,1), 10, 6); k.cyl("wood_dark", .30, .025, V(0,.105,0), Vector3.ZERO, -1, 18); k.ring("brass", .29, .315, V(0,.105,0), Vector3.ZERO, 20, 5)
	k.ring("brass", .222, .258, V(0,Y+.443,0), Vector3.ZERO, 24, 6); k.ring("copper", .232, .246, V(0,Y+.470,0), Vector3.ZERO, 24, 5); node(v, k, "Stand")
	var w := un(v, "Water", V(0,Y,0)); k = kit()
	# sand, with dunes
	solid26(k, "sand", 8, 22, func(u, t):
		var r: float = (.40*pow(minf(u*1.6,1),.8) if u < .625 else .40*(1-(u-.625)/.375)); var g: float = t*TAU
		var y: float = -sqrt(maxf(.4925*.4925-r*r,0)) if u < .625 else -.325+.028*sin(g*2+r*9)*(1-r/.40*.6)+.03*r/.40; return V(cos(g)*r,y,sin(g)*r), false)
	for i in 16: var g := rng.randf()*TAU; var r := rng.randf_range(.08,.33); k.ball(pick(["stone_light","stone","lilac","amber","slate"]), rng.randf_range(.010,.026), V(cos(g)*r,-.315,sin(g)*r), V(1,.7,1), 6, 4, V(0,rng.randf()*90,0))
	# a small drowned tower, like this one
	k.to(Transform3D(Basis.from_euler(V(4,20,-7)*PI/180), V(-.13,-.345,-.10))); k.cyl("stone", .062, .27, V(0,.135,0), Vector3.ZERO, .052, 11); k.cyl("stone_dark", .070, .03, V(0,.015,0), Vector3.ZERO, .066, 11); k.cyl("plum", .078, .12, V(0,.325,0), Vector3.ZERO, .004, 11); k.cyl("stone_light", .072, .014, V(0,.172,0), Vector3.ZERO, .075, 11); k.box("window_light", V(.022,.036,.012), V(0,.215,.052)); k.box("ink", V(.030,.05,.012), V(0,.035,.062)); k.ball("brass", .006, V(0,.39,0))
	for i in 9: k.box("stone_dark", V(.022,.012,.006), V(cos(i*2.1)*.056,.05+i*.02,sin(i*2.1)*.056), V(0,90-i*2.1*180/PI,0))
	k.to(Transform3D.IDENTITY); node(w, k, "Bed"); k = kit()
	for q in [[.21,-.16,"weed_green",9,.40],[.27,.05,"weed_teal",6,.26],[-.27,.12,"weed_green",7,.34],[.05,-.28,"weed_red",7,.30],[-.05,.27,"weed_teal",5,.12]]:
		for i in q[3]:
			var g := rng.randf()*TAU; var p := V(q[0]+cos(g)*.035,-.335,q[1]+sin(g)*.035); var h: float = q[4]*rng.randf_range(.65,1.0); var wide := .010+.004*rng.randf(); var side := V(cos(g*3),0,sin(g*3))*wide; var lean := V(cos(g),0,sin(g))*.05
			for j in 6:
				var t := j/6.0; var n := (j+1)/6.0; var A := p+V(0,h*t,0)+lean*t*t; var B := p+V(0,h*n,0)+lean*n*n; var wa := side*(1-t*t*.8); var wb := side*(1-n*n*.95)
				k.tri(q[2], A-wa, A+wa, B-wb); k.tri(q[2], A+wa, B+wb, B-wb)
	node(w, k, "Weed", Vector3.ZERO, false)
	var s := un(w, "Surface", V(0,.300,0)); k = kit()
	for q in [[.13,.10,.055,.3],[.19,-.02,.040,2.0],[-.16,.15,.047,4.0]]:
		for i in 9: var g: float = q[3]+.35+i*(TAU-.7)/9; var h: float = g+(TAU-.7)/9; k.tri("leaf", V(q[0],.004,q[1]), V(q[0]+cos(g)*q[2],.006,q[1]+sin(g)*q[2]), V(q[0]+cos(h)*q[2],.006,q[1]+sin(h)*q[2]))
	k.ball("lilac", .014, V(.145,.014,.10), V(1,.9,1), 6, 4); k.ball("cream", .008, V(.145,.024,.10)); node(s, k, "Lilies", Vector3.ZERO, false)
	var gl := MeshInstance3D.new(); var sm := SphereMesh.new(); sm.radius = R; sm.height = R*2; sm.radial_segments = 48; sm.rings = 28; gl.mesh = sm; gl.material_override = shaded("props/aquarium_glass.gdshader", {globe_radius=R}); gl.cast_shadow = 0; gl.gi_mode = 0; uniq(add(w, gl, "Glass"))
	var li := OmniLight3D.new(); li.light_color = Color("9fe6df"); li.light_energy = .55; li.omni_range = 2.4; li.omni_attenuation = 1.3; li.light_specular = .3; uniq(add(w, li, "WaterLight", V(.05,.18,.05)))
	var b := un(root, "Bubble"); var bm := MeshInstance3D.new(); var bs := SphereMesh.new(); bs.radius = .20; bs.height = .40; bs.radial_segments = 24; bs.rings = 14; bm.mesh = bs; bm.material_override = shaded("props/aquarium_glass.gdshader", {globe_radius=.2,level=.5}); bm.cast_shadow = 0; add(b, bm, "Drop")
	var u := parts(w, "Bubbles", V(-.10,-.02,-.08), {amount=9,life=2.4,v=[.05,.10],dir=V(0,1,0),spread=6.0,gravity=V(0,.05,0),radius=.012,size=.005,smin=.5,smax=1.3,curve=[[0,.4],[1,1]],colors=[Color(.8,1,1),Color(.8,1,1)]}); u.visibility_aabb = AABB(V(-.3,-.2,-.3), V(.6,.7,.6))
	var body: StaticBody3D = add(root, StaticBody3D.new(), "Body"); body.collision_mask = 0; var c1 := CollisionShape3D.new(); var ss := SphereShape3D.new(); ss.radius = R+.01; c1.shape = ss; add(body, c1, "Globe", V(0,Y,0)); var c2 := CollisionShape3D.new(); var cs := CylinderShape3D.new(); cs.radius = .36; cs.height = .80; c2.shape = cs; add(body, c2, "Foot", V(0,.40,0))
	var i := area(root, "Interactable", "aquarium", "Look into the aquarium", V(.80,.80,.80), V(0,.40,0)); var c3 := CollisionShape3D.new(); var s3 := SphereShape3D.new(); s3.radius = R+.05; c3.shape = s3; add(i, c3, "Globe", V(0,Y,0))
	lean(root, V(0,Y+.10,1.22), V(0,Y-.02,0), i, "Wheel to choose a fish     Click to tap the glass     Right mouse to step back"); root.get_node("LeanIn").set("fov", 50.0)
	for q in [["SplashSound","globe_splash",-9.0],["TapSound","globe_tap",-8.0],["SloshSound","globe_slosh",-10.0]]: sound(root, q[0], "effects/"+q[1], "Effects", V(0,Y,0), q[2], 4.0); root.get_node(q[0]).max_db = -3.0
	sound(root, "BubbleSound", "effects/globe_bubbles", "Effects", V(0,Y,0), -24.0, 1.2); root.get_node("BubbleSound").autoplay = true; root.get_node("BubbleSound").max_db = -16.0; root.get_node("BubbleSound").max_distance = 6.0
	save(root, "props/aquarium.tscn")

# the wizard in the mirror is made by dev/wizard28/make.py
const MIRROR_Y := 1.11
func mirror27() -> void:
	var a := start("Mirror", "props/mirror.gd"); var root: Node = a[0]; var v: Node = a[1]; var k = kit(); var W := .80; var H := 1.74; var Y := MIRROR_Y
	# frame: posts, rails, and a crest with a moon that is looking the other way
	k.box("wood_dark", V(W+.10,H+.10,.035), V(0,Y,-.035))
	for s in [-1,1]:
		k.box("wood", V(.075,H+.13,.075), V(s*(W/2+.030),Y,-.002)); k.box("brass", V(.014,H+.01,.012), V(s*(W/2+.002),Y,.036)); k.ball("brass", .042, V(s*(W/2+.03),Y+H/2+.105,0), Vector3.ONE, 11, 7); k.cyl("wood_dark", .034, .05, V(s*(W/2+.03),Y+H/2+.065,0), Vector3.ZERO, .024, 9)
		k.box("wood_dark", V(.085,.12,.50), V(s*(W/2+.03),.06,.0)); k.ball("wood_dark", .052, V(s*(W/2+.03),.05,.245), V(1,1,1), 9, 6); k.rod("wood", V(s*(W/2+.03),.10,-.22), V(s*(W/2+.03),.72,-.04), .020, .016); k.rod("wood", V(s*(W/2+.03),.10,.19), V(s*(W/2+.03),.42,.035), .018, .014)
		for i in 4: k.ball("brass", .012, V(s*(W/2+.03),.55+.36*i,.038), V(1,1,.6), 7, 4)
	k.box("wood", V(W+.13,.085,.075), V(0,Y+H/2+.035,-.002)); k.box("wood", V(W+.13,.09,.075), V(0,Y-H/2-.035,-.002)); k.box("brass", V(W+.01,.014,.012), V(0,Y+H/2+.002,.036)); k.box("brass", V(W+.01,.014,.012), V(0,Y-H/2-.002,.036))
	var top := Y+H/2+.075; k.flat("wood", [-.30,top-.005,.30,top-.005,.24,top+.06,.13,top+.10,.0,top+.225,-.13,top+.10,-.24,top+.06], .024); k.flat("wood_dark", [-.30,top-.005,.30,top-.005,.24,top+.06,.13,top+.10,.0,top+.225,-.13,top+.10,-.24,top+.06], -.02)
	var c := []
	for i in 11: var g := PI/2+PI*i/10; c += [cos(g)*.062,sin(g)*.062]
	for i in range(1,10): var g := -PI/2-PI*i/10; c += [cos(g)*.030,sin(g)*.062]
	k.flat("brass", c, .034, Vector2(.012,top+.095))
	for q in [[-.17,.040,.024],[.18,.040,.020],[.075,.150,.013]]: k.star("brass", q[2], .033, Vector2(q[0],top+q[1]))
	node(v, k, "Frame")
	# the hat and the traveling cloak, still unused, over the corner away from the orb
	k = kit(); var X := W/2+.03; var T := Y+H/2+.10
	k.cyl("plum", .190, .020, V(X+.02,T+.045,.02), V(6,0,-12), -1, 24); k.cyl("plum", .112, .20, V(X+.043,T+.15,.02), V(6,0,-12), .073, 18); k.cyl("plum", .074, .17, V(X+.098,T+.30,.045), V(26,0,-32), .012, 14); k.ring("amber", .098, .119, V(X+.026,T+.072,.02), V(6,0,-12), 20, 6)
	for i in 8:
		var y := T-.03; var x := X+.060+.007*i; var z := -.10+.034*i; k.rod("slate" if i%2 else "pine", V(X+.045,y,-.03+.010*i), V(x,.34+.035*absf(i-3.5),z), .020, .036, 6)
	k.ball("pine", .055, V(X+.045,T-.03,.0), V(.8,.7,1.2)); k.ball("brass", .016, V(X+.058,T-.09,.055)); node(v, k, "HatAndCloak")
	var gl := MeshInstance3D.new(); var qm := QuadMesh.new(); qm.size = Vector2(W,H); gl.mesh = qm; var gm := shaded("props/mirror.gdshader"); gm.resource_local_to_scene = true; gl.material_override = gm; gl.cast_shadow = 0; gl.gi_mode = 0; uniq(add(v, gl, "Glass", V(0,Y,.001)))
	var sv := SubViewport.new(); sv.size = Vector2i(496,1080); sv.use_hdr_2d = true; sv.msaa_3d = Viewport.MSAA_2X; sv.positional_shadow_atlas_size = 2048; sv.render_target_update_mode = 0; sv.handle_input_locally = false; sv.gui_disable_input = true; uniq(add(root, sv, "View"))
	var cam := Camera3D.new(); cam.keep_aspect = Camera3D.KEEP_HEIGHT; cam.cull_mask = 1048575-64; cam.current = true; cam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; uniq(add(sv, cam, "MirrorEye"))
	# lights nobody but the reflection, whose bright side is always turned to the glass
	var li := OmniLight3D.new(); li.light_color = Color("ffd9ad"); li.light_energy = .9; li.omni_range = 5.0; li.omni_attenuation = .8; li.light_specular = .1; li.light_cull_mask = 32; add(root, li, "FaceLight", V(.25,1.75,.25))
	solids(root, [[V(W+.14,H+.36,.10),V(0,(H+.36)/2,-.005)],[V(W+.14,.14,.52),V(0,.07,0)]])
	area(root, "Interactable", "mirror", "Address your reflection", V(W+.06,H+.10,.16), V(0,Y,.03))
	voice_of(root, "reflection", V(.0,.98,.10), Vector2(150,330))
	save(root, "props/mirror.tscn")

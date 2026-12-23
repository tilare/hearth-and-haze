extends "build7.gd"
# Stage 9: the valley. All heights are above the valley floor.
const Kit := preload("kit9.gd")
const RIVER := [470,-640, 300,-430, 170,-330, 104,-275, 48,-222, 36,-160, 58,-104, 130,-62, 300,-20, 640,70]
const LAKE := [150,-262, 62,34]
const FIELDS := [[-118,-150,34,24,14,"field_wheat"],[-84,-126,26,30,14,"field_green"],[-120,-122,30,22,14,"field_soil"],[-52,-118,26,22,14,"field_wheat"],[-128,-184,26,30,14,"field_green"],[4,-206,22,26,-18,"field_wheat"],[0,-156,24,24,-18,"field_green"],[-20,-122,26,20,14,"field_soil"],[-14,-240,34,22,-18,"field_green"]]
const MILL := Vector3(-92,0,-168)
const RUIN := Vector3(178,0,-198)
var river := PackedVector2Array()
var road := PackedVector2Array()

func kit() -> RefCounted: return Kit.new(M)
func pick(a: Array) -> Variant: return a[rng.randi() % a.size()]
func node(p: Node, k, name: String, pos := Vector3.ZERO, shadow := true) -> MeshInstance3D:
	var n := MeshInstance3D.new(); n.mesh = k.mesh(); n.cast_shadow = 1 if shadow else 0; add(p, n, name, pos); return n
func far_node(p: Node, k, name: String) -> MeshInstance3D:
	var n := node(p, k, name, Vector3.ZERO, false); n.gi_mode = 0; return n
func write(p: String, s: String) -> void:
	var f := FileAccess.open(p, FileAccess.WRITE); f.store_string(s); f.close()
func plan() -> void:
	var p := []
	for i in range(0, RIVER.size(), 2): p.append(Vector2(RIVER[i],RIVER[i+1]))
	river.clear(); road.clear()
	for i in 91: river.append(spline(p, minf(i/90.0,.9999)))
	p = [Vector2(-20,-158),Vector2(4,-178),Vector2(40,-184),Vector2(84,-196),Vector2(126,-206),Vector2(160,-202)]
	for i in 61: road.append(spline(p, minf(i/60.0,.9999)))
func clear_of(p: Vector2, extra := 0.0) -> bool:
	for q in river:
		if q.distance_to(p) < 20+extra: return false
	if ((p-Vector2(LAKE[0],LAKE[1]))/Vector2(LAKE[2]+8+extra,LAKE[3]+8+extra)).length() < 1: return false
	for f in FIELDS:
		var l: Vector2 = (p-Vector2(f[0],f[1])).rotated(deg_to_rad(f[4]))
		if absf(l.x) < f[2]/2.0+3+extra and absf(l.y) < f[3]/2.0+3+extra: return false
	if p.distance_to(Vector2(-45,-190)) < 47+extra or p.distance_to(Vector2(MILL.x,MILL.z)) < 13+extra or p.distance_to(Vector2(RUIN.x,RUIN.z)) < 32: return false
	for q in road:
		if q.distance_to(p) < 5+extra: return false
	return true
func ribbon(k, m: String, pts: PackedVector2Array, y: float, w: Callable) -> void:
	for i in pts.size()-1:
		var a := pts[i]; var b := pts[i+1]
		var da: Vector2 = (b-pts[maxi(i-1,0)]).normalized().orthogonal()*w.call(i); var db: Vector2 = (pts[mini(i+2,pts.size()-1)]-a).normalized().orthogonal()*w.call(i+1)
		k.tri(m, V(a.x-da.x,y,a.y-da.y), V(a.x+da.x,y,a.y+da.y), V(b.x+db.x,y,b.y+db.y)); k.tri(m, V(a.x-da.x,y,a.y-da.y), V(b.x+db.x,y,b.y+db.y), V(b.x-db.x,y,b.y-db.y))
func soft_dot() -> GradientTexture2D:
	var g := Gradient.new(); g.offsets = PackedFloat32Array([0,.45,1]); g.colors = PackedColorArray([Color(1,1,1,1),Color(1,1,1,.55),Color(1,1,1,0)])
	var t := GradientTexture2D.new(); t.gradient = g; t.fill = GradientTexture2D.FILL_RADIAL; t.fill_from = Vector2(.5,.5); t.fill_to = Vector2(1,.5); t.width = 64; t.height = 64; return t

func valley9() -> void:
	plan(); var root := Node3D.new(); root.name = "ValleyLife"; root.set_script(script_of("room/valley.gd"))
	land(root); lake(root); trees(root); chimneys(root); balloon(root); mist(root)
	save(root, "room/valley.tscn")
	var p := "res://main.tscn"; var s := FileAccess.get_file_as_string(p)
	if not s.contains("room/valley.tscn"):
		s = s.insert(s.find("\n[node name=\"Main\""), '[ext_resource type="PackedScene" path="res://room/valley.tscn" id="12_valley"]\n')
		s = s.insert(s.find("\n[node name=\"WeatherEffects\""), '\n[node name="ValleyLife" parent="." instance=ExtResource("12_valley")]\ntransform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, -70, 0)\n')
		write(p, s)
func land(root: Node) -> void:
	var k = kit(); ribbon(k, "meadow", river, .10, func(i): return 17.0+3.0*sin(i*.37)); ribbon(k, "road", road, .16, func(_i): return 1.5)
	for f in FIELDS:
		k.to(Transform3D(Basis(V(0,1,0),deg_to_rad(f[4])), V(f[0],0,f[1]))); k.box(f[5], V(f[2],.5,f[3]), V(0,.1,0))
		for i in int(f[2]/2.6):
			var x: float = -f[2]/2.0+1.6+i*2.6
			match f[5]:
				"field_wheat": k.box("amber", V(1.1,1.5,f[3]-1.5), V(x,.2,0))
				"field_green": k.box("field_soil", V(.8,.55,f[3]-1.5), V(x,.12,0))
				_: k.box("wood_dark", V(.8,.55,f[3]-1.5), V(x,.12,0))
	k.to(Transform3D.IDENTITY)
	for i in 9:
		var f: Array = FIELDS[[0,3,5][i%3]]; k.cyl("field_wheat", 1.7, 2.6, V(f[0]+rng.randf_range(-15,15),1.3,f[1]+f[3]*.5+rng.randf_range(2,4)), Vector3.ZERO, .4, 7)
	# bridge, where the road meets the river
	var bp := road[0]; var best := 99.0
	for q in road:
		for r in river:
			if q.distance_to(r) < best: best = q.distance_to(r); bp = q
	k.to(Transform3D(Basis(V(0,1,0),deg_to_rad(4)), V(bp.x,0,bp.y)))
	for i in 7:
		var u := (i-3)/3.0; k.box("stone_light", V(5.6,1.0,5), V(u*15,2.2-1.7*u*u,0), V(0,0,-u*16))
		for s in [-1,1]: k.box("stone", V(5.6,1.0,.7), V(u*15,3.2-1.7*u*u,s*2.4), V(0,0,-u*16))
	# a ruin on its own hill, with one light on
	k.to(Transform3D(Basis(), RUIN)); k.cyl("meadow", 30, 14, V(0,7,0), Vector3.ZERO, 14, 9); k.cyl("stone", 5.5, 24, V(-3,26,0), Vector3.ZERO, 4.8, 9); k.cyl("stone_dark", 5.8, 2, V(-3,37,0), Vector3.ZERO, 5.8, 9); k.box("stone", V(16,9,2.2), V(7,18,2), V(0,-12,0)); k.box("stone", V(4,5,2.2), V(4,24,2.6), V(0,-12,6)); k.box("stone_dark", V(2.4,14,8), V(14,20,-2), V(0,-12,0)); k.box("window_light", V(1.4,2.4,.4), V(-4,29,5.0))
	k.to(Transform3D(Basis(), MILL)); k.cyl("cream", 4.6, 13, V(0,6.5,0), Vector3.ZERO, 3.0, 8); k.cyl("red_cap", 3.7, 4, V(0,15,0), Vector3.ZERO, .2, 8); k.box("wood_dark", V(1.8,3,.4), V(0,1.5,4.3)); k.box("window_light", V(1,1.2,.4), V(0,7.5,3.7)); far_node(root, k, "Land")
	var mill: Node3D = add(root, Node3D.new(), "Mill", MILL+V(0,13.2,4.2)); mill.rotation.y = .1; k = kit(); k.ball("wood_dark", .8)
	for i in 4:
		k.to(Transform3D(Basis(V(0,0,1),i*PI/2+.3), Vector3.ZERO)); k.box("wood_dark", V(.35,10,.3), V(0,5,0)); k.box("cream", V(2.0,7.4,.12), V(1.05,6,0))
	far_node(mill, k, "Sails"); root.set("mill", mill)
func lake(root: Node) -> void:
	var wm := ShaderMaterial.new(); wm.shader = load("res://room/water.gdshader"); M["_water"] = wm; var inner := []; var shore := []
	for i in 22:
		var g := i*TAU/22; var w := 1.0+.13*sin(g*3+1)+.07*sin(g*5); inner += [cos(g)*LAKE[2]*w, sin(g)*LAKE[3]*w]; shore += [cos(g)*(LAKE[2]*w+5), sin(g)*(LAKE[3]*w+5)]
	var down := Transform3D(Basis(V(1,0,0),PI/2), V(LAKE[0],0,LAKE[1])); var k = kit(); k.to(down); k.flat("meadow", shore, -.12); far_node(root, k, "Shore")
	k = kit(); ribbon(k, "_water", river, .22, func(i): return 11.0+3.0*sin(i*.37)); k.to(down); k.flat("_water", inner, -.24); far_node(root, k, "Water"); root.set("water", wm)
	k = kit(); k.to(Transform3D(Basis(V(0,1,0),.7), V(132,.3,-250))); k.ball("wood", 1, V(0,.3,0), V(1.1,.6,2.8), 8, 4); k.box("cream", V(.1,3.2,2.0), V(0,3,0)); k.box("wood_dark", V(.2,5,.2), V(0,2.6,-1.1)); far_node(root, k, "Boat")
func trees(root: Node) -> void:
	for q in [["tree_green",190],["tree_gold",55],["tree_rust",35]]:
		var k = kit(); k.cyl("wood_dark", .10, .5, V(0,.2,0), Vector3.ZERO, .07, 5); k.ball(q[0], .42, V(0,.66,0), V(1,.92,1), 7, 5); k.ball(q[0], .27, V(.26,.52,.08), Vector3.ONE, 6, 4)
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = k.mesh(); mm.instance_count = q[1]
		for i in q[1]:
			var p := Vector2.ZERO; var tries := 0
			while true:
				tries += 1; var c := rng.randf()
				if c < .25: p = river[rng.randi_range(14,76)] + Vector2.from_angle(rng.randf()*TAU)*rng.randf_range(20,34)
				elif c < .75: p = Vector2(-45,-185) + Vector2.from_angle(rng.randf()*TAU)*rng.randf_range(48,96)
				else: p = Vector2.from_angle(rng.randf_range(-PI,0))*rng.randf_range(80,330)
				if (p.length() > 66 and clear_of(p, -2.0)) or tries > 80: break
			var h := rng.randf_range(6,12); mm.set_instance_transform(i, Transform3D(Basis(V(0,1,0),rng.randf()*TAU).scaled(V(h,h*rng.randf_range(.85,1.15),h)), V(p.x,0,p.y)))
		var n := MultiMeshInstance3D.new(); n.multimesh = mm; n.cast_shadow = 0; n.gi_mode = 0; add(root, n, "Trees_" + q[0])
func chimneys(root: Node) -> void:
	var env: Node = load("res://room/environment.tscn").instantiate(); var vi: Node3D = env.get_node("Landscape/Village")
	var sm := StandardMaterial3D.new(); sm.shading_mode = 0; sm.transparency = 1; sm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; sm.vertex_color_use_as_albedo = true; sm.albedo_texture = soft_dot(); sm.disable_receive_shadows = true
	var pm := ParticleProcessMaterial.new(); pm.direction = V(.3,1,0); pm.spread = 5; pm.initial_velocity_min = 1.6; pm.initial_velocity_max = 2.2; pm.gravity = V(0,-.06,0); pm.scale_min = .8; pm.scale_max = 1.3; pm.turbulence_enabled = true; pm.turbulence_noise_strength = .4; pm.turbulence_noise_scale = 6; pm.turbulence_influence_min = .02; pm.turbulence_influence_max = .06
	var cu := Curve.new(); cu.add_point(Vector2(0,.22)); cu.add_point(Vector2(1,1)); var ct := CurveTexture.new(); ct.curve = cu; pm.scale_curve = ct
	var gr := Gradient.new(); gr.offsets = PackedFloat32Array([0,.1,.5,1]); gr.colors = PackedColorArray([Color(1,1,1,0),Color(1,1,1,1),Color(1,1,1,.6),Color(1,1,1,0)]); var gt := GradientTexture1D.new(); gt.gradient = gr; pm.color_ramp = gt
	var qm := QuadMesh.new(); qm.size = Vector2(7,7); qm.material = sm; var ch: Array[GPUParticles3D] = []; var hs := vi.get_children().filter(func(x): return str(x.name).begins_with("House")); var k = kit()
	for i in range(0, hs.size(), 3):
		var h: Node3D = hs[i]; var s: float = h.get_node("Part").mesh.size.x; var top: Vector3 = vi.transform*h.transform*V(s*.22,s*1.28,-s*.05); k.box("stone_dark", V(.9,s*.6,.9), top-V(0,s*.25,0))
		var g := GPUParticles3D.new(); g.amount = 16; g.lifetime = 13; g.preprocess = 13; g.process_material = pm; g.draw_pass_1 = qm; g.visibility_aabb = AABB(V(-60,-5,-60),V(120,60,120)); g.cast_shadow = 0; add(root, g, "Smoke", top+V(0,.4,0)); ch.append(g)
	far_node(root, k, "Chimneys"); env.free(); root.set("chimneys", ch); root.set("smoke_material", sm)
func balloon(root: Node) -> void:
	var ba: Node3D = add(root, Node3D.new(), "Balloon", V(0,90,-270)); var k = kit(); var prof := [[0.0,9.0],[3.6,8.2],[6.2,5.6],[7.2,2.0],[6.6,-1.8],[4.6,-5.6],[1.7,-9.2]]
	for i in 10:
		var a := Vector2.from_angle(i*TAU/10); var b := Vector2.from_angle((i+1)*TAU/10); var m := "balloon_glow" if i%2 else "balloon_cream"
		for j in prof.size()-1:
			var r0: float = prof[j][0]; var y0: float = prof[j][1]; var r1: float = prof[j+1][0]; var y1: float = prof[j+1][1]
			if r0 > 0: k.tri(m, V(a.x*r0,y0,a.y*r0), V(b.x*r0,y0,b.y*r0), V(b.x*r1,y1,b.y*r1))
			k.tri(m, V(a.x*r0,y0,a.y*r0), V(b.x*r1,y1,b.y*r1), V(a.x*r1,y1,a.y*r1))
	k.box("leather", V(2.2,1.7,2.2), V(0,-13.4,0))
	for x in [-1,1]:
		for z in [-1,1]: k.rod("rope", V(x,-12.6,z), V(x*1.3,-9.0,z*1.3), .09, -1, 4)
	far_node(ba, k, "Model"); root.set("balloon", ba); root.set("balloon_glow", M["balloon_glow"])
func mist(root: Node) -> void:
	var m := ShaderMaterial.new(); m.shader = load("res://room/valley_mist.gdshader"); var nt := NoiseTexture2D.new(); nt.seamless = true; nt.width = 256; nt.height = 256; nt.generate_mipmaps = true; var fn := FastNoiseLite.new(); fn.frequency = .012; fn.fractal_octaves = 4; nt.noise = fn; m.set_shader_parameter("noise", nt)
	for y in [9.0,14.0,20.0]:
		var pl := PlaneMesh.new(); pl.size = Vector2(1300,1300); var n := MeshInstance3D.new(); n.mesh = pl; n.material_override = m; n.cast_shadow = 0; n.gi_mode = 0; add(root, n, "Mist", V(0,y,0))
	root.set("mist", m)
# Plants the pines again, in clumps, around the water and the fields.
func pines9() -> void:
	plan(); var src: Node = load("res://room/environment.tscn").instantiate(PackedScene.GEN_EDIT_STATE_MAIN); var noise := FastNoiseLite.new(); noise.frequency = .011; noise.seed = 5
	for q in ["Pines1","Pines2"]:
		var n: MultiMeshInstance3D = src.get_node("Landscape/"+q); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = n.multimesh.mesh; mm.instance_count = 1700
		for i in 1700:
			var p := Vector2.ZERO; var t := 0
			while true:
				t += 1; var a := deg_to_rad(rng.randf_range(-110,110)); p = Vector2(sin(a),-cos(a))*sqrt(rng.randf_range(65*65,385*385))
				if clear_of(p) and (t > 60 or noise.get_noise_2d(p.x,p.y) > rng.randf_range(-.28,.02)): break
			var h := rng.randf_range(8,17)*clampf(1.0+noise.get_noise_2d(p.x,p.y)*1.1,.65,1.4); var w := h*rng.randf_range(.22,.30)
			mm.set_instance_transform(i, Transform3D(Basis(V(0,1,0),rng.randf()*TAU)*Basis.from_scale(V(w,h,w)), V(p.x,h/2,p.y)))
		n.multimesh = mm
	var ps := PackedScene.new(); ps.pack(src); ResourceSaver.save(ps, "res://room/environment.tscn"); src.free()

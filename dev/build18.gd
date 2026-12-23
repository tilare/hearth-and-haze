extends "build17.gd"
# The wand and the volumetric fire.
func _initialize() -> void:
	for f in DirAccess.get_files_at("res://materials"):
		if f.ends_with(".tres"): M[f.get_basename()] = load("res://materials/" + f)
	for step in ["wand18","fire18"]:
		if step in OS.get_cmdline_user_args(): call(step)
	print("BUILD18 DONE"); quit()
func near_sound(root: Node, name: String, file: String, db: float) -> void:
	var a := AudioStreamPlayer.new(); a.stream = load("res://assets/audio/effects/%s.wav" % file); a.bus = "Effects"; a.volume_db = db; uniq(add(root, a, name))
func streak(p: Node, name: String, life: float, width: float, color: Color) -> Node:
	var t := Trail3D.new(); t.lifetime = life; t.width = width; t.min_section_length = .012; t.material_mode = LineBase3D.MATERIAL_MODE_ADD; t.color = color
	var c := Curve.new(); c.add_point(Vector2(0,0)); c.add_point(Vector2(.35,1)); c.add_point(Vector2(1,.15)); t.width_curve = c
	return add(p, t, name)
func hot18(energy: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = Color(1,.72,.30); m.emission_enabled = true; m.emission = Color(1,.55,.16); m.emission_energy_multiplier = energy; return m
func wand18() -> void:
	var root := Node3D.new(); root.name = "Wand"; root.set_script(script_of("player/wand.gd"))
	var g := un(root, "Grip"); var side := V(1,0,0)
	# the wand points along -Z, held near its thick end
	sk(g, "wood_dark", "Stick", func(s): loft(s, [V(0,0,.075),V(0,.001,.03),V(.001,0,-.04),V(-.002,.002,-.14),V(.002,0,-.24),V(0,.001,-.33)], [RR(.0125),RR(.0105),RR(.0100),RR(.0078),RR(.0062),RR(.0042)], side, 26, 8))
	sk(g, "brass", "Rings", func(s):
		for z in [-.052,-.062,.070]: loft(s, [V(0,0,z+.004),V(0,0,z),V(0,0,z-.004)], [RR(.0105),RR(.0140),RR(.0105)], side, 5, 8))
	# right hand, seen from behind: back of the hand up and right, fingers under and around, thumb along the top
	var w := V(.030,-.004,.088); var arm := V(.34,-.40,.85).normalized()
	skin(g, func(s):
		loft(s, [V(.017,.010,-.044),V(.024,.010,-.020),V(.028,.007,.018),V(.030,.002,.055),w,w+arm*.03,w+arm*.05], [RR(.018,.012),RR(.026,.0165),RR(.030,.0185),RR(.028,.0190),RR(.0235,.0195),RR(.0225,.0205),RR(.0225,.0205)], V(.35,1,0).normalized(), 18, 10)
		for i in 4:
			var z: float = [-.036,-.013,.010,.031][i]; var k: float = [1.0,1.04,1.0,.88][i]
			loft(s, [V(.026,.016,z),V(.034,-.002,z-.003),V(.022,-.021*k,z-.004),V(.000,-.0225*k,z-.002),V(-.0175,-.010,z),V(-.0135,.006,z+.002)], [RR(.0112*k),RR(.0112*k),RR(.0106*k),RR(.0102*k),RR(.0096*k),RR(.0074*k)], V(0,0,1), 18)
		loft(s, [V(.022,.018,.040),V(.010,.026,.014),V(.000,.0225,-.016),V(-.003,.0165,-.044)], [RR(.0150),RR(.0135),RR(.0112),RR(.0084)], V(1,0,0), 14))
	sleeve(g, w + arm*.012, arm, .92)
	var tip := un(g, "Tip", V(0,.001,-.335))
	var glow := un(tip, "TipGlow"); var gm := mi(glow, ball(.013,10,6), "amber", V(0,0,0), Vector3.ZERO, Vector3.ONE, "Bead"); gm.material_override = hot18(3.0); gm.cast_shadow = 0
	var l := OmniLight3D.new(); l.light_color = Color(1,.62,.28); l.light_energy = 1.1; l.omni_range = 2.6; l.shadow_enabled = false; uniq(add(tip, l, "TipLight"))
	var hues := [Color(2.6,1.7,.6,1),Color(2.0,.45,.08,1)]
	uniq(parts(tip, "TipSparks", V(0,0,0), {amount=26, life=.38, radius=.004, dir=V(0,1,0), spread=180.0, gravity=V(0,-1.6,0), v=[.15,.55], colors=hues, size=.0022})); tip.get_node("TipSparks").emitting = false
	uniq(streak(tip, "Ribbon", .34, .020, Color(.30,.42,.50)))
	# the spark in flight: a small flame with sparks falling off it
	var sp := un(root, "Spark"); var b := mi(sp, ball(.026,10,7), "amber", V(0,0,0), Vector3.ZERO, Vector3.ONE, "Bead"); b.material_override = hot18(3.4); b.cast_shadow = 0
	var sl := OmniLight3D.new(); sl.light_color = Color(1,.58,.24); sl.light_energy = 1.8; sl.omni_range = 3.2; sl.shadow_enabled = false; add(sp, sl, "SparkLight")
	streak(sp, "Tail", .16, .040, Color(2.4,.95,.22))
	uniq(parts(sp, "SparkTrail", V(0,0,0), {amount=46, life=.55, radius=.012, dir=V(0,1,0), spread=180.0, gravity=V(0,-1.1,0), v=[.05,.35], colors=hues, size=.0034})); sp.get_node("SparkTrail").emitting = false
	var gu := un(root, "Gust")
	for i in 7: streak(gu, "Streak", .36, .036 + .012*(i%3), Color(.42,.52,.60)*(.7+.15*(i%3)))
	near_sound(root, "SparkSound", "wand_spark", -1.0); near_sound(root, "GustSound", "wand_gust", -1.0)
	for n in root.find_children("*","GeometryInstance3D",true,false): n.cast_shadow = 0
	save(root, "player/wand.tscn")
func fire18() -> void:
	var f := edit("props/fireplace.tscn"); var v: Node = f.get_node("Visual")
	for n in ["Flames","Spell"]:
		if v.has_node(n): var o: Node = v.get_node(n); v.remove_child(o); o.free()
	if v.has_node("Kindling"): v.get_node("Kindling").free()
	if f.has_node("DouseSound"): f.get_node("DouseSound").free()
	var low := V(-.66,0,-.32); var size := V(1.32,1.24,.62); var bm := BoxMesh.new(); bm.size = size
	# a box mesh has its origin in the middle, the fire has it on the floor
	var st := SurfaceTool.new(); st.create_from(bm, 0); var am := ArrayMesh.new(); am = st.commit(); var md := MeshDataTool.new(); md.create_from_surface(am, 0)
	for i in md.get_vertex_count(): md.set_vertex(i, md.get_vertex(i) + low + size*.5)
	var out := ArrayMesh.new(); md.commit_to_surface(out)
	var m := shaded("materials/flame.gdshader", {noise=load("res://smoke/volumes/noise.png"), box_low=low, box_size=size})
	var mesh := MeshInstance3D.new(); mesh.mesh = out; mesh.material_override = m; mesh.cast_shadow = 0; uniq(add(v, mesh, "Flames", V(0,.12,-.43)))
	# embers instead of the teal sparks of the old spell
	var pm: ParticleProcessMaterial = v.get_node("Burst").process_material; var gr := Gradient.new(); gr.offsets = PackedFloat32Array([0.0,.45,1.0]); gr.colors = PackedColorArray([Color(2.4,1.15,.28,1),Color(2.2,.50,.07,1),Color(.9,.10,.02,1)])
	var gt := GradientTexture1D.new(); gt.gradient = gr; gt.use_hdr = true; pm.color_ramp = gt; pm.color = Color.WHITE
	un(v, "Kindling", V(0,.34,-.34)); sound(f, "DouseSound", "effects/fire_douse", "Effects", V(0,.5,0), -2.0, 4.0)
	f.get_node("IgniteSound").max_db = -1.0; f.get_node("IgniteSound").volume_db = -3.0; f.get_node("SnuffSound").volume_db = -2.0
	save(f, "props/fireplace.tscn")

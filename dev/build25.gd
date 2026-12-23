extends "build24.gd"
# Tins that open, float and pour; the revelations of Toad Venom.
func _initialize() -> void:
	for f in DirAccess.get_files_at("res://materials"):
		if f.ends_with(".tres"): M[f.get_basename()] = load("res://materials/" + f)
	for step in ["tins25","thought25"]:
		if step in OS.get_cmdline_user_args(): call(step)
	print("BUILD25 DONE"); quit()
func tins25() -> void:
	var r := edit("props/kitchen.tscn"); var v: Node = r.get_node("Visual"); var tins: Node = v.get_node("Tins"); gone(r, ["%Pinch","%LeafFall","%LeafSound","%LidOpenSound","%LidCloseSound"]); var looks := ["lilac","red_cap","slate","leaf"]
	for i in 4:
		var t: Node3D = tins.get_node("Tin%d" % (i+1)); for c in t.get_children(): c.free()
		t.position.y = .945; var k = kit(); k.cyl(looks[i], .058, .125, V(0,.0625,0), Vector3.ZERO, -1, 14); k.ring("brass", .056, .0605, V(0,.008,0), Vector3.ZERO, 14, 4); k.ring("brass", .050, .0600, V(0,.124,0), Vector3.ZERO, 14, 4); k.box("cream", V(.070,.058,.004), V(0,.066,.0575))
		k.cyl("wood_dark", .051, .002, V(0,.1262,0), Vector3.ZERO, -1, 14)
		for j in 9: k.ball(["leaf_gold","leaf_red","slate","leaf"][i], .012, V(cos(j*2.4)*.034*(j/8.0),.127,sin(j*2.4)*.034*(j/8.0)), V(1.3,.35,.8), 5, 3)
		match i:
			0: k.disc("amber", .013, .0605, Vector2(0,.066), 8)
			1: k.flat("red_cap", [-.014,.052,.014,.052,0,.084], .0605)
			2: k.star("slate", .020, .0605, Vector2(0,.066), 5)
			3: k.flat("leaf", [.006,.090,-.012,.064,.0,.064,-.006,.042,.012,.068,.0,.068], .0605)
		node(t, k, "Model"); var cap := Node3D.new(); add(t, cap, "Cap", V(0,.134,0)); k = kit(); k.cyl("brass", .0625, .026, Vector3.ZERO, Vector3.ZERO, .058, 14); k.ball("brass", .012, V(0,.018,0)); node(cap, k, "Model")
	var pot: Node = v.get_node("Kettle"); if pot.has_node("Mouth"): pot.get_node("Mouth").free()
	var h = kit(); h.cyl("wood_dark", .058, .002, V(0,.1815,0), Vector3.ZERO, -1, 14); node(pot, h, "Mouth")
	var g: GPUParticles3D = uniq(parts(v, "LeafFall", V(0,1.3,0), {amount=70, life=.36, radius=.016, dir=V(-.35,-1,0), spread=9.0, gravity=V(0,-3.2,0), v=[.05,.25], size=.004, glow=false, colors=[Color.WHITE,Color.WHITE]})); g.emitting = false
	var bm := BoxMesh.new(); bm.size = V(.013,.003,.007); var m := StandardMaterial3D.new(); m.vertex_color_use_as_albedo = true; m.roughness = 1.0; bm.material = m; g.draw_pass_1 = bm; g.material_override = null
	var pm: ParticleProcessMaterial = g.process_material; pm.color_ramp = null; pm.scale_curve = null; pm.scale_min = .7; pm.scale_max = 1.3; pm.angle_min = -180; pm.angle_max = 180; pm.particle_flag_rotate_y = true
	var at: Vector3 = v.get_node("Kettle").position + V(0,.2,0)
	sound(r, "LeafSound", "effects/leaf_pour", "Effects", at, -6.0, 3.0); sound(r, "LidOpenSound", "effects/lid_open", "Effects", at, -7.0, 3.0); sound(r, "LidCloseSound", "effects/lid_close", "Effects", at, -7.0, 3.0)
	for n in ["LeafSound","LidOpenSound","LidCloseSound"]: r.get_node(n).max_db = -3.0
	save(r, "props/kitchen.tscn")
func thought25() -> void:
	var p := edit("player/player.tscn"); gone(p, ["%Thought"]); var l := Label.new(); l.text = "Nothing is separate. This explains the socks."
	l.set_anchors_preset(Control.PRESET_FULL_RECT); l.anchor_left = .2; l.anchor_right = .8; l.anchor_top = .56; l.anchor_bottom = .80; l.offset_left = 0; l.offset_right = 0; l.offset_top = 0; l.offset_bottom = 0
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_override("font", load("res://assets/fonts/im_fell_english/IMFellEnglish-Italic.ttf")); l.add_theme_font_size_override("font_size", 46); l.add_theme_color_override("font_color", Color(1,.95,.84)); l.add_theme_color_override("font_shadow_color", Color(.03,.01,.06,.75)); l.add_theme_constant_override("shadow_offset_y", 2); l.add_theme_constant_override("shadow_offset_x", 0); l.add_theme_constant_override("shadow_outline_size", 16)
	l.material = shaded("ui/opening.gdshader"); l.visible = false; uniq(add(p.get_node("Elsewhere"), l, "Thought")); save(p, "player/player.tscn")

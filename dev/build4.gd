extends "build3.gd"
# Stage 4: climate data, sky, weather effects, hourglass, record crate, keg tap, joint grip, menus.
const KEN := "effects/kenney_rpg_audio/"

func _initialize() -> void:
	for f in DirAccess.get_files_at("res://materials"):
		if f.ends_with(".tres"):
			M[f.get_basename()] = load("res://materials/" + f)
	mat("leaf_orange", "d9772b"); mat("leaf_red", "b0432e"); mat("leaf_gold", "e0a83a")
	var only := OS.get_cmdline_user_args()
	for step in ["climate_data","styles","items","p_table","crate","player_record","p_hourglass","p_book4","theme","ui4","debug","effects","environment4","player4","world4"]:
		if only.is_empty() or step in only: call(step)
	print("BUILD4 DONE")
	quit()

func snd(root: Node, name: String, file: String, bus: String, pos: Vector3, db := 0.0, unit := 4.0) -> AudioStreamPlayer3D:
	var a := AudioStreamPlayer3D.new()
	a.stream = load("res://assets/audio/" + file); a.bus = bus; a.volume_db = db; a.unit_size = unit
	uniq(add(root, a, name, pos))
	return a

func climate_data() -> void:
	for t in [
		["morning","Morning",.08,"5f86c4","f6cfa8","56607a","d8bfb0","f6dfd8",0.0,"ffdcae",2.4,"8f9cc8",1.0,"b9b6cc",.026,.1,1.0,0.0,0.0],
		["day","Day",.32,"3f78c8","b9d8ee","5b6f78","a9c3cf","f4f6fa",0.0,"fff0d6",3.0,"9db4d6",1.15,"a9bfd6",.012,0.0,.7,0.0,0.0],
		["sunset","Sunset",.52,"35407a","f0a377","3a3a5c","c98d8a","d99a94",0.0,"ffb27a",2.2,"7a64a4",.9,"8f7fae",.014,.8,.25,.15,.1],
		["night","Night",.80,"0b1030","2b2f5c","10122a","23264a","2c3054",1.0,"ffb27a",0.0,"4a4f8c",.75,"2c3160",.012,1.0,0.0,1.0,1.0]]:
		var r: Resource = load("res://climate/time_phase.gd").new()
		r.id = StringName(t[0]); r.title = t[1]; r.center = t[2]; r.top_color = Color(t[3]); r.horizon_color = Color(t[4]); r.ground_color = Color(t[5]); r.ground_horizon_color = Color(t[6]); r.cloud_color = Color(t[7]); r.stars = t[8]
		r.sun_color = Color(t[9]); r.sun_energy = t[10]; r.ambient_color = Color(t[11]); r.ambient_energy = t[12]; r.fog_color = Color(t[13]); r.haze = t[14]; r.village_lights = t[15]; r.birds = t[16]; r.crickets = t[17]; r.fireflies = t[18]
		ResourceSaver.save(r, "res://climate/times/%s.tres" % t[0])
	var i := 0
	for w in [
		["clear","Clear","ffc86b","The sky clears its throat and starts again.",{clouds=.22}],
		["rain","Rain","5b8fd0","Rain. The universally accepted excuse.",{overcast=.9,sunlight=.15,ambient=.85,fog_density=.45,fog_on_sky=.15,wind=1.3,rain=.6,rain_sound=.8,wind_sound=.2,wildlife=0.0}],
		["thunderstorm","Thunderstorm","6a4fc4","The sky has opinions tonight, and a drum.",{overcast=1.0,sunlight=.05,ambient=.65,fog_density=.55,fog_on_sky=.25,wind=2.4,rain=1.0,lightning=1.0,storm_sound=.9,wind_sound=.5,wildlife=0.0}],
		["snowfall","Snowfall","eaf2ff","The valley is being gently deleted.",{overcast=.75,sunlight=.3,ambient=1.0,fog_density=.6,fog_on_sky=.3,wind=.5,snow=.55,cold=.6,wind_sound=.12,wildlife=0.0}],
		["blizzard","Blizzard","9fe0f0","Outside has been cancelled.",{overcast=1.0,sunlight=.05,ambient=.9,fog_density=.97,fog_on_sky=.85,wind=5.0,snow=1.0,cold=1.0,wind_sound=1.0,wildlife=0.0}],
		["mist","Mist","b9b4c8","The view is now a rumor.",{overcast=.35,sunlight=.4,fog_density=.95,fog_on_sky=.75,wind=.4,wind_sound=.05,wildlife=.3}],
		["autumn_wind","Autumn Wind","e07a2c","The trees are handing out their leaves again. Take one.",{overcast=.15,clouds=.6,sunlight=.9,wind=2.2,leaves=1.0,wind_sound=.55,wildlife=.5}],
		["aurora","Aurora","4ff0a8","Someone left the heavens on.",{clouds=.05,aurora=1.0,wind=.8,cold=.3,wildlife=.6,night_only=true}]]:
		var r: Resource = load("res://climate/weather_data.gd").new()
		r.id = StringName(w[0]); r.title = w[1]; r.sand_color = Color(w[2]); r.remark = w[3]; r.order = i; i += 1
		for k in w[4]: r.set(k, w[4][k])
		ResourceSaver.save(r, "res://climate/weathers/%s.tres" % w[0])

func styles() -> void:
	for r in [["the_lute_of_least_resistance","Medieval",""],["tavern_after_everyone_left","Medieval",""],["the_old_tower_inn","Medieval","RandomMind"],["kings_feast","Medieval","RandomMind"],
			["moss_listening","Ambient",""],["the_tower_dreams_of_being_a_tree","Ambient",""],["cathedral_in_the_forest","Ambient","congusbongus"],["ambient_relaxing_loop","Ambient","isaiah658"]]:
		var d: Resource = load("res://records/%s.tres" % r[0])
		d.style = r[1]; d.credit = r[2]
		ResourceSaver.save(d, "res://records/%s.tres" % r[0])

# ---------- the joint, held between fingers and thumb
func finger(h: Node, pts: Array, w: float, name: String) -> void:
	for i in pts.size()-1:
		beam(h, pts[i], pts[i+1] + (pts[i+1]-pts[i]).normalized()*w*.3, w, "skin", name)
func pinch(root: Node) -> void:
	var h: Node = add(root, Node3D.new(), "Hand")
	finger(h, [V(.047,-.026,.040),V(.034,.006,.004),V(.010,.0095,-.024)], .0165, "Index")
	finger(h, [V(.020,-.052,.045),V(.010,-.028,.004),V(.004,-.0125,-.022)], .0175, "Thumb")
	finger(h, [V(.056,-.040,.034),V(.047,-.012,-.004),V(.020,-.006,-.030)], .0165, "Middle")
	finger(h, [V(.060,-.055,.030),V(.057,-.036,-.008),V(.036,-.040,-.022)], .016, "Ring")
	finger(h, [V(.060,-.069,.028),V(.058,-.058,-.004),V(.041,-.061,-.012)], .0145, "Pinky")
	mi(h, box(.036,.062,.05), "skin", V(.05,-.053,.052), V(-18,0,-20), Vector3.ONE, "Palm")
	var a := V(.42,-.62,.66).normalized()
	for c in [[cyl(.026,.06,.024,7),"skin",.045,"Wrist"],[cyl(.046,.026,.046,8),"amber",.075,"Cuff"],[cyl(.075,.34,.042,8),"plum",.24,"Sleeve"]]:
		var n := mi(h, c[0], c[1], V(.052,-.066,.06) + a*c[2], Vector3.ZERO, Vector3.ONE, c[3])
		n.basis = Basis(Quaternion(Vector3.DOWN, a))
	for c in h.get_children(): c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

# ---------- keg tap
func tap(v: Node, pos: Vector3) -> void:
	var t: Node = add(v, Node3D.new(), "Tap", pos)
	t.set_script(script_of("props/beer_tap.gd"))
	uniq(t)
	mi(t, cyl(.03,.014,-1,8), "brass", V(0,0,.004), V(90,0,0)); mi(t, cyl(.013,.13,-1,8), "brass", V(0,0,.06), V(90,0,0)); mi(t, cyl(.021,.045,-1,8), "brass", V(0,0,.12)); mi(t, cyl(.0105,.045,.014,8), "brass", V(0,-.036,.12))
	var hd: Node = uniq(add(t, Node3D.new(), "Handle", V(0,.022,.12)))
	mi(hd, cyl(.007,.04,-1,6), "brass", V(0,.018,0)); mi(hd, cyl(.013,.055,.017,8), "wood_dark", V(0,.062,0))
	var sp: Node = uniq(add(t, Node3D.new(), "Spout", V(0,-.057,.12)))
	var st: Node = uniq(add(sp, Node3D.new(), "Stream"))
	var c := cyl(.0052,1.0,.0078,10)
	c.rings = 14
	var m := ShaderMaterial.new()
	m.shader = load("res://props/beer_stream.gdshader")
	var n := MeshInstance3D.new()
	n.mesh = c; n.material_override = m; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add(st, n, "Mesh", V(0,-.5,0))
	mi(uniq(add(sp, Node3D.new(), "Drip")), ball(.007,7,5), "beer", Vector3.ZERO, Vector3.ZERO, V(1,1.4,1))
	parts(sp, "Splash", V(0,-.1,0), {amount=22, life=.38, radius=.012, v=[.12,.32], spread=62.0, gravity=V(0,-2.6,0), size=.0045, glow=false, colors=[Color("f7ecd0"),Color("e9b04e")]})
	snd(t, "PourSound", "effects/beer_pour.wav", "Effects", V(0,-.05,.12))

# ---------- records
func crate() -> void:
	var s := Node3D.new()
	s.name = "RecordSleeve"; s.set_script(script_of("props/record_sleeve.gd"))
	uniq(mi(s, box(.3,.3,.007), "cream", V(0,.15,0), Vector3.ZERO, Vector3.ONE, "Cover"))
	uniq(mi(s, cyl(.062,.003,-1,12), "cream", V(0,.108,.004), V(90,0,0), Vector3.ONE, "Emblem"))
	mi(s, cyl(.012,.004,-1,8), "ink", V(0,.108,.005), V(90,0,0), Vector3.ONE, "Hole")
	for l in [["Title",44,V(0,.232,.0045),.00062],["Style",28,V(0,.026,.0045),.00062]]:
		var t := Label3D.new()
		t.font_size = l[1]; t.pixel_size = l[3]; t.width = 440; t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; t.modulate = Color("f8ecd2"); t.outline_modulate = Color(.1,.05,.12,.7); t.outline_size = 8; t.line_spacing = -8; t.double_sided = false; t.shaded = false
		uniq(add(s, t, l[0], l[2]))
	save(s, "props/record_sleeve.tscn")
	var a := start("RecordCrate", "props/record_crate.gd")
	var root: Node = a[0]
	var v: Node = a[1]
	root.set("sleeve_scene", load("res://props/record_sleeve.tscn"))
	# a low bench with a slatted crate on it
	mi(v, box(.5,.05,.64), "wood", V(0,.335,0))
	for x in [-1,1]:
		for z in [-1,1]: mi(v, box(.06,.31,.06), "wood_dark", V(x*.19,.155,z*.26))
	mi(v, box(.4,.02,.54), "wood_dark", V(0,.37,0))
	for x in [-1,1]:
		for y in 2: mi(v, box(.018,.085,.56), "wood_light", V(x*.195,.42+y*.1,0))
	for z in [-1,1]:
		for y in 2: mi(v, box(.41,.085,.018), "wood_light", V(0,.42+y*.1,z*.275))
		for x in [-1,1]: mi(v, box(.03,.21,.03), "wood_dark", V(x*.185,.475,z*.262))
	uniq(add(v, Node3D.new(), "Rack", V(0,.382,0)))
	solids(root, [[V(.5,.6,.62),V(0,.3,0)]])
	var i := area(root, "Interactable", "record_shelf", "Flip through the records", V(.54,.82,.7), V(0,.41,0))
	lean(root, V(0,1.2,.64), V(0,.60,-.02), i, "Mouse wheel to flip     A / D to change style     Click to play     Right mouse to step back")
	snd(root, "FlipSound", KEN + "book_flip2.ogg", "Effects", V(0,.6,0), -4.0)
	save(root, "props/record_crate.tscn")
func lean(root: Node, eye: Vector3, target: Vector3, inter: Node, hint: String) -> void:
	var l := Node3D.new()
	l.set_script(script_of("interaction/lean_in.gd"))
	add(root, l, "LeanIn", eye)
	l.basis = Basis.looking_at(target - eye)
	l.set("interactable", inter); l.set("hint", hint)

func player_record() -> void:
	var p: Node = load("res://props/record_player.tscn").instantiate(PackedScene.GEN_EDIT_STATE_MAIN)
	if p.has_node("Crate"): p.get_node("Crate").free()
	var c: Node = load("res://props/record_crate.tscn").instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	uniq(add(p, c, "Crate", V(-.86,0,.2), V(0,14,0)))
	save(p, "props/record_player.tscn")

# ---------- hourglass
func p_hourglass() -> void:
	var a := start("Hourglass", "props/hourglass.gd")
	var root: Node = a[0]
	var v: Node = a[1]
	mi(v, box(.42,.08,.42), "stone_dark", V(0,.04,0)); mi(v, box(.3,.6,.3), "stone", V(0,.36,0)); mi(v, box(.42,.08,.42), "stone_dark", V(0,.7,0))
	for x in [-1,1]:
		mi(v, box(.03,.46,.05), "brass", V(x*.235,.95,0)); mi(v, cyl(.022,.05,-1,8), "brass", V(x*.222,1.12,0), V(0,0,90))
	mi(v, box(.5,.03,.07), "brass", V(0,.735,0))
	var g: Node = uniq(add(v, Node3D.new(), "Glass", V(0,1.12,0)))
	for y in [-1,1]:
		mi(g, cyl(.17,.04,-1,10), "brass", V(0,y*.285,0)); mi(g, cyl(.13,.012,-1,10), "wood_dark", V(0,y*.308,0))
		mi(g, ball(.022,6,4), "teal_glow", V(0,y*.32,0))
	for i in 4: mi(g, cyl(.011,.55,-1,5), "brass", V(sin(i*TAU/4+TAU/8)*.15,0,cos(i*TAU/4+TAU/8)*.15))
	mi(g, cyl(.12,.265,.017,12), "glass", V(0,-.1325,0)).cast_shadow = 0; mi(g, cyl(.017,.265,.12,12), "glass", V(0,.1325,0)).cast_shadow = 0
	var sm: ShaderMaterial = M["amber"].duplicate()
	sm.set_shader_parameter("emission", Color("ffc86b")); sm.set_shader_parameter("emission_energy", .55)
	for s in [["SandTop",V(0,.012,0),cyl(.012,.2,.088,12),V(0,.1,0)],["SandBottom",V(0,-.262,0),cyl(.105,.15,.012,12),V(0,.075,0)],["SandStream",V(0,-.13,0),cyl(.0045,.25,-1,6),V(0,0,0)]]:
		var n: Node = uniq(add(g, Node3D.new(), s[0], s[1]))
		mi(n, s[2], "amber", s[3], Vector3.ZERO, Vector3.ONE, "Sand").material_override = sm
	uniq(light(v, "SandGlow", V(0,1.12,.3), "ffc86b", 1.0, 3.0, false))
	parts(v, "Sparkle", V(0,1.12,0), {amount=60, life=1.8, once=true, explode=.35, radius=.2, v=[.2,.7], spread=180.0, gravity=V(0,.25,0), damp=.4, turb=.4, size=.007, colors=[Color(4,2.8,1.2),Color(1.2,3,2.8)]})
	solids(root, [[V(.44,.76,.44),V(0,.38,0)],[V(.5,.7,.36),V(0,1.1,0)]])
	var i := area(root, "Interactable", "hourglass", "Turn the enchanted hourglass", V(.6,1.52,.52), V(0,.76,0))
	lean(root, V(0,1.33,.98), V(0,1.1,0), i, "A / D for the time of day     Mouse wheel for the weather     Click to flip the glass     Right mouse to step back")
	snd(root, "DialSound", KEN + "metal_click.ogg", "Effects", V(0,1.1,0), -8.0); snd(root, "FlipSound", "effects/hourglass_flip.wav", "Effects", V(0,1.1,0))
	save(root, "props/hourglass.tscn")
func p_book4() -> void:
	var p: Node = load("res://props/self_turning_book.tscn").instantiate(PackedScene.GEN_EDIT_STATE_MAIN)
	if not p.has_node("FlipSound"): snd(p, "FlipSound", KEN + "book_flip1.ogg", "Effects", V(0,1.1,0), -10.0, 2.5)
	save(p, "props/self_turning_book.tscn")

# ---------- interface
func flatbox(col: Color, border := Color(0,0,0,0), bw := 0, pad := 10, r := 8) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = col; s.border_color = border; s.set_border_width_all(bw); s.set_corner_radius_all(r); s.set_content_margin_all(pad)
	s.content_margin_left = pad*1.6; s.content_margin_right = pad*1.6
	return s
func theme() -> void:
	var t := Theme.new()
	t.default_font_size = 22
	var cream := Color("f6e6c8"); var amber := Color("d9943f"); var dark := Color("2a1a34")
	for c in ["Button","OptionButton"]:
		t.set_stylebox("normal", c, flatbox(Color("4a2c50"), Color("6b3f6c"), 1, 7)); t.set_stylebox("hover", c, flatbox(Color("643a66"), amber, 1, 7)); t.set_stylebox("pressed", c, flatbox(Color("381f40"), amber, 2, 7)); t.set_stylebox("focus", c, flatbox(Color(0,0,0,0), Color("ffd08a"), 2, 7))
		t.set_color("font_color", c, cream); t.set_color("font_hover_color", c, Color.WHITE); t.set_color("font_focus_color", c, cream); t.set_color("font_pressed_color", c, Color("ffd08a"))
	for s in ["normal","hover","pressed","hover_pressed"]: t.set_stylebox(s, "CheckButton", flatbox(Color(0,0,0,0), Color(0,0,0,0), 0, 4))
	for s in ["normal","hover","pressed","hover_pressed"]: t.get_stylebox(s, "CheckButton").content_margin_left = 0
	t.set_stylebox("focus", "CheckButton", flatbox(Color(0,0,0,0), Color("ffd08a"), 2, 4)); t.set_color("font_color", "CheckButton", cream); t.set_color("font_pressed_color", "CheckButton", cream); t.set_color("font_hover_color", "CheckButton", Color.WHITE); t.set_color("font_hover_pressed_color", "CheckButton", Color.WHITE)
	t.set_color("font_color", "Label", cream)
	t.set_type_variation("SectionLabel", "Label"); t.set_color("font_color", "SectionLabel", Color("ffd08a")); t.set_font_size("font_size", "SectionLabel", 26)
	t.set_type_variation("TitleLabel", "Label"); t.set_font_size("font_size", "TitleLabel", 44)
	t.set_stylebox("panel", "PanelContainer", flatbox(Color(dark, .94), Color("6b3f6c"), 2, 24, 16))
	t.set_stylebox("slider", "HSlider", flatbox(Color("1b1022"), Color(0,0,0,0), 0, 3, 4)); t.set_stylebox("grabber_area", "HSlider", flatbox(amber, Color(0,0,0,0), 0, 3, 4)); t.set_stylebox("grabber_area_highlight", "HSlider", flatbox(Color("ffb75e"), Color(0,0,0,0), 0, 3, 4))
	t.set_stylebox("separator", "HSeparator", flatbox(Color("6b3f6c"), Color(0,0,0,0), 0, 1, 0)); t.set_constant("separation", "HSeparator", 6)
	t.set_stylebox("panel", "PopupMenu", flatbox(dark, amber, 1, 8)); t.set_color("font_color", "PopupMenu", cream)
	ResourceSaver.save(t, "res://ui/theme.tres")

func lb(parent: Node, text: String, variation := "", w := 0) -> Label:
	var l := Label.new()
	l.text = text; l.theme_type_variation = variation; l.custom_minimum_size.x = w
	add(parent, l, text.to_pascal_case().validate_node_name() if w == 0 else "Label")
	return l
func slider(col: Node, id: String, text: String, lo: float, hi: float) -> void:
	var row: HBoxContainer = add(col, HBoxContainer.new(), id + "Row")
	row.add_theme_constant_override("separation", 14)
	lb(row, text, "", 190)
	var s := HSlider.new()
	s.min_value = lo; s.max_value = hi; s.step = .05; s.custom_minimum_size.x = 210; s.size_flags_horizontal = Control.SIZE_EXPAND_FILL; s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	uniq(add(row, s, id))
	var v := Label.new()
	v.custom_minimum_size.x = 66; v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add(row, v, "Value")
func button(parent: Node, id: String, text: String) -> Button:
	var b := Button.new()
	b.text = text; b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b.custom_minimum_size.y = 48
	uniq(add(parent, b, id))
	return b
func ui4() -> void:
	var th: Theme = load("res://ui/theme.tres")
	var p := CanvasLayer.new()
	p.name = "PauseMenu"; p.layer = 10; p.process_mode = Node.PROCESS_MODE_ALWAYS; p.set_script(script_of("ui/pause_menu.gd"))
	var dim: ColorRect = add(p, ColorRect.new(), "Dim")
	dim.color = Color(.07,.04,.1,.55); anchor(dim,[0,0,1,1])
	var ce: CenterContainer = add(p, CenterContainer.new(), "Center")
	anchor(ce,[0,0,1,1]); ce.theme = th
	var pc: PanelContainer = add(ce, PanelContainer.new(), "Panel")
	var vb: VBoxContainer = add(pc, VBoxContainer.new(), "Menu")
	vb.add_theme_constant_override("separation", 18)
	lb(vb, "Chilling, Paused", "TitleLabel").horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var cols: HBoxContainer = add(vb, HBoxContainer.new(), "Columns")
	cols.add_theme_constant_override("separation", 56)
	var c1: VBoxContainer = add(cols, VBoxContainer.new(), "Sound"); var c2: VBoxContainer = add(cols, VBoxContainer.new(), "ViewAndComfort")
	for c in [c1,c2]: c.add_theme_constant_override("separation", 12); c.custom_minimum_size.x = 510
	lb(c1, "Sound", "SectionLabel")
	for b in ["Master","Music","Ambience","Effects","Voices"]: slider(c1, b, b, 0, 1)
	lb(c2, "View and Comfort", "SectionLabel")
	slider(c2, "Sensitivity", "Mouse sensitivity", .2, 3.0); slider(c2, "HeadSway", "Head sway", 0, 1); slider(c2, "Flashing", "Lightning flashes", 0, 1)
	var hb := CheckButton.new()
	hb.text = "Head bob"
	uniq(add(c2, hb, "HeadBob"))
	var qr: HBoxContainer = add(c2, HBoxContainer.new(), "QualityRow")
	qr.add_theme_constant_override("separation", 14)
	lb(qr, "Quality", "", 190)
	var o := OptionButton.new()
	o.add_item("High"); o.add_item("Max Beauty"); o.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	uniq(add(qr, o, "Quality"))
	add(vb, HSeparator.new(), "Line")
	var br: HBoxContainer = add(vb, HBoxContainer.new(), "Buttons")
	br.add_theme_constant_override("separation", 16)
	button(br, "Resume", "Resume"); button(br, "Sober", "Sober up now"); button(br, "Quit", "Quit game")
	save(p, "ui/pause_menu.tscn")

	var h: Node = load("res://ui/hud.tscn").instantiate(PackedScene.GEN_EDIT_STATE_MAIN)
	if h.has_node("LeanPanel"): h.get_node("LeanPanel").free()
	var bc := CenterContainer.new()
	uniq(add(h, bc, "LeanPanel")); anchor(bc, [0,.8,1,.99]); bc.theme = th; bc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var lp: PanelContainer = add(bc, PanelContainer.new(), "Panel")
	lp.add_theme_stylebox_override("panel", flatbox(Color("1d1126", .8), Color("6b3f6c"), 1, 14, 14)); lp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var lv: VBoxContainer = add(lp, VBoxContainer.new(), "Rows")
	var rt := RichTextLabel.new()
	rt.bbcode_enabled = true; rt.fit_content = true; rt.scroll_active = false; rt.autowrap_mode = TextServer.AUTOWRAP_OFF; rt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; rt.custom_minimum_size.x = 900; rt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for k in ["normal_font_size","bold_font_size"]: rt.add_theme_font_size_override(k, 24)
	rt.add_theme_color_override("default_color", Color("f6e6c8"))
	uniq(add(lv, rt, "LeanText"))
	var hl := Label.new()
	hl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; hl.add_theme_font_size_override("font_size", 18); hl.modulate = Color(1,1,1,.75)
	uniq(add(lv, hl, "LeanHint"))
	save(h, "ui/hud.tscn")

func debug() -> void:
	var d := CanvasLayer.new()
	d.name = "DebugMenu"; d.layer = 20; d.set_script(script_of("debug/debug_menu.gd"))
	var f := lab(d, "Fps", 22)
	f.position = Vector2(16,10)
	var p := PanelContainer.new()
	p.theme = load("res://ui/theme.tres")
	uniq(add(d, p, "Panel")); p.position = Vector2(24,24)
	var vb: VBoxContainer = add(p, VBoxContainer.new(), "Rows")
	lb(vb, "Debug", "TitleLabel"); lb(vb, "F1 or Esc closes. The game keeps running.", "").modulate = Color(1,1,1,.7)
	var c := HBoxContainer.new()
	c.add_theme_constant_override("separation", 28)
	uniq(add(vb, c, "Columns"))
	save(d, "debug/debug_menu.tscn")

# ---------- weather effects
func fall(root: Node, name: String, amount: int, life: float, center: Vector3, ext: Vector3, mesh: Mesh, o := {}) -> GPUParticles3D:
	var g := GPUParticles3D.new()
	g.amount = amount; g.lifetime = life; g.emitting = false; g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.visibility_aabb = AABB(-ext - V(12,12,12), ext*2 + V(24,24,24)); g.local_coords = false
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX; pm.emission_box_extents = ext
	pm.direction = o.get("dir", V(0,-1,0)); pm.spread = o.get("spread", 3.0); pm.gravity = o.get("gravity", Vector3.ZERO)
	pm.initial_velocity_min = o.get("v", 1.0); pm.initial_velocity_max = pm.initial_velocity_min*1.2
	pm.scale_min = o.get("smin", .7); pm.scale_max = o.get("smax", 1.2)
	if o.get("spin", false):
		pm.angle_min = 0; pm.angle_max = 360; pm.angular_velocity_min = -160; pm.angular_velocity_max = 160; pm.particle_flag_rotate_y = true
	if o.has("turb"):
		pm.turbulence_enabled = true; pm.turbulence_noise_strength = o.turb; pm.turbulence_noise_scale = 3.0; pm.turbulence_influence_min = .05; pm.turbulence_influence_max = o.get("infl", .12)
	var c := Curve.new()
	for q in o.get("curve", [[0,0],[.12,1],[.88,1],[1,0]]): c.add_point(Vector2(q[0],q[1]))
	var ct := CurveTexture.new()
	ct.curve = c; pm.scale_curve = ct
	if o.has("ramp"):
		var gr := Gradient.new()
		gr.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
		gr.offsets = PackedFloat32Array([0,.33,.66]); gr.colors = PackedColorArray(o.ramp)
		var gt := GradientTexture1D.new()
		gt.gradient = gr; pm.color_initial_ramp = gt
	g.process_material = pm; g.draw_pass_1 = mesh
	uniq(add(root, g, name, center))
	return g
func plain(col: Color, unshaded: bool, glow := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col; m.vertex_color_use_as_albedo = true; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.roughness = 1.0; m.metallic_specular = 0.0
	if unshaded: m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if col.a < 1: m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if glow > 0: m.emission_enabled = true; m.emission = col; m.emission_energy_multiplier = glow
	return m
func near_fade(m: PrimitiveMesh, a: float, b: float) -> void:
	m.material.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA; m.material.distance_fade_min_distance = a; m.material.distance_fade_max_distance = b
func effects() -> void:
	var r := Node3D.new()
	r.name = "WeatherEffects"; r.set_script(script_of("climate/weather_effects.gd"))
	var drop := box(.007,.42,.007)
	drop.material = plain(Color(.72,.8,.95,.3), true)
	var ra := fall(r, "Rain", 5200, .85, V(0,1.5,-16.2), V(17,9,10), drop, {v=15.0, spread=1.0, curve=[[0,1],[1,1]]})
	ra.transform_align = GPUParticles3D.TRANSFORM_ALIGN_Y_TO_VELOCITY
	var spm := ball(.009,5,3)
	spm.material = plain(Color(.75,.82,.95,.6), true)
	near_fade(drop, 1.5, 5.0)
	fall(r, "Splashes", 170, .3, V(0,.02,-7.0), V(1.75,.005,.85), spm, {dir=V(0,1,0), v=.7, spread=55.0, gravity=V(0,-5,0), curve=[[0,1],[1,.2]]})
	var fl := ball(.016,5,3)
	fl.material = plain(Color(.93,.95,1.0,.98), true)
	near_fade(fl, .5, 1.8)
	fall(r, "Snow", 4200, 3.0, V(0,1.5,-11.2), V(9,5,5), fl, {turb=.6})
	var ff := ball(.035,5,3)
	ff.material = plain(Color(.9,.93,1.0), true)
	fall(r, "SnowFar", 6500, 4.0, V(0,1,-27), V(24,13,13), ff, {turb=.6})
	var lf := QuadMesh.new()
	lf.size = Vector2(.1,.065); lf.material = plain(Color.WHITE, false)
	var tones := [Color("d9772b"),Color("b0432e"),Color("e0a83a")]
	fall(r, "Leaves", 260, 6.0, V(0,1.5,-14.5), V(13,6,8), lf, {turb=2.0, infl=.2, spin=true, ramp=tones})
	fall(r, "LeavesInside", 9, 4.5, V(0,1.5,-5.75), V(.9,.7,.15), lf, {dir=V(0,.05,1), v=.75, spread=22.0, gravity=V(0,-.16,0), turb=1.2, spin=true, ramp=tones})
	var fy := ball(.018,6,4)
	fy.material = plain(Color(2.6,2.9,.7), true)
	fall(r, "Fireflies", 46, 5.0, V(0,.6,-10), V(5.5,2.2,3.2), fy, {v=.12, spread=180.0, turb=1.4, infl=.2, curve=[[0,0],[.2,1],[.35,.15],[.55,1],[.7,.1],[.85,.9],[1,0]]})
	# birds
	var fk: Node = uniq(add(r, Node3D.new(), "Flock", V(4,-6,-62)))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for s in [-1,1]:
		for q in [V(0,0,-.35),V(s*1.0,0,.12),V(0,0,.2)]: st.set_normal(V(0,1,0)); st.add_vertex(q)
	for q in [V(-.1,0,.15),V(.1,0,.15),V(0,0,.5)]: st.set_normal(V(0,1,0)); st.add_vertex(q)
	var bm := st.commit()
	var bmat := ShaderMaterial.new()
	bmat.shader = load("res://climate/bird.gdshader")
	for i in 9:
		var ang := i*.13 + (i%3)*.05
		var n := MeshInstance3D.new()
		n.mesh = bm; n.material_override = bmat; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.extra_cull_margin = 2.0
		add(fk, n, "Bird", V(cos(ang)*(24+i%4*2.2),(i%5)*1.3+.17*i,-sin(ang)*(24+i%4*2.2)), V(0,rad_to_deg(ang)+180,0))
	# what the weather leaves behind
	var li: Node = uniq(add(r, Node3D.new(), "Litter"))
	var rr := RandomNumberGenerator.new()
	rr.seed = 12
	for i in 26:
		var pos := V(rr.randf_range(-1.6,1.6), .012, rr.randf_range(-7.6,-6.0)) if i%3==0 else V(rr.randfn(0,.75), .012, -5.2 + absf(rr.randfn(0,1.0)))
		mi(li, box(.1,.004,.06), ["leaf_orange","leaf_red","leaf_gold"][i%3], pos, V(rr.randf_range(-8,8),rr.randf_range(0,360),rr.randf_range(-8,8)), Vector3.ONE*rr.randf_range(.8,1.2), "Leaf")
	var sd: Node = uniq(add(r, Node3D.new(), "SnowDrift", V(0,0,-5.6)))
	for q in [[0,0,.95,.09,.5],[-.65,.05,.55,.13,.4],[.7,.0,.5,.11,.42],[.25,.35,.4,.05,.35]]: mi(sd, ball(1.0,10,6), "snow", V(q[0],0,q[1]), Vector3.ZERO, V(q[2],q[3],q[4]), "Mound")
	# lightning
	var dl := DirectionalLight3D.new()
	dl.light_color = Color("b9c4ff"); dl.light_energy = 0; dl.shadow_enabled = true; dl.directional_shadow_max_distance = 40; dl.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	uniq(add(r, dl, "FlashLight"))
	var bo := MeshInstance3D.new()
	bo.mesh = ImmediateMesh.new(); bo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; bo.extra_cull_margin = 16000
	var bmt := plain(Color(3.2,3.4,5.0,.99), true)
	bmt.vertex_color_use_as_albedo = false; bmt.disable_fog = true
	bo.material_override = bmt
	uniq(add(r, bo, "Bolt"))
	var th := AudioStreamPlayer.new()
	th.stream = load("res://assets/audio/effects/thunder.ogg"); th.bus = "Ambience"; th.max_polyphony = 3
	uniq(add(r, th, "Thunder"))
	for s in [["RainSound","rain.ogg",4.0],["StormSound","rain_heavy.ogg",3.4],["WindSound","wind_loop.wav",4.0],["BirdSound","birds.ogg",6.0],["CricketSound","crickets.mp3",4.5]]:
		snd(r, s[0], "ambience/" + s[1], "Ambience", V(0,1.8,-7.2), -60.0, s[2])
	save(r, "climate/weather_effects.tscn")

func environment4() -> void:
	var e: Node = load("res://room/environment.tscn").instantiate(PackedScene.GEN_EDIT_STATE_MAIN)
	e.set("village_windows", M["window_light"])
	var env: Environment = e.get_node("WorldEnvironment").environment
	var sm := ShaderMaterial.new()
	sm.shader = load("res://climate/sky.gdshader")
	env.sky.sky_material = sm; env.sky.process_mode = Sky.PROCESS_MODE_REALTIME; env.sky.radiance_size = Sky.RADIANCE_SIZE_256
	e.get_node("Sun").sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	env.fog_mode = Environment.FOG_MODE_DEPTH; env.fog_depth_begin = 9.0; env.fog_depth_end = 230.0; env.fog_depth_curve = .55
	var vi: Node = e.get_node("Landscape/Village")
	if not vi.has_node("Hill"):
		vi.position.y = 15
		var hill := mi(vi, cyl(44,15,30,11), "valley", V(0,-7.5,0), Vector3.ZERO, Vector3.ONE, "Hill")
		hill.cast_shadow = 0; hill.gi_mode = 0
		for w in vi.find_children("Part*", "MeshInstance3D", true, false):
			if w.material_override == M["window_light"] or (w.mesh.surface_get_material(0) == M["window_light"]): w.scale = V(1.7,1.7,1)
	if not e.has_node("Moon"):
		var m := DirectionalLight3D.new()
		m.light_color = Color("a9b8ff"); m.light_energy = .5; m.shadow_enabled = true; m.directional_shadow_max_distance = 70; m.light_angular_distance = .6; m.light_volumetric_fog_energy = 2.5; m.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
		add(e, m, "Moon")
	save(e, "room/environment.tscn")

func player4() -> void:
	var p: Node = load("res://player/player.tscn").instantiate(PackedScene.GEN_EDIT_STATE_MAIN)
	if not p.has_node("StepSound"):
		var rz := AudioStreamRandomizer.new()
		rz.random_pitch = 1.12; rz.random_volume_offset_db = 2.0
		for i in 5: rz.add_stream(i, load("res://assets/audio/" + KEN + "footstep0%d.ogg" % i))
		var a := AudioStreamPlayer3D.new()
		a.stream = rz; a.bus = "Effects"; a.volume_db = -12.0; a.max_polyphony = 2
		uniq(add(p, a, "StepSound", V(0,.1,0)))
	save(p, "player/player.tscn")

func world4() -> void:
	var t: Node = load("res://room/tower_room.tscn").instantiate(PackedScene.GEN_EDIT_STATE_MAIN)
	var w: Node = t.get_node("Window")
	if not w.has_node("Drops"):
		var n := MeshInstance3D.new()
		var q := QuadMesh.new()
		q.size = Vector2(1.5,1.7)
		var m := ShaderMaterial.new()
		m.shader = load("res://room/window_drops.gdshader")
		n.mesh = q; n.material_override = m; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.set_script(script_of("room/window_drops.gd"))
		add(w, n, "Drops", V(0,0,.014))
	var d: Node = t.get_node("Decor")
	for c in d.get_children():
		if str(c.name).begins_with("BookGroupMedium"): c.position = polar(207,5.12); c.rotation_degrees.y = -207
	save(t, "room/tower_room.tscn")
	var mn: Node = load("res://main.tscn").instantiate(PackedScene.GEN_EDIT_STATE_MAIN)
	for k in ["DebugKeys","DebugMenu","WeatherEffects"]:
		if mn.has_node(k): mn.get_node(k).free()
	var we: Node = load("res://climate/weather_effects.tscn").instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	add(mn, we, "WeatherEffects")
	mn.move_child(we, 1)
	var dm: Node = load("res://debug/debug_menu.tscn").instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	add(mn, dm, "DebugMenu")
	dm.set("player", mn.get_node("Player")); dm.set("tricks", mn.get_node("Player/Head/Camera/Mouth")); dm.set("weather_effects", we)
	save(mn, "main.tscn")

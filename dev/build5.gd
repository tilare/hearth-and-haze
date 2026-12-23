extends "build4.gd"
# Stage 5: hands made of continuous shapes, the Grimoire, HUD note, pause menu without the sober button.
const FELL := "res://assets/fonts/im_fell_english/"
const PW := .18
const PH := .25

func _initialize() -> void:
	for f in DirAccess.get_files_at("res://materials"):
		if f.ends_with(".tres"):
			M[f.get_basename()] = load("res://materials/" + f)
	var only := OS.get_cmdline_user_args()
	for step in ["items","page_theme","p_grimoire","ui5","player5"]:
		if only.is_empty() or step in only: call(step)
	print("BUILD5 DONE")
	quit()

# ---------- hands: tubes swept along smooth curves, with rounded ends
func spline(p: Array, t: float) -> Variant:
	var n := p.size()-1
	var i := mini(int(t*n), n-1)
	var f := t*n - i
	var a = p[maxi(i-1,0)]; var b = p[i]; var c = p[i+1]; var d = p[mini(i+2,n)]
	return (b*2.0 + (c-a)*f + (a*2.0-b*5.0+c*4.0-d)*f*f + (b*3.0-a-c*3.0+d)*f*f*f)*.5
## radii are (across, thick): across is the direction of `side`.
func loft(s: Sculpt, pts: Array, radii: Array, side: Vector3, nu := 12, sides := 8) -> void:
	var length := 0.0
	for i in pts.size()-1: length += (pts[i+1]-pts[i]).length()
	var at := func(u): return spline(pts, clampf(u,0,1))
	var f := func(u, v):
		var q: Vector3 = (at.call(u+.02) - at.call(u-.02)).normalized()
		var y := q.cross(side).normalized(); var x := y.cross(q).normalized()
		var r: Vector2 = spline(radii, u)
		var cap := minf(.45, r.y/length*1.1)
		var e := minf(u, 1.0-u)/cap
		var k := sqrt(1.0 - pow(1.0-minf(e,1.0),2.0)) if e < 1.0 else 1.0
		return [at.call(u) + (x*cos(v*TAU+.4)*r.x + y*sin(v*TAU+.4)*r.y)*k, Color.BLACK]
	# Rings sit closer together near the ends, so the tips are round.
	var ease_u := func(u): return u - sin(u*TAU)/TAU*.55
	s.grid(nu, sides, func(u,v): return f.call(ease_u.call(u), v), func(u,_v): return at.call(ease_u.call(u)))
func RR(a: float, b := -1.0) -> Vector2: return Vector2(a, b if b > 0 else a)
func skin(h: Node, build: Callable, name := "Skin") -> void:
	var s := Sculpt.new()
	build.call(s)
	s.st.generate_normals(); s.st.index()
	mi(h, s.st.commit(), "skin", Vector3.ZERO, Vector3.ZERO, Vector3.ONE, name)
func sleeve(h: Node, wrist: Vector3, dir: Vector3, k := 1.0) -> void:
	var a := dir.normalized()
	for c in [[cyl(.044*k,.024*k,.041*k,10),"amber",.030*k,"Cuff"],[cyl(.085*k,.36*k,.041*k,10),"plum",.215*k,"Sleeve"]]:
		var n := mi(h, c[0], c[1], wrist + a*c[2], Vector3.ZERO, Vector3.ONE, c[3])
		n.basis = Basis(Quaternion(Vector3.DOWN, a))
	for c in h.get_children(): c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

## Thumb and index finger pinch the filter at the origin; the rest curl beside them.
func pinch(root: Node) -> void:
	var h: Node = add(root, Node3D.new(), "Hand")
	var z := V(0,0,1)
	skin(h, func(s):
		# palm, from the knuckles to the wrist
		loft(s, [V(.050,.000,-.022),V(.070,-.003,-.020),V(.096,-.014,-.013),V(.122,-.031,-.003),V(.146,-.049,.008)], [RR(.028,.017),RR(.035,.0215),RR(.034,.0225),RR(.025,.0195),RR(.021,.0175)], z, 14, 10)
		# index and thumb lie close together and meet on the filter
		loft(s, [V(.072,.008,.004),V(.048,.0175,.003),V(.024,.0165,-.004),V(.0005,.0098,-.012)], [RR(.0118),RR(.0112),RR(.0098),RR(.0076)], z)
		loft(s, [V(.100,-.024,.014),V(.074,-.021,.017),V(.047,-.0165,.013),V(.022,-.0145,.001),V(-.001,-.0098,-.0105)], [RR(.0150),RR(.0145),RR(.0118),RR(.0102),RR(.0078)], z, 14)
		# the other three are tucked in behind
		for q in [[-.0165,1.0,.004],[-.0355,.95,.000],[-.052,.84,-.005]]:
			var zz: float = q[0]; var k: float = q[1]; var d: float = q[2]
			loft(s, [V(.070,.008+d,zz),V(.044,.019*k+d,zz-.002),V(.022+(1-k)*.05,.008+d,zz-.005),V(.025+(1-k)*.05,-.011+d,zz-.004),V(.046,-.017+d,zz)], [RR(.0112*k),RR(.0112*k),RR(.0104*k),RR(.0098*k),RR(.0086*k)], z, 16))
	sleeve(h, V(.136,-.042,.004), V(.70,-.56,.36), .95)

## Four fingers wrapped around something upright at the hand's left side.
func hand(root: Node, pos: Vector3, rot: Vector3, arm: Vector3, thumb := true) -> void:
	var h: Node = add(root, Node3D.new(), "Hand", pos, rot)
	var up := V(0,1,0)
	var a := arm.normalized()
	skin(h, func(s):
		var w := V(.032,-.012,.050)
		loft(s, [V(.026,.000,-.034),V(.036,.000,-.008),V(.036,-.003,.022),w,w+a*.05,w+a*.09], [RR(.040,.012),RR(.044,.017),RR(.040,.021),RR(.030,.021),RR(.024,.021),RR(.024,.021)], up, 16, 10)
		for i in 4:
			var y := -.0335+i*.0222; var k: float = [.90,.98,1.0,.94][i]
			loft(s, [V(.037,y,-.022),V(.026,y,-.052*k),V(.000,y,-.056*k),V(-.021,y,-.038*k),V(-.020,y-.001,-.012)], [RR(.0122*k),RR(.0122*k),RR(.0118*k),RR(.0110*k),RR(.0092*k)], up, 14)
		if thumb:
			loft(s, [V(.040,.022,.030),V(.034,.044,.016),V(.014,.053,-.002),V(-.012,.052,-.012)], [RR(.0140),RR(.0125),RR(.0110),RR(.0092)], up, 14))
	sleeve(h, V(.032,-.012,.050) + a*.055, a, 1.25)

# ---------- the Grimoire
func page_theme() -> void:
	var t := Theme.new()
	var reg: Font = load(FELL + "IMFellEnglish-Regular.ttf"); var ita: Font = load(FELL + "IMFellEnglish-Italic.ttf"); var cap: Font = load(FELL + "IMFellEnglishSC-Regular.ttf")
	var ink := Color("33202b")
	for v in [["PageText",reg,54,Color.WHITE],["PageRiddle",ita,52,Color.WHITE],["PageTitle",cap,64,Color.WHITE],["PageHeading",cap,96,Color("5b2f56")],["PageNumber",ita,40,Color("7a5a4c")]]:
		t.set_type_variation(v[0], "Label"); t.set_font("font", v[0], v[1]); t.set_font_size("font_size", v[0], v[2]); t.set_color("font_color", v[0], v[3]); t.set_constant("line_spacing", v[0], 0)
	t.set_font("normal_font", "RichTextLabel", reg); t.set_font("italics_font", "RichTextLabel", ita)
	for k in ["normal_font_size","italics_font_size"]: t.set_font_size(k, "RichTextLabel", 46)
	t.set_color("default_color", "RichTextLabel", ink)
	ResourceSaver.save(t, "res://grimoire/page_theme.tres")

func page_view() -> void:
	var v := SubViewport.new()
	v.name = "PageView"; v.set_script(script_of("grimoire/page_view.gd"))
	v.size = Vector2i(1024,1422); v.transparent_bg = true; v.disable_3d = true; v.gui_disable_input = true; v.render_target_update_mode = SubViewport.UPDATE_DISABLED
	var m: MarginContainer = add(v, MarginContainer.new(), "Page")
	anchor(m, [0,0,1,1]); m.theme = load("res://grimoire/page_theme.tres")
	for k in [["left",124],["right",124],["top",104],["bottom",150]]: m.add_theme_constant_override("margin_" + k[0], k[1])
	var b: VBoxContainer = add(m, VBoxContainer.new(), "Rows")
	b.alignment = BoxContainer.ALIGNMENT_CENTER; b.add_theme_constant_override("separation", 20)
	var label := func(name: String, kind: String, centered: bool) -> void:
		var l := Label.new()
		l.theme_type_variation = kind; l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
		if centered: l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		uniq(add(b, l, name))
	label.call("Heading", "PageHeading", true)
	var e := Control.new()
	e.set_script(script_of("grimoire/section_emblem.gd")); e.custom_minimum_size = Vector2(300,280)
	uniq(add(b, e, "Emblem"))
	var r := RichTextLabel.new()
	r.bbcode_enabled = true; r.fit_content = true; r.scroll_active = false; r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	uniq(add(b, r, "Body"))
	label.call("Title1", "PageTitle", true); label.call("Text1", "PageText", false)
	var d: Label
	label.call("Divider", "PageHeading", true)
	d = b.get_node("Divider"); d.text = "~"; d.modulate = Color(1,1,1,.6)
	label.call("Title2", "PageTitle", true); label.call("Text2", "PageText", false)
	var n := Label.new()
	n.theme_type_variation = "PageNumber"; n.theme = m.theme; n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	uniq(add(v, n, "Number")); anchor(n, [0,.905,1,.955])
	save(v, "grimoire/page_view.tscn")

func page_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 28
	for i in n:
		for q in [[i,.5],[i+1,.5],[i+1,-.5],[i,.5],[i+1,-.5],[i,-.5]]:
			st.set_normal(V(0,0,1)); st.add_vertex(V(float(q[0])/n, q[1], 0))
	st.index()
	var m := st.commit()
	m.custom_aabb = AABB(V(-.25,-.2,-.05), V(.5,.4,.3))
	return m

func p_grimoire() -> void:
	page_view()
	var g := Node3D.new()
	g.name = "Grimoire"; g.set_script(script_of("grimoire/grimoire.gd"))
	var b: Node = uniq(add(g, Node3D.new(), "Book", V(0,-.010,-.222), V(-9,0,0)))
	var pm := page_mesh()
	var page := func(parent: Node, name: String, turn: float, lift: float) -> void:
		var m := ShaderMaterial.new()
		m.shader = load("res://grimoire/page.gdshader"); m.set_shader_parameter("page_size", Vector2(PW,PH)); m.set_shader_parameter("turn", turn); m.set_shader_parameter("lift", lift); m.set_shader_parameter("glow", .24)
		var n := MeshInstance3D.new()
		n.mesh = pm; n.material_override = m; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		uniq(add(parent, n, name))
	for side in [-1,1]:
		var half: Node = add(b, Node3D.new(), "LeftHalf" if side < 0 else "RightHalf")
		if side < 0: uniq(half)
		# cover: leather board, brass corners, and on the front an emblem
		mi(half, box(PW+.008,PH+.016,.005), "plum_dark", V(side*(PW+.008)/2,0,-.0225), Vector3.ZERO, Vector3.ONE, "Cover")
		for y in [-1,1]: mi(half, box(.03,.03,.0075), "brass", V(side*(PW-.004),y*(PH/2-.004),-.0226), Vector3.ZERO, Vector3.ONE, "Corner")
		var st: Node = uniq(add(half, Node3D.new(), "LeftStack" if side < 0 else "RightStack", V(0,0,0)))
		mi(st, box(PW-.001,PH-.002,.019), "cream", V(side*PW/2,0,-.0102), Vector3.ZERO, Vector3.ONE, "Pages")
		page.call(half, "LeftPage" if side < 0 else "RightPage", 1.0 if side < 0 else 0.0, .0004)
		if side < 0:
			for q in [[.052,.044],[.030,.024]]: mi(half, torus(q[1],q[0],20), "brass", V(-PW/2,0,-.0255), V(90,0,0), V(1,.25,1), "Seal")
			for i in 6: mi(half, box(.004,.022,.002), "brass", V(-PW/2+sin(i*TAU/6)*.036,cos(i*TAU/6)*.036,-.0258), V(0,0,-i*60), Vector3.ONE, "Ray")
			mi(half, ball(.011,8,5), "teal_glow", V(-PW/2,0,-.0255), Vector3.ZERO, V(1,1,.5), "Gem")
	var sp: Node = uniq(add(b, Node3D.new(), "Spine"))
	mi(sp, box(.030,PH+.016,.006), "plum_dark", V(0,0,-.0225), Vector3.ZERO, Vector3.ONE, "Back")
	for y in [-.08,0,.08]: mi(sp, box(.033,.008,.008), "brass", V(0,y,-.0228), Vector3.ZERO, Vector3.ONE, "Band")
	page.call(b, "Leaf", 0.0, .0012)
	b.get_node("Leaf").material_override.set_shader_parameter("bulge", .012)
	mi(b, box(.008,.05,.0012), "amber", V(.004,-.148,-.004), V(0,0,3), Vector3.ONE, "Ribbon")
	# hands: thumbs over the lower corners, palms behind
	for side in [-1,1]:
		var par: Node = b.get_node("LeftHalf" if side < 0 else "RightHalf")
		var h: Node = add(par, Node3D.new(), "Hand")
		var k: float = side
		skin(h, func(s):
			loft(s, [V(k*.150,-.075,-.040),V(k*.180,-.095,-.040),V(k*.202,-.122,-.032),V(k*.216,-.152,-.022),V(k*.226,-.180,-.014)], [RR(.030,.011),RR(.033,.014),RR(.030,.016),RR(.021,.016),RR(.019,.016)], V(k*.7,.7,0), 14, 10)
			loft(s, [V(k*.206,-.128,-.022),V(k*.207,-.104,.000),V(k*.193,-.079,.012),V(k*.170,-.062,.0125)], [RR(.0125),RR(.0115),RR(.0100),RR(.0080)], V(0,0,1), 14)
			for i in 3: loft(s, [V(k*.150,-.062+i*.021,-.036),V(k*.178,-.058+i*.021,-.038),V(k*.1935,-.056+i*.021,-.030)], [RR(.0085),RR(.0088),RR(.0078)], V(0,1,0), 10))
		sleeve(h, V(k*.221,-.168,-.018), V(k*.30,-.85,.22), .80)
	for i in 4:
		var v: Node = load("res://grimoire/page_view.tscn").instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
		uniq(add(g, v, "View%d" % (i+1)))
	for q in [["OpenSound",KEN+"book_open.ogg",0.0],["CloseSound",KEN+"book_close.ogg",-13.0],["TurnSound",KEN+"book_flip2.ogg",-8.0],["QuillSound","effects/quill.wav",-12.0]]:
		var a := AudioStreamPlayer.new()
		a.stream = load("res://assets/audio/" + q[1]); a.bus = "Effects"; a.volume_db = q[2]
		uniq(add(g, a, q[0]))
	save(g, "grimoire/grimoire.tscn")

func ui5() -> void:
	var p: Node = load("res://ui/pause_menu.tscn").instantiate(PackedScene.GEN_EDIT_STATE_MAIN)
	var so := p.find_child("Sober", true, false)
	if so: so.free()
	save(p, "ui/pause_menu.tscn")
	var h: Node = load("res://ui/hud.tscn").instantiate(PackedScene.GEN_EDIT_STATE_MAIN)
	if not h.has_node("Note"):
		var l := lab(h, "Note", 22)
		l.text = "The Grimoire is writing something down     [G]"
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		anchor(l, [.5,.03,.98,.08])
		var a := AudioStreamPlayer.new()
		a.stream = load("res://assets/audio/effects/quill_note.wav"); a.bus = "Effects"; a.volume_db = -14.0
		uniq(add(h, a, "NoteSound"))
	save(h, "ui/hud.tscn")

func player5() -> void:
	var p: Node = load("res://player/player.tscn").instantiate(PackedScene.GEN_EDIT_STATE_MAIN)
	var c: Node = p.get_node("Head/Camera")
	if c.has_node("Grimoire"): c.get_node("Grimoire").free()
	var g: Node = load("res://grimoire/grimoire.tscn").instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	add(c, g, "Grimoire")
	g.set("player", p)
	save(p, "player/player.tscn")

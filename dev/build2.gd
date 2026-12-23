extends "build.gd"
# Stage 2: replaces four props, the pause menu, and edits the tower room and main scene.

func _initialize() -> void:
	for f in DirAccess.get_files_at("res://materials"):
		if f.ends_with(".tres"):
			M[f.get_basename()] = load("res://materials/" + f)
	mat("spell", "bafff2", 1.0, 0.0, "5ffbe6", 9.0)
	buses(); records(); p_fireplace(); p_armchair(); p_hammock(); p_record_player(); ui2(); room2()
	print("BUILD2 DONE")
	quit()

func buses() -> void:
	for b in ["Music", "Ambience", "Effects", "Voices"]:
		if AudioServer.get_bus_index(b) == -1:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, b)
			AudioServer.set_bus_send(AudioServer.bus_count - 1, "Master")
	for i in AudioServer.bus_count:
		AudioServer.set_bus_volume_db(i, 0.0)
	ResourceSaver.save(AudioServer.generate_bus_layout(), "res://default_bus_layout.tres")

func records() -> void:
	for r in [["the_lute_of_least_resistance","The Lute of Least Resistance","medieval lo-fi","Beats to do nothing whatsoever to.","d9943f"],
			["moss_listening","Moss, Listening","ambient mystical","Forty years in the making. It is mostly moss.","5e8c57"],
			["tavern_after_everyone_left","Tavern, After Everyone Left","medieval lo-fi","Recorded live, in the sense that the bard was alive.","b6403c"],
			["the_tower_dreams_of_being_a_tree","The Tower Dreams of Being a Tree","ambient mystical","The tower asks that you not bring this up.","7d6cff"]]:
		var d: Resource = load("res://records/record_data.gd").new()
		d.title = r[1]; d.style = r[2]; d.remark = r[3]; d.label_color = Color(r[4])
		d.stream = load("res://assets/audio/music/%s.wav" % r[0])
		ResourceSaver.save(d, "res://records/%s.tres" % r[0])

func uniq(n: Node) -> Node:
	n.unique_name_in_owner = true
	return n
func start(name: String, script: String) -> Array:
	var root := Node3D.new()
	root.name = name
	root.set_script(script_of(script))
	return [root, add(root, Node3D.new(), "Visual")]
func solids(root: Node, list: Array) -> void:
	var b: StaticBody3D = add(root, StaticBody3D.new(), "Body")
	b.collision_mask = 0
	for s in list:
		shape(b, s[0], s[1])
func area(root: Node, name: String, id: String, prompt: String, size: Vector3, pos: Vector3) -> Area3D:
	var a := Area3D.new()
	a.set_script(script_of("interaction/interactable.gd"))
	a.set("id", StringName(id)); a.set("prompt", prompt)
	a.collision_layer = 2; a.collision_mask = 0; a.monitoring = false
	add(root, a, name)
	shape(a, size, pos)
	return a
func sound(root: Node, name: String, file: String, bus: String, pos: Vector3, db := 0.0, unit := 4.0) -> void:
	var a := AudioStreamPlayer3D.new()
	if file != "":
		a.stream = load("res://assets/audio/%s.wav" % file)
	a.bus = bus; a.volume_db = db; a.unit_size = unit
	uniq(add(root, a, name, pos))
func parts(parent: Node, name: String, pos: Vector3, o: Dictionary) -> GPUParticles3D:
	var g := GPUParticles3D.new()
	g.amount = o.amount; g.lifetime = o.life; g.one_shot = o.get("once", false); g.explosiveness = o.get("explode", 0.0)
	g.emitting = not g.one_shot
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.visibility_aabb = AABB(V(-2,-1,-2), V(4,5,4))
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE; pm.emission_sphere_radius = o.get("radius", .1)
	pm.direction = o.get("dir", V(0,1,0)); pm.spread = o.get("spread", 25.0); pm.gravity = o.get("gravity", V(0,.4,0))
	pm.initial_velocity_min = o.v[0]; pm.initial_velocity_max = o.v[1]; pm.damping_min = o.get("damp", 0.0); pm.damping_max = pm.damping_min
	pm.scale_min = o.get("smin", .6); pm.scale_max = o.get("smax", 1.2)
	pm.angle_min = 0; pm.angle_max = 360
	if o.has("turb"):
		pm.turbulence_enabled = true; pm.turbulence_noise_strength = o.turb; pm.turbulence_noise_scale = 1.6
	var c := Curve.new()
	for p in o.get("curve", [[0,1],[1,0]]):
		c.add_point(Vector2(p[0], p[1]))
	var ct := CurveTexture.new()
	ct.curve = c
	pm.scale_curve = ct
	var gr := Gradient.new()
	gr.offsets = PackedFloat32Array([0.0, 1.0]); gr.colors = PackedColorArray(o.colors)
	var gt := GradientTexture1D.new()
	gt.gradient = gr; gt.use_hdr = true
	pm.color_ramp = gt
	g.process_material = pm
	var mesh := ball(o.size, 6, 3)
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	if o.get("glow", true):
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if o.get("alpha", false):
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mesh.material = m
	g.draw_pass_1 = mesh
	uniq(add(parent, g, name, pos))
	return g

func p_fireplace() -> void:
	var a := start("Fireplace", "props/fireplace.gd")
	var root: Node = a[0]
	var v: Node = a[1]
	fireplace_static(v)
	for c in v.get_children():
		if c is MeshInstance3D and c.material_override == M["ember"]:
			c.material_override = M["ember"].duplicate()
			c.name = "Embers"
			uniq(c)
	var fm := ShaderMaterial.new()
	fm.shader = load("res://materials/flame.gdshader")
	fm.set_shader_parameter("magic", 0.0)
	var f: Node = uniq(add(v, Node3D.new(), "Flames", V(0,.14,-.43)))
	for p in [[0,0,.17,.78],[-.21,.05,.12,.5],[.21,-.04,.13,.56],[.09,.12,.1,.38],[-.1,-.1,.11,.6],[.3,.08,.07,.3],[-.31,-.06,.07,.32]]:
		var cone := cyl(p[2], 1.0, 0.0, 6)
		cone.rings = 6
		var n := MeshInstance3D.new()
		n.mesh = cone; n.material_override = fm; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add(f, n, "Flame", V(p[0], p[3]*.5, p[1]))
		n.scale = V(1, p[3], 1)
	uniq(light(v, "FireLight", V(0,.7,.12), "ffa062", 4.6, 9.5, true, .25))
	parts(v, "Sparks", V(0,.45,-.43), {amount=14, life=2.2, radius=.22, v=[.3,.8], spread=18.0, gravity=V(0,.5,0), turb=.5, size=.008, colors=[Color(4,2.0,.6),Color(2.5,.4,.1)]})
	parts(v, "Burst", V(0,.35,-.35), {amount=60, life=1.4, once=true, explode=.95, radius=.12, v=[.8,2.4], spread=70.0, gravity=V(0,-1.6,0), damp=.8, size=.014, colors=[Color(1.2,4,3.4),Color(3.5,1.2,.3)]})
	parts(v, "Smoke", V(0,.4,-.4), {amount=16, life=3.0, once=true, explode=.75, radius=.15, v=[.25,.6], spread=20.0, gravity=V(0,.18,0), damp=.15, turb=.3, size=.11, glow=false, alpha=true, curve=[[0,.3],[.35,1],[1,1.5]], colors=[Color(.62,.58,.66,.6),Color(.5,.46,.6,0)]})
	var s: Node = uniq(add(v, Node3D.new(), "Spell"))
	mi(s, ball(.035, 7, 4), "spell", Vector3.ZERO).cast_shadow = 0
	light(s, "SpellLight", Vector3.ZERO, "5fe8d8", 1.6, 3.0, false)
	var t := Trail3D.new()
	t.lifetime = .4; t.width = .07; t.min_section_length = .025; t.material_mode = LineBase3D.MATERIAL_MODE_ADD; t.color = Color(.6, 2.4, 2.1)
	var wc := Curve.new()
	wc.add_point(Vector2(0,1)); wc.add_point(Vector2(1,0))
	t.width_curve = wc
	uniq(add(s, t, "SpellTrail"))
	solids(root, [[V(.5,1.4,.9),V(-1.0,.7,-.45)],[V(.5,1.4,.9),V(1.0,.7,-.45)],[V(2.7,.24,1.0),V(0,1.48,-.42)],[V(1.9,2.8,.7),V(0,3,-.5)],[V(1.6,1.4,.2),V(0,.7,-.85)],[V(1.6,.3,.7),V(0,.15,-.4)]])
	area(root, "Interactable", "fireplace", "Snuff the fire", V(2.75,1.65,.75), V(0,.82,-.25))
	sound(root, "Crackle", "ambience/fire_loop", "Ambience", V(0,.5,-.2), -4.0, 3.0)
	sound(root, "IgniteSound", "effects/fire_ignite", "Effects", V(0,.5,0))
	sound(root, "SnuffSound", "effects/fire_snuff", "Effects", V(0,.5,0))
	save(root, "props/fireplace.tscn")

# The stage 1 fireplace without its flames and light.
func fireplace_static(v: Node) -> void:
	for s in [-1,1]:
		for i in 4:
			mi(v, box(.5 + (i%2)*.06,.34,.88+(i%2)*.05), "stone_dark" if i%2 else "stone", V(1.0*s,.17+i*.345,-.45))
	mi(v, box(1.6,1.4,.12), "ink", V(0,.7,-.86)); mi(v, box(1.5,.08,.75), "stone_dark", V(0,.04,-.45))
	mi(v, box(2.7,.2,1.02), "wood_dark", V(0,1.48,-.42)); mi(v, box(2.1,1.2,.74), "stone", V(0,2.18,-.5)); mi(v, box(1.7,1.7,.62), "stone_dark", V(0,3.6,-.54))
	mi(v, box(2.4,.06,.5), "stone_light", V(0,.03,.24))
	for r in [[-.12,.16,-.36,8],[.14,.16,-.5,-14],[0,.3,-.43,30]]:
		mi(v, cyl(.085,.85,.075,7), "wood_dark", V(r[0],r[1],r[2]), V(0,r[3],90))
	mi(v, cyl(.4,.06,.3), "ember", V(0,.1,-.43))
	for i in 3:
		mi(v, box(.1,.2+.05*i,.16), ["plum","amber","leaf"][i], V(-.95+i*.115,1.68+.025*i,-.42))
	mi(v, cyl(.05,.2,.05,7), "wax", V(.9,1.68,-.4)); mi(v, cyl(.022,.08,0,5), "flame_core", V(.9,1.82,-.4))

func seat(root: Node, eye_parent: Node, eye_pos: Vector3, eye_yaw: float, exit_pos: Vector3, inter: Node, limit: float, pitch: float) -> void:
	var s: Node = Node3D.new()
	s.set_script(script_of("interaction/seat.gd"))
	add(root, s, "Seat")
	s.set("eye", add(eye_parent, Marker3D.new(), "Eye", eye_pos, V(0,eye_yaw,0)))
	s.set("exit", add(root, Marker3D.new(), "Exit", exit_pos))
	s.set("interactable", inter)
	s.set("yaw_limit", deg_to_rad(limit)); s.set("rest_pitch", deg_to_rad(pitch))

func p_armchair() -> void:
	var a := start("Armchair", "props/armchair.gd")
	var root: Node = a[0]
	var v: Node = a[1]
	mi(v, box(.95,.28,.85), "plum_dark", V(0,.21,0))
	var c: Node = uniq(add(v, Node3D.new(), "Cushion", V(0,.34,.05)))
	mi(c, box(.68,.16,.7), "plum", V(0,.08,0))
	mi(v, box(.86,.85,.2), "plum", V(0,.78,-.38), V(-8,0,0)); mi(v, box(.6,.22,.24), "plum", V(0,1.13,-.42), V(-8,0,0))
	for s in [-1,1]:
		mi(v, box(.19,.44,.8), "plum", V(.45*s,.42,.02)); mi(v, cyl(.115,.82), "plum_dark", V(.45*s,.65,.02), V(90,0,0))
		for z in [-.33,.33]:
			mi(v, cyl(.04,.12,.055,6), "wood_dark", V(.38*s,.06,z))
	mi(v, box(.34,.34,.12), "amber", V(.14,.67,-.2), V(-20,0,14))
	solids(root, [[V(.95,.42,.9),V(0,.21,0)],[V(.95,1.15,.22),V(0,.6,-.4)],[V(.18,.68,.8),V(-.45,.34,.02)],[V(.18,.68,.8),V(.45,.34,.02)]])
	var i := area(root, "Interactable", "armchair", "Sit in the armchair", V(1.14,1.24,1.06), V(0,.61,-.02))
	seat(root, root, V(0,1.18,.04), 180, V(0,.02,.95), i, 115, -7)
	sound(root, "SitSound", "effects/armchair_sit", "Effects", V(0,.5,0))
	save(root, "props/armchair.tscn")

func p_hammock() -> void:
	var a := start("Hammock", "props/hammock.gd")
	var root: Node = a[0]
	var v: Node = a[1]
	var sl: Node = uniq(add(v, Node3D.new(), "Sling", V(0,1.35,0)))
	for s in [-1,1]:
		mi(v, box(.12,.1,1.1), "wood_dark", V(1.3*s,.05,0))
		for z in [-.42,.42]:
			mi(v, cyl(.055,1.4,.045,6), "wood", V(1.3*s,.75,z), Vector3.ZERO, Vector3.ONE, "Post")
			beam(sl, V(1.0*s,-.36,z*.5), V(1.29*s,0,z*.95), .025, "cream", "Rope")
	mi(v, box(2.6,.08,.1), "wood_dark", V(0,.05,0))
	for i in 9:
		var x := -1.0 + i * .25
		mi(sl, box(.29,.045,.78 - absf(x) * .3), "lilac" if i % 2 else "plum", V(x,-.8 + x*x*.44,0), V(0,0,rad_to_deg(atan(.88 * x))), Vector3.ONE, "Slat")
	mi(sl, box(.34,.13,.5), "cream", V(.72,-.49,0), V(0,0,32), Vector3.ONE, "Pillow")
	solids(root, [[V(2.0,.3,.7),V(0,.62,0)],[V(.14,1.5,1.0),V(-1.3,.75,0)],[V(.14,1.5,1.0),V(1.3,.75,0)]])
	var i := area(root, "Interactable", "hammock", "Lie in the hammock", V(2.1,.55,.8), V(0,.66,0))
	seat(root, sl, V(.6,-.26,0), 90, V(0,.02,.8), i, 150, 5)
	sound(root, "Creak", "effects/hammock_creak", "Effects", V(0,1.3,0), -5.0)
	save(root, "props/hammock.tscn")

func p_record_player() -> void:
	var a := start("RecordPlayer", "props/record_player.gd")
	var root: Node = a[0]
	var v: Node = a[1]
	var list: Array[RecordData] = []
	for n in ["the_lute_of_least_resistance","moss_listening","tavern_after_everyone_left","the_tower_dreams_of_being_a_tree"]:
		list.append(load("res://records/%s.tres" % n))
	root.set("records", list)
	mi(v, box(1.0,.07,.5), "wood", V(0,.765,0))
	for p in [[V(.94,.05,.44),V(0,.05,0)],[V(.94,.7,.05),V(0,.38,-.2)],[V(.05,.7,.44),V(-.45,.38,0)],[V(.05,.7,.44),V(.45,.38,0)],[V(.05,.7,.4),V(.1,.38,0)]]:
		mi(v, box(p[0].x,p[0].y,p[0].z), "wood_dark", p[1])
	for i in 11:
		mi(v, box(.024,.34,.34), ["plum","amber","cream","leaf","red_cap","lilac"][i%6], V(-.39+i*.043,.25,.0), V(0,0,-5), Vector3.ONE, "Sleeve")
	for i in 3:
		mi(v, box(.26,.05,.3), ["leather","leaf","plum"][i], V(.27,.1+i*.052,.0), V(0,i*9-8,0), Vector3.ONE, "Book")
	mi(v, box(.42,.14,.38), "wood_light", V(.18,.87,0)); mi(v, cyl(.15,.012,-1,14), "brass", V(.18,.944,0))
	var d: Node = uniq(add(v, Node3D.new(), "Disc", V(.18,.957,0)))
	mi(d, cyl(.165,.012,-1,14), "ink", Vector3.ZERO)
	var lb := mi(d, cyl(.055,.016,-1,8), "amber", Vector3.ZERO, Vector3.ZERO, Vector3.ONE, "Label")
	lb.material_override = M["amber"].duplicate()
	uniq(lb)
	mi(d, box(.012,.018,.03), "cream", V(.035,0,0), Vector3.ZERO, Vector3.ONE, "LabelMark")
	mi(v, cyl(.018,.05,-1,6), "brass", V(.35,.965,-.13))
	var arm: Node = uniq(add(v, Node3D.new(), "Arm", V(.35,.988,-.13)))
	mi(arm, box(.014,.014,.21), "brass", V(0,0,.105)); mi(arm, box(.024,.022,.035), "iron", V(0,-.006,.21))
	var h: Node = uniq(add(v, Node3D.new(), "Horn", V(-.04,.94,-.12)))
	beam(h, V(0,0,0), V(0,.36,-.02), .035, "brass", "HornNeck"); mi(h, cyl(.03,.38,.22,9), "brass", V(0,.47,.13), V(62,0,0), Vector3.ONE, "HornBell"); mi(h, cyl(.02,.02,.15,9), "ink", V(0,.555,.29), V(62,0,0), Vector3.ONE, "HornMouth")
	parts(v, "Sparkle", V(.18,1.12,0), {amount=36, life=1.3, once=true, explode=.6, radius=.16, v=[.05,.35], spread=180.0, gravity=V(0,.15,0), turb=.3, size=.009, colors=[Color(1.4,4,3.6),Color(2,1.4,4)]})
	solids(root, [[V(1.0,.8,.5),V(0,.4,0)]])
	area(root, "Interactable", "record_player", "Play the record", V(1.06,.86,.6), V(0,1.22,0))
	area(root, "Crate", "record_shelf", "Pick another record", V(1.06,.78,.6), V(0,.395,0))
	sound(root, "Music", "", "Music", V(0,1.45,.2), 0.0, 5.0)
	sound(root, "Needle", "effects/needle_drop", "Effects", V(.18,1,0), -4.0)
	sound(root, "SwapSound", "effects/record_swap", "Effects", V(.18,1.1,0), -2.0)
	save(root, "props/record_player.tscn")

func ui2() -> void:
	var p := CanvasLayer.new()
	p.name = "PauseMenu"; p.layer = 10; p.process_mode = Node.PROCESS_MODE_ALWAYS
	p.set_script(script_of("ui/pause_menu.gd"))
	var dim: ColorRect = add(p, ColorRect.new(), "Dim")
	dim.color = Color(.09,.05,.13,.62)
	anchor(dim,[0,0,1,1])
	var ce: CenterContainer = add(p, CenterContainer.new(), "Center")
	anchor(ce,[0,0,1,1])
	var vb: VBoxContainer = add(ce, VBoxContainer.new(), "Menu")
	vb.custom_minimum_size = Vector2(560,0)
	vb.add_theme_constant_override("separation", 14)
	lab(vb,"Title",44,false).text = "Chilling, Paused"
	var bt := func(n, name, text):
		n.add_theme_font_size_override("font_size", 24)
		if text != "":
			n.text = text
		uniq(add(vb, n, name))
	bt.call(Button.new(), "Resume", "Resume")
	for s in [["Sensitivity","Mouse sensitivity",.2,3.0],["Music","Music",0,1.0],["Ambience","Ambience",0,1.0],["Effects","Effects",0,1.0],["Voices","Voices",0,1.0]]:
		var row: HBoxContainer = add(vb, HBoxContainer.new(), s[0] + "Row")
		var l := lab(row, "Label", 24, false)
		l.text = s[1]; l.custom_minimum_size = Vector2(240,0); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		var sl := HSlider.new()
		sl.min_value = s[2]; sl.max_value = s[3]; sl.step = .05
		sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL; sl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		uniq(add(row, sl, s[0]))
	bt.call(CheckButton.new(), "HeadBob", "Head bob")
	var o := OptionButton.new()
	o.add_item("Quality: High"); o.add_item("Quality: Max Beauty")
	bt.call(o, "Quality", "")
	bt.call(Button.new(), "Quit", "Quit")
	save(p, "ui/pause_menu.tscn")

func room2() -> void:
	var t: Node = load("res://room/tower_room.tscn").instantiate(PackedScene.GEN_EDIT_STATE_MAIN)
	t.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	if not t.has_node("Window/Frost"):
		var f := MeshInstance3D.new()
		var q := QuadMesh.new()
		q.size = Vector2(1.5,1.7)
		f.mesh = q
		var m := ShaderMaterial.new()
		m.shader = load("res://materials/frost.gdshader")
		f.material_override = m
		f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		f.set_script(script_of("room/window_frost.gd"))
		add(t.get_node("Window"), f, "Frost", V(0,0,.02))
	save(t, "room/tower_room.tscn")
	var p: Node = load("res://player/player.tscn").instantiate(PackedScene.GEN_EDIT_STATE_MAIN)
	p.get_node("Head").physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	save(p, "player/player.tscn")

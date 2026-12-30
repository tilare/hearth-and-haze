extends SceneTree
# Writes props/small_home.tscn: the ground floor of the small house, out of the models of props36/make_home.py and of
# furniture of the tower, in meters of somebody small. May run again; hand edits there are lost then.
# <engine> --headless --path <project> -s dev/home78.gd ; bodies: dev/club74.py; test: bash dev/some.sh test15 house smaller
const MADE := "res://assets/models/wizard_props/%s.res"
const HOUSE_LAYER := 1 << 12
var home: Node3D
var loaded := {}
func at(p: Vector3, yaw := 0.0, k := 1.0) -> Transform3D: return Transform3D(Basis(Vector3.UP, deg_to_rad(yaw)).scaled(Vector3.ONE*k), p)
func add(n: Node, name_: String, parent: Node, unique := false) -> Node: n.name = name_; parent.add_child(n); n.owner = home; n.unique_name_in_owner = unique; return n
func quiet(m: GeometryInstance3D, casts := true) -> void: m.gi_mode = GeometryInstance3D.GI_MODE_DISABLED; m.layers = 1 | HOUSE_LAYER; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if casts else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
func made(mesh: String, name_: String, t := Transform3D.IDENTITY, parent: Node = null, casts := true) -> MeshInstance3D:
	var m := MeshInstance3D.new(); m.mesh = load(MADE % mesh); m.transform = t; add(m, name_, parent if parent else home); quiet(m, casts); return m
# Copies all meshes under some nodes of a scene, turned by `yaw`, after turning them straight by `flat` (what hangs on the round wall
# of the tower stands at an angle in its own scene). `to` is where the box around them goes: by its middle, and by its foot, or by
# a side: "x>2.49" its right side, "y<" its foot, and so on, with "=" for the middle.
func take(scene: String, nodes: Array, name_: String, yaw: float, k: float, to: Dictionary, flat := 0.0, keep := false) -> void:
	if not loaded.has(scene): loaded[scene] = load("res://"+scene+".tscn").instantiate()
	var src: Node = loaded[scene]; var turn := Basis(Vector3.UP, deg_to_rad(yaw+flat)).scaled(Vector3.ONE*k); var box := AABB(); var got := []
	for path in nodes:
		var top: Node = src if path == "." else src.get_node(path); var list: Array = top.find_children("*","MeshInstance3D",true,false); if top is MeshInstance3D: list.push_front(top)
		for m in list:
			if not m.mesh or not m.visible: continue
			var t := Transform3D.IDENTITY; var n: Node = m
			while n != src: t = (n as Node3D).transform*t; n = n.get_parent()
			t = Transform3D(turn, Vector3.ZERO)*t; got.append([m, t]); if m.mesh.get_aabb().size.length() > .001: box = t*m.mesh.get_aabb() if box.size == Vector3.ZERO else box.merge(t*m.mesh.get_aabb())
	var o := Vector3.ZERO
	if keep: o = Vector3(to["x"], to["y"], to["z"])
	else:
		for a in to: var i: int = "xyz".find(a[0]); o[i] = to[a] - (box.position[i] if a.ends_with("<") else box.end[i] if a.ends_with(">") else box.get_center()[i])
	var g: Node3D = add(Node3D.new(), name_, home); g.position = o
	for q in got:
		var m: MeshInstance3D = q[0]; var c := MeshInstance3D.new(); c.mesh = m.mesh; c.transform = q[1]; c.material_override = m.material_override
		for s in m.mesh.get_surface_count(): if m.get_surface_override_material(s): c.set_surface_override_material(s, m.get_surface_override_material(s))
		add(c, String(m.get_parent().name)+String(m.name), g, false); quiet(c, m.mesh.get_aabb().size.length()*k > .25 and not "Flame" in String(m.name)); print("  ", name_, "/", c.name)
	print("TOOK ", name_, " ", AABB(box.position+o, box.size))
func sound(name_: String, stream: AudioStream, parent: Node, p: Vector3, pitch: float, db: float) -> void:
	var s := AudioStreamPlayer3D.new(); s.stream = stream; s.position = p; s.pitch_scale = pitch; s.volume_db = db; s.unit_size = .5; s.max_db = -6.0; s.bus = &"Effects"; add(s, name_, parent, true)
func _initialize() -> void:
	home = Node3D.new(); home.name = "SmallHome"
	var shell := made("home_shell", "Shell"); shell.layers |= 1 << 10 | 1 << 11 # keeps the daylight of the tower out
	for q in [["Left",Vector3(.5,6.6,5.9),Vector3(-2.95,2.8,-3.35)],["Right",Vector3(.5,6.6,5.9),Vector3(2.95,2.8,-3.35)],["Back",Vector3(6.4,6.6,.5),Vector3(0,2.8,-6.80)],["Top",Vector3(6.4,.4,6.6),Vector3(0,5.92,-3.70)]]: # shadows begin too late behind walls this thin, so more is hidden in the masonry around them
		var b := MeshInstance3D.new(); b.mesh = BoxMesh.new(); b.mesh.size = q[1]; b.position = q[2]; add(b, "Dark"+q[0], home); quiet(b); b.layers |= 1 << 10 | 1 << 11; b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	var pane := made("home_pane", "Pane", Transform3D.IDENTITY, null, false); pane.unique_name_in_owner = true; var glow: ShaderMaterial = load("res://materials/moonlight.tres").duplicate(); glow.set_shader_parameter("emission_energy", .3); pane.material_override = glow
	made("home_stairs", "Stairs"); made("home_things", "Things"); made("home_bed", "Bed", at(Vector3(-1.76,0,-1.55)))
	# the hearth, a little more than half as large as the one next door
	take("props/fireplace", ["Visual/Part","Visual/Embers","Visual/Books","Visual/Candle1","Visual/Candle2","Visual/MantelFlame","Visual/MantelFlame2","Visual/Flames"], "Hearth", -90, .6, {"x":1.93,"y":0.0,"z":-1.45}, 0, true)
	# the kitchen, whose two halves follow a round wall in the tower and stand straight in here
	take("props/kitchen", ["Visual/Counter","Visual/CounterFlame","Visual/Cabinet","Visual/LeftHinge","Visual/RightHinge","Visual/Tins"], "Counter", -90, .92, {"x>":2.47,"y<":0.0,"z=":-3.18}, 7.5)
	take("props/kitchen", ["Visual/Stove","Visual/Kettle/Model","Visual/Kettle/KettleLid"], "Stove", -90, .92, {"x>":2.45,"y<":0.0,"z=":-4.40}, -7.5)
	take("props/armchair", ["Visual/Cushion","Visual/Frame","Visual/Comforts","Visual/Cords"], "Armchair", 74, .88, {"x=":.66,"y<":0.0,"z=":-1.72})
	take("props/table_lantern", ["Visual/Model","Visual/LanternFlame"], "Lantern", 40, .80, {"x=":.52,"y<":0.0,"z=":-2.58})
	take("props/stool", ["Visual/Stool"], "Stool", 25, .95, {"x=":.70,"y<":0.0,"z=":.02})
	take("room/furnishings", ["Boots"], "Boots", 68, .9, {"x<":-1.72,"y<":0.0,"z=":.42}, 0)
	take("room/furnishings", ["Doormat"], "Doormat", 0, .95, {"x=":-.44,"y<":0.002,"z=":.88})
	take("room/furnishings", ["Clock"], "Clock", 90, .85, {"x<":-2.49,"y=":1.86,"z=":-2.72}, 157.5)
	take("room/furnishings", ["Hanging/Garlic"], "Garlic", 0, .8, {"x=":1.42,"y>":2.50,"z=":-3.18})
	take("room/furnishings", ["Hanging/Herbs2"], "Herbs1", 30, .8, {"x=":1.05,"y>":2.50,"z=":-3.18})
	take("room/furnishings", ["Hanging/Herbs9"], "Herbs2", 0, .8, {"x=":1.72,"y>":2.50,"z=":-3.18})
	made("books_long", "Books", at(Vector3(-2.40,1.543,-1.16),90)); made("candle_short", "ShelfCandle", at(Vector3(-2.37,1.543,-.56),40)); made("book_stack", "BookStack", at(Vector3(-2.24,.56,-2.98),70,.8))
	made("candle_tall", "BedCandle", at(Vector3(-2.06,.565,-2.80),0,.9)); made("teacup", "Cup", at(Vector3(.98,.762,.30),200))
	take("fishing/models/teapot", ["."], "Teapot", 150, 1.0, {"x=":1.39,"y<":.761,"z=":.58})
	for q in [["ShelfFlame",Vector3(-2.37,1.698,-.56)],["BedFlame",Vector3(-2.06,.817,-2.80)]]: var f := made("candle_flame", q[0], at(q[1]), null, false); f.extra_cull_margin = .1
	# somebody even smaller
	var S := Node3D.new(); S.set_script(load("res://props/smaller_door.gd")); add(S, "SmallerDoor", home, true); S.position = Vector3(.56,0,-5.03)
	made("home_tiny", "Front", Transform3D.IDENTITY, S); var hinge: Node3D = add(Node3D.new(), "Leaf", S, true); hinge.position = Vector3(-.126,.008,.0); made("home_tiny_door", "Boards", Transform3D.IDENTITY, hinge)
	for q in [["Frame","Visual/Frame"],["Cushion","Visual/Cushion/Model"],["Comforts","Visual/Comforts"]]:
		var a: MeshInstance3D = loaded["props/armchair"].get_node(q[1]); var b := MeshInstance3D.new(); b.mesh = a.mesh; b.transform = at(Vector3(.22,.012,-.40),-35,.17)*(Transform3D(Basis.IDENTITY,Vector3(0,.34,.05)) if q[0] == "Cushion" else Transform3D.IDENTITY)
		for s in a.mesh.get_surface_count(): if a.get_surface_override_material(s): b.set_surface_override_material(s, a.get_surface_override_material(s))
		add(b, "Chair"+q[0], S); quiet(b, false)
	made("books_long", "TinyBooks", at(Vector3(-.23,.012,-.56),20,.20), S, false); made("teacup", "TinyCup", at(Vector3(-.25,.075,-.545),0,.22), S, false)
	var z: Node3D = add(Node3D.new(), "Smaller", S, true); z.transform = at(Vector3(-.02,.012,-.32),0,.19); var fig: Node3D = load("res://player/wizard/wizard_figure.tscn").instantiate(); add(fig, "SmallerFigure", z, true); fig.transform = at(Vector3.ZERO,180)
	var mo := Node.new(); mo.set_script(load("res://player/wizard/wizard_motion.gd")); add(mo, "SmallerMotion", z, true); mo.set("figure", fig)
	var L := OmniLight3D.new(); add(L, "SmallerLight", S, true); L.position = Vector3(.0,.44,-.22); L.light_color = Color(1,.76,.48); L.light_energy = 0; L.omni_range = .085; L.visible = false
	var u := Area3D.new(); u.set_script(load("res://interaction/interactable.gd")); add(u, "SmallerKnocker", S, true); u.collision_layer = 2; u.collision_mask = 0; u.monitoring = false; u.set("id", &"smaller_door"); u.set("prompt", "Knock on the even smaller door"); u.set("enabled", false)
	var sh := CollisionShape3D.new(); sh.shape = BoxShape3D.new(); sh.shape.size = Vector3(.62,.84,.34); sh.position = Vector3(.05,.42,.13); add(sh, "Shape", u)
	sound("SmallerKnock", borrowed("Knock"), S, Vector3(0,.3,.05), 1.7, -10.0); sound("SmallerHinge", borrowed("DoorSound"), S, Vector3(0,.3,.05), 1.8, -14.0)
	var p := PackedScene.new(); print("PACK ", p.pack(home), " SAVE ", ResourceSaver.save(p, "res://props/small_home.tscn")); home.free(); for n in loaded.values(): n.free()
	quit()
func borrowed(n: String) -> AudioStream:
	var s: Node = load("res://props/small_door.tscn").instantiate(); var a: AudioStream = s.get_node(n).stream; s.free(); return a

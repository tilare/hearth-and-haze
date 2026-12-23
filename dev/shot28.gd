extends "shot27.gd"
# The wizard itself, seen by a camera in the room instead of by the mirror. wiz <what>
var wc: Camera3D
func R() -> Node: return pl.get_node("Reflection")
func see(from: Vector3, to: Vector3, n: String, fov := 38.0) -> void:
	var b: Node3D = R()._body; var f := Transform3D(Basis(Vector3.UP, R()._body_yaw), Vector3(b.global_position.x, pl.global_position.y, b.global_position.z)); wc.global_position = f*from; wc.look_at(f*to); wc.fov = fov; await secs(.12); await snap("wiz_"+n)
func both(n: String) -> void:
	await see(V(1.3,1.45,-2.6), V(0,1.12,0), n); await see(V(.75,1.45,-1.35), V(.02,1.22,-.2), n+"_near"); await see(V(1.9,1.3,-.5), V(0,1.2,-.25), n+"_side", 32)
func wiz(a) -> void:
	main.get_node("Hud").hide(); await sky("day","clear"); M().set_process(false); R().watched = true; pl.global_position = V(-.4,.02,.4); pl.get_node("Head").rotation = V(0,.9,0)
	wc = Camera3D.new(); root.add_child(wc); wc.cull_mask = 1048575-64; wc.make_current(); var key := OmniLight3D.new(); root.add_child(key); key.light_color = Color(1,.86,.7); key.omni_range = 4.5; key.light_energy = .9; key.light_cull_mask = 32; await secs(1.0); key.global_position = R()._body.global_transform*V(1.0,2.2,-2.0)
	await call("w_"+a[0], a.slice(1))
func w_stand(_a) -> void:
	await see(V(0,1.35,-3.6), V(0,1.2,0), "front"); await see(V(3.4,1.35,-.4), V(0,1.2,0), "side"); await see(V(-.35,1.6,-1.7), V(0,1.52,0), "face"); await see(V(1.35,1.62,-.75), V(.1,1.52,-.05), "ear", 26); await see(V(1.2,.8,-1.5), V(.32,.85,0), "hand", 24); await see(V(.8,2.6,-1.3), V(0,1.95,0), "hat", 34)
	pl.set_process(false); pl.set_physics_process(false); pl.get_node("Head").position.y = .9; await secs(.7); await see(V(1.6,1.2,-2.9), V(0,.8,0), "crouch")
func w_item(a) -> void:
	# whatever is held, by the class of its script: LongPipe, Joint, Tankard, Teacup, Letter, Lute, WateringCan, FishingRod
	var home: Node = null
	for h in main.find_children("*","Node3D",true,false): if h.get_script() and h.get_script().get_global_name() == &"ItemHome" and h.item and h.item.get_script().get_global_name() == a[0]: home = h; break
	if a[0] == "Joint": N("ApothecaryTable").get_node("Tray").interact(); await secs(2.5)
	E27().item_requested.emit(home); await secs(1.9); await both(a[0]); if a[0] == "FishingRod": return
	Input.mouse_mode = 2; pl.get_node("Head/Camera/Hands").home.item.use(); var it = pl.get_node("Head/Camera/Hands").home.item; it.raised = true; pl.get_node("Head/Camera/Hands").set_process(false); await secs(.5); if not (it.get_script().get_global_name() in [&"LongPipe",&"Joint"]): it.set_process(false); it.lift = 1.0
	await secs(.9); await both(a[0]+"_use")
	it.set_process(true); it.raised = false; await secs(.35); await see(V(.75,1.45,-1.35), V(.02,1.22,-.2), a[0]+"_after")
func w_book(_a) -> void: pl.get_node("Head/Camera/Grimoire").open(); await secs(1.8); await both("book")
func w_wand(_a) -> void:
	var W = pl.get_node("Head/Camera/Wand")
	for q in [[W.SPARK,.45],[W.GUST,.8],[W.WARD,.9]]: E27().spell_requested.emit(q[0], N("Fireplace"), func(): pass); await secs(q[1]); await see(V(1.3,1.45,-2.6), V(0,1.2,0), "wand_%s" % q[0]); await secs(3)
func w_seat(a) -> void:
	N(a[0]).get_node("Interactable").interact(); await secs(2.8); await see(V(-1.9,1.9,.2) if a[0] == "Hammock" else V(-1.2,1.5,-1.9), V(0,.95,.8 if a[0] == "Hammock" else -.2), a[0], 50); await see(V(-1.0,2.1,-.9) if a[0] == "Hammock" else V(-1.9,1.2,-.6), V(0,.85,.7 if a[0] == "Hammock" else 0.0), a[0]+"_b", 50)
func w_floor(_a) -> void: pl.set_adrift(true); await secs(2.6); await see(V(1.5,1.5,-2.2), V(0,.7,0), "floor", 42)
func w_walk(_a) -> void:
	pl.set_physics_process(true); pl.set_process(true)
	pl.get_node("Head").rotation = V(0,0,0); pl.global_position = V(-1.2,.02,2.4); await secs(.3); Input.action_press("move_forward"); await secs(.6)
	for i in 3: await see(V(-2.2,1.3,-2.0), V(0,1.1,0), "walk%d" % i, 42)
	Input.action_release("move_forward"); await secs(.6); Input.action_press("hurry"); Input.action_press("move_back"); await secs(.35); await see(V(-2.2,1.3,-2.0), V(0,1.1,0), "back", 42); Input.action_release("move_back"); Input.action_release("hurry"); Input.action_press("move_left"); await secs(.4); await see(V(0,1.3,-3.0), V(0,1.05,0), "left", 42)
func w_trip(a) -> void: pl.set_process(false); await begin27(a[0], float(a[1])); await see(V(.5,1.5,-2.3), V(0,1.35,0), a[0]); await see(V(-.35,1.6,-1.5), V(0,1.55,0), a[0]+"_face")

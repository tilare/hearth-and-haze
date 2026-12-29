extends "res://dev/shot54.gd"
# Moving pictures for the website, frame by frame: bash dev/web88.sh <function> [...]   (into dev/isolated/web/<name>/)
const FPS := 30.0
func _initialize() -> void: aside(); go88()
func go88() -> void: await run()
func pretty() -> void: root.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT; root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE; root.content_scale_size = Vector2i(2560, 1440); var S = root.get_node("Settings"); S.quality = 1; S.head_bob = 0.0
func film(n: String, seconds: float, each: Callable, step := 1) -> void:
	var dir := ProjectSettings.globalize_path("res://dev/isolated/web/"+n); DirAccess.make_dir_recursive_absolute(dir); var all := int(seconds*FPS)
	for i in all:
		each.call(float(i)/maxf(all-1,1)); await process_frame; await RenderingServer.frame_post_draw
		if i % step == 0: root.get_texture().get_image().save_jpg(dir+"/%04d.jpg" % (i/step), .96)
	print("FILMED ", n, " ", all)
func hush() -> void: for l in root.find_children("*","Label3D",true,false): if l.get_parent().has_method("say"): l.visibility_range_end = .001
func eyes88() -> void: pl.get_node("Head/Camera").make_current(); pl.set_process(true)
func cam(from: Vector3, to: Vector3, fov := 50.0) -> void:
	if not c33: c33 = Camera3D.new(); root.add_child(c33); c33.near = .02; c33.cull_mask = pl.get_node("Head/Camera").cull_mask
	c33.make_current(); c33.fov = fov; c33.global_position = from; c33.look_at(to)
func ready88(t: String, w := "clear") -> void: pretty(); await calm(t, w); main.get_node("Hud").hide(); await secs(1.0); E.slow_changes_skipped.emit(); await secs(1.5)
# The way from the main menu's view back through the arch, then around to the hearth and the room
func flight88(a) -> void:
	pretty(); await sky(a[0] if a.size() else "sunset","clear"); var o = main.get_node("Opening"); o.begin(); main.get_node("Hud").hide(); pl.get_node("Head/Camera/Hands").hide(); hush()
	for n in ["Title","Line","Ask","Dark"]: o.get_node("%"+n).hide()
	await secs(5); o.set_process(false); o._time = 0.0; o._place(0); var c: Camera3D = o._camera; var first := c.global_transform; var q0 := first.basis.get_rotation_quaternion()
	var way := Curve3D.new(); for p in [first.origin, V(-.5,1.95,-8.4), V(-.2,1.8,-5.9), V(-.35,1.72,-3.4), V(-.9,1.70,-4.1)]: way.add_point(p)
	for i in range(1,4): var d: Vector3 = (way.get_point_position(i+1)-way.get_point_position(i-1))/6.0; way.set_point_in(i,-d); way.set_point_out(i,d)
	var e0 := first.basis.get_euler(); var goal := Basis.looking_at(V(.9,1.2,2.2)-V(-.9,1.70,-4.1)).get_euler(); var y1: float = goal.y; while y1 > e0.y: y1 -= TAU
	await film("flight", 4.0, func(t):
		var k := smoothstep(0.0,1.0,t); c.global_position = way.sample_baked(lerpf(t,k,.6)*way.get_baked_length(), true); var turn := smoothstep(.42,1.0,t)
		c.global_basis = Basis.from_euler(V(lerpf(e0.x, goal.x if t > .5 else 0.0, smoothstep(0.0,.55,t) if t <= .5 else 1.0) if t <= .5 else lerpf(lerpf(e0.x,0.0,smoothstep(0.0,.55,.5)), goal.x, smoothstep(.5,1.0,t)), lerpf(e0.y, y1, turn), 0)); c.fov = lerpf(62.0,74.0,k))
func smoke88(a) -> void:
	await ready88("night"); hush(); var m = pl.get_node("Head/Camera/Mouth"); m.unlock_all(); C.speed = 0; var id: String = a[0]; var f := Transform3D(Basis.looking_at(V(-1.6,.10,-4.0)), V(-.15,1.22,1.9) if a.size() > 4 else V(1.1,1.35,2.2)); cam(V(.6,1.6,2.2),V(-1.2,1.7,-3.0),50); await secs(.3)
	var s = m.blow(m.library.find(id), .75, Color(a[1] if a.size() > 1 else "e8dcc8"), f); var look := [s.global_position]; var far := float(a[2]) if a.size() > 2 else 1.7; var turn := float(a[3]) if a.size() > 3 else 60.0; for i in 6: await process_frame
	await film("smoke_"+id, 9.0, func(t):
		if is_instance_valid(s): look[0] = look[0].lerp(s.global_position,.3)
		var y := deg_to_rad(turn + 22.0*t); cam(look[0] + V(sin(y)*far, -.12, cos(y)*far), look[0] + V(0,.06,0), 44))
func fire88(_a) -> void:
	await ready88("night"); hush(); var F = N("Fireplace"); pl.set_process(false); pl.global_position = V(2.2,.02,-.35); var h = pl.get_node("Head"); h.position = V(0,1.25,0); h.look_at(F.global_position+V(-.1,.72,.05)); eyes88(); pl.set_process(false); F._finish(false); F.intensity = 0.0; F._ember_heat = .25; await secs(2.5); var done := [false]
	await film("fire", 7.0, func(t): if t > .06 and not done[0]: done[0] = true; F.toggle())
func train88(_a) -> void:
	await ready88("sunset"); var o := outfits(); var t = N("Railway"); t.along = t._stop_at(); t._pause = 99; await secs(.3); var z: float = load("res://player/player.gd").TINY_SIZE; pl.global_position = V(0,.02,2)
	for i in 4: guest47("A", o[i%3], t.seats[i].eye.global_position-V(0,.144,0), t.seats[i].facing_yaw(), {"seat": t.seats[i], "walking": false, "size": z, "eyes": t.seats[i].eye.global_position, "pitch": -.05})
	for g in stood: for l in g[0].find_children("*","Label3D",true,false): l.visibility_range_end = .001
	await secs(1.0); t._is_called = false; t.stage = 1; t.stretch = 2; t.along = 3.0; t.speed = .34; t._behind = 0; await secs(.4); var RC = load("res://props/railway/rail_car.gd")
	await film("train", 8.0, func(k):
		var p: Vector3 = RC.place_on(t.stretches[2], t.along - .28); var q := V(p.x,0,p.z).normalized(); var d: Vector3 = RC.way_on(t.stretches[2], t.along-.28, .1)
		cam(p - q*lerpf(.62,.86,k) + d*lerpf(.52,.18,k) + V(0,lerpf(.16,.24,k),0), p + V(0,.05,0) , 48))
func portal88(_a) -> void:
	await ready88("sunset"); hush(); at(V(1.35,0,-8.05),-4,-3); await secs(.3); pl.get_node("Head/Camera/Hands").show(); N("FishingSpot").get_node("Interactable").interact(); await secs(1.6); Input.mouse_mode = 2; pl.set_process(false); eyes88(); pl.set_process(false); var r = rod(); var st := [0]
	await film("portal", 16.0, func(t):
		var s: float = t*16.0
		if st[0] == 0: st[0] = 1; Input.action_press("use_item")
		if st[0] == 1 and s > .9: st[0] = 2; Input.action_release("use_item")
		if st[0] == 2 and s > 4.6: st[0] = 3; r.bite()
		if st[0] == 3 and s > 5.4: st[0] = 4; r.caught = load("res://fishing/catch_library.gd").find(&"left_boot"); Input.action_press("use_item"))
	Input.action_release("use_item")
func tub88(_a) -> void:
	await ready88("night","aurora"); var o := outfits(); var T0 = N("HotTub"); at(V(-1.0,.02,-6.6),0,0); var s = T0.get_node("WaterSeats").get_children(); for i in 2: on48("V", o[i+1], s[i+1])
	for g in stood: for l in g[0].find_children("*","Label3D",true,false): l.visibility_range_end = .001
	var d = T0.get_node("Dome"); d.perform(&"set",[true],false); await secs(3.0); d.take_in(T0.to_global(V(0,1.7,0)), .30, Color(.56,.90,.86)); d._settle(); await secs(1.0); var m: Vector3 = T0.global_position; var st := [0]
	await film("tub", 9.0, func(t):
		var y := lerpf(.22,.66,smoothstep(0.0,1.0,t)); cam(m+V(sin(y)*3.3,2.05,cos(y)*2.2+.2), m+V(-.2,1.25,-.3), 62)
		if t > .08 and st[0] < 1: st[0] = 1; d.take_in(T0.to_global(V(.3,1.7,-.2)), .45, Color(.77,.54,.84))
		if t > .5 and st[0] < 2: st[0] = 2; d.perform(&"set",[false],false))
func stars88(_a) -> void:
	await ready88("sunset"); T.begin(by52("star_tincture")); while T.amount(&"cosmos") < .12: T._process(.25); await process_frame
	await film("stars", 8.0, func(t):
		if T.amount(&"cosmos") < .985: T._process(.10)
		cam(V(-.3,1.65,2.9), V(.3,lerpf(2.6,4.3,smoothstep(0.0,.8,t)),-1.6), 82))
func passer88(a) -> void:
	var kind: String = a[0]; await ready88("day" if kind == "dragon" else "night"); hush(); main.find_child("Cover",true,false).hide(); var P88 = main.get_node("PassersBy"); P88.send(StringName(kind)); await secs(.2); var f: Node3D = P88._flyers[StringName(kind)]; var e := V(-.6,1.9,-9.3)
	var at0 := float(a[1]) if a.size() > 1 else 14.0; await secs(at0); var old := [f.global_position]; var look := [f.global_position]
	await film("passer_"+kind, 8.0, func(_t): var v: Vector3 = (f.global_position-old[0])*30.0; old[0] = f.global_position; look[0] = look[0].lerp(f.global_position + v*.3, .12); cam(e, look[0], 19 if kind == "dragon" else 15))
func dance88(_a) -> void:
	await ready88("night"); var o := outfits(); var now := [8.0]; var W = load("res://player/emotes.gd"); var k := 0
	for q in [["fever",V(1.25,0,-.75),-2.35],["jig",V(.35,0,-.05),-2.55],["twist",V(-.65,0,.35),-2.7]]:
		var num: int = W.number_of(StringName(q[0]))
		guest47("A", o[k], q[1], q[2]+PI, {"emote": num, "emote_turn": 1}); k += 1
	for g in stood: g[0].body.motion().music = func(): return Vector2(now[0], 104.0/60.0); for l in g[0].find_children("*","Label3D",true,false): l.visibility_range_end = .001
	await secs(2.0); var names := []; for g in stood: names += g[0].find_children("*","Label3D",true,false)
	await film("dance", 8.0, func(t):
		for l in names: l.layers = 0
		now[0] += 104.0/60.0/FPS; var y := lerpf(-2.75,-2.35,smoothstep(0.0,1.0,t)); cam(V(.2+sin(y)*3.0,1.45,cos(y)*3.0), V(.4,.95,-.1), 52))
func cat88(_a) -> void:
	await ready88("sunset"); var c = N("Cat"); var L = c._spots(); print("SPOTS ", L.map(func(s): return s.name)); c._settle_at(L[int(_a[0]) if _a.size() else 0]); await secs(.6)
	pl.set_physics_process(true); pl.global_position = c.global_position + c.global_basis.z*1.1; pl.global_position.y = .02; eyes88(); pl.get_node("Head").look_at(c.global_position); var i = c.find_children("*","Area3D",true,false).filter(func(x): return x.has_method("interact"))[0]; i.interact(); await secs(1.2)
	await film("cat", 8.0, func(t): if t > .02: Input.action_press("use_item"))
	Input.action_release("use_item")

# The cat of the website, alone and without a background
func poses88(_a) -> void:
	pretty(); var dir := ProjectSettings.globalize_path("res://dev/isolated/web/poses"); DirAccess.make_dir_recursive_absolute(dir)
	for p in [["asleep",72,Vector2(.12,.14),0.0,0.0,0.0],["looks",58,Vector2(.85,.04),1.0,.07,0.0],["up",66,Vector2(.55,-.38),1.0,.075,0.0],["back",-62,Vector2(-.85,.02),1.0,.07,0.0],["dozes",-74,Vector2(-.6,.06),.35,.03,0.0]]:
		var vp := SubViewport.new(); vp.size = Vector2i(1200,1000); vp.transparent_bg = true; vp.own_world_3d = true; vp.msaa_3d = Viewport.MSAA_8X; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; root.add_child(vp)
		var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_CLEAR_COLOR; e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.environment.ambient_light_color = Color(.8,.70,.80); e.environment.ambient_light_energy = .7; e.environment.tonemap_mode = Environment.TONE_MAPPER_AGX; vp.add_child(e); var yaw := float(p[1])
		for l in [[Vector3(-42, yaw+35, 0), Color(1,.86,.66), 2.3], [Vector3(-12, yaw-120, 0), Color(.75,.70,1), 1.3]]: var d := DirectionalLight3D.new(); d.rotation_degrees = l[0]; d.light_color = l[1]; d.light_energy = l[2]; d.shadow_enabled = l[2] > 2; d.directional_shadow_max_distance = 6; vp.add_child(d)
		var c: Node3D = load("res://props/cat.tscn").instantiate(); vp.add_child(c); for i in 3: await process_frame
		c.process_mode = Node.PROCESS_MODE_DISABLED; for n in c.get_children(): if n is Node3D and n.name != "Visual": n.hide()
		var h: Node3D = c.get_node("Visual/Head"); h.position = V(0,.165+p[4],.25-p[4]*.2); h.rotation = V(p[2].y, p[2].x, 0)
		for l in c._eyelids: l.set_instance_shader_parameter("open", p[3])
		if p[5] > 0: c._paw.position = c._paw_rest + V(.02,.17,.13)
		var k := Camera3D.new(); vp.add_child(k); k.make_current(); k.fov = 20; k.near = .01; k.global_transform = Transform3D(Basis.from_euler(V(deg_to_rad(-7), deg_to_rad(yaw), 0)), V(0,.17,0)); k.global_position += k.global_basis.z*2.5
		for i in 12: await process_frame
		vp.get_texture().get_image().save_png(dir+"/%s.png" % p[0]); vp.queue_free(); await process_frame

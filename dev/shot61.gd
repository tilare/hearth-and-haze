extends "shot60.gd"
# Stage 5 and its corrections: SHOT=shot61 bash dev/snap.sh. mouth61: ways to hold the joint at the lips
func mouth61(a) -> void:
	root.get_node("Settings").quality = 1; main.get_node("Hud").hide(); at(V(-.4,.02,.4), 20, -8); await take32("Joint"); await lift_to("Joint", 1); var it = thing59("Joint"); var arm = it.find_children("*","Node3D",true,false).filter(func(q): return q is WizardOwnArm)[0]
	var L := [[V(0,-.14,-.15),V(12,20,0),V(.33,-.5,0)],[V(0,-.14,-.15),V(12,20,0),V(.28,-.62,0)],[V(-.005,-.135,-.165),V(9,14,0),V(.33,-.5,0)],[V(-.005,-.14,-.18),V(12,24,0),V(.33,-.5,0)]]
	for i in L.size(): it.mouth_position = L[i][0]; it.mouth_degrees = L[i][1]; arm.elbow = L[i][2]; await secs(.7); await snap("mo_%02d" % i); print("STRAIN %d %.0f" % [i, rad_to_deg(arm.strain())])
# closer looks at the wizard in a seat from the side: sit61 <robe> <seats>
func sit61(a) -> void:
	await pre("day"); N("Cat").hide(); me = walker(a[0], V(0,.02,.9), 0); walk_ = CharacterBody3D.new(); main.add_child(walk_)
	for n in a.slice(1):
		for s in main.find_children("*","Node3D",true,false): if is_seat(s) and String(s.get_parent().name).begins_with(n): sit(s); mo.fresh = true; break
		await secs(1.6); seated59(200); var o: Vector3 = me.to_global(V(0,mo.seat_height+.1,0)); var b := Basis(Vector3.UP, me.global_rotation.y)
		o += V(0,.15,0); await cam33(o+b*V(1.4,.25,-.5), o, 52, "si_%s_%s_1" % [a[0],n]); await cam33(o+b*V(-1.25,.1,-.1), o, 48, "si_%s_%s_2" % [a[0],n]); await cam33(o+b*V(.7,.35,-1.3), o, 48, "si_%s_%s_3" % [a[0],n])
func V61(p: Vector3) -> Vector3: return N("Mirror").global_transform.orthonormalized()*p
func before61(away: float) -> void: var p := V61(V(0,0,away)); pl.global_position = V(p.x,.02,p.z); var g := V61(V(0,1.5,0)); pl._head.look_at(g)
# The mirror: mirr61 <time> <things>, trip61 <trip> <s>, red61
func mirr61(a) -> void:
	await calm(a[0], "clear"); pl.get_node("Head/Camera/Hands").show(); main.get_node("Hud").hide(); pl.set_physics_process(false); pl.get_node("Head/Camera").fov = 50; before61(1.15); await secs(1.0); await snap("m_stand")
	for n in a.slice(1):
		if n == "book": await act("grimoire")
		else: await take32(n)
		await secs(1.2); before61(1.15); await secs(.6); await snap("m_"+n)
		if n not in ["book","Lute"]: await lift_to(n, 1); await secs(.5); await snap("m_%s_up" % n)
		if n == "book": await act("grimoire")
		else: await act("put_away")
		await secs(1.6)
func act(n: String) -> void: var e := InputEventAction.new(); e.action = n; e.pressed = true; Input.parse_input_event(e); await secs(.05); e = InputEventAction.new(); e.action = n; Input.parse_input_event(e)
func trip61(a) -> void:
	await calm("day", "clear"); main.get_node("Hud").hide(); before61(1.0); await secs(.5); var T = root.get_node("Trips"); T.begin(T.all.filter(func(t): return str(t.id) == a[0])[0])
	for i in int(a[1]): await secs(.3); T.skip_stage()
	pl.set_physics_process(true); pl.set_process(true); pl.process_mode = Node.PROCESS_MODE_ALWAYS; await secs(9.0 if a[0] == "moon_caps" else (25.0 if a[0] == "toad_venom" else 2.5)); before61(.3 if a[0] == "moon_caps" else 1.0)
	if a[0] == "moon_caps": pl._head.look_at(V61(V(0,.12,0))); print("SIZE ", pl.size if "size" in pl else pl.scale)
	for i in 3: await secs(.5); await snap("t_%s_%d" % [a[0], i])
func red61(_a) -> void:
	await calm("night", "clear"); main.get_node("Hud").hide(); before61(1.0); for i in 5: root.get_node("Events").buzz_added.emit(&"joint", .5)
	await secs(4.0); await snap("m_red")
func arrive61(_a) -> void:
	await calm("sunset", "clear"); var g = guest47("Vera", outfits()[1], V(.2,0,.2), 3.1); g.arrives = true
	for i in 5: await secs(.45); await cam33(V(.8,1.5,2.6),V(.2,1.0,.2),54,"ar_%d" % i)
func _process(delta: float) -> bool:
	for one in stood: one[0].receive(Time.get_ticks_msec(), one[1])
	return super(delta)
func toad61(_a) -> void:
	await calm("day", "clear"); var g = guest47("Vera", outfits()[1], V(0,0,0), PI); await secs(1.5); var rf = g.body; rf.set_process(false); var f = rf.figure()
	for i in 3: f.show_state([.25,.5,1.0][i], 0.0, 0.0); f.open_third_eye([.25,.5,1.0][i]); f.reset_physics_interpolation(); await cam33(V(.25,1.65,1.15),V(0,1.5,0),40,"to_%d" % i)
	await cam33(V(.12,1.95,.6),V(0,1.75,0),30,"to_3")
func num61(a) -> void:
	await pre("day"); me = walker("Panel", V(0,.02,.9), 0); walk_ = CharacterBody3D.new(); main.add_child(walk_)
	for s in main.find_children("*","Node3D",true,false): if is_seat(s) and String(s.get_parent().name).begins_with(a[0]): sit(s); mo.fresh = true; break
	await secs(1.6); seated59(200); print("NUM rests ", me._rests, " seat ", mo.seat_height, " hips ", mo.bones.at[mo._trunk[0]], " outline ", mo.outline, " from ", mo.outline_begins)
	var mesh = me._parts["Robe_Panel"].mesh.surface_get_arrays(0); var lo := V(9,9,9); var hi := V(-9,-9,-9); for i in mesh[0].size(): var p := V(mesh[4][i].x, mesh[4][i].y, mesh[5][i].x); lo = lo.min(p); hi = hi.max(p)
	print("NUM uv ", lo, hi, " v0 ", mesh[0][0], mesh[4][0], mesh[5][0])
func lap61(a) -> void:
	await pre("day"); N("Cat").hide(); me = walker(a[0], V(0,.02,.9), 0); walk_ = CharacterBody3D.new(); main.add_child(walk_)
	for s in main.find_children("*","Node3D",true,false): if is_seat(s) and String(s.get_parent().name).begins_with("HearthCushion"): sit(s); mo.fresh = true; break
	await secs(1.6); seated59(200); var o: Vector3 = me.global_position + V(0,.2,0); var b := Basis(Vector3.UP, me.global_rotation.y)
	for h in 2:
		me._parts["Robe_"+a[0]].visible = h == 0
		await cam33(o+b*V(.3,1.5,.9), o+b*V(0,0,.15), 40, "la_%s_%d0" % [a[0],h]); await cam33(o+b*V(1.4,.7,-.4), o, 40, "la_%s_%d1" % [a[0],h])
# Folded legs under the robe from the front, both sides and above: cross61 <robe> <seat>
func cross61(a) -> void:
	await pre("day"); N("Cat").hide(); me = walker(a[0], V(0,.02,.9), 0); walk_ = CharacterBody3D.new(); main.add_child(walk_)
	for s in main.find_children("*","Node3D",true,false): if is_seat(s) and String(s.get_parent().name).begins_with(a[1]): sit(s); mo.fresh = true; break
	await secs(1.6); seated59(200); var t: Transform3D = me.skeleton.global_transform.orthonormalized(); var o := t*V(0,.22,.18); var i := 0
	for p in [V(0,.75,1.15),V(.95,.55,.75),V(-.95,.55,.75),V(0,1.25,.55)]: i += 1; await cam33(o+t.basis*p, o, 48, "cr_%s_%d" % [a[0],i])
# In the window, seen from the room: win61 <robe>
func win61(a) -> void:
	await pre("day"); me = walker(a[0], V(0,.02,.9), 0); walk_ = CharacterBody3D.new(); main.add_child(walk_); var li := OmniLight3D.new(); main.add_child(li); li.global_position = N("WindowSeat").to_global(V(.3,2.0,2.0)); li.light_energy = 1.2; li.omni_range = 5
	for s in main.find_children("*","Node3D",true,false): if is_seat(s) and s.get_parent().name == "WindowSeat": sit(s); mo.fresh = true; break
	await secs(1.6); seated59(200); var t: Transform3D = N("WindowSeat").global_transform; var i := 0
	for p in [[V(0,1.35,2.3),V(0,.95,0)],[V(.95,1.5,1.5),V(-.1,.8,0)],[V(-.75,1.45,1.6),V(.05,.75,0)],[V(.1,2.1,.9),V(.05,.6,.05)]]: i += 1; await cam33(t*p[0], t*p[1], 50, "wi_%s_%d" % [a[0],i])
# What the player sees from the window seat: view61 <time>
func view61(a) -> void:
	await calm(a[0], "clear"); var s = N("WindowSeat").get_node("Seat"); root.get_node("Events").seat_requested.emit(s); await secs(2.5); await snap("vw_1"); print("VIEW yaw ", rad_to_deg(pl._head.global_rotation.y), " seat ", rad_to_deg(s.facing_yaw()))
# Folded legs without the robe, close: boots61 <robe>
func boots61(a) -> void:
	await pre("day"); N("Cat").hide(); me = walker(a[0], V(0,.02,.9), 0); walk_ = CharacterBody3D.new(); main.add_child(walk_)
	for s in main.find_children("*","Node3D",true,false): if is_seat(s) and String(s.get_parent().name).begins_with("HearthCushion"): sit(s); mo.fresh = true; break
	await secs(1.6); seated59(200); var t: Transform3D = me.skeleton.global_transform.orthonormalized(); var o := t*V(0,.12,.25)
	for h in 2:
		me._parts["Robe_"+a[0]].visible = h == 0; var i := 0
		for p in [V(0,.45,.85),V(.75,.35,.45),V(-.75,.35,.45)]: i += 1; await cam33(o+t.basis*p, o, 42, "bo_%s_%d%d" % [a[0],h,i])
	for x in ["lowerleg.l","foot.l","toes.l","lowerleg.r","foot.r","toes.r"]: print("BONE ", x, " ", me.skeleton.get_bone_global_pose(me.skeleton.find_bone(x)).origin)
# The two pictures of README.md with him in them: docs61 <time>
func docs61(a) -> void:
	await calm(a[0], "clear"); pl.get_node("Head/Camera/Hands").show(); main.get_node("Hud").hide(); pl.set_physics_process(false); pl.get_node("Head/Camera").fov = 56; before61(1.1); pl._head.rotate_y(-.16); await secs(1.5); while pl.get_node("Reflection").motion()._blink > 0.0: await process_frame
	await snap("d_mirror")

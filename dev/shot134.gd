extends "shot59.gd"
# The whole hands (dev/hands/). pet134: stroking the cat, five moments, and from beside. arms134 <class|wand>: as own59, and prints how the arm gets there
func pet134(_a) -> void:
	main.get_node("Hud").hide(); await sky("day","clear"); var cat = main.find_child("Cat", true, false); var l = cat.get_node("LeanIn"); E27().lean_requested.emit(l); await secs(1.1); cat.set_process(true); var cam: Camera3D = pl.get_node("Head/Camera"); var arm = cat.get_node("PettingHand").get_node("%Arm")
	cat._stroke_in = -1.0; cat._stroke = -1.0; cat._withdrawn = 1.0; cat._strokes = 0; cat.stroke(); cat.set_process(false); var c := Camera3D.new(); root.add_child(c); c.cull_mask = cam.cull_mask; c.near = .01
	for k in 5:
		cat._stroke = [.25,.52,.95,1.35,1.75][k]; cat._move_hand(cam.global_transform); cam.make_current(); await secs(.1); await snap("pet_%d" % k); var p: Vector3 = arm.wrist(); print("PET %d eyes to wrist %.2f bent %.0f apart %.2f" % [k, p.distance_to(cam.global_position), rad_to_deg(arm.strain()), arm._apart.length()])
		if k in [1,3]: c.global_position = p+cam.global_basis*V(-.5,.25,-.25); c.look_at(p); c.fov = 55; c.make_current(); await secs(.05); await snap("pet_%ds" % k)
func arms134(a) -> void:
	await own59(a); var n := str(a[0]); call_group(WizardFigure.OWN_ARMS, &"dress"); await secs(.1)
	for u in 2:
		await lift_to(n, u); pl.get_node("Head/Camera").make_current(); await secs(.05)
		if a.size() > 1: await snap("robe_%s_%s_%d" % [a[1], n, u])
		for arm in thing59(n).find_children("*","Node3D",true,false): if arm.has_method("reach_from"): print("ARM %s %d bent %.0f apart %.3f elbow %.0f" % [n, u, rad_to_deg(arm.strain()), arm._apart.length(), rad_to_deg(arm.forearm.angle_to(arm._upper))])
# skin134 [grip, or open]: the bare hand close up in daylight: back, palm, thumb side, nails
func skin134(a) -> void:
	main.get_node("Hud").hide(); root.get_node("Settings").quality = 1; await sky("day","clear"); at(V(-.4,.02,.4), 20, -8); await secs(.3); var cam: Camera3D = pl.get_node("Head/Camera"); var g := str(a[0]) if a.size() > 0 else "pet"
	var arm = load("res://player/wizard/wizard_own_arm.gd").new(); arm.side = 1; var r = load("res://player/wizard/grips/%s.tres" % g).duplicate(); var flip: bool = g == "pet"; r.place = Transform3D(Basis(), Vector3.ZERO); r.play = 0.0
	if flip: var q: PackedFloat32Array = r.closed.duplicate(); for i in range(0, q.size(), 4): q[i+1] = -q[i+1]; q[i+2] = -q[i+2]
	arm.grip = r; arm.follows = false; main.add_child(arm); arm.global_position = cam.global_position + cam.global_basis * V(0,0,-.5); arm.forearm = V(0,0,1); arm._upper = V(0,0,1)
	if flip: arm.grip.closed = PackedFloat32Array(Array(r.closed))
	arm.arrange(); var c := Camera3D.new(); root.add_child(c); c.cull_mask = cam.cull_mask; c.near = .01; c.make_current(); var k := 0
	for v in [[V(.9,.25,0), V(0,0,-.055), 15], [V(-.9,.25,0), V(0,0,-.055), 15], [V(.45,.8,-.1), V(0,.01,-.055), 15], [V(.6,.35,-.5), V(0,.005,-.10), 8]]:
		arm.global_basis = cam.global_basis * Basis(V(1,0,0), PI/2); var t: Vector3 = arm.global_transform * v[1]; c.global_position = t + cam.global_basis * Basis(V(1,0,0), PI/2) * v[0] * .6; c.look_at(t, cam.global_basis.y if k != 3 else cam.global_basis.y); c.fov = v[2]*1.6; await secs(.15); await snap("skin_%d" % k); k += 1
	# the bare arm: outside, inside, thumb side, and the inside of the wrist close up
	arm._model.find_children("Sleeve_*","MeshInstance3D",true,false).map(func(m): m.hide())
	for v in [[V(1,.15,0), V(0,0,.07), 24], [V(-1,.15,0), V(0,0,.07), 24], [V(.1,1,0), V(0,0,.07), 24], [V(-1,.1,0), V(0,0,.03), 10], [V(-.9,-.45,-.2), V(0,0,-.05), 14]]:
		arm.global_basis = cam.global_basis * Basis(V(1,0,0), PI/2); var t: Vector3 = arm.global_transform * v[1]; c.global_position = t + cam.global_basis * Basis(V(1,0,0), PI/2) * v[0] * .6; c.look_at(t, cam.global_basis.y); c.fov = v[2]*1.6; await secs(.15); await snap("skin_%d" % k); k += 1
# trips134: the hand with the pipe as a toad's, and as the night of Star Tincture
func trips134(_a) -> void:
	await own59(["LongPipe"]); var m: ShaderMaterial = WizardFigure.own_cloth(); var cam: Camera3D = pl.get_node("Head/Camera"); cam.make_current(); m.set_shader_parameter("toad", 1.0); pl.get_node("Reflection").set_process(false); await secs(.05); m.set_shader_parameter("toad", 1.0); await process_frame; await snap("trip_toad")

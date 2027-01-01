extends "shot59.gd"
# The whole hands (dev/hands/). pet134: stroking the cat, five moments, and from beside. arms134 <class|wand>: as own59, and prints how the arm gets there
func pet134(_a) -> void:
	main.get_node("Hud").hide(); await sky("day","clear"); var cat = main.find_child("Cat", true, false); var l = cat.get_node("LeanIn"); E27().lean_requested.emit(l); await secs(1.1); cat.set_process(true); var cam: Camera3D = pl.get_node("Head/Camera"); var arm = cat.get_node("PettingHand").get_node("%Arm")
	cat._stroke_in = -1.0; cat._stroke = -1.0; cat._withdrawn = 1.0; cat._strokes = 0; cat.stroke(); cat.set_process(false); var c := Camera3D.new(); root.add_child(c); c.cull_mask = cam.cull_mask; c.near = .01
	for k in 5:
		cat._stroke = [.25,.52,.95,1.35,1.75][k]; cat._move_hand(cam.global_transform); cam.make_current(); await secs(.1); await snap("pet_%d" % k); var p: Vector3 = arm.wrist(); print("PET %d eyes to wrist %.2f bent %.0f apart %.2f" % [k, p.distance_to(cam.global_position), rad_to_deg(arm.strain()), arm._apart.length()])
		if k in [1,3]: c.global_position = p+cam.global_basis*V(-.5,.25,-.25); c.look_at(p); c.fov = 55; c.make_current(); await secs(.05); await snap("pet_%ds" % k)
func arms134(a) -> void:
	await own59(a); var n := str(a[0])
	for u in 2:
		await lift_to(n, u)
		for arm in thing59(n).find_children("*","Node3D",true,false): if arm.has_method("reach_from"): print("ARM %s %d bent %.0f apart %.3f elbow %.0f" % [n, u, rad_to_deg(arm.strain()), arm._apart.length(), rad_to_deg(arm.forearm.angle_to(arm._upper))])

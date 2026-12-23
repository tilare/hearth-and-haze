extends "shot29.gd"
# The wardrobe. robes: closed, ajar and open; piece <n>: everything of one kind; dressed <outfit ids>: worn, before the mirror.
func W30(): return N("Wardrobe")
func robes(_a) -> void:
	await sky("day","clear"); at(V(-.2,.02,1.2), 180+12, -6); await secs(1.0); await snap("wr_far"); at(V(.7,.02,3.0), 180+2, -10); await secs(.5); await snap("wr_near")
	var c = N("Cat"); c._settle_at(main.find_child("CatSpots",true,false).get_node("Wardrobe")); W30()._place_doors(.2); await secs(.5); await snap("wr_cat"); eye(V(.7,2.2,3.7), c.global_position); await secs(.3); await snap("wr_cat2")
	at(V(1.5,3.0,3.0), 180, -50); eye(V(.8,3.2,3.2), V(.9,.6,4.8)); await secs(.3); await snap("wr_top"); at(V(.7,.02,3.0), 180, 0); use("Wardrobe","Interactable"); await secs(2.2); await snap("wr_open")
func piece(a) -> void:
	await sky("day","clear"); at(V(.7,.02,3.0), 180, 0); W30().find_all(); await secs(.5); use("Wardrobe","Interactable"); await secs(2.0); var w = W30(); var n := int(a[0]); w._turn_goal = 0; w.piece = n; w.chosen[n] = 0; w._show_choice(); await secs(.6)
	for i in WG().of_slot(n).size(): await snap("pc_%d_%d" % [n,i]); await act("shape_next"); await secs(.25)
func WG(): return load("res://player/wizard/wizard_garment.gd")
func locked(_a) -> void:
	at(V(.7,.02,3.0), 180, 0); await secs(.3); use("Wardrobe","Interactable"); await secs(2.0); var w = W30(); w.piece = 0; w.chosen[0] = 4; w._show_choice(); await secs(.3); await snap("pc_locked")
func dressed(a) -> void:
	# worn: before the mirror and on the own arm
	W30().find_all(); var w = W30(); for id in a: 
		for g in WG().all(): if str(g.id) == id: w.piece = g.slot; w.chosen[g.slot] = WG().of_slot(g.slot).find(g); w._wear()
	main.get_node("Hud").hide(); await sky("day","clear"); stand(V(0,1.6,1.6)); await secs(1.0); await snap("dr_%s" % a[0])
	at(V(-.4,.02,.4), 20, -6); E27().item_requested.emit(hold("LongPipe")); await secs(1.8); await snap("dr_%s_own" % a[0])
func topcat(_a) -> void:
	await sky("day","clear"); at(V(.7,.02,3.6), 180, 10); await secs(.3); var c = N("Cat"); c._settle_at(main.find_child("CatSpots",true,false).get_node("Wardrobe")); await secs(.6); c.get_node("Interactable").interact(); await secs(2.0); await snap("tc_1"); await act("use_item"); await secs(1.6); await snap("tc_2")
func swing(_a) -> void:
	# how far the hat's tip leaves its place when walking, turning and jumping
	await wiz(["none"]); var S: Skeleton3D = R()._body._skeleton; var hat := S.find_bone("hat_4"); var hd := S.find_bone("head"); var most := [0.0]; var last := [0.0]; var jig := [0.0]
	S.skeleton_updated.connect(func(): var q := (S.get_bone_global_pose(hd).basis*S.get_bone_global_rest(hd).basis.inverse()).orthonormalized().inverse()*(S.get_bone_global_pose(hat).basis*S.get_bone_global_rest(hat).basis.inverse()).orthonormalized(); var g := rad_to_deg(q.get_rotation_quaternion().get_angle()); most[0] = maxf(most[0],g); jig[0] += absf(g-last[0]); last[0] = g)
	await secs(1); for what in ["walk","turn","jump"]:
		most[0] = 0.0; jig[0] = 0.0; var t := 0.0
		while t < 3.0:
			if what == "walk": pl.global_position += Vector3(0,0,-1.6 if int(t)%2==0 else 1.6)*root.get_process_delta_time(); pl.velocity = Vector3(0,0,1.6)
			if what == "turn": pl.get_node("Head").rotation.y = sin(t*4.0)*1.2
			if what == "jump": pl.global_position.y = .02+absf(sin(t*4.0))*.45
			await process_frame; t += root.get_process_delta_time()
		print("SWING %s most %.1f deg, travel %.0f deg" % [what, most[0], jig[0]])

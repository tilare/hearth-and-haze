extends "res://dev/shot87.gd"
# now92 <time>: chandelier, planets, sheet, magic lantern (lit), hat on the mirror, cat in the window, signpost
func now92(a) -> void:
	await ready86(a[0]); var c = N("Cat"); c._settle_at(main.find_child("CatSpots",true,false).get_node("WindowSill")); await secs(.8)
	var f := Transform3D(Basis(V(.70710677,0,-.70710677),V(0,1,0),V(.70710677,0,.70710677)),V(-3.9598,0,-3.9598))
	await cam33(f*V(0,1.3,1.4), f*V(0,.7,0), 60, "n2_cat_"+a[0]); await cam33(f*V(-.5,1.2,.9), f*V(.3,.6,0), 60, "n2_catb_"+a[0])
	var m = N("Mirror").global_transform.orthonormalized(); await cam33(m*V(.6,1.75,1.1), m*V(.47,2.05,0), 50, "n2_hat_"+a[0]); await cam33(m*V(1.4,1.9,.5), m*V(.45,1.95,0), 45, "n2_hatb_"+a[0])
	await cam33(V(1.0,1.7,1.8), V(0,3.6,0), 60, "n2_chan_"+a[0]); await cam33(V(1.3,2.9,.9), V(0,3.25,0), 62, "n2_plan_"+a[0])
	var l = N("MagicLantern"); l._switch(true, false, false); await secs(5.0)
	await cam33(V(1.2,1.6,1.0), V(3.4,2.4,-2.08), 62, "n2_sheet_"+a[0]); await cam33(V(1.9,1.7,-.6), V(3.3,3.3,-2.08), 70, "n2_ropes_"+a[0])
	await cam33(V(1.5,1.9,1.0), V(1.0,2.1,1.7), 50, "n2_lens_"+a[0]); await cam33(V(.2,1.7,1.0), V(1.0,2.2,1.75), 55, "n2_lamp_"+a[0])
# moth92 <time>: the moths and the rail from near by, the lens, the sheet up and on its way
func moth92(a) -> void:
	await ready86(a[0]); var l = N("MagicLantern"); var h: Node3D = l.get_node("Hanging")
	await cam33(h.to_global(V(1.0,.05,.75)), h.to_global(V(1.25,.13,0)), 50, "n3_a_"+a[0]); await cam33(h.to_global(V(-1.1,-.3,.9)), h.to_global(V(-1.25,.05,0)), 55, "n3_b_"+a[0]); await cam33(h.to_global(V(0,-.9,2.6)), h.to_global(V(0,-.1,0)), 60, "n3_c_"+a[0])
	l._switch(true, false, false); await secs(5.0); await cam33(h.to_global(V(-1.0,-1.3,.8)), h.to_global(V(-1.3,-1.5,0)), 55, "n3_d_"+a[0]); await cam33(V(1.6,1.95,.9), V(1.0,2.05,1.45), 40, "n3_e_"+a[0]); await cam33(V(.5,2.0,2.3), V(1.0,2.1,1.8), 50, "n3_f_"+a[0])
	await cam33(V(.5,3.75,.75), V(.75,3.42,.3), 50, "n3_g_"+a[0]); await cam33(V(.2,3.15,.5), V(0,3.3,0), 70, "n3_h_"+a[0]); await cam33(V(-1.5,1.6,2.5), V(0,3.0,-.5), 75, "n3_i_"+a[0])
# open92 <time> [weather]: Star Tincture at its peak, from indoors, balcony and terrace
func open92(a) -> void:
	await calm(a[0], a[1] if a.size() > 1 else "clear"); main.get_node("Hud").hide(); T.begin(by52("star_tincture")); T.skip_stage(); T._process(.01); T._process(.01); await secs(4.0); var n: String = "_"+a[0]; print("COSMOS ", T.amount(&"cosmos"), " ", T.stage)
	var far := float(a[2]) if a.size() > 2 else 0.0
	if far > 0: T._elapsed = far*T.current.peak_seconds; await secs(1.0)
	await cam33(V(0,1.65,3.2), V(0,2.3,-3), 80, "op_room"+n); await cam33(V(-1.5,1.65,1), V(5,1.9,-1), 80, "op_east"+n); await cam33(V(0,1.65,-6.6), V(-6,.2,-30), 80, "op_vale"+n)
	await cam33(V(0,1.65,-8.0), V(0,4.0,0), 80, "op_tower"+n); await cam33(V(-5.6,1.65,-8.2), V(-1,2.2,-3), 80, "op_side"+n); await cam33(V(-4.73,1.75,-6.2), V(-4.9,.75,-7.4), 70, "op_tub"+n)
	await cam33(V(.9,1.65,-8.3), V(40,-14,-60), 80, "op_river"+n); await cam33(V(-5.5,1.7,-8.0), V(-40,-6,18), 80, "op_back"+n)
# isle92 <time> <share of the peak>: the land in pieces, from the railing, the terrace and from far off
func isle92(a) -> void:
	await calm(a[0], "clear"); main.get_node("Hud").hide(); T.begin(by52("star_tincture")); T.skip_stage(); T._process(.01); T._process(.01); T._elapsed = float(a[1])*T.current.peak_seconds; await secs(2.5); var n: String = "_"+a[0]+a[1]; print("ISLANDS ", T.islands())
	await cam33(V(0,1.65,-8.4), V(-46,-60,-187), 80, "is_village"+n); await cam33(V(1.2,1.65,-8.3), V(60,-30,-60), 80, "is_east"+n); await cam33(V(-6.3,1.7,-8.2), V(-60,-30,10), 80, "is_west"+n)
	await cam33(V(0,1.65,2.8), V(0,1.2,-6), 80, "is_room"+n); await cam33(V(260,60,180), V(-40,-70,-60), 70, "is_far"+n); await cam33(V(-6.4,1.7,-6), V(-30,-20,40), 80, "is_south"+n)
# whale92 <time> <share of its way ...>: the whale from the balcony, the room and beside it
func whale92(a) -> void:
	await calm(a[0], "clear"); main.get_node("Hud").hide(); T.begin(by52("star_tincture")); T.skip_stage(); T._process(.01); T._process(.01); var w = main.find_child("StarWhale", true, false); var n := 0
	T._elapsed = .4*T.current.peak_seconds; w._side = 1.0; await secs(1.5)
	for s in a.slice(1):
		w._begins = T.peak_progress() - float(s)*w.SECONDS/T.current.peak_seconds; await secs(.3); var p: Vector3 = w.global_position; print("WHALE ", w.along(), p)
		await cam33(V(-1.5,1.65,-8.2), p, 80, "wh_eye%s" % s); w._begins = T.peak_progress() - float(s)*w.SECONDS/T.current.peak_seconds; await secs(.1); p = w.global_position; await cam33(p + w.global_basis*V(17,3,-15), p, 65, "wh_near%s" % s)
# fog92 <time>: smoke as a nebula, indoors and in the full dome, then the cloud
func fog92(a) -> void:
	await calm(a[0], "clear"); main.get_node("Hud").hide(); T.begin(by52("star_tincture")); T.skip_stage(); T._process(.01); T._process(.01); await secs(1.5); var t = N("HotTub"); var d = t.get_node("Dome")
	var lib = load("res://smoke/smoke_library.tres")
	var make := func(k: int, p: Vector3, col: Color) -> void:
		var s = lib.shapes[k].scene.instantiate(); main.add_child(s); s.global_position = p; s.launch(V(0,0,-1)*.02, .8, col) if s.has_method("launch") else null
	print("SHAPES ", lib.shapes.map(func(s): return s.id)); for m in load("res://smoke/smoke_shape.gd").get_script_method_list(): if not m.name.begins_with("_"): print("SM ", m.name, m.args.map(func(q): return q.name))
	d.perform(&"set", [true], false); await secs(2.5); d.take_in(t.to_global(V(0,1.7,0)), 1.0, Color(.56,.90,.86)); d._settle(); await secs(3.0)
	await cam33(t.to_global(V(-.1,1.45,.2)), V(-40,0,-60), 75, "fo_in"); await cam33(V(-3.3,1.75,-6.2),V(-5.6,1.15,-7.4),66,"fo_dome")
	d.perform(&"set", [false], false); await secs(5.0); await cam33(V(-2.2,1.75,-6.9),V(-7,.6,-9),75,"fo_cloud"); await secs(5.0); await cam33(V(-2.2,1.75,-8.2),V(-9,-1,-14),75,"fo_cloud2")
# puffs92 <time> <shapes>: smoke in the room, seen while it rises
func puffs92(a) -> void:
	await calm(a[0], "clear"); main.get_node("Hud").hide(); T.begin(by52("star_tincture")); T.skip_stage(); T._process(.01); T._process(.01); await secs(1.5); var m = pl.get_node("Head/Camera/Mouth"); m.unlock_all()
	for id in a.slice(1):
		eye(V(.6,1.6,2.2),V(-1.2,1.7,-3.0)); await secs(.4); m.blow(m.puff if id == "puff" else m.library.find(id), .9, Color("7fe0d0"), m.global_transform)
		for t in 3: await secs([1.2,3.0,4.0][t]); eye(V(.6,1.6,2.2),V(-1.2,[1.7,2.3,3.0][t],-3.0)); await secs(.1); await snap("pu_%s_%d" % [id, t])
		await secs(3)

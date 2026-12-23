extends "shot33.gd"
# Portraits of everything, for judging the art style. portraits <time> [names]: every prop from the front, near.
func box36(n: Node) -> AABB:
	var b := AABB(); var first := true
	for q in n.find_children("*","MeshInstance3D",true,false)+([n] if n is MeshInstance3D else []):
		if not q.is_visible_in_tree() or not q.mesh or q.layers & 64 or "Beam" in str(q.name) or "Sheet" in str(q.name): continue
		var a: AABB = q.global_transform * q.get_aabb(); b = a if first else b.merge(a); first = false
	return b
func shoot36(n: Node, name: String, yaws: Array, pitch := 18.0, close := 1.0, fov := 32.0) -> void:
	var b := box36(n); var r: float = b.size.length()*.5; var c := b.get_center(); var i := 0
	for y in yaws:
		var d := Basis.from_euler(Vector3(deg_to_rad(-pitch), n.global_rotation.y+deg_to_rad(y), 0)).z * (r/sin(deg_to_rad(fov*.5))*.86*close)
		var in_room := Vector2(c.x,c.z).length() < 5.6; var p: Vector3 = c+d
		if in_room and Vector2(p.x,p.z).length() > 5.2 and p.z > -5: var q := Vector2(p.x,p.z).normalized()*5.2; p = Vector3(q.x,p.y,q.y)
		await cam33(p, c, fov, "%s_%d" % [name, i]); i += 1
func portraits(a) -> void:
	main.get_node("Hud").hide(); await sky(str(a[0]),"clear"); at(V(0,.02,.6), 0, 0); await secs(1.0); pl.get_node("Head/Camera/Hands").hide()
	var P = main.get_node("TowerRoom/Props"); var names: Array = a.slice(1) if a.size() > 1 else P.get_children().map(func(n): return str(n.name))
	for n in names:
		var q = P.get_node_or_null(str(n)); if not q: q = main.find_child(str(n), true, false)
		if q: await shoot36(q.get_node_or_null("Visual") if q.has_node("Visual") else q, "po_"+str(n), [25,-35] if a.size() < 9 else [25])
# look36 <name> <from x y z> <to x y z> <fov> [time]
func look36(a) -> void:
	main.get_node("Hud").hide(); await sky(str(a[8]) if a.size() > 8 else "day","clear"); at(V(0,.02,.6), 0, 0); await secs(1.0); var f: Array = Array(a).map(func(x): return float(str(x))); await cam33(V(f[1],f[2],f[3]), V(f[4],f[5],f[6]), f[7], str(a[0]))
# near36 <time>: the four things the user named, close up
func near36(a) -> void:
	var t := str(a[0]); main.get_node("Hud").hide(); await sky(t,"clear"); at(V(0,.02,.6), 0, 0); await secs(1.2); pl.get_node("Head/Camera/Hands").hide()
	for q in [["PipeStand",V(.1,1.25,.95),V(0,.86,0),40,"pipes"],["PipeStand",V(.0,1.08,.42),V(0,.93,0),42,"jars"],["ApothecaryTable",V(.42,1.02,.52),V(.48,.84,.22),36,"tabs"],["ApothecaryTable",V(.1,1.1,.4),V(.0,.9,-.15),50,"table"],["PipeStand",V(.2,1.62,.75),V(.02,1.33,.1),45,"pipe"],["PipeStand",V(.52,1.52,.55),V(.28,1.36,.1),30,"bowl"],["ApothecaryTable",V(.80,1.0,.44),V(.74,.88,.16),32,"venom"],["Kitchen",V(.28,1.12,.32),V(.14,.94,.02),40,"cup"],["Kitchen",V(-.45,1.35,1.0),V(-.45,.95,0),45,"stove"],["Kitchen",V(.45,1.35,1.0),V(.45,1.0,0),45,"tins"],["Kitchen",V(0,1.5,2.3),V(0,1.1,0),55,"tea"],["OrbAlcove",V(0,1.55,1.7),V(0,1.2,0),45,"orbn"],["OrbAlcove",V(.3,1.6,3.0),V(0,1.2,0),50,"orbf"]]:
		if a.size() > 1 and not q[4] in a.slice(1): continue
		var n = N(q[0]); if q[0] == "ApothecaryTable": n.get_node("Visual/VenomVial").visible = true
		await cam33(n.to_global(q[1]), n.to_global(q[2]), q[3], "n_"+q[4])

# closer <time> [names]: details of what was made by hand, and the characters
func closer(a) -> void:
	main.get_node("Hud").hide(); await sky(str(a[0]),"clear"); at(V(0,.02,.6), 0, 0); await secs(1.2); pl.get_node("Head/Camera/Hands").hide()
	for q in [["Fireplace",V(.2,1.1,2.0),V(0,.75,0),55,"hearth"],["Fireplace",V(.5,2.0,.8),V(.45,1.65,-.1),50,"mantel"],["ApothecaryTable",V(-.45,1.35,.75),V(-.66,1.08,0),45,"keg"],["ApothecaryTable",V(.1,.75,1.0),V(.05,.35,0),50,"shelf"],["RecordPlayer",V(.35,1.55,.75),V(0,1.15,0),50,"gramophone"],["Cat",V(.35,.75,.75),V(0,.12,0),40,"cat"],["Toad",V(.25,.95,.85),V(0,.62,0),38,"toad"],["Skull",V(.12,.32,.55),V(0,.17,0),36,"skull"],["RavenPerch",V(.5,1.75,.85),V(0,1.55,0),40,"raven"],["Telescope",V(.9,1.7,1.4),V(0,1.1,0),45,"scope"],["LuteStand",V(.3,1.2,1.1),V(0,.6,0),50,"lutes"],["MoodyPlant",V(.4,1.1,1.0),V(0,.6,0),50,"plant"],["TrinketShelf",V(.2,.35,1.0),V(0,.05,0),50,"trinkets"],["Armchair",V(.9,1.4,1.6),V(0,.6,0),50,"chair"]]:
		if a.size() > 1 and not q[4] in a.slice(1): continue
		var n = N(q[0]) if main.has_node(P+q[0]) else null
		if n == null: print("NO ", q[0]); continue
		if n.has_node("Visual") == false: pass
		var t: Transform3D = n.global_transform.orthonormalized(); await cam33(t*q[1], t*q[2], q[3], "c_"+q[4])
	if a.size() == 1 or "top" in a.slice(1):
		await cam33(V(1.0,2.6,1.6), V(0,3.45,0), 50, "c_chandelier"); await cam33(V(-1.2,1.2,1.6), V(.3,0,.1), 60, "c_rug"); await cam33(V(-2.0,.45,2.8), V(-2.6,0,3.6), 55, "c_floor"); await cam33(V(-1.5,1.6,2.6), V(-3.2,1.9,4.6), 45, "c_stones")

# faraway: the village and what else lies in the valley, through a long lens; the raven on its perch
func faraway(_a) -> void:
	main.get_node("Hud").hide(); await sky("day","clear"); at(V(0,.02,-6.5), 0, 0); await secs(1.0); pl.get_node("Head/Camera/Hands").hide()
	await cam33(V(0,3.5,-10), V(-45,-55,-190), 26, "f_village"); await cam33(V(0,3.5,-10), V(40,-60,-150), 40, "f_river"); await cam33(V(6,3.0,-9), V(120,-10,-240), 40, "f_mountain"); await cam33(V(0,3.5,-10), V(-90,-55,-120), 34, "f_west")
	var p = N("RavenPerch"); var r = p.get_node("Raven"); r.show(); r.process_mode = Node.PROCESS_MODE_DISABLED; r.position = V(0,0,0); await secs(.3); var t: Transform3D = p.global_transform
	await cam33(t*V(.45,1.8,.75), t*V(0,1.62,0), 32, "f_raven")
	await cam33(V(16,2,-22), V(0,1.5,-2), 45, "f_tower")

# faces: what the faces of Toad Venom look like on the things that have them, while it wears off
func faces(_a) -> void:
	main.get_node("Hud").hide(); await sky("day","clear"); at(V(0,.02,.6), 0, 0); pl.get_node("Head/Camera/Hands").hide(); await secs(1.0)
	for f in main.find_children("TripFace*","",true,false): f.set_process(false); f.show(); f.scale = f.scale if f.scale.x > .01 else Vector3.ONE
	for q in [["PipeStand",V(.4,1.2,1.7),V(0,.7,0)],["Fireplace",V(.5,1.6,2.9),V(0,1.2,0)],["ApothecaryTable",V(-.5,1.4,1.2),V(-.7,1.1,0)],["OrbAlcove",V(.3,1.5,2.4),V(0,1.2,0)],["Armchair",V(.5,1.3,1.5),V(0,.8,0)],["RecordPlayer",V(.4,1.4,1.5),V(0,.8,0)]]:
		var t: Transform3D = N(q[0]).global_transform; await cam33(t*q[1], t*q[2], 50, "t_"+q[0])

# wardrobe37 [frames]: the doors opening, picture by picture
func wardrobe37(_a) -> void:
	main.get_node("Hud").hide(); await sky("day","clear"); var w = N("Wardrobe"); var t: Transform3D = w.global_transform; at(V(.7,.02,3.0), 180, 0); await secs(1.0)
	await cam33(t*V(.0,1.25,2.4), t*V(0,1.0,0), 50, "w_shut"); w._move_doors(w.OPEN_ANGLE); w._show_choice()
	var c: Camera3D = root.get_viewport().get_camera_3d()
	for i in 9:
		await secs(.09); await snap("w_o%d" % i)
	await secs(.6); await snap("w_open"); await cam33(t*V(.0,.95,1.3), t*V(0,.85,0), 60, "w_in"); await cam33(t*V(1.3,1.5,1.5), t*V(0,.9,0), 50, "w_side")
	var k = N("Cat"); k._settle_at(main.find_child("CatSpots",true,false).get_node("Wardrobe")); w._move_doors(0.0); await secs(1.2); await cam33(t*V(.3,2.3,1.5), t*V(0,1.6,0), 50, "w_cat")

# valley37 [day|night|...]: the valley from everywhere it can be seen, and the land behind the tower
func valley37(a) -> void:
	var tod: String = a[0] if a.size() > 0 else "day"; main.get_node("Hud").hide(); await sky(tod,"clear"); at(V(0,.02,-6.5), 0, 0); await secs(1.0); pl.get_node("Head/Camera/Hands").hide()
	var s := "v_"+tod+"_"
	await cam33(V(0,3.5,-10), V(-45,-55,-190), 16, s+"village"); await cam33(V(0,3.5,-10), V(-45,-53,-190), 8, s+"village2"); await cam33(V(0,3.5,-10), V(-100,-65,-140), 22, s+"farms"); await cam33(V(0,3.5,-10), V(36,-66,-183), 14, s+"bridge"); await cam33(V(0,3.5,-10), V(-92,-58,-168), 9, s+"mill"); await cam33(V(0,3.5,-10), V(178,-45,-198), 13, s+"ruin")
	await cam33(V(3.0,1.65,-6.9), V(30,-4,14), 75, s+"east"); await cam33(V(-3.0,1.65,-6.9), V(-30,-4,14), 75, s+"west"); await cam33(V(2.9,1.65,-7.4), V(40,-12,-5), 75, s+"east2"); await cam33(V(-2.9,1.65,-7.4), V(-40,-12,-5), 75, s+"west2")
	await cam33(V(0,60,-60), V(0,-60,160), 70, s+"south"); await cam33(V(0,40,40), V(60,-65,160), 45, s+"southfarm")
	var b = main.find_child("Balloon",true,false); if b: 
		b.visible = true; b.set_process(false); var p: Vector3 = b.global_position; await cam33(p+V(10,-6,34), p+V(0,-2,0), 45, s+"balloon"); await cam33(p+V(3,-12,9), p+V(0,-12.6,0), 40, s+"basket")
	var f = main.find_child("Flock",true,false); if f: 
		f.show(); var c = f.get_child(0); var q: Vector3 = c.global_position; await cam33(q+V(2,1.4,3), q, 40, s+"bird")

# tea37: the jars, the tea of every leaf at every height, tilted, in the hand and at the lips
func tea37(a) -> void:
	var tod: String = a[0] if a.size() > 0 else "day"; main.get_node("Hud").hide(); await sky(tod,"clear"); var k = N("Kitchen"); at(V(-2.6,.02,.6), 100, -20); await secs(1.0); pl.get_node("Head/Camera/Hands").hide()
	await cam33(k.to_global(V(.80,1.22,.45)), k.to_global(V(.80,1.02,-.2)), 45, "te_jars_"+tod); await cam33(k.to_global(V(.62,1.12,.10)), k.to_global(V(.62,1.02,-.23)), 42, "te_near_"+tod); await cam33(k.to_global(V(1.0,1.12,.12)), k.to_global(V(1.0,1.02,-.2)), 42, "te_near2_"+tod)
	var c = k._cup; var p: Vector3 = c.global_position; var i := 0
	for t in k.teas:
		c.tea = t; c.fill = [1.0,.8,.6,1.0][i]; await cam33(p+k.global_basis*V(.03,.24,.13), p+V(0,.06,0), 34, "te_cup%d_%s" % [i,tod]); i += 1
	c.fill = .8; k._cup_home.request(); await secs(1.5); pl.get_node("Head/Camera/Hands").show(); pl.get_node("Head/Camera").make_current(); await secs(.3); await snap("te_own_"+tod); c.fill = .5; c.set_process(false); c.lift = 1.0; await secs(.2); c.set_process(true); c.raised = true; await secs(.7); await snap("te_sip_"+tod)

# doses37 <venom|tabs>: how a dose is taken, picture by picture, from the player's own eyes
func doses37(a) -> void:
	main.get_node("Hud").hide(); await sky("day","clear"); var T = N("ApothecaryTable"); var w: String = a[0]; var x := .74 if w == "venom" else .5
	var g := func(x1,y,z) -> Vector3: return T.to_global(V(x1,y,z))
	T._show_venom(true); var stand: Vector3 = g.call(x-.1,0,.85); at(stand, 0, 0); await secs(.6); var cam: Camera3D = pl.get_node("Head/Camera"); var d: Vector3 = cam.global_position.direction_to(g.call(x,.92,.18)); at(stand, rad_to_deg(atan2(-d.x,-d.z)), rad_to_deg(asin(d.y))); await secs(.6)
	T.get_node("ToadVenom" if w == "venom" else "PrismTabs").interact()
	for i in 14: await secs(.24); await snap("d_%s%02d" % [w,i])
	await secs(1.0); await cam33(g.call(x+.03,1.02,.52), g.call(x,.87,.18), 34, "d_%s_end" % w)

# flames37 <time>: every kind of candle, near
func flames37(a) -> void:
	main.get_node("Hud").hide(); await sky(a[0],"clear"); at(V(0,.02,.6), 0, 0); await secs(1.0); pl.get_node("Head/Camera/Hands").hide(); var R = main.get_node("TowerRoom")
	var c: Vector3 = R.get_node("FloatingCandles/Candle").global_position; R.get_node("FloatingCandles/Candle").set_process(false); await cam33(c+V(.3,.12,.35), c+V(0,.08,0), 32, "fl_float_"+a[0]); await snap("fl_float2_"+a[0]); await cam33(c+V(.1,.5,.1), c+V(0,.08,0), 32, "fl_above_"+a[0]); await cam33(V(0,1.65,2.6), V(-1.0,2.9,0), 60, "fl_room_"+a[0])
	var f = N("Fireplace"); await cam33(f.to_global(V(.86,1.86,.6)), f.to_global(V(.86,1.76,0)), 34, "fl_mantel_"+a[0]); var h: Vector3 = R.get_node("Decor/ChandelierFlame3").global_position; await cam33(h+V(.1,-.35,-.9), h, 40, "fl_chan_"+a[0])
	var k = N("Kitchen"); await cam33(k.to_global(V(.14,1.12,.28)), k.to_global(V(.14,1.0,-.27)), 34, "fl_kitchen_"+a[0]); await cam33(V(-4.6,3.2,.4), V(-5.3,3.05,-.13), 40, "fl_shelf_"+a[0])
	var l = main.find_child("TableLantern",true,false); if l: l._toggle() if not l.lit else null; await secs(1.0); var q: Vector3 = l.get_node("%LanternFlame").global_position; await cam33(q+V(-.3,.12,.35), q, 40, "fl_lantern_"+a[0])

# plant37: the plant from soaked to dry, young and in bloom
func plant37(_a) -> void:
	main.get_node("Hud").hide(); await sky("day","clear"); at(V(0,.02,.6), 0, 0); await secs(.5); pl.get_node("Head/Camera/Hands").hide(); var p = N("MoodyPlant"); var i := 0
	for q in [[.6,1.0,0.0],[.0,1.0,1.0],[.0,1.0,1.0],[.0,.45,1.0],[1.2,1.0,.6],[.12,1.0,.5]]:
		p.water = q[0]; p.growth = q[1]; p._bloomed = q[1] >= 1.0; p._droop = q[2]; await secs(.1); p._droop = q[2]; await cam33(p.to_global(V(.25,.95,1.15) if i != 2 else V(-1.0,.55,.55)), p.to_global(V(0,.42,0)), 45, "pl_%d" % i); i += 1

# raven37: the raven on its perch, near. door37: the little door and its fire
func raven37(_a) -> void:
	main.get_node("Hud").hide(); await sky("day","clear"); at(V(-1.0,.02,-7.0), 0, 0); var p = N("RavenPerch"); await secs(.5); pl.get_node("Head/Camera/Hands").hide(); p.call_raven()
	await secs(9.0); var r = p.find_child("Raven",true,false); var c: Vector3 = r.global_position; await cam33(c+V(.55,.25,.7), c+V(0,.14,0), 36, "rv_0"); await cam33(c+V(-.1,.2,.85), c+V(0,.14,0), 34, "rv_1"); await cam33(c+V(.62,.35,.05), c+V(0,.24,.05), 24, "rv_2")
func door37(_a) -> void:
	main.get_node("Hud").hide(); await sky("night","clear"); at(V(0,.02,.6), 0, 0); await secs(.6); pl.get_node("Head/Camera/Hands").hide(); var d = N("SmallDoor"); await cam33(d.to_global(V(.1,.3,.8)), d.to_global(V(0,.15,0)), 36, "dr_0")

# soft38: Max Beauty with shadow maps of 8192 and of 4096
func soft38(_a) -> void:
	main.get_node("Hud").hide(); await sky("sunset","clear"); var S = root.get_node("Settings"); S._loading = true; S.quality = 1; S._loading = false; S.quality_changed.emit(); at(V(0,.02,.6), 0, 0); await secs(1.5); pl.get_node("Head/Camera/Hands").hide()
	for q in [[V(.8,1.6,-2.2),V(1.6,0,.2),"floor"],[V(.4,1.6,1.4),V(3.5,1.4,4.2),"wall"],[V(-1.5,1.6,-.6),V(-3.2,.1,-1.2),"globe"]]:
		for f in [8192,4096]: RenderingServer.directional_shadow_atlas_set_size(f,true); root.positional_shadow_atlas_size = f; await secs(.4); await cam33(q[0], q[1], 34, "so_%s%d" % [q[2],f])

# lids38: the cat's eyes open, half shut and shut, from the front and from the side
func lids38(_a) -> void:
	main.get_node("Hud").hide(); await sky("day","clear"); at(V(0,.02,.6), 0, 0); await secs(1.0); pl.get_node("Head/Camera/Hands").hide(); var c = N("Cat"); c.set_process(false); var h: Node3D = c.get_node("Visual/Head"); var t: Transform3D = h.global_transform.orthonormalized()
	for i in 3:
		for lid in c._eyelids: lid.set_instance_shader_parameter("open", 1.0-i*.5)
		await cam33(t*V(.03,.04,.42), t*V(0,.01,.05), 32, "lid_%d" % i); await cam33(t*V(.28,.03,.30), t*V(.02,.01,.05), 32, "lids_%d" % i)
# red38: the eyes in the mirror after some hits: <hits> ...
func red38(a) -> void:
	main.get_node("Hud").hide(); await sky("day","clear"); await secs(.6); stand(V(0,1.5,.62) if not "far" in a else V(0,1.5,1.1)); var b = pl.get_node("Buzz")
	for h in a:
		b.levels[&"joint"] = 0.0
		for i in int(str(h)): b.levels[&"joint"] += (1.0-b.levels[&"joint"])*.12
		if str(h) == "far": continue
		if not "far" in a: pl.get_node("Head/Camera").fov = 32
		await secs(4.0); while main.find_child("Reflection",true,false)._pose.lids > .6: await process_frame
		print("RED ", h, " ", b.levels[&"joint"], " ", b.redness()); await snap("red_%s%s" % [str(h), "f" if "far" in a else ""])
func tub39(a) -> void:
	# tub39 <time> [weather]: the terrace with the hot tub, from all sides and from the water
	await sky(a[0], a[1] if a.size() > 1 else "clear"); await secs(2.5); var t = N("HotTub"); if a.size() > 2: root.get_node("Events").slow_changes_skipped.emit(); await secs(1.5)
	var n: String = "_"+a[0]+("_"+a[1] if a.size() > 1 else "")
	for q in [["arch",V(.2,1.62,-5.9),V(-5,.7,-7.4),62],["door",V(-1.6,1.62,-7.2),V(-5.6,.6,-7.3),66],["near",V(-3.3,1.62,-6.2),V(-5.6,.5,-7.4),66],["side",V(-4.3,1.62,-8.7),V(-5.4,.4,-6.9),68],["out",V(-7.5,3.4,-12.5),V(-3.6,.2,-6.9),52],["top",V(-3.6,10,-6.6),V(-3.6,0,-6.61),44]]:
		cam33(q[1],q[2],q[3]); await secs(.35); await snap("tub_"+q[0]+n)
	eye_back(); await tubseats(n)
func tubseats(n: String) -> void:
	var t = N("HotTub"); var h = pl.get_node("Head"); pl.global_position = t.to_global(V(-.1,.2,.2)); h.global_rotation = V(-.5,1.3,0); await secs(1.2); await snap("tub_wade"+n); h.global_rotation = V(-.9,2.4,0); await secs(.3); await snap("tub_wade2"+n)
	for q in [["s1","WaterSeats/Seat1"],["s2","WaterSeats/Seat2"],["s3","WaterSeats/Seat3"],["edge","EdgeSeat"],["bench","BenchSeat"]]:
		t.get_node(q[1]).interactable.interact(); await secs(2.2); await snap("tub_%s%s" % [q[0],n]); pl.get_up(); await secs(1.4)
func round40(a) -> void:
	# round40 <time> <weather>: the weather from the tub and the terrace, in every direction
	await sky(a[0],a[1]); await secs(5.0); var k := 0
	for q in [[V(-5.3,1.5,-7.3),V(-12,2,-7.3)],[V(-5.3,1.5,-7.3),V(-9,2,-1)],[V(-5.9,1.6,-6.2),V(-7,1.2,6)],[V(-5.3,1.5,-7.3),V(0,1.8,-7)],[V(2.6,1.6,-6.2),V(9,1.5,2)],[V(0,1.6,1),V(0,1.7,-8)],[V(-2.6,1.7,-2.4),V(-5,1.9,-5)],[V(0,1.6,-2),V(0,5,4)]]:
		k += 1; cam33(q[0],q[1],72); await secs(.4); await snap("ro%d_%s_%s" % [k,a[0],a[1]])
func eye_back() -> void: pl.get_viewport().get_camera_3d(); pl.get_node("Head/Camera").make_current()
func portal39(a) -> void:
	await sky(a[0],"clear"); await secs(.6); at(V(1.0,0,-7.4),-14,-6); await secs(.3); N("FishingSpot").get_node("Interactable").interact(); await secs(1.6); Input.mouse_mode = 2; pl.set_process(false); var r = rod(); var n: String = "_"+a[0]
	Input.action_press("use_item"); await secs(1.0); Input.action_release("use_item"); await secs(.35); await snap("po_cast1"+n); await secs(.4); await snap("po_cast2"+n); await secs(.5); await snap("po_cast3"+n); await secs(3); await snap("po_wait"+n)
	r.bite(); await secs(.6); await snap("po_bite"+n); r.caught = load("res://fishing/catch_library.gd").find(&"left_boot"); Input.action_press("use_item"); for i in 40:
		await secs(.12)
		if r._model: break
	await secs(.1); await snap("po_out"+n); await secs(3.0); Input.action_release("use_item"); await secs(.6); await snap("po_show"+n); Input.action_press("use_item"); await secs(.4); Input.action_release("use_item"); await snap("po_throw"+n); await secs(.8); await snap("po_gone"+n); await secs(1.6); await snap("po_shut"+n)
	cam33(V(.3,1.62,-2.5),V(1.2,1.2,-9),70); r._cast() if r.has_method("_cast") else null; await secs(2.5); await snap("po_room"+n)
func fungi39(_a) -> void:
	await sky("day","clear"); var T = root.get_node("Trips"); T.begin(T.all.filter(func(t): return str(t.id) == "moon_caps")[0]); T._elapsed = 60.0; await secs(4.0)
	for q in [["room1",V(0,1.7,-1.5),V(4,.4,3)],["room2",V(0,1.7,1.5),V(-4,.3,-3)],["room3",V(-.5,1.7,-.5),V(4.5,.5,-3)],["room4",V(.5,1.7,-.5),V(-3,.3,4.2)],["beams",V(0,1.6,1.0),V(-3,4.4,-4)],["mantel",V(3.0,1.8,.2),V(5,1.6,.3)],["hourglass",V(-1.2,1.62,-3.0),V(-1.9,.8,-4.5)],["kitchen",V(-3.3,1.62,1.6),V(-5.2,.9,1.0)],["jar",V(1.2,1.62,-3.2),V(2.35,.9,-4.4)],["mirror",V(-1.2,1.62,2.7),V(-2.1,1.0,4.5)],["doorout",V(-5.0,.16,-.66),V(0,.35,-.1)],["doorin",V(-2.6,.5,-.5),V(-5.4,.25,-.7)],["plant",V(-2.9,1.5,-1.4),V(-4.5,.4,-2.4)],["wardrobe",V(.4,1.62,2.6),V(.9,.8,5)]]:
		cam33(q[1],q[2],70); await secs(.35); await snap("fu_"+q[0])
# menuview41 <time>: the main menu's view without its words, for the launcher (launcher/pictures/). SIZE=1920x1080
func menuview41(a) -> void:
	await sky(a[0],"clear"); await secs(.5); var o = main.get_node("Opening"); o.begin(); main.get_node("Hud").hide()
	for n in ["Title","Line","Ask"]: o.get_node(n).hide()
	await secs(6); await process_frame; root.get_texture().get_image().save_png(out+"menu_"+a[0]+".png")

extends "shot36.gd"
# Pictures for the readme, in full size: printf 'rooms\n' | SHOT=shot42 SIZE=1920x1080 bash dev/snap.sh, then choose and put them into docs/
func snap(n: String) -> void:
	main.get_node("Hud").hide(); await process_frame; await process_frame; var im := root.get_texture().get_image(); im.resize(1920,1080,Image.INTERPOLATE_LANCZOS); im.save_png(out+n+".png")
func calm(t: String, w: String) -> void:
	main.get_node("Hud").hide(); await sky(t,w); at(V(0,.02,.6),0,0); await secs(1.5); pl.get_node("Head/Camera/Hands").hide()
func rooms(_a) -> void:
	await calm("sunset","clear"); await cam33(V(-3.9,1.75,1.2),V(2.4,1.15,-.5),72,"d_room1"); await cam33(V(-1.0,1.7,-4.6),V(.9,1.2,2.2),74,"d_room2"); await cam33(V(-3.3,1.9,3.0),V(1.6,1.2,-2.0),74,"d_room3"); await cam33(V(2.6,1.7,3.6),V(-1.6,1.1,-1.8),74,"d_room4")
func evening(_a) -> void:
	await calm("night","clear"); var c = N("Cat"); await cam33(V(-.6,1.35,1.6),V(3.4,.95,-.2),62,"d_hearth1"); await cam33(V(-1.4,1.2,-.9),V(3.2,1.0,.8),62,"d_hearth2"); await cam33(V(-3.9,1.75,1.2),V(2.4,1.15,-.5),72,"d_night"); print("CAT ", c.global_position)
	for s in c._spots(): print("SPOT ", s.name, " ", s.global_position)
func outside(a) -> void:
	await calm(a[0],a[1]); await secs(4); var n: String = "_%s_%s" % [a[0],a[1]]
	await cam33(V(-4.3,1.75,-8.9),V(-5.4,.5,-6.6),66,"d_tub1"+n); await cam33(V(-2.4,1.8,-6.3),V(-6.6,.7,-8.4),70,"d_tub2"+n); await cam33(V(-.6,1.65,-5.0),V(.2,1.35,-10),72,"d_porch1"+n); await cam33(V(-1.9,1.7,-6.4),V(3.4,1.0,-7.8),68,"d_porch2"+n); await cam33(V(6.5,3.6,-15),V(-1.4,1.2,-6),52,"d_tower"+n)
func cat42(_a) -> void:
	await calm("sunset","clear"); var c = N("Cat"); var i := 0
	for s in c._spots(): c._settle_at(s); await secs(.6); var t: Transform3D = c.global_transform.orthonormalized(); await cam33(t*V(.55,.55,1.0),t*V(0,.12,0),40,"d_cat%d" % i); i += 1
func globe42(_a) -> void:
	await calm("night","clear"); var g = N("Aquarium")
	for d in lib(): if d.kind == 2: for n in d.most: g._add(d, V(randf()*.3-.15,randf()*.3-.1,randf()*.3-.1))
	await secs(7); await cam33(g.to_global(V(.55,1.25,1.15)),g.to_global(V(0,.98,0)),46,"d_globe1"); await cam33(g.to_global(V(1.1,1.5,1.7)),g.to_global(V(-.1,.95,0)),50,"d_globe2")
func smoke42(_a) -> void:
	await calm("sunset","clear"); var m = pl.get_node("Head/Camera/Mouth"); m.unlock_all(); C.speed = 0; var s = m.blow(m.library.find("ship"), 1.0, Color("e8dcc8"), Transform3D(Basis.looking_at(V(-1.2,.12,-3)), V(.9,1.5,1.4))); await secs(2.6)
	var o: Vector3 = s.global_position; print("SHIP ", o); await cam33(o+V(.5,-.15,2.2), o+V(.1,.12,0), 60, "d_smoke1"); await cam33(o+V(-1.9,-.1,1.3), o+V(0,.1,0), 62, "d_smoke2"); await cam33(o+V(1.7,-.2,1.6), o+V(0,.12,0), 62, "d_smoke3")
func banner42(_a) -> void:
	await sky("sunset","clear"); await secs(.5); var o = main.get_node("Opening"); o.begin(); o.get_node("Ask").hide(); o.get_node("Line").text = o.FIRST_LINE; await secs(6); await snap("d_banner")
func toad42(_a) -> void:
	await calm("sunset","clear"); var t = N("Toad").global_transform.orthonormalized(); await cam33(t*V(-.5,.95,1.5),t*V(-.05,.55,0),44,"d_toad"); var k = N("Skull").global_transform.orthonormalized(); await cam33(k*V(.3,.3,.75),k*V(0,.13,0),36,"d_skull")

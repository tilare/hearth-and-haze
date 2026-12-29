extends "res://dev/shot85.gd"
# What was made anew at the end of 2026, in the room:
# keeps86 <time>  every keepsake in its place   shelf86 <time>  the raven's shelf, full   hook86 <time> <catch ids>  on the line, before the eyes
func ready86(t: String) -> void:
	main.get_node("Hud").hide(); at(V(0,.02,.6), 0, 0); await sky(t,"clear"); await secs(1.0); root.get_node("Events").slow_changes_skipped.emit(); pl.get_node("Head/Camera/Hands").hide(); pl.get_node("Head/Camera").current = false
func keeps86(a) -> void:
	await ready86(a[0]); var k = main.find_child("Keepsakes", true, false)
	for c in k.get_children(): c.show(); if c.has_node("Thing"): c.get_node("Thing").show()
	await secs(1.0)
	for q in [["Gnome",V(.62,.12,.22),V(0,-.18,0),40],["PubSign",V(-1.25,-.25,-.25),V(0,-.12,0),32],["Weathervane",V(-1.0,.10,.75),V(0,-.15,0),36],["Signpost",V(1.2,.25,1.35),V(0,-.35,0),42],["BottledMessage",V(-.35,.05,.62),V(0,-.15,0),36],["SmallCloud",V(1.1,-.05,.45),V(0,-.18,0),40]]:
		var o: Vector3 = k.get_node(q[0]).global_position; await cam33(o+q[1], o+q[2], q[3], "k8_%s_%s" % [q[0], a[0]])
func shelf86(a) -> void:
	await ready86(a[0]); var s = N("TrinketShelf"); s.fill(); await secs(1.5); var v = s.get_node("Visual")
	for q in [["all",V(0,.55,1.5),V(0,.25,0),46],["low",V(-.1,.30,.75),V(-.12,.08,.13),44],["up",V(-.05,.80,.75),V(-.08,.56,.13),52],["rack",V(.55,.35,.70),V(.45,.10,.13),36]]: await cam33(v.to_global(q[1]), v.to_global(q[2]), q[3], "s8_%s_%s" % [q[0], a[0]])
func hook86(a) -> void:
	await ready86(a[0]); var i := 0
	for n in a.slice(1):
		var c = load("res://fishing/models/%s.tscn" % n).instantiate(); main.add_child(c); c.global_position = V(-4.4,1.75,-6.2); c.rotation_degrees.y = 25; await cam33(V(-4.0,1.62,-5.25), V(-4.4,1.52,-6.2), 34, "h8_%s" % n); c.queue_free()
# greens86 <time>  what grows and hangs
func greens86(a) -> void:
	await ready86(a[0]); var h = main.get_node("TowerRoom/Furnishings/Hanging"); var o := func(n): return h.get_node(n).global_position
	var L: Node3D = main.find_child("Litter", true, false); main.find_child("WeatherEffects", true, false).set_process(false)
	for c in L.get_children(): c.show()
	await cam33(V(1.6,1.6,-7.2), V(2.82,.75,-5.72), 45, "g8_lemon_"+a[0]); await cam33(V(-.9,1.6,-7.4), V(-1.98,.95,-8.59), 45, "g8_box_"+a[0]); await cam33(V(-.5,1.9,-7.6), V(-1.157,2.4,-8.614), 45, "g8_fern_"+a[0])
	await cam33(V(-2.2,3.3,.9), o.call("Bat")+V(0,-.2,0), 32, "g8_bat_"+a[0]); await cam33(V(-3.4,3.1,-.3), V(-3.4,3.9,-1.7), 55, "g8_h1_"+a[0]); await cam33(V(3.6,3.1,.3), V(3.6,3.9,1.7), 55, "g8_h2_"+a[0]); await cam33(V(3.6,3.1,-.3), V(3.6,3.9,-1.7), 50, "g8_h3_"+a[0]); await cam33(V(-3.55,3.1,.3), V(-3.55,3.9,1.7), 50, "g8_h4_"+a[0])
	await cam33(V(-1.0,.55,-6.3), V(-1.35,.0,-7.1), 45, "g8_leaf_"+a[0])
# orbs86 <visions, or all>  the small worlds of the orb, without the glass
func orbs86(a) -> void:
	main.hide(); main.process_mode = Node.PROCESS_MODE_DISABLED; var l := []; for f in ResourceLoader.list_directory("res://visions/scenes"): if a[0]=="all" or f.get_basename() in a: l.append(f)
	for f in l:
		var v := SubViewport.new(); v.own_world_3d = true; v.size = Vector2i(720,720); v.msaa_3d = Viewport.MSAA_4X; v.render_target_update_mode = SubViewport.UPDATE_ALWAYS; root.add_child(v); v.add_child(load("res://visions/scenes/"+f).instantiate()); await secs(1.6); await process_frame
		v.get_texture().get_image().save_png("res://dev/s9_v8_%s.png" % f.get_basename()); v.queue_free()

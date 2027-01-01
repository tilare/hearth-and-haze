extends "shot87.gd"
# Paper things, stage 5 of the old models: SHOT=shot129 SIZE=1400x900 bash dev/snap.sh
# sleeves129 <time> all sleeves in a row; post129 <time> tray with envelope, with pouch, the rack, a letter in hand
func sleeves129(a) -> void:
	await calm(a[0], "clear"); var s: PackedScene = load("res://props/record_sleeve.tscn"); var i := 0; var o := Node3D.new(); main.add_child(o); o.global_position = V(0, 1.1, .2)
	for f in DirAccess.get_files_at("res://records"):
		if not f.ends_with(".tres"): continue
		var q = s.instantiate(); o.add_child(q); q.position = V((i % 4 - 1.5) * .33, .34 * (1 - i / 4), 0); q.show_record(load("res://records/" + f)); i += 1
	var l := OmniLight3D.new(); o.add_child(l); l.position = V(-.5, .9, 1.2); l.light_energy = .6; l.omni_range = 4.0
	await cam33(V(0, 1.43, 1.45), V(0, 1.43, .2), 36, "s129_" + a[0]); await cam33(V(-.3, 1.66, .62), V(-.33, 1.6, .2), 44, "s129n_" + a[0])
func post129(a) -> void:
	await calm(a[0], "clear"); var p := N("RavenPerch"); var t: Transform3D = p.global_transform; p.get_node("%Envelope").show(); p.get_node("%Pouch").hide()
	await cam33(t * V(.12, 1.32, .48), t * V(0, 1.01, .135), 34, "p129_env"); p.get_node("%Envelope").hide(); p.get_node("%Pouch").show(); await cam33(t * V(.10, 1.22, .48), t * V(0, 1.05, .135), 32, "p129_pouch")
	var h := N("TrinketShelf"); var u: Transform3D = h.global_transform
	for c in h.get_node("%Envelopes").get_children(): c.show()
	await cam33(u * V(.42, .30, .62), u * V(.5, .09, .1), 34, "p129_rack")
	var n: Node3D = load("res://items/letter.tscn").instantiate(); main.add_child(n); n.set_process(false); n.global_position = V(0, 1.5, .2); n.show_letter(load("res://characters/raven_post.gd").letters()[0]); var l := OmniLight3D.new(); main.add_child(l); l.global_position = V(-.4, 1.9, .9); l.light_energy = .5; await cam33(V(.02, 1.5, .68), V(0, 1.5, .2), 40, "p129_letter")
# king129: the Idle King as the orb sees him, and in the orb
func king129(_a) -> void:
	await calm("night", "clear"); var k: Node3D = load("res://visions/scenes/idle_king.tscn").instantiate(); var sv := SubViewport.new(); sv.own_world_3d = true; sv.size = Vector2i(900, 900); sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS; root.add_child(sv); sv.add_child(k)
	var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_COLOR; e.environment.background_color = Color("070616"); e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.environment.ambient_light_color = Color("3a3a6a"); e.environment.glow_enabled = true; sv.add_child(e)
	for c in k.find_children("*", "Camera3D", true, false): c.current = true
	await secs(1.0); sv.get_texture().get_image().save_png(out + "s9_king129.png")
# cost129: what the new models of stages 4 and 5 cost at most, drawn and not drawn in turns, from three places
func cost129(_a) -> void:
	await calm("day", "clear"); DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0
	var all := []; var tris := 0; var re := RegEx.new(); re.compile("wizard_props/(star_chart|toad_notice|ring_poster|doormat|cobweb|wind_chime|washing_line|aquarium_stand|hourglass_|stool|wardrobe_|letter_|envelope_|raven_pouch|sleeve_|chess_|floating_candle|plant_[pschkt]|skull_[bsc]|tapestry_)")
	for m in main.find_children("*", "MeshInstance3D", true, false):
		if m.mesh and re.search(m.mesh.resource_path) and m.is_visible_in_tree(): all.append(m); for i in m.mesh.get_surface_count(): tris += m.mesh.surface_get_array_index_len(i) / 3
	print("COST models ", all.size(), " triangles ", tris); var vp := root.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true)
	for c in [["room", V(-3.5, 1.7, 3.5), V(0, 1, -.5)], ["wardrobe", V(0, 1.6, 1.0), V(1, 1, 5)], ["middle", V(0, 1.6, 4), V(-1, 1, -4)]]:
		await cam33(c[1], c[2], 75); await secs(1.5); var s := [0.0, 0.0]; var n := [0, 0]
		for r in 12:
			for k in 2:
				for m in all: m.visible = k == 0
				for f in 8: await process_frame
				for f in 50: await process_frame; s[k] += RenderingServer.viewport_get_measured_render_time_gpu(vp); n[k] += 1
		for m in all: m.visible = true
		print("COST %s  with %.3f ms  without %.3f ms" % [c[0], s[0] / n[0], s[1] / n[1]])

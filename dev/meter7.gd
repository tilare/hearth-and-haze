extends "meter3.gd"
# Peaks of the stage 7 sounds, heard from beside each one.
func run() -> void:
	var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0; AudioServer.set_bus_mute(0, true); await create_timer(.5).timeout
	print("driver ", AudioServer.get_driver_name()); var pl = main.get_node("Player"); pl.set_process(false); pl.set_physics_process(false); var h = pl.get_node("Head"); var P := "TowerRoom/Props/"
	for q in [["Skull","Talker"],["Toad","Talker"],["RavenPerch","Raven/Talker"]]:
		var t = main.get_node(P+q[0]+"/"+q[1]); h.global_position = t.global_position + t.global_basis.z * 1.3; t.say("This is about as loud as I intend to get tonight."); print("%s voice %.1f" % [q[0], await peak("Voices", 2.0)]); t.hush(); await create_timer(.4).timeout
	for q in [["Cat","Purr"],["Cat","Voice"],["Cat","PawSound"],["Cat","LandSound"],["Toad","Croak"],["RavenPerch","Caw"],["RavenPerch","CrumbSound"],["Skull","Chalk"],["TrinketShelf","TrinketSound"],["MoodyPlant","BloomSound"]]:
		var n = main.get_node(P+q[0]); var s = n.get_node("%"+q[1]); h.global_position = s.global_position + n.global_basis.z * 1.1 + Vector3.UP * .5
		if q[1] == "Purr": n.content = 1.0
		elif s.stream: s.play()
		else: n._play_voice(n.meow)
		print("%s %s on %s: %.1f" % [q[0], q[1], s.bus, await peak(s.bus, 2.0)]); n.set("content", 0.0); await create_timer(.6).timeout
	quit()

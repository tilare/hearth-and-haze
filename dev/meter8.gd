extends "meter3.gd"
# Peaks of the stage 8 sounds, where the player hears them. Reference: an older effect at the end.
func run() -> void:
	var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0; AudioServer.set_bus_mute(0, true); await create_timer(.5).timeout
	print("driver ", AudioServer.get_driver_name()); var pl = main.get_node("Player"); pl.set_process(false); pl.set_physics_process(false); var h = pl.get_node("Head"); var P := "TowerRoom/Props/"
	print("silence %.1f" % await peak("Effects", 1.0)); main.get_node(P+"Lute/Interactable").interact(); await create_timer(1.2).timeout; var l = pl.get_node("Head/Camera/Hands").home.item
	for i in [0,3,7]: l.play(i); print("string %d: %.1f" % [i+1, await peak("Effects", .7)]); await create_timer(.6).timeout
	l.use(); print("strum %.1f" % await peak("Effects", 1.0)); await create_timer(1.5).timeout
	for q in [["Telescope","Chime"],["Telescope","FoundSound"],["Telescope","SlideSound"],["Fireplace","YawnSound"],["Toad","WaltzMusic"],["SmallDoor","*"],["../../Nap","*"],["Fireplace","*"],["BrassBell","*"]]:
		var n = main.get_node(P+q[0]); var list = n.find_children("*", "", true, false).filter(func(x): return (x is AudioStreamPlayer or x is AudioStreamPlayer3D) and x.stream and x.name != "Hum") if q[1] == "*" else [n.get_node("%"+q[1])]
		for s in list:
			if s is AudioStreamPlayer3D: h.global_position = s.global_position + n.global_basis.z * 1.1 + Vector3.UP * .5
			await create_timer(.1).timeout; s.play(); print("%s %s on %s: %.1f" % [q[0], s.name, s.bus, await peak(s.bus, 1.5)]); s.stop(); await create_timer(.3).timeout
	quit()

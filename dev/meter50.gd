extends "meter3.gd"
# The curiosities, from where one leans in, and the two loops from two meters away.
func run() -> void:
	var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0; AudioServer.set_bus_mute(0, true); await create_timer(.5).timeout
	var pl = main.get_node("Player"); pl.set_process(false); pl.set_physics_process(false); var h = pl.get_node("Head"); var P = main.get_node("TowerRoom/Props")
	for a in main.get_node("WeatherEffects").find_children("*","AudioStreamPlayer3D",true,false): a.stop()
	for n in ["BottleShip","BottledStorm"]: for a in P.get_node(n).find_children("*","AudioStreamPlayer3D",true,false): a.stop()
	for f in main.find_children("*","AudioStreamPlayer3D",true,false): if f.playing: f.stop()
	for n in ["Crystals","BottleShip","LittleLand","Specimens","BottledStorm","JarUniverse"]:
		var o = P.get_node(n); h.global_position = o.get_node("LeanIn").global_position; await create_timer(.2).timeout
		if n == "Crystals": o._ring(3, 1.0); print("Ring %.1f" % await peak(o._sound.bus, 1.5)); o._sound.stop(); continue
		for a in o.find_children("*","AudioStreamPlayer3D",true,false): a.play(); print("%s %s %.1f" % [n, a.name, await peak(a.bus, 2.0)]); a.stop(); await create_timer(.2).timeout
	h.global_position = Vector3(1.6,1.6,1.9)
	for a in [P.get_node("BottleShip")._waves, P.get_node("BottledStorm")._hum]: a.play(); print("far %s %.1f" % [a.name, await peak(a.bus, 3.0)]); a.stop()
	quit()

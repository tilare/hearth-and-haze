extends "meter3.gd"
# The train: aboard, beside it and across the room.
func run() -> void:
	var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0; AudioServer.set_bus_mute(0, true); await create_timer(.5).timeout
	var pl = main.get_node("Player"); pl.set_process(false); pl.set_physics_process(false); var h = pl.get_node("Head"); var P = main.get_node("TowerRoom/Props")
	for a in main.get_node("WeatherEffects").find_children("*","AudioStreamPlayer3D",true,false): a.stop()
	for n in ["BottleShip","BottledStorm"]: for a in P.get_node(n).find_children("*","AudioStreamPlayer3D",true,false): a.stop()
	for f in main.find_children("*","AudioStreamPlayer3D",true,false): if f.playing: f.stop()
	var t = P.get_node("Railway"); t.set_process(false);
	for place in [["aboard", t.seats[1].eye.global_position], ["standing by", Vector3(-4.4,1.6,-.7)], ["across the room", Vector3(2.0,1.6,1.0)]]:
		h.global_position = place[1]; await create_timer(.3).timeout
		for a in [t._run_sound, t._whistle, t._steam_sound, t._lever_sound]: a.volume_db = t._run_loudness if a == t._run_sound else a.volume_db; a.play(); print("%s %s %.1f" % [place[0], a.name, await peak(a.bus, 2.0)]); a.stop(); await create_timer(.2).timeout
	quit()

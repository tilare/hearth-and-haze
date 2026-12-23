extends "meter3.gd"
# Jar and egg from in front of them, the passers from the balcony.
func run() -> void:
	var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0; AudioServer.set_bus_mute(0, true); await create_timer(.5).timeout
	var pl = main.get_node("Player"); pl.set_process(false); pl.set_physics_process(false); var h = pl.get_node("Head"); var P = main.get_node("TowerRoom/Props"); var j = P.get_node("JarUniverse"); var e = P.get_node("MysteriousEgg"); var p = main.get_node("PassersBy"); var s = P.get_node("Skull")
	for a in main.get_node("WeatherEffects").find_children("*","AudioStreamPlayer3D",true,false): a.stop()
	for q in [[j.to_global(Vector3(0,1.1,.7)),[j._tap,j._star_sound,j._sky_sound]],[e.to_global(Vector3(0,1.4,1.0)),[e._rock,e._knock,e._reply,e._hum]],[s.global_position+Vector3(-.5,.7,-1.2),[s.get_node("Talker")._voice]]]:
		h.global_position = q[0]
		for a in q[1]: a.play(); print("%s %.1f" % [a.name, await peak(a.bus, 1.8)]); a.stop(); await create_timer(.2).timeout
	h.global_position = Vector3(0,1.6,-7.6); pl.global_position = Vector3(0,0,-7.6)
	for k in ["dragon","witch"]: p.send(StringName(k)); p._along = .46; await create_timer(.3).timeout; print("%s %.1f" % [k, await peak(&"Outside", 4.0)]); p._arrive(); p._calls[StringName(k)].stop()
	quit()

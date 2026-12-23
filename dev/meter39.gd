extends "meter3.gd"
# The hot tub from inside and from the room, the portal from the railing.
func run() -> void:
	var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0; AudioServer.set_bus_mute(0, true); await create_timer(.5).timeout
	var pl = main.get_node("Player"); pl.set_process(false); pl.set_physics_process(false); var h = pl.get_node("Head"); var P = main.get_node("TowerRoom/Props"); var t = P.get_node("HotTub"); var o = P.get_node("FishingSpot/Portal")
	t.get_node("%Surface").monitoring = false
	for a in main.get_node("WeatherEffects").find_children("*","AudioStreamPlayer3D",true,false): a.stop()
	for a in main.find_children("*","AudioStreamPlayer3D",true,false)+main.find_children("*","AudioStreamPlayer",true,false): if a.bus == &"Outside" and a != t.get_node("%Bubbles") and not o.is_ancestor_of(a): a.bus = &"Voices"
	var place := func(v: Vector3) -> void: pl.global_position = v-Vector3(0,1.6,0); h.global_position = v
	for q in [["bubbles, in the tub",t.get_node("%Eye").global_position],["bubbles, by the arch",Vector3(0,1.6,-6.5)],["bubbles, middle of the room",Vector3(0,1.6,0)]]: place.call(q[1]); await create_timer(3.0).timeout; print("%s %.1f" % [q[0], await peak(&"Outside", 2.5)], " ", t.get_node("%Bubbles").playing, " ", t.get_node("%Bubbles").volume_db, " ", t.heat, " ", t.is_processing(), " ", t.get_node("%Bubbles").global_position, h.global_position, " bus db ", AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Outside")))
	place.call(t.get_node("%Eye").global_position)
	for n in ["SplashSound","WadeSound","Squeak","LightSound","SnuffSound"]: var a = t.get_node(n); a.play(); print("%s %.1f" % [n, await peak(a.bus, 1.8)]); a.stop(); await create_timer(.2).timeout
	t.get_node("%Bubbles").stop(); place.call(Vector3(1.0,1.6,-7.4)); o.open(Vector3(1.0,1.6,-7.4), Vector3(0,0,-1)); print("open %.1f" % await peak(&"Effects", 2.0)); await create_timer(1.0).timeout
	print("hum %.1f" % await peak(o.get_node("%Hum").bus, 3.0)); o.touch(o.global_position, 1.6, true); print("splash %.1f" % await peak(&"Effects", 1.5)); o.get_node("%Hum").volume_db = -60; o.close(); print("close %.1f" % await peak(&"Effects", 1.6))
	quit()

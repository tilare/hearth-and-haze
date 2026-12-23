extends "meter3.gd"
# The sounds of stage 27, each heard from where it happens.
func run() -> void:
	var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0; AudioServer.set_bus_mute(0, true); await create_timer(.5).timeout
	var pl = main.get_node("Player"); pl.set_process(false); pl.set_physics_process(false); var h = pl.get_node("Head"); var P = main.get_node("TowerRoom/Props"); var r = get_nodes_in_group("fishing_rod")[0]; var g = P.get_node("Aquarium"); var m = P.get_node("Mirror")
	r.set_process(false); g.get_node("BubbleSound").stop()
	for q in [[Vector3(1.4,1.6,-7.6),[r._cast_sound,r._reel_sound,r._bite_sound,r._land_sound,r._throw_sound]],[g.to_global(Vector3(0,1.4,1.2)),[g._splash,g._tap,g._slosh_sound,g.get_node("BubbleSound")]],[m.to_global(Vector3(0,1.6,1.4)),[m._talker._voice]],[P.get_node("Skull").global_position+Vector3(-.5,.7,-1.2),[P.get_node("Skull/Talker")._voice]]]:
		h.global_position = q[0]
		for a in q[1]: if a == r._reel_sound: a.volume_db = -9; 
		for a in q[1]: a.play(); print("%s %.1f" % [a.name if str(a.name) != "Voice" else a.get_parent().get_parent().name, await peak(a.bus, 1.5)]); a.stop(); await create_timer(.25).timeout
	quit()

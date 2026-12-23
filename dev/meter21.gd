extends "meter3.gd"
# Outdoor sound with and without the ward, and the ward's own sounds, from the middle of the room.
func run() -> void:
	var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0; AudioServer.set_bus_mute(0, true); await create_timer(.5).timeout
	var pl = main.get_node("Player"); pl.set_process(false); pl.set_physics_process(false); var w = main.get_node("TowerRoom/Props/ArchWard"); var h = pl.get_node("Head"); h.global_position = Vector3(0,1.6,-2.5); var fx = main.get_node("WeatherEffects"); fx.set_process(false); var C = root.get_node("Climate"); C.speed = 0
	for up in [false,true]:
		w.up = up; w._settle(); await create_timer(.5).timeout
		for q in [fx._rain_sound,fx._wind_sound,fx._bird_sound,fx._cricket_sound,fx._thunder]:
			q.volume_db = 0.0; q.play(1.0 if q != fx._thunder else 0.0); await create_timer(.3).timeout; print("ward %s %s %.1f" % [up, q.name, await peak("Ambience", 3.0)]); q.stop(); await create_timer(.4).timeout
	var wand = pl.get_node("Head/Camera/Wand")
	for q in [wand._ward_sound,wand._poke_sound,w._spread_sound,w._pop_sound,w._cross_sound]:
		q.play(); print("%s %.1f" % [q.name, await peak("Effects", 2.0)]); q.stop(); await create_timer(.3).timeout
	quit()

extends "meter3.gd"
# Peaks of the fire and the wand, heard from in front of the hearth.
func run() -> void:
	var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0; AudioServer.set_bus_mute(0, true); await create_timer(.5).timeout
	var pl = main.get_node("Player"); pl.set_process(false); pl.set_physics_process(false); var f = main.get_node("TowerRoom/Props/Fireplace"); var h = pl.get_node("Head"); h.global_position = f.to_global(Vector3(.1,1.6,1.75)); h.look_at(f.to_global(Vector3(0,.7,-.4)))
	print("crackle on Ambience %.1f" % await peak("Ambience", 2.0)); var w = pl.get_node("Head/Camera/Wand")
	for q in [w._spark_sound,w._gust_sound,f._ignite_sound,f._snuff_sound,f._douse_sound,main.get_node("TowerRoom/Props/BrassBell").find_children("*","AudioStreamPlayer3D",true,false)[0]]:
		q.play(); print("%s %.1f" % [q.name, await peak("Effects", 1.8)]); q.stop(); await create_timer(.4).timeout
	quit()

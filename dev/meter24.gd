extends "meter3.gd"
# The small spells, each heard from where it is cast.
func run() -> void:
	var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0; AudioServer.set_bus_mute(0, true); await create_timer(.5).timeout
	var pl = main.get_node("Player"); pl.set_process(false); pl.set_physics_process(false); var h = pl.get_node("Head"); var wand = h.get_node("Camera/Wand"); var P = main.get_node("TowerRoom/Props"); var k = P.get_node("Kitchen"); var m = P.get_node("MagicLantern"); var l = main.find_child("TableLantern",true,false)
	for q in [[k.to_global(Vector3(.2,1.6,1.4)),[wand._ember_sound,wand._pinch_sound,k._stove_sound]],[l.global_position+Vector3(-.75,1.2,0),[l._light_sound,l._snuff_sound]],[P.get_node("Armchair/Seat").eye.global_position,[m._leap_sound,m._down_sound,m._on_sound]]]:
		h.global_position = q[0]
		for a in q[1]: a.play(); print("%s %.1f" % [a.name, await peak(a.bus, 1.6)]); a.stop(); await create_timer(.3).timeout
	quit()

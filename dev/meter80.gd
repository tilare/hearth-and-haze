extends "meter74.gd"
# How loud fog machine and cannon are, for whoever uses them and from across the hall, against music, a beer and the crowd's cheer.
func run() -> void:
	var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0; AudioServer.set_bus_mute(0, true); await create_timer(.5).timeout
	var pl = main.get_node("Player"); var c = main.get_node("TowerRoom/Props/MouseClub"); c.bring(pl); await create_timer(4.5).timeout; print("music: peak %.1f" % await peak("Music", 4.0))
	for far in [false, true]:
		for q in [["steam", c._fog, "Steam", 3.0], ["button", c._fog, "Click", .5], ["bang", c._popper, "Bang", 1.0], ["load", c._popper, "Load", 1.0]]:
			pl.global_position = c.to_global(Vector3(-.4,.004,.7)) if far else q[1].to_global(Vector3(0,.004,.0)) + c.global_basis.z * .13; await create_timer(.4).timeout; q[1].get_node(q[2]).play(); print("%s, %s: peak %.1f" % [q[0], "across" if far else "near", await peak("Effects", q[3])]); q[1].get_node(q[2]).stop()
	c._crowd._cheer_sound.play(); print("cheer: %.1f" % await peak("Effects", 1.5)); quit()

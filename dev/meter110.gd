extends "meter74.gd"
# How loud the soda fountain is, beside the tablet and pouring a beer.
func run() -> void:
	var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0; AudioServer.set_bus_mute(0, true); await create_timer(.5).timeout
	var pl = main.get_node("Player"); var c = main.get_node("TowerRoom/Props/MouseClub"); c.bring(pl); await create_timer(4.5).timeout; pl.global_position = c.to_global(Vector3(1.19,.004,.17)); await create_timer(.4).timeout; var b = c._bar
	for q in [["soda", b._fizzer._soda], ["slide", b._fizzer._slide], ["plop", b._bliss._sound], ["fizz", b._bliss._fizz], ["beer", b._tap._sound]]: q[1].play(); print("%s: peak %.1f" % [q[0], await peak("Effects", 1.0)]); q[1].stop()
	quit()

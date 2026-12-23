extends "test3.gd"
func run() -> void:
	var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0
	var Pr := root.get_node("Progress"); for k in ["leapfrog","ship","jellyfish","dragon"]: Pr._found["smoke/"+k] = true
	var pl = main.get_node("Player"); var hd = pl.get_node("Head"); var tr = hd.get_node("Camera/Mouth"); await secs(.5)
	main.get_node("TowerRoom/Props/PipeStand/PipeSpot").interact(); await secs(1)
	for b in [[MOUSE_BUTTON_WHEEL_UP,1],[MOUSE_BUTTON_WHEEL_UP,2],[MOUSE_BUTTON_WHEEL_DOWN,1]]:
		for d in [true,false]:
			var e := InputEventMouseButton.new(); e.button_index = b[0]; e.pressed = d; e.factor = 1.0; Input.parse_input_event(e)
			await process_frame
		await process_frame; ok(tr.selected == b[1], "real wheel event selects %d" % tr.selected)
	for b in [[MOUSE_BUTTON_LEFT,"use_item"],[MOUSE_BUTTON_RIGHT,"put_away"]]:
		var e := InputEventMouseButton.new(); e.button_index = b[0]; ok(InputMap.event_is_action(e, b[1]), "mouse button is " + b[1])
	pl.set_physics_process(false); pl.global_position = Vector3(0,.02,-6.8); hd.global_rotation = Vector3.ZERO; await secs(.1)
	for i in 5:
		tr.selected = i; tr.exhale(.8, Color.WHITE); var s = get_nodes_in_group("smoke").back(); var t := 0.0
		while is_instance_valid(s) and t < 20: await secs(.25); t += .25
		ok(t > s_life(i, tr) * .55, "%s lasts %.1f s on the balcony" % [tr.current().title, t])
	print("FAILS ", fails); quit()
func s_life(i: int, tr) -> float: return tr.library.shapes[i].lifetime

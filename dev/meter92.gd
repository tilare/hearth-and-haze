extends "meter74.gd"
# How loud the whale of stars is over the tower, from the balcony and the room, against a record.
func run() -> void:
	var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0; AudioServer.set_bus_mute(0, true); await create_timer(.8).timeout
	var pl = main.get_node("Player"); var r = main.get_node("TowerRoom/Props/RecordPlayer"); pl.global_position = r.global_position*.72 + Vector3(0,.1,0); r.find_child("Interactable", true, false).interact(); await create_timer(8).timeout; print("record: peak %.1f" % await peak("Music", 3.0)); r.find_child("Interactable", true, false).interact(); await create_timer(2).timeout
	var T = root.get_node("Trips"); T.begin(T.all.filter(func(x): return x.id == &"star_tincture")[0]); T.skip_stage(); await create_timer(.3).timeout
	var w = main.find_child("StarWhale", true, false); w.call_now(); pl.global_position = Vector3(0,.1,-7.5); await create_timer(1).timeout; var song = w.get_node("%Song"); w.set_process(false)
	for q in [["balcony", Vector3(0,.1,-7.5)], ["room", Vector3(0,.1,1)]]:
		pl.global_position = q[1]; await create_timer(.6).timeout; print("%s, without: peak %.1f" % [q[0], await peak("Outside", 2.0)])
		for far in [60.0, 18.0]: song.global_position = Vector3(0, far, -7); song.play(); print("%s, %d m: peak %.1f" % [q[0], far, await peak("Outside", 6.0)]); song.stop()
	quit()

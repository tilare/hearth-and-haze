extends "meter74.gd"
# Wisecaps against a record: hum, bell, chime, bite and tree.
func run() -> void:
	var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0; AudioServer.set_bus_mute(0, true); await create_timer(.8).timeout
	var pl = main.get_node("Player"); var r = main.get_node("TowerRoom/Props/RecordPlayer"); pl.global_position = r.global_position*.72 + Vector3(0,.1,0); r.find_child("Interactable", true, false).interact(); await create_timer(8).timeout; print("record: peak %.1f" % await peak("Music", 3.0)); r.find_child("Interactable", true, false).interact(); await create_timer(2).timeout
	var T = root.get_node("Trips"); T.begin(T.all.filter(func(x): return x.id == &"wisecaps")[0]); T.skip_stage(); await create_timer(1).timeout; T.set_process(false); T.strength = 1.0; var d = main.find_child("TripSound", true, false); print("hum: ", d.get_node("Drone").bus, " %.1f" % await peak(str(d.get_node("Drone").bus), 8.0))
	pl.global_position = Vector3(1.6,.1,2.6); var G = main.find_child("Grove", true, false); G.set_process(false); await create_timer(.5).timeout; main.find_child("WisecapsDose", true, false).get_node("GlassSound").play(); print("bell %.1f" % await peak("Effects", 1.5))
	for n in [-14, 0, 12]: await create_timer(2.5).timeout; G._chimes[0].global_position = pl.global_position + Vector3(.5,.2,0); G._chimes[0].volume_db = -15; G._chimes[0].pitch_scale = pow(2.0, n/12.0); G._chimes[0].play(); print("chime %d: %.1f" % [n, await peak("Effects", 1.0)])
	var o = main.find_child("OddCap", true, false); pl.global_position = o.global_position + Vector3(1,0.1,0); await create_timer(2.5).timeout; o._sound.play(); print("bite %.1f" % await peak("Effects", 2.0))
	await create_timer(3).timeout; var t = main.find_child("GreatTree", true, false); pl.global_position = Vector3(-1.5,.1,1.5); await create_timer(.3).timeout; t._sound.play(); print("tree %.1f" % await peak("Effects", 14.0)); quit()

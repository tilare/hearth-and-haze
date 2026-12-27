extends "meter3.gd"
# Loudness of claps, the pat with something in hand, the steps of the jig, and an ordinary step to compare.
func run() -> void:
	var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0; AudioServer.set_bus_mute(0, true); await create_timer(.5).timeout
	var pl = main.get_node("Player"); pl.global_position = Vector3(0,.02,1); pl.emotes().set_process(false); await create_timer(1.5).timeout; var e = pl.emotes()._sound
	for a in main.find_children("*","AudioStreamPlayer3D",true,false)+main.find_children("*","AudioStreamPlayer",true,false): if a.bus == &"Effects" and a != e: a.stop(); a.bus = &"Voices"
	print("LOUD silence %.1f, ears %s, sound %s" % [await peak(&"Effects", 1.0), root.get_camera_3d().global_position, e.global_position])
	for q in [["clap",e.claps,e.CLAP_DB,1.0],["pat",e.claps,e.CLAP_DB+e.PAT_DB,e.PAT_PITCH],["jig step",e.steps,e.STEP_DB,1.0]]:
		var s := ""
		for i in 5: e._play(q[1],q[2],q[3]); s += " %.1f" % await peak(&"Effects", .5); await create_timer(.3).timeout
		print("LOUD ", q[0], s)
	var st = pl.get_node("StepSound"); st.bus = &"Effects"; var s := ""
	for i in 4: st.play(); s += " %.1f" % await peak(&"Effects", .5)
	print("LOUD footstep", s); quit()

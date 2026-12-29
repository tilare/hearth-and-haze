extends "res://dev/shot86.gd"
## The visions as the player sees them, in the orb itself, and how long each takes to appear.
func inorb87(a) -> void:
	await sky(a[0], "clear"); var o: Node = main.get_node(P + "OrbAlcove"); at(Vector3(-.45, 0, 3.3), 187, -12); await secs(.3); o.get_node("Interactable").interact(); await secs(1.2)
	for v in o.visions:
		if o._tween: o._tween.kill()
		var from: int = Time.get_ticks_usec(); o._show_vision(v); await process_frame; await process_frame; print("ORB %s %.1f ms" % [v.id, (Time.get_ticks_usec() - from) / 1000.0])
		o._set_clarity(1.0); await secs(.8); await snap("w8_" + str(v.id))

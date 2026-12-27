extends SceneTree
# Shows the presence on the Discord that runs on this computer for 25 s: bash dev/run.sh discord66
func _init() -> void: run()
func run() -> void:
	await process_frame; var main = load("res://main.tscn").instantiate(); root.add_child(main); await create_timer(1.0).timeout; current_scene = main
	var D = root.get_node("Presence"); D._tell(); print("asked ", D._discord != null); D._discord.presence_connected.connect(func(_u): print("CONNECTED")); D._discord.presence_disconnected.connect(func(): print("DISCONNECTED"))
	var worst := 0.0; var t := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t < 12000:
		var a := Time.get_ticks_usec(); D._discord._process(0.0); worst = maxf(worst, (Time.get_ticks_usec() - a) / 1000.0); await process_frame
	print("sent ", D._shown, " longest %.2f ms, still up %s" % [worst, D._discord._ready_received])
	main.get_tree().get_first_node_in_group("player"); var M = root.get_node("Party").members; M[1] = {}; M[2] = {}; D._shown = {}; await create_timer(8.0).timeout
	root.get_node("Settings").put(&"discord", false); await create_timer(1.0).timeout; print("switched off ", D._discord == null); quit()

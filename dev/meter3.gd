extends SceneTree
# real driver, master muted: peaks per bus for records (at listening spot) and every effect player
func _initialize() -> void: run()
func peak(bus: String, sec: float) -> float:
	var m := -200.0; var i := AudioServer.get_bus_index(bus); var t := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t < sec*1000:
		await process_frame
		for c in AudioServer.get_bus_channels(i): m = maxf(m, AudioServer.get_bus_peak_volume_left_db(i, c))
	return m
func run() -> void:
	print("driver ", AudioServer.get_driver_name())
	var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0; AudioServer.set_bus_mute(0, true)
	for b in ["Music","Effects","Ambience"]: AudioServer.set_bus_volume_db(AudioServer.get_bus_index(b), 0)
	await create_timer(.5).timeout
	print("crackle %.1f" % await peak("Ambience", 1.0))
	if OS.get_cmdline_user_args()[0] == "records":
		var r = main.get_node("TowerRoom/Props/RecordPlayer"); var mu = r.get_node("%Music"); r.get_node("Interactable").interact(); await create_timer(3.5).timeout
		for i in r.records.size():
			print("%-36s %.1f dB playing %s" % [mu.stream.resource_path.get_file(), await peak("Music", 2.0), mu.playing]); r.get_node("Crate").interact(); await create_timer(5.0).timeout
	else:
		for p in main.find_children("*", "", true, false):
			if (p is AudioStreamPlayer or p is AudioStreamPlayer3D) and p.bus == "Effects" and p.stream:
				var v: float = p.volume_db
				if v < -30: p.volume_db = 0
				p.play(); var d := await peak("Effects", .7); p.stop(); print("%-40s %.1f" % [str(p.get_parent().name) + "/" + p.name, d]); await create_timer(.15).timeout
	quit()

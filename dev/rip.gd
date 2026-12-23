extends "shot6.gd"
func run() -> void:
	await boot(); use("RecordPlayer","Interactable"); pl.set_physics_process(true); await peak("prism_tabs")
	var r = main.get_node("TripRoom/MusicNotes"); var beats := [0]; r.beat.connect(func(): beats[0] += 1); var rp = main.get_node(P+"RecordPlayer")
	for rec in Array(OS.get_cmdline_user_args()).map(func(x): return int(x)):
		rp.play(rp.records[rec]); await secs(4.5); beats[0] = 0; var mx := 0.0; var mn := 9.0
		for i in 400:
			await process_frame
			var sp = AudioServer.get_bus_effect_instance(AudioServer.get_bus_index(&"Music"),0)
			var l: float = sp.get_magnitude_for_frequency_range(40,260).length()+sp.get_magnitude_for_frequency_range(260,4000).length(); mx = maxf(mx,l); mn = minf(mn,l)
		print(rp.current.title, " playing ", rp._music.playing, " min ", mn, " max ", mx, " avg ", r._average, " beats ", beats[0], " notes ", r.count())
	quit()

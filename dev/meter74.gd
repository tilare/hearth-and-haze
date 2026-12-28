extends "meter3.gd"
# The club against a record, both as loud as they get, and its voices and small noises.
func rms(bus: String, s: float) -> float:
	var i := AudioServer.get_bus_index(bus); var c := AudioEffectCapture.new(); c.buffer_length = 4.0; AudioServer.add_bus_effect(i, c); await create_timer(s).timeout; var f := c.get_buffer(c.get_frames_available()); AudioServer.remove_bus_effect(i, AudioServer.get_bus_effect_count(i)-1); var e := 0.0
	for v in f: e += (v.x*v.x+v.y*v.y)*.5
	return 10*log(maxf(e/maxf(f.size(),1), 1e-10))/log(10)
func run() -> void:
	var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0; AudioServer.set_bus_mute(0, true); await create_timer(.5).timeout
	var pl = main.get_node("Player"); var P = main.get_node("TowerRoom/Props"); var r = P.get_node("RecordPlayer"); var c = P.get_node("MouseClub"); pl.global_position = r.global_position*.72 + Vector3(0,.1,0); r.find_child("Interactable", true, false).interact(); await create_timer(8).timeout; print("record: peak %.1f, middle %.1f" % [await peak("Music", 3.0), await rms("Music", 3.0)]); r.find_child("Interactable", true, false).interact(); await create_timer(3).timeout
	c.bring(pl); await create_timer(4.5).timeout; pl.global_position = c.to_global(Vector3(-.4,.004,.45))
	for i in c._beat._tracks.size(): await create_timer(.3).timeout; c._beat.skipped += 30.0; await create_timer(1.5).timeout; print("%s: peak %.1f, middle %.1f" % [c._beat.track.title, await peak("Music", 3.0), await rms("Music", 3.0)]); c.ask_for_next()
	await create_timer(1).timeout; pl._step_sound.max_db = pl.TINY_STEP_DB; pl._step_sound.play(); print("own step %.1f" % await peak("Effects", .6)); c._dj_talker.say_about(&"chat"); print("dj from the floor %.1f" % await peak("Voices", 3.0)); await create_timer(4).timeout; pl.global_position = c.to_global(Vector3(.27,.154,-1.13)); await create_timer(2).timeout; c._dj_talker.say_about(&"chat"); print("dj from beside him %.1f" % await peak("Voices", 3.0)); pl.global_position = c.to_global(Vector3(1.18,.004,.03)); await create_timer(3).timeout; c._bar._talker.say_about(&"chat"); print("barkeep %.1f" % await peak("Voices", 3.0)); c._crowd._cheer_sound.play(); print("cheer %.1f" % await peak("Effects", 3.0))
	var d = P.get_node("SmallDoor"); for q in [["landing", Vector3(.1,.266,-.3)], ["ground floor", Vector3(0,.012,-.2)]]: pl.global_position = d.to_global(q[1]); await create_timer(1.5).timeout; print("%s: peak %.1f" % [q[0], await peak("Music", 3.0)])
	d._bouncer._talker.say_about(&"chat"); print("bouncer (from below) %.1f" % await peak("Voices", 3.0)); quit()

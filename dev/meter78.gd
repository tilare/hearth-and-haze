extends "meter74.gd"
# How loud drinking is in the club, against its music, and things of its new rooms: bash dev/run.sh meter78
func run() -> void:
	var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0; AudioServer.set_bus_mute(0, true); await create_timer(.5).timeout
	var pl = main.get_node("Player"); var P = main.get_node("TowerRoom/Props"); var c = P.get_node("MouseClub"); var E = root.get_node("Events")
	E.item_requested.emit(P.get_node("ApothecaryTable").find_children("*", "", true, false).filter(func(h): return h.has_method("request") and h.item.get_script().get_global_name() == &"Tankard")[0]); await create_timer(2).timeout
	var up = pl.get_node("Head/Camera/Hands").home.item; up._play(up._gulp_sound, up.GULP_DB, up.GULP_DB_BELOW); print("gulp upstairs %.1f" % await peak("Effects", 1.2)); E.put_away_requested.emit(); await create_timer(2).timeout
	c.bring(pl); await create_timer(4).timeout; pl.global_position = c.to_global(Vector3(1.08,.004,.05)); await create_timer(2).timeout; print("music rms %.1f" % await rms("Music", 3.0)); print("nothing %.1f" % await peak("Effects", 1.2))
	E.item_requested.emit(c._bar.find_children("*Mug*", "", true, false).filter(func(h): return h.has_method("request"))[0]); await create_timer(2).timeout; var m = c._bar._mug; m._play(m._gulp_sound, m.GULP_DB, m.GULP_DB_BELOW); print("gulp in the club %.1f, held %s" % [await peak("Effects", 1.2), m.held]); m._play(m._sigh_sound, m.SIGH_DB, m.SIGH_DB_BELOW); print("sigh %.1f" % await peak("Effects", 1.2)); E.put_away_requested.emit(); await create_timer(2).timeout
	c._bar._bliss_home.request(); await create_timer(2).timeout; var g = c._bar._bliss._glass; g.get_node("GulpSound").play(); print("bliss gulp %.1f" % await peak("Effects", 1.2))
	pl.global_position = c.to_global(Vector3(-1.45,.004,.10)); print("door %.1f" % await peak("Effects", 1.5)); quit()

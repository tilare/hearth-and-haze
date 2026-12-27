extends "shot60.gd"
# Lists beside a close-up: SHOT=shot66 bash dev/snap.sh. rows66 <time> [text size]: hourglass, records, wardrobe
func rows66(a) -> void:
	await sky(a[0], "clear"); with_hud = true; var t: String = a[1] if a.size() > 1 else "1"; root.get_node("Settings").put(&"text_size", float(t)); var E2 = root.get_node("Events")
	at(V(-1.0,0,-2.6), 24, -10); await secs(.3); use("Hourglass","Interactable"); await secs(1.5); await act("move_right"); await act("move_back"); await secs(.4); await snap("r66_glass_" + t); E2.lean_ended.emit(); await secs(1.2)
	N("RecordPlayer").get_node("%Crate").get_node("Interactable").interact(); await secs(1.5); N("RecordPlayer").get_node("%Crate")._selected = 0; for n in 8: if "Being a Tree" not in N("RecordPlayer").get_node("%Crate").selected_record().title: await act("move_right")
	await secs(.8); await snap("r66_crate_" + t); E2.lean_ended.emit(); await secs(1.2)
	await opened(); for n in 2: await act("move_right"); await act("move_back"); await act("move_right"); await act("move_back"); await act("move_back"); await act("move_right"); await secs(1.5); await snap("r66_robe_" + t)

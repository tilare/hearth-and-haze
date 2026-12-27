extends "shot60.gd"
# Lists beside a close-up: SHOT=shot66 bash dev/snap.sh. rows66 <time> [text size]: hourglass, records, wardrobe
func rows66(a) -> void:
	await sky(a[0], "clear"); with_hud = true; var t: String = a[1] if a.size() > 1 else "1"; root.get_node("Settings").put(&"text_size", float(t)); var E2 = root.get_node("Events")
	at(V(-1.0,0,-2.6), 24, -10); await secs(.3); use("Hourglass","Interactable"); await secs(1.5); await act("move_right"); await act("move_back"); await secs(.4); await snap("r66_glass_" + t); E2.lean_ended.emit(); await secs(1.2)
	N("RecordPlayer").get_node("%Crate").get_node("Interactable").interact(); await secs(1.5); N("RecordPlayer").get_node("%Crate")._selected = 0; for n in 8: if "Being a Tree" not in N("RecordPlayer").get_node("%Crate").selected_record().title: await act("move_right")
	await secs(.8); await snap("r66_crate_" + t); E2.lean_ended.emit(); await secs(1.2)
	await opened(); for n in 2: await act("move_right"); await act("move_back"); await act("move_right"); await act("move_back"); await act("move_back"); await act("move_right"); await secs(1.5); await snap("r66_robe_" + t)
# wheel67 <time> [text size] [choice]: the wheel, open; then the corner picture while it goes on
func wheel67(a) -> void:
	await sky(a[0], "clear"); with_hud = true; root.get_node("Settings").put(&"text_size", float(a[1]) if a.size() > 1 else 1.0); at(V(0,0,1.5), 0, -5); await secs(.5)
	var w: Node = main.find_child("EmoteWheel", true, false); print("wheel ", w)
	Input.action_press("emote"); var e := InputEventAction.new(); e.action = "emote"; e.pressed = true; Input.parse_input_event(e); await secs(.8)
	for k in 6: var m := InputEventMouseMotion.new(); m.relative = Vector2(30, -14); Input.parse_input_event(m); await secs(.05)
	await secs(1.2); await snap("w67_open_%s" % a[0]); Input.action_release("emote"); var u := InputEventAction.new(); u.action = "emote"; Input.parse_input_event(u); await secs(2.0); await snap("w67_corner_%s" % a[0])

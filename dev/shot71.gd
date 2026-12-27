extends "shot48.gd"
# The match of chess: SHOT=shot71 bash dev/snap.sh
# old71 <time> the old game with its trays; match71 <time> [text size] leaning in as White, Black, watching, choosing, given up; play71 <time> two wizards at it
const GAME := "e2e4 d7d5 e4d5 d8d5 b1c3 d5a5 d2d4 c7c6 g1f3 c8g4 f1c4 e7e6 e1g1 g8f6 c1f4 f8b4 f3e5 g4d1 f4e5"
var b: Node
func sq(n: String) -> int: return "abcdefgh".find(n[0]) + 8*(int(n[1])-1)
func match71(line: String) -> void:
	b = N("Chessboard"); var P = root.get_node("Party"); P.members.assign({1:{"name":"Hilda","worn":{}},2:{"name":"Rowan","worn":{}}}); var ms := PackedInt32Array()
	for m in line.split(" ", false): ms.append(sq(m.left(2)) | sq(m.substr(2,2)) << 6)
	b.take_state({"moves": ms, "given_up": 0}); print("MOVES ", b.game.moves.size(), "/", ms.size())
func whole71(n: String) -> void: await secs(.7); await process_frame; root.get_texture().get_image().save_png(out+"s9_"+n+".png")
func point(n: String) -> void: b._pointer = Vector2(b.place_of(sq(n)).x, b.place_of(sq(n)).z); b._refresh()
func old71(a) -> void:
	await calm(a[0], "clear"); b = N("Chessboard"); var t: Transform3D = b.global_transform
	await cam33(t*V(.55,.95,.75), t*V(0,.22,0), 42, "o_a"); await cam33(t*V(.75,.5,.25), t*V(.2,.24,0), 38, "o_b"); await cam33(t*V(-1.5,1.6,1.5), t*V(0,.2,0), 45, "o_c")
func lean71(a) -> void:
	await calm(a[0], "clear"); main.get_node("Hud").show(); root.get_node("Settings").put(&"text_size", float(a[1]) if a.size() > 1 else 1.0); match71(GAME + " a5b6 a2a3 b4c3 b2c3 b6b2")
	var seat = b._white; b._black.interactable.taken = true; seat.interactable.interact(); await secs(2.4); await whole71("l_seat"); b._interactable.interact(); await secs(1.2); point("c4"); await whole71("l_point"); b._confirm(); point("e6"); await secs(.4); await whole71("l_lift")
	b._put_down(); b._holding = 0.0; b.set_process(false); root.get_node("Events").hold_changed.emit(.6); await whole71("l_hold"); b.set_process(true); root.get_node("Events").remarked.emit("The Skull:  A bold sacrifice. I sacrificed a neck once."); await whole71("l_say"); b._holding = -1.0
	await secs(5); b.game.give_up(true); b._lay_down(b.game.king_of(true)); b._after_change(false); await secs(1.2); await whole71("l_fall")
func black71(a) -> void:
	await calm(a[0], "clear"); main.get_node("Hud").show(); match71("f2f4 e7e5 f4e5 d7d6 e5d6 g8f6 d6c7 b8c6 b1c3"); b._white.interactable.taken = true; b._black.interactable.interact(); await secs(2.4); b._interactable.interact(); await secs(1.2); point("e8"); await whole71("k_black")
	match71("f2f4 e7e5 f4e5 d7d6 e5d6 g8f6 d6c7 b8c6"); await whole71("k_wait"); var E2 = root.get_node("Events"); E2.lean_ended.emit(); await secs(1.0); pl.respawn(); b._black.interactable.taken = true; await secs(.5)
	b._white.interactable.taken = false; b._white.interactable.interact(); await secs(2.4); b._interactable.interact(); await secs(1.2); point("c7"); b._confirm(); point("d8"); b._confirm(); await whole71("k_choose")
	E2.lean_ended.emit(); await secs(1.0); pl.respawn(); b._white.interactable.taken = true; at(V(-1.5,.02,-1.3), 40, -30); await secs(.4); b._interactable.interact(); await secs(1.2); await whole71("k_watch")
func two71(a) -> void:
	await calm(a[0], "clear"); match71(GAME); var o := outfits(); on48("A", o[0], b._white, -.5); on48("B", o[1], b._black, -.5); await secs(1.5); var t: Transform3D = b.global_transform
	await cam33(t*V(1.7,1.15,.3), t*V(0,.5,0), 48, "t_a"); await cam33(t*V(.9,1.5,1.5), t*V(0,.4,-.1), 48, "t_b")
# against71 <time>: the view of a player with somebody opposite, in every robe
func against71(a) -> void:
	await calm(a[0], "clear"); main.get_node("Hud").show(); match71(GAME); var W = load("res://player/wizard/wizard_clothing.gd"); b._white.interactable.interact(); await secs(2.4)
	for i in 4:
		var g = on48("A", {0: str(W.of_slot(0)[i].id)}, b._black, 0); await secs(5.0)
		if i == 0: await whole71("g_seat"); b._interactable.interact(); await secs(1.0)
		await whole71("g_%d" % i); stood.clear(); g.queue_free()

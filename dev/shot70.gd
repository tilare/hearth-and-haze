extends "shot69.gd"
# The self-turning book: stand70 <time> the lectern in its place, read70 <time> <part of a line's text> leaned in, while and after writing;
# turn70 <time> a page on its way, hurry70 <time> several, cover70 <time> being secretive. SHOT=shot70 SIZE=1920x1080 bash dev/snap.sh
var sb: Node3D
func begin70(a, near: bool) -> void:
	with_hud = near; main.get_node("Hud").visible = near; await sky(str(a[0]),"clear"); fill69(1.0); at(V(0,.02,-1.5), 0, 0); await secs(.6); sb = N("SelfTurningBook"); sb._timer.stop()
	if near: root.get_node("Events").lean_requested.emit(sb.get_node("LeanIn")); await secs(1.6); sb._patience = 999.0
func stand70(a) -> void:
	await begin70(a, false); pl.get_node("Head/Camera/Hands").hide(); var t: Transform3D = sb.global_transform.orthonormalized()
	await cam33(t*V(.75,1.55,1.75), t*V(.02,.66,0), 45, "st_%s_a" % a[0]); await cam33(t*V(-.1,1.65,.75), t*V(0,1.0,.02), 48, "st_%s_b" % a[0]); await cam33(t*V(-.55,.85,.75), t*V(.0,.70,0), 45, "st_%s_c" % a[0])
func read70(a) -> void:
	await begin70(a, true); if sb._open.is_writing(): sb._open.finish()
	var l = sb._chronicler.chronicle.lines.filter(func(x): return " ".join(Array(a).slice(1)) in x.text)[0]; sb._add(l); sb._turn(l, 1, 1, true); await secs(2.6); await snap("rd_%s_0" % a[1]); await secs(9.0); await snap("rd_%s_1" % a[1])
func _frames70(name: String, n: int, gap: float) -> void:
	for k in n: await secs(gap); await snap("%s_%d" % [name, k])
func turn70(a) -> void:
	await begin70(a, true); sb._open.finish(); await secs(.2); sb._turn(sb._history[sb._at], 1)
	for sh in sb._sheets: sh.set_process(false)
	for k in 5:
		for tw in get_processed_tweens(): tw.pause()
		sb._sheets[0].material_override.set_shader_parameter("turn", [.15,.3,.5,.7,.9][k]); sb._sheets[0].show(); await snap("tn_%d" % k)
func hurry70(a) -> void:
	await begin70(a, true); sb._open.finish(); root.get_node("Codex").set_state(&"passer:dragon", true); sb._foretell_in = 0.0; await _frames70("hu", 5, .12)
func cover70(a) -> void:
	await begin70(a, true); if not sb._open.is_writing(): sb._write_on()
	await secs(1.8); sb.cover(); await _frames70("cv", 3, .5)
func faces70(a) -> void:
	await begin70(a, false); var q = sb.get_node("Visual/TripFace"); q.set_process(false); q.show(); await cam33(sb.to_global(V(.2,1.1,1.5)), sb.to_global(V(0,.7,0)), 45, "fc70")

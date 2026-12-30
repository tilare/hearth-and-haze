extends "shot66.gd"
# The Grimoire: SHOT=shot69 SIZE=1920x1080 bash dev/snap.sh. book69 <time> <chapter 0-7> [share found 0-1] [text size], fresh69 a first find being written, tab69
var bk: Node3D
func fill69(share: float) -> void:
	var X = root.get_node("Codex"); var Pr = root.get_node("Progress"); seed(5)
	for e in X.entries: if randf() < share: Pr.discover(e.progress_id()); X.mark_seen(e)
func show69(a, n: int) -> void:
	bk = pl.get_node("Head/Camera/Grimoire"); pl.get_node("Head/Camera/Hands").visible = true
	bk.open(); await secs(1.3); bk._go_to(n); await secs(1.6)
func book69(a) -> void:
	with_hud = true; await sky(a[0], "clear"); fill69(float(a[2]) if a.size() > 2 else 1.0); at(V(0,0,1.5), 0, -5); await secs(1.0)
	await show69(a, int(a[1])); await secs(3.0); await snap("b69_%s_%s_%s" % [a[0], a[1], a[2] if a.size() > 2 else "1"])
func fresh69(a) -> void:
	with_hud = true; await sky(a[0], "clear"); fill69(.5); at(V(0,0,1.5), 0, -5); await secs(.6); for i in ["codex/saw_witch","seen/saw_witch"]: root.get_node("Progress").forget(i)
	var Ev = root.get_node("Events")
	Ev.happened.emit(&"saw:witch"); await secs(1.5); await snap("f69_note"); bk = pl.get_node("Head/Camera/Grimoire"); bk.open()
	for k in 5: await secs([1.0,.5,.8,1.5,6.0][k]); await snap("f69_%d" % k)
func odd69(a) -> void:          # odd69 <sit|tiny|mirror>: the book in a seat, on Wisecaps, before the mirror
	with_hud = true; await sky("night", "clear"); fill69(1.0)
	if a[0] == "sit": use("Armchair","Interactable"); await secs(2.5)
	if a[0] == "tiny": at(V(0,0,1.5), 0, -5); var T = root.get_node("Trips"); T.begin(T.all.filter(func(t): return str(t.id) == "wisecaps")[0]); T.make_small(); T.skip_stage(); await secs(8.0)
	if a[0] == "mirror": N("Mirror"); eye(V(0,1.6,0), V(0,1.6,-1)); stand(V(-1.0,1.6,2.0), N("Mirror").global_position + V(0,1.2,0)); await secs(1)
	await show69(a, 2); await secs(1.0); await snap("o69_" + a[0])

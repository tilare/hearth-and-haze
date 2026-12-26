extends "shot59.gd"
# The wardrobe of the slim wizard: SHOT=shot60 bash dev/snap.sh. pieces60 <time>: every piece in the close-up; all60 <slot>: every choice of one;
# robes60 every robe turned around; far60 <time> the wardrobe in the room; own60 <time>: the player's own sleeves in other clothes
func WD(): return N("Wardrobe")
func WCL(): return load("res://player/wizard/wizard_clothing.gd")
func opened() -> void:
	at(V(.7,.02,3.0), 180, 0); await secs(.5); use("Wardrobe","Interactable"); await secs(2.6); WD()._turn_goal = 0; await secs(.8)
func look60(slot: int, n: int) -> void:
	var w = WD(); w.piece = slot; w.chosen[slot] = n; w._show_choice()
var with_hud := false
func snap(n: String) -> void:
	if not with_hud: await super(n); return
	main.get_node("Hud").show(); await process_frame; await process_frame; var im := root.get_texture().get_image(); im.save_png(out+n+".png")
func pieces60(a) -> void:
	await sky(a[0], "clear"); await opened()
	with_hud = true
	for s in 7: look60(s, 1 if s == 4 else 0); await secs(1.2); await snap("wp_%s_%d" % [a[0], s])
func all60(a) -> void:
	await sky("day", "clear"); await opened(); var s := int(a[0])
	for n in WCL().of_slot(s).size(): look60(s, n); await secs(1.2 if n == 0 else .3); await snap("wa_%d_%d" % [s, n])
func robes60(_a) -> void:
	await sky("day", "clear"); await opened()
	for n in 4:
		look60(0, n)
		for t in 4: WD()._turn_goal = t*TAU/4 + .5; await secs(1.1); await snap("wr_%d_%d" % [n, t])
func far60(a) -> void:
	await sky(a[0], "clear"); at(V(-.2,.02,1.2), 180+12, -6); await secs(1.0); await snap("wf_shut"); WD()._move_doors(1.62); await secs(1.5); await snap("wf_open"); WD()._place_doors(.6); await secs(.3); await snap("wf_half")
func own60(a) -> void:
	await sky(a[0], "clear"); var w = WD()
	for t in [[1,1,2],[2,2,1],[3,3,4],[0,6,6]]:
		for q in 3: w.piece = q; w.chosen[q] = t[q]; w._wear()
		at(V(-.4,.02,.4), 20, -6); root.get_node("Events").item_requested.emit(hold("Tankard")); await secs(1.8); await snap("wo_%d" % t[0]); root.get_node("Events").put_away_requested.emit(); await secs(1.5)
# whole figures in mixed clothes, side by side
func mixed60(a) -> void:
	await pre(a[0]); var sets := [[0,1,1,1,1,2,1],[1,3,3,3,0,5,4],[2,2,2,2,4,1,4],[3,5,6,5,3,7,2],[0,7,4,7,2,0,5],[1,8,5,8,0,6,7],[2,4,4,4,3,3,6],[3,6,1,6,1,2,1]]
	for i in 8:
		var f = fig(V(-1.35+.9*(i%4),.02,.9), 0); var c: Array[WizardClothing] = []; for s in 7: c.append(WCL().of_slot(s)[sets[i][s]])
		f.wear(c)
		if i%4 == 3: await cam33(V(0,1.35,-3.4), V(0,1.12,.9), 42, "wm_%d_%s" % [i/4, a[0]]); for g in F: g.queue_free()
		if i%4 == 3: F.clear()
func trousers60(_a) -> void:
	await sky("day","clear"); WD().piece = 0; WD().chosen[0] = 1; WD()._wear(); await opened()
	for n in [0,1,5]: look60(5, n); await secs(1.2); await snap("wt_%d" % n)
	look60(5, 0); WD()._lean.position.y += .8; WD().set_process(false); await secs(.1); await snap("wt_top")

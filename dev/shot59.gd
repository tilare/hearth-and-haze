extends "viewer56.gd"
# The slim wizard's own arms: SHOT=shot59 bash dev/snap.sh. own59 <class|wand|book>: own view at rest and in use, and close up from five sides
const ROUND59 := [["1",Vector3(-.34,.10,.02)],["2",Vector3(-.10,.10,-.36)],["3",Vector3(.02,.36,.05)],["4",Vector3(.34,.06,-.10)],["5",Vector3(.0,-.30,-.18)]]
func thing59(n: String) -> Node3D: return pl.get_node("Head/Camera/Wand") if n == "wand" else pl.get_node("Head/Camera/Grimoire") if n == "book" else pl.get_node("Head/Camera/Hands").home.item
func own59(a) -> void:
	var n := str(a[0]); root.get_node("Settings").quality = 1; WizardFigure.worn = StringName(a[1] if a.size() > 1 else "Panel"); main.get_node("Hud").hide(); at(V(-.4,.02,.4), 20, -8)
	if n == "book": await sky("day","clear"); pl.get_node("Head/Camera/Grimoire").open(); await secs(1.8)
	else: await take32(n)
	var cam: Camera3D = pl.get_node("Head/Camera"); var c := Camera3D.new(); root.add_child(c); c.cull_mask = cam.cull_mask; c.near = .01
	for u in (1 if n == "book" else 2):
		if n != "book": await lift_to(n, u)
		cam.make_current(); await secs(.05); await snap("ow_%s_%d0" % [n,u]); var arms := thing59(n).find_children("*","Node3D",true,false).filter(func(q): return q is WizardOwnArm)
		for arm in arms: print("STRAIN %s %d %s %.0f apart %.2f" % [n, u, arm.get_parent().name, rad_to_deg(arm.strain()), arm._apart.length()])
		var p: Vector3 = arms.back().global_position; c.make_current()
		for q in ROUND59: c.global_position = p+cam.global_basis*q[1]; c.look_at(p, cam.global_basis.y if absf(q[1].y) < .2 else -cam.global_basis.z); c.fov = 40; await secs(.05); await snap("ow_%s_%d%s" % [n,u,q[0]])
# held59 <robe> <classes, wand or book>: the slim wizard with something, at rest and in use, from three sides. Prints wrists and arms that are too short
func held59(a) -> void:
	await pre("day"); me = walker(a[0], V(0,.02,.9), 0); hold59(30)
	for n in a.slice(1):
		await give59(n); await secs(.6 if n in ["wand","book"] else .1); if n in ["wand","book"]: hands59(); (gh.wand if n == "wand" else gh.book).set_process(false)
		hold59(60)
		for u in (1 if n in ["book","Lute"] else 2):
			mo.held.lift = float(u)
			if gs.held: gh.item.lift = float(u)
			hold59(90); print("HELD %s %d wrists %.0f %.0f short %.3f %.3f" % [n, u, rad_to_deg(mo.strain[1]), rad_to_deg(mo.strain[0]), mo.short[1], mo.short[0]]); var o: Vector3 = me.global_position
			await cam33(o+V(.55,1.45,-1.75), o+V(0,1.18,0), 40, "he_%s_%d1" % [n,u]); await cam33(o+V(1.45,1.35,-.75), o+V(0,1.18,-.1), 40, "he_%s_%d2" % [n,u]); await cam33(o+V(-1.1,1.6,-1.2), o+V(0,1.18,-.1), 40, "he_%s_%d3" % [n,u])
# tune59 <class|wand|book> <0 rest, 1 used> [how far it may turn, 1 as a rule] [level: its tilt stays]: looks near the pose in WizardHeld for one with straighter wrists, prints the best
func tune59(a) -> void:
	await pre("day"); me = walker("Panel", V(0,.02,.9), 0); hold59(5); await give59(a[0]); await secs(.5); var u: bool = a[1] == "1"
	var K = StringName({"wand":"Wand","book":"Grimoire"}.get(a[0],a[0])); var base: Array = load("res://player/wizard/wizard_held.gd").get("USED" if u else "AT")[K]
	var much: float = float(a[2]) if a.size() > 2 else 1.0; mo.held.lift = 0.0; seed(3); var best: Array = base; var least := INF
	for n in 260:
		var w: float = 1.0 if n < 130 else .35; var from: Array = base if n < 130 else best
		var t: Array = from if n == 0 else [from[0]+V(randf_range(-.08,.08),randf_range(-.08,.12),randf_range(-.07,.05))*w, from[1]+V(randf_range(-22,22)*much,randf_range(-30,30)*much,randf_range(-14,14)*much)*w]; if a.size() > 3 and n > 0: t[1].x = base[1].x
		mo.held.trial = t; mo.fresh = true; mo.advance(1.0/60.0)
		var s: float = pow(mo.strain[1]/.4,2)+pow(mo.strain[0]/.4,2)+20*(mo.short[0]+mo.short[1])+(t[0]-base[0]).length_squared()*25+(t[1]-base[1]).length_squared()/1800.0
		if n == 0: print("TUNE %s %s was %.0f %.0f" % [a[0],a[1],rad_to_deg(mo.strain[1]),rad_to_deg(mo.strain[0])])
		if s < least: least = s; best = t; print("TUNE %s %s %s %s wrists %.0f %.0f short %.3f" % [a[0],a[1],best[0],best[1],rad_to_deg(mo.strain[1]),rad_to_deg(mo.strain[0]),mo.short[0]+mo.short[1]])
# sits59 <robe> <seat> <classes, wand or book>: the same in a seat
func sits59(a) -> void:
	await pre("day"); me = walker(a[0], V(0,.02,.9), 0); walk_ = CharacterBody3D.new(); main.add_child(walk_)
	for s in main.find_children("*","Node3D",true,false): if is_seat(s) and String(s.get_parent().name).begins_with(a[1]): seat_ = s; sit(s); mo.fresh = true; break
	for k in 60: ride()
	seated59(200)
	for n in a.slice(2):
		await give59(n); await secs(.6 if n in ["wand","book"] else .1); if n in ["wand","book"]: hands59(); (gh.wand if n == "wand" else gh.book).set_process(false)
		for u in (1 if n in ["book","Lute","wand"] else 2):
			mo.held.lift = float(u); if gs.held: gh.item.lift = float(u)
			seated59(120); print("HELD %s %s %d wrists %.0f %.0f short %.3f %.3f" % [a[1], n, u, rad_to_deg(mo.strain[1]), rad_to_deg(mo.strain[0]), mo.short[1], mo.short[0]])
			var o: Vector3 = me.to_global(V(0,mo.seat_height+.42,0)); var b := Basis(Vector3.UP, yaw)
			await cam33(o+b*V(.45,.35,-1.35), o, 46, "si_%s_%s_%d1" % [a[1],n,u]); await cam33(o+b*V(-.9,.35,-1.05), o, 46, "si_%s_%s_%d2" % [a[1],n,u])
func seated59(n: int) -> void:
	for k in n: ride(); hands59(); mo.velocity = V(0,0,0); mo.on_floor = true; mo.advance(1.0/60.0)
func lute59(_a) -> void:
	await pre("day"); me = walker("Panel", V(0,.02,.9), 0); hold59(5); await give59("Lute"); hold59(30); var t: Node3D = gh.item
	for arm in t.find_children("*","Node3D",true,false): if arm is WizardOwnArm:
		var x: Transform3D = t.global_transform.affine_inverse()*arm.global_transform; var x2 := x.orthonormalized(); print("LUTE side %d origin %s wrist %s fingers %s palm-ish %s" % [arm.side, x.origin, x.origin+x2.basis*(WizardOwnArm.WRIST-arm.held_at()), -x2.basis.z, x2.basis.x])
	var nk := t.find_children("*","MeshInstance3D",true,false); for m in nk: print("LUTE ", m.name, " ", (t.global_transform.affine_inverse()*m.global_transform)*m.get_aabb())

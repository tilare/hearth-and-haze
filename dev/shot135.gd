extends "res://dev/shot59.gd"
# The hands of the whole wizard from close up: SHOT=shot135 bash dev/snap.sh, or bash dev/hands/seen.sh
# seen135 <robe> <things>: both hands from two sides, at rest and in use. free135 <robe> [gesture:second ...]: empty hands
func near135(n: String) -> void:
	var sk: Skeleton3D = me.skeleton
	for s in ["r","l"]:
		var h: Vector3 = sk.global_transform*sk.get_bone_global_pose(sk.find_bone("Middle_Metacarpal."+s)).origin; var out: float = -1.0 if s == "r" else 1.0; var b: Basis = sk.global_basis.orthonormalized()
		await cam33(h+b*V(out*.34,.10,.34), h, 36, "%s_%s1" % [n,s]); await cam33(h+b*V(-out*.24,.14,.42), h, 36, "%s_%s2" % [n,s])
func seen135(a) -> void:
	await pre("day"); me = walker(a[0], V(0,.02,.9), 0); hold59(30)
	for n in a.slice(1):
		await give59(n); await secs(.6 if n in ["wand","book"] else .1); if n in ["wand","book"]: hands59(); (gh.wand if n == "wand" else gh.book).set_process(false)
		for u in (1 if n in ["book","Lute","wand"] else 2):
			mo.held.lift = float(u); if gs.held: gh.item.lift = float(u)
			hold59(90); print("HELD %s %d wrists %.0f %.0f short %.3f %.3f" % [n, u, rad_to_deg(mo.strain[1]), rad_to_deg(mo.strain[0]), mo.short[1], mo.short[0]]); await near135("sn_%s%d" % [n,u])
func free135(a) -> void:
	await pre("day"); me = walker(a[0], V(0,.02,.9), 0); hold59(40); await near135("fr_rest"); await cam33(me.global_position+V(.5,1.45,-2.0), me.global_position+V(0,1.15,0), 40, "fr_rest_w")
	for q in a.slice(1):
		var g: PackedStringArray = q.split(":"); mo.act(StringName(g[0])); hold59(int(float(g[1])*60)); await near135("fr_"+g[0]); await cam33(me.global_position+V(.5,1.45,-2.0), me.global_position+V(0,1.15,0), 40, "fr_%s_w" % g[0]); hold59(400)
# ends135 <robe> <gesture> <second>: the whole wizard from ahead with empty hands, with the tankard, in a chair and looking aside
func ends135(a) -> void:
	await pre("day"); me = walker(a[0], V(0,.02,.9), 0); hold59(30)
	for c in ["empty","away","Tankard","chair","aside"]:
		if c == "Tankard": await give59(c); await secs(.1); hold59(60)
		if c == "chair": mo.posture = 1; mo.seat_height = .5; hold59(60)
		if c in ["away","aside"]: mo.posture = 0; mo.look = Vector2(.7,0); hold59(90)
		else: mo.look = Vector2.ZERO
		mo.act(StringName(a[1])); hold59(int(float(a[2])*60)); var h: Vector3 = me.global_position+V(0,1.25 if c != "chair" else .95,0); await cam33(h+V(-.1,.05,-1.75), h, 42, "en_%s" % c); hold59(400)

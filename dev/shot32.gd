extends "shot31.gd"
# pair wand: the wand close up like everything else held, ready and after the flick. menu [height]: the debug menu.
func ready_wand(t: float) -> Node:
	var W = pl.get_node("Head/Camera/Wand"); W.set_process(true); E27().spell_requested.emit(W.SPARK, N("Fireplace"), func(): pass); W._time = t; W._released = true; W._pose(); W.set_process(false); return W
const SIDES_OWN := [["1",Vector3(-.42,.10,.0)],["2",Vector3(-.10,.12,-.42)],["3",Vector3(.02,.42,.05)]]
const SIDES_MIRROR := [["4",Vector3(.35,.12,-.62)],["5",Vector3(-.55,.10,-.45)],["6",Vector3(.05,.55,-.45)]]
# take <class or wand> <0 at rest, 1 in use>: ready to be photographed
func take32(n: String) -> void:
	main.get_node("Hud").hide(); await sky("day","clear"); at(V(-.4,.02,.4), 20, -6); await secs(.2)
	if n == "wand": ready_wand(.36); return
	if n == "Joint": N("ApothecaryTable").get_node("Tray").interact(); await secs(2.3)
	if n == "Teacup": brew()
	E27().item_requested.emit(hold(n)); await secs(1.0); pl.get_node("Head/Camera/Hands").home.item.set_process(false)
func lift_to(n: String, u: int) -> void:
	if n == "wand": ready_wand([.36,.95][u])
	else: pl.get_node("Head/Camera/Hands").home.item.lift = float(u)
	await secs(.8)
# pairown and pairmir <class or wand>: close up from all sides, before the player's eyes and as the wizard
func pairown(a) -> void:
	var n := str(a[0]); await take32(n); var cam: Camera3D = pl.get_node("Head/Camera"); var c := Camera3D.new(); root.add_child(c); c.cull_mask = cam.cull_mask; c.near = .01; c.make_current()
	for u in 2:
		await lift_to(n, u); var thing: Node3D = pl.get_node("Head/Camera/Wand") if n == "wand" else pl.get_node("Head/Camera/Hands").home.item; var p: Vector3 = R()._arms_of(thing).back().global_position
		c.global_transform = cam.global_transform; c.look_at(p); c.fov = 26 if u == 0 else 40; await secs(.05); await snap("pr_%s_%d0" % [n,u])
		for q in SIDES_OWN: c.global_position = p+cam.global_basis*q[1]; c.look_at(p); c.fov = 36; await secs(.05); await snap("pr_%s_%d%s" % [n,u,q[0]])
func menu(a) -> void:
	var d = main.get_node("DebugMenu"); if a.size() > 0: root.content_scale_size = Vector2i(int(a[1]) if a.size() > 1 else 1920, int(a[0]))
	await secs(.5); d.set_open(true); await secs(.5); var n := "menu"+(str(a[0]) if a.size() > 0 else ""); await snap(n)
	var P: Control = d.get_node("%Panel"); var S: ScrollContainer = d.get_node("%Scroll"); print("MENU ", n, " view ", d.get_viewport().get_visible_rect().size, " panel ", P.get_rect(), " bar ", S.get_v_scroll_bar().visible, " columns ", d._columns.get_child_count())
	S.scroll_vertical = 99999; await secs(.2); var last: Control = d._sections.back(); print("MENU last visible ", S.get_global_rect().encloses(last.get_child(last.get_child_count()-1).get_global_rect())); await snap(n+"_end")
# turns <class> <pitch,pitch..> <yaw,yaw..> <x,y,z of the place>: how far the wrists bend for every way of holding it at rest
# jointclose <lift>: the pinch in detail, from the player's side, from the front, above and below
func jointclose(a) -> void:
	await take32("Joint"); pl.get_node("Head/Camera/Hands").home.item.lift = float(a[0]); await secs(.7); var cam: Camera3D = pl.get_node("Head/Camera"); var c := Camera3D.new(); root.add_child(c); c.cull_mask = cam.cull_mask; c.near = .01; c.make_current(); var p: Vector3 = R()._arms_of(pl.get_node("Head/Camera/Hands").home.item).back().global_position
	var i := 0
	for q in [V(-.02,.10,.30),V(-.05,.05,-.30),V(.01,.30,.02),V(-.28,.05,.10)]: c.global_position = p+cam.global_basis*q; c.look_at(p); c.fov = 24; await secs(.05); await snap("jc_%s_%d" % [a[0],i]); i += 1
# spells: the wand in the middle of the other spells. tray: the joint where it is rolled
func spells(_a) -> void:
	main.get_node("Hud").hide(); await sky("day","clear"); at(V(-.4,.02,.4), 20, -6); await secs(.3); var W = pl.get_node("Head/Camera/Wand")
	for q in [["gust",.8],["ward",.9],["ember",.4],["pinch",.36]]: E27().spell_requested.emit(StringName(q[0]), N("Fireplace"), func(): pass); await secs(q[1]); await snap("sp_"+q[0]); await secs(2.0)
func tray(_a) -> void:
	main.get_node("Hud").hide(); await sky("day","clear"); var t = N("ApothecaryTable"); var j = t.get_node("JointHome/Joint"); j.left = 1.0; j.visible = true; var p: Vector3 = j.global_position; at(V(2.2,.02,2.6), 0, 0); var c := Camera3D.new(); root.add_child(c); c.make_current(); c.global_position = p+V(-.25,.3,-.25); c.look_at(p); c.fov = 45; await secs(.3); await snap("sp_tray")

extends "shot28.gd"
# First-person hands. hands <class> photographs an item at rest and in use; hands wand, book, cat.
func hold(cls: String) -> Node:
	for h in main.find_children("*","Node3D",true,false): if h.get_script() and h.get_script().get_global_name() == &"ItemHome" and h.item and h.item.get_script().get_global_name() == cls: return h
	return null
func brew() -> void: var c = hold("Teacup").item; c.tea = N("Kitchen").teas[0]; c.fill = 1.0
func hands(a) -> void:
	main.get_node("Hud").hide(); await sky("day","clear"); at(V(-.4,.02,.4), 20, -6); await secs(.4); var H = pl.get_node("Head/Camera/Hands")
	if a[0] == "wand": E27().spell_requested.emit(pl.get_node("Head/Camera/Wand").SPARK, N("Fireplace"), func(): pass); await secs(.4); await snap("fp_wand"); return
	if a[0] == "book": pl.get_node("Head/Camera/Grimoire").open(); await secs(1.8); await snap("fp_book"); return
	if a[0] == "Joint": N("ApothecaryTable").get_node("Tray").interact(); await secs(2.5)
	if a[0] == "Teacup": brew()
	E27().item_requested.emit(hold(a[0])); await secs(1.8); await snap("fp_"+a[0]); if a.size() > 1: return
	var it = H.home.item; it.set_process(false); it.lift = 1.0; await secs(.6); await snap("fp_%s_use" % a[0])
func w_item(a) -> void:
	if a[0] == "Teacup": brew()
	await super(a)
func w_sip(_a) -> void:
	# the whole movement from the side, and with the cup nearly empty
	brew(); E27().item_requested.emit(hold("Teacup")); await secs(1.9); var it = pl.get_node("Head/Camera/Hands").home.item; it.set_process(false); pl.get_node("Head/Camera/Hands").set_process(false)
	for i in 6: it.lift = [0,.4,.7,1,1,1][i]; it.fill = [1,1,1,1,.5,.05][i]; await secs(.7); await see(V(1.0,1.45,-1.2), V(.05,1.3,-.25), "sip%d" % i, 34)
	it.fill = .6; await secs(.3); await see(V(-.9,1.4,-1.2), V(.05,1.3,-.25), "sip6", 34); await see(V(1.3,1.45,-.35), V(.05,1.3,-.35), "sip7", 34)
func sipping(_a) -> void:
	# the same before the player's own eyes
	main.get_node("Hud").hide(); at(V(-.4,.02,.4), 20, -6); brew(); E27().item_requested.emit(hold("Teacup")); await secs(1.9); var it = pl.get_node("Head/Camera/Hands").home.item; it.set_process(false)
	for i in 6: it.lift = [.33,.66,1,1,1,1][i]; it.fill = [1,1,1,.6,.3,.05][i]; await secs(.4); await snap("own%d" % i)

func fp(a) -> void:
	# close-ups of the player's own arms: fp <class>, seen by the player and from the left, right, above
	await hands([a[0]]+["rest"])
	var c := Camera3D.new(); root.add_child(c); c.cull_mask = 1048575-32; c.make_current(); c.near = .01; var it: Node3D = pl.get_node("Head/Camera/Wand") if a[0] == "wand" else pl.get_node("Head/Camera/Grimoire") if a[0] == "book" else pl.get_node("Head/Camera/Hands").home.item
	paused = true
	var cam: Node3D = pl.get_node("Head/Camera"); var arm: Node3D = it.find_children("*","Node3D",true,false).filter(func(n): return n.get_script() and n.get_script().get_global_name() == &"WizardArm").back(); var p: Vector3 = arm.global_position
	var k := OmniLight3D.new(); root.add_child(k); k.global_position = p+cam.global_basis*V(-.3,.5,.3); k.omni_range = 3; k.light_energy = .5
	for q in [["l",V(-.45,.05,.05)],["r",V(.42,.12,-.2)],["t",V(-.05,.45,.12)],["f",V(-.15,.05,-.45)]]: c.global_position = p+cam.global_basis*q[1]; c.look_at(p); c.fov = 42; await secs(.15) ; await snap("fp_%s_%s" % [a[0],q[0]])
func after(s_: float) -> void:
	# seconds into the afterglow of Toad Venom, when the room is back
	var T = root.get_node("Trips"); T.begin(T.all.filter(func(t): return str(t.id) == "toad_venom")[0]); T._fade_from = 1.0; T.stage = 3; T._elapsed = s_-2.0; await secs(2.0); print("faces ", T.amount(&"faces"), " cover ", T.amount(&"breakthrough"))
func w_after(a) -> void:
	pl.set_process(false); await after(float(a[0])); await see(V(.5,1.5,-2.3), V(0,1.35,0), "after"+a[0]); await see(V(-.35,1.6,-1.5), V(0,1.55,0), "afterface"+a[0])
func mirafter(a) -> void:
	await sky("day","clear"); stand(V(0,1.6,1.6)); await after(float(a[0])); stand(V(0,1.6,1.6)); await secs(.2); await snap("mirafter"+a[0])
func ownarm(a) -> void:
	# the player's own arm during a trip
	main.get_node("Hud").hide(); at(V(-.4,.02,.4), 20, -6); brew(); E27().item_requested.emit(hold("Teacup")); await secs(1.8); await begin27(a[0], float(a[1])); await snap("arm_"+a[0])
func pair(a) -> void:
	# one item close up, at rest and in use: the player's view zoomed in, then the wizard from three sides
	await hands([a[0], "rest"]); var H = pl.get_node("Head/Camera/Hands"); var it = H.home.item; var cam: Camera3D = pl.get_node("Head/Camera"); var c := Camera3D.new(); root.add_child(c); c.cull_mask = cam.cull_mask; c.near = .01; c.make_current(); it.set_process(false)
	for u in 2:
		it.lift = float(u); await secs(.7); var p: Vector3 = it.get_node("Hand/Arm").global_position if a[0] != "Lute" else it.get_node("Hand/RightHand").global_position
		c.global_transform = cam.global_transform; c.look_at(p); c.fov = 26 if u == 0 else 44; await secs(.1); await snap("pr_%s_%d0" % [a[0],u])
		for q in [["1",V(-.42,.10,.0)],["2",V(-.10,.12,-.42)],["3",V(.02,.42,.05)]]: c.global_position = p+cam.global_basis*q[1]; c.look_at(p); c.fov = 36; await secs(.1); await snap("pr_%s_%d%s" % [a[0],u,q[0]])
	it.lift = 0; await secs(.3); M().set_process(false); R().watched = true; c.cull_mask = 1048575-64; c.near = .05; var key := OmniLight3D.new(); root.add_child(key); key.omni_range = 4.5; key.light_energy = .9; key.light_cull_mask = 32; wc = c
	await secs(1.0); key.global_position = R()._body.global_transform*V(.6,2.2,-2.0)
	for u in 2:
		it.lift = float(u); if u == 1: H.set_process(false)
		await secs(1.0); var h: Vector3 = R()._pose.reach_at[1]; var b: Basis = R()._body.global_basis.orthonormalized()
		for q in [["4",V(.35,.12,-.62)],["5",V(-.55,.10,-.45)],["6",V(.05,.55,-.45)]]: c.global_position = h+b*q[1]; c.look_at(h); c.fov = 34; await secs(.1); await snap("pr_%s_%d%s" % [a[0],u,q[0]])
func whole(a) -> void:
	# the whole wizard with something: at rest and in use, from the front right and the left
	await wiz(["none"]); var n := str(a[0])
	if n == "book": pl.get_node("Head/Camera/Grimoire").open(); await secs(1.8); await see(V(1.3,1.35,-2.7), V(0,1.05,0), "wh_book0"); await see(V(2.3,1.25,-.9), V(0,1.05,-.2), "wh_book1"); return
	if n == "wand":
		var W = pl.get_node("Head/Camera/Wand"); E27().spell_requested.emit(W.SPARK, N("Fireplace"), func(): pass); await secs(.35); await see(V(1.3,1.35,-2.7), V(0,1.05,0), "wh_wand0"); await secs(3); E27().spell_requested.emit(W.GUST, N("Fireplace"), func(): pass); await secs(.7); await see(V(2.3,1.25,-.9), V(0,1.05,-.2), "wh_wand1"); return
	if n == "Joint": N("ApothecaryTable").get_node("Tray").interact(); await secs(2.0)
	if n == "Teacup": brew()
	E27().item_requested.emit(hold(n)); await secs(1.9); var H = pl.get_node("Head/Camera/Hands"); var it = H.home.item; it.set_process(false); await see(V(1.3,1.35,-2.7), V(0,1.05,0), "wh_%s0" % n); await see(V(2.3,1.25,-.9), V(0,1.05,-.2), "wh_%s1" % n)
	it.lift = 1.0; await secs(1.0); await see(V(1.3,1.35,-2.7), V(0,1.05,0), "wh_%s2" % n); await see(V(2.3,1.25,-.9), V(0,1.05,-.2), "wh_%s3" % n)
func w_none(_a) -> void: pass

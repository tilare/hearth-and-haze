extends "shot50.gd"
# The renewed curiosities. SHOT=shot95 bash dev/snap.sh
# the three levels of the jar and the way between them: jar95 <time>
func jar95(a) -> void:
	await calm(a[0], "clear"); main.get_node("Hud").hide(); var j = N("JarUniverse"); j.stars = 10; E27().lean_requested.emit(j.get_node("LeanIn")); await secs(1.6); await snap("j5_0"); j._go(1); await secs(.4); await snap("j5_01"); await secs(3.0); await snap("j5_1"); j._go(1); await secs(.4); await snap("j5_12"); await secs(3.0); await snap("j5_2"); j._turn += 2.6; await secs(.2); await snap("j5_2b"); j.tap(); await secs(.2); await snap("j5_2t")
	await cam33(j.global_transform*V(.03,.23,.24), j.global_transform*V(0,.17,0), 38, "j5_n2"); j._go(-1); await secs(3.0); await cam33(j.global_transform*V(.03,.23,.24), j.global_transform*V(0,.17,0), 38, "j5_n1")
# the five specimen jars, before and after a tap, and all of them as one leans in: spec95 <time>
func spec95(a) -> void:
	await calm(a[0], "clear"); main.get_node("Hud").hide(); var n = N("Specimens"); n.get_node("LeanIn").active = true; await secs(1.0); await lean50(n, "sp_all_" + a[0], 1.4)
	for i in 5:
		n.chosen = i; await secs(1.8); await lean50(n, "sp_%d" % i, .75); n.perform(&"tap", [i], false); await secs([.35,2.0,1.0,.4,2.0][i]); await lean50(n, "sp_%d_t" % i, .75)
# the koi through a tap, and the moonflower at five hours: koi96 <time>, moon96
func koi96(a) -> void:
	await calm(a[0], "clear"); main.get_node("Hud").hide(); var n = N("Specimens"); n.get_node("LeanIn").active = true; n.chosen = 3; await secs(1.8)
	for i in 4: n._swum = i*TAU/4 + .8; await lean50(n, "ko_%s_%d" % [a[0], i], .5)
	n._swum = 0.6; n.perform(&"tap", [3], false)
	for i in 5: await lean50(n, "ko_%s_t%d" % [a[0], i], .5); await secs(1.05)
func moon96(_a) -> void:
	await calm("day", "clear"); main.get_node("Hud").hide(); var n = N("Specimens"); n.get_node("LeanIn").active = true; n.chosen = 4; await secs(1.8); await lean50(n, "mo_day", .55); n.perform(&"tap", [4], false); await secs(.5); await lean50(n, "mo_day_t", .55); await secs(4); n.set_process(false)
	for o in [.3,.6,.85]: n._open = o; n.set_process(true); n._dark(); n._move_moonflower(0.0); n.set_process(false); await lean50(n, "mo_%d" % int(o*100), .55)
	n.set_process(true); await calm("night", "clear"); n.get_node("LeanIn").active = true; n.chosen = 4; await secs(6.0); await lean50(n, "mo_night", .55); n.perform(&"tap", [4], false); await secs(.6); await lean50(n, "mo_night_t", .55); await lean50(n, "mo_all", 1.4)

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

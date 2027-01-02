extends "shot131.gd"
# storm133 <clock> <seconds into the storm> <views, of shot131 or shot118> [bolt|crawl|tower] [name]: a thunderstorm at any moment (56)
func storm133(a) -> void:
	await calm("day", "thunderstorm"); main.get_node("Hud").hide(); var C = root.get_node("Climate"); C.clock = float(a[0]); C.speed = 0; C.storm.age = float(a[1]); C.storm.presence = 1.0; await secs(6.5); var W = main.get_node("WeatherEffects"); W.get_node("StormNear").charge = 1.0; await secs(.8)
	var mine := {"edge": [[1.6,1.7,-8.7],[14,16,-32],85], "tower": [[-4.2,1.8,-9.6],[.7,13.5,0],60], "pier": [[-.6,1.65,-7.0],[-5.2,.7,-8.2],70], "rod": [[1.0,1.65,-7.2],[2.3,1.9,-9.2],60]}
	for v in str(a[2]).split(","):
		var w = mine[v] if v in mine else MORE[v] if v in MORE else LOOKS[v]
		if "bolt" in a or "crawl" in a or "tower" in a: W._strike_in = 99; W._glow_in = 99; await secs(1.2); W.perform(&"strike", [1 if "crawl" in a else (2 if "tower" in a else 0), V(.7,13.85,.16) if "tower" in a else V(60,0,-260), 7], true); await secs(.6 if "crawl" in a else .16)
		await cam33(V(w[0][0],w[0][1],w[0][2]), V(w[1][0],w[1][1],w[1][2]), w[2], "st_%s_%s_%s_%s" % [a[0], str(a[1]).pad_zeros(3), v, str(a[-1])])
# call133 <clock>: calling the lightning, six moments before the eyes
func call133(a) -> void:
	await calm("day", "thunderstorm"); main.get_node("Hud").hide(); var C = root.get_node("Climate"); C.clock = float(a[0]); C.speed = 0; C.storm.age = 200.0; C.storm.presence = 1.0; await secs(6.5); var M = main.get_node("WeatherEffects/StormNear"); M.charge = 1.0
	pl.global_position = V(1.6,.02,-8.5); pl.get_node("Head").global_rotation = V(.5,-.1,0); await secs(1.0); print("CALL ", M._use.enabled); M._use.interact(); var t := 0.0
	for u in [.55,1.1,1.4,1.62,1.75,2.2]: await secs(u - t); t = u; root.get_viewport().get_texture().get_image().save_png("res://dev/s9_st_call_%03d.png" % int(u*100))

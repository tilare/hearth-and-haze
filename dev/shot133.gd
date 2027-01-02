extends "shot131.gd"
# storm133 <clock> <seconds into the storm> <views, of shot131 or shot118> [bolt|crawl] [name]: a thunderstorm at any moment (56)
func storm133(a) -> void:
	await calm("day", "thunderstorm"); main.get_node("Hud").hide(); var C = root.get_node("Climate"); C.clock = float(a[0]); C.speed = 0; C.storm.age = float(a[1]); C.storm.presence = 1.0; await secs(6.5); var W = main.get_node("WeatherEffects"); W.get_node("StormNear").charge = 1.0; await secs(.8)
	var mine := {"edge": [[1.6,1.7,-8.7],[14,16,-32],85], "tower": [[-4.2,1.8,-9.6],[.7,13.5,0],60], "pier": [[-.6,1.65,-7.0],[-5.2,.7,-8.2],70], "rod": [[1.0,1.65,-7.2],[2.3,1.9,-9.2],60]}
	for v in str(a[2]).split(","):
		var w = mine[v] if v in mine else MORE[v] if v in MORE else LOOKS[v]
		if "bolt" in a or "crawl" in a: W._strike_in = 99; W._glow_in = 99; await secs(1.2); W.perform(&"strike", [1 if "crawl" in a else 0, V(60,0,-260), 7], true); await secs(.6 if "crawl" in a else .16)
		await cam33(V(w[0][0],w[0][1],w[0][2]), V(w[1][0],w[1][1],w[1][2]), w[2], "st_%s_%s_%s_%s" % [a[0], str(a[1]).pad_zeros(3), v, str(a[-1])])
# ways133 <clock> <weather> <weather>: one turning into the other by itself, every ten seconds (10)
func ways133(a) -> void:
	await calm("day", a[1]); main.get_node("Hud").hide(); var C = root.get_node("Climate"); C.clock = float(a[0]); C.speed = 0; await secs(8.0); C.move_on(C.find_weather(StringName(a[2])))
	for i in 4: await cam33(V(0,1.7,-8.9), V(0,22,-60), 90, "st_%s_%s_%d" % [a[1], a[2], i]); await secs(9.5)

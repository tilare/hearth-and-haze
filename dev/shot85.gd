extends "res://dev/shot83.gd"
# hot85 <time> <weather> [full]: out of the hot tub, at the village, at the tower and along the railing, through a full dome
func hot85(a) -> void:
	await sky(a[0], a[1]); await secs(1.5); root.get_node("Events").slow_changes_skipped.emit(); main.get_node("Hud").hide(); var t = N("HotTub"); var d = t.get_node("Dome"); var n := "_%s_%s" % [a[0],a[1]]
	d.perform(&"set", [true], false); await secs(3.0)
	var village := V(-10,-66,-95)
	for amount in ([.35, 1.0] if a.size() < 3 else [1.0]):
		d.take_in(t.to_global(V(0,1.7,0)), amount, Color(.56,.90,.86)); d._settle(); await secs(4.0)
		for q in [["v", village, 60], ["t", V(0,2.2,-5.8), 75], ["w", V(-40,-20,-60), 75]]:
			cam33(t.to_global(V(-.1,1.45,.2)), q[1], q[2], ""); await secs(.6); await snap("ht_%s%d%s" % [q[0], int(amount*100), n])

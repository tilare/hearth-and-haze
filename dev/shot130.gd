extends "shot115.gd"
# The balloon and its station: station130 <clock> <weather> <views>, after everybody is where they belong at that hour
const SPOTS := {"front": [[84,-58,-140],[97,-61,-166],50], "high": [[70,-42,-150],[97,-64,-165],45], "back": [[116,-60,-184],[96,-63,-164],55], "near": [[91,-64.3,-152.5],[98,-65.3,-165],45], "hut": [[90,-63,-146],[88,-65,-160],50], "stand": [[0,1.75,-8.6],[98,-58,-165],40], "lens": [[0,1.75,-8.6],[97,-60,-165],9], "bridge2": [[20,-58,-165],[36,-66,-183],50]}
func station130(a) -> void:
	await calm("day", a[1]); main.get_node("Hud").hide(); var C = root.get_node("Climate"); C.speed = 0; C.clock = float(a[0]); await secs(.3); root.get_node("Events").slow_changes_skipped.emit(); await secs(2.0)
	var B = main.get_node("ValleyLife/Balloon"); print("BALLOON ", B.along, " ", B.position)
	for n in a.slice(2):
		if n == "chase": await cam33(B.global_position+V(9,-9,15), B.global_position+V(0,-6,0), 60, "ba_chase_"+a[0]); continue
		if n == "room": await cam33(V(0,1.75,-8.6), B.global_position, 60, "ba_room_"+a[0]); continue
		if n == "basket": await cam33(B.global_position+(V(0,2,-8)-B.global_position).normalized()*5.0+V(0,-11,0), B.global_position+V(0,-12.5,0), 45, "ba_basket_"+a[0]); continue
		var v = SPOTS[n]; await cam33(V(v[0][0],v[0][1],v[0][2]), V(v[1][0],v[1][1],v[1][2]), v[2], "ba_%s_%s" % [n, a[0]])

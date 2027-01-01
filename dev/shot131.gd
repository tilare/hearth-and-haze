extends "shot118.gd"
# aurora131 <how wild, 0 to 1> <clock> <views, of shot118 or below> [snowy] [notes] [seconds of the shared clock to hold at]: the northern lights (10)
const MORE := {"up": [[0,1.7,-8.9],[0,40,-30],95], "over": [[-4.5,1.7,-9.0],[-4.6,40,-10],100], "north": [[0,1.7,-8.9],[0,22,-60],90], "room": [[1.8,1.65,2.6],[-.6,1.4,-6],80], "shelf": [[2.0,1.75,2.6],[3.6,1.75,3.9],42], "west": [[-3.0,1.65,-8.2],[-50,20,-40],85], "tubs": [[-3.4,1.9,-6.6],[-5.2,.7,-8.4],65], "lakes": [[0,3.5,-10],[154,-68,-262],26], "vil": [[0,1.75,-8.9],[-42,-50,-186],60]}
func aurora131(a) -> void:
	await calm("night", "aurora"); main.get_node("Hud").hide(); var C = root.get_node("Climate"); C.speed = 0; C.clock = float(a[1]); var R = main.get_node("RoomEnvironment"); R.aurora.held = float(a[0]); await secs(7)
	if "snowy" in a: C.snow_cover = 1.0; C.ice = 1.0; C.set_process(false); C._settle(0.0); await secs(3)
	if "notes" in a: for s in [0, 7, 2, 5]: root.get_node("Events").note_played.emit(s, Vector3.ZERO); await secs(.45)
	for v in str(a[2]).split(","): var w = MORE[v] if v in MORE else LOOKS[v]; await cam33(V(w[0][0],w[0][1],w[0][2]), V(w[1][0],w[1][1],w[1][2]), w[2], "au_%s_%s_%s%s" % [a[0], a[1], v, "_s" if "snowy" in a else ("_n" if "notes" in a else "")])

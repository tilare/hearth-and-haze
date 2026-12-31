extends "shot112.gd"
# The weather (10 in TECHNICAL.md): weather118 <time or clock> <weather> <views> [long | how strong the gust is, 0 to 1]
const LOOKS := {"out": [[0,1.7,-8.6],[-20,-6,-60],75], "balcony": [[2.6,1.65,-8.4],[-3,.6,-8.6],75], "rail": [[1.2,1.55,-8.0],[1.9,1.0,-8.7],60], "terrace": [[-3.0,1.9,-8.1],[-5.6,.1,-8.6],70], "floor": [[-3.1,1.3,-8.4],[-4.6,0,-9.0],55],
	"tub": [[-3.4,1.9,-6.6],[-4.8,.7,-7.2],60], "win": [[-2.75,1.95,-2.75],[-4.22,1.95,-4.22],62], "win2": [[2.6,1.95,-2.6],[3.95,1.95,-3.95],62], "near": [[-3.45,2.0,-3.45],[-4.22,1.95,-4.22],60], "eave": [[-1.2,1.7,-7.4],[-1.8,2.6,-9.2],60], "roof": [[-6.4,2.2,-8.4],[0,2.6,-7.5],65],
	"sky": [[0,1.7,-8.6],[-10,14,-40],80], "valley": [[0,3.5,-10],[-42,-54,-186],38], "bow": [[0,1.7,-8.6],[30,0,-60],90], "bowl": [[0,1.7,-8.6],[-30,0,-60],90], "ruin": [[0,3.5,-10],[178,-52,-198],14], "lake": [[0,3.5,-10],[120,-68,-232],16], "whirl": [[-2.6,1.6,-8.2],[-5.0,.5,-8.9],70], "arch": [[0,1.65,1.2],[0,1.6,-8],70]}
func weather118(a) -> void:
	var C = root.get_node("Climate"); var clock := -1.0
	if str(a[0]).is_valid_float(): clock = float(a[0])
	await calm("day" if clock >= 0 else a[0], a[1]); main.get_node("Hud").hide()
	if clock >= 0: C.speed = 0; C.clock = clock
	await secs(7); E27().slow_changes_skipped.emit(); await secs(4 if not "long" in a else 14); if clock >= 0: C.clock = clock
	if "bow" in a[2] or "bowl" in a[2]: C.rainbow_left = 60.0; C.rainbow = 1.0
	if a.size() > 3 and str(a[3]).is_valid_float(): C.set_process(false); C.gust = float(a[3])
	if "snowy" in a: C.snow_cover = 1.0; C.ice = 1.0; C.set_process(false); C._settle(0.0); await secs(9)
	await secs(.5)
	if "flash" in a: main.get_node("WeatherEffects").glow(); await secs(.05)
	if "whirl" in a[2]: C.set_process(true); main.get_node("WeatherEffects/WeatherNear").perform(&"whirl", [2.7,3.5], true); main.get_node("TowerRoom/Window/Leaves").stick(0); await secs(5.0)
	for v in str(a[2]).split(","): await cam33(V(LOOKS[v][0][0],LOOKS[v][0][1],LOOKS[v][0][2]), V(LOOKS[v][1][0],LOOKS[v][1][1],LOOKS[v][1][2]), LOOKS[v][2], "w_%s_%s_%s" % [a[1], a[0], v]); print("GUST ", v, " ", C.gust)

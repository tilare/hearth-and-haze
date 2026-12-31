extends "shot50.gd"
# land112 <time> [weather] [views]: the valley as one sees it from the balcony, through the telescope and from above
const VIEWS := {"c_wheat": [[-14,-60.5,-68],[-21,-64,-81],50], "c_cabbage": [[-78,-60,-108],[-85,-65,-118],50], "c_pumpkin": [[-112,-59,-108],[-119,-64,-119],50], "c_stubble": [[-44,-59,-102],[-50,-64,-112],55], "c_lavender": [[10,-60,-128],[6,-64,-137],50], "c_beans": [[9,-60,-96],[5,-64,-106],50], "c_sun": [[-20,-49,-252],[-23,-55,-264],55], "t_wheat": [[0,1.7,-8.6],[-21,-64,-81],9], "t_sun": [[0,1.7,-8.6],[-24,-52,-262],4.5], "t_sun9": [[0,1.7,-8.6],[-24,-52,-262],9], "t_lav": [[0,1.7,-8.6],[5,-63,-139],6], "c_sun2": [[136,-58,50],[146,-62,56],50], "door": [[-52,-52.5,-188],[-56,-52,-212],55], "smith": [[-36,-53,-178],[-27.5,-54,-191.5],50], "square": [[-30,-36,-160],[-44,-52,-190],50], "lane": [[-62,-48,-166],[-50,-52,-200],50], "street": [[-43.5,-53,-168],[-44.5,-51.5,-200],55], "behind": [[-20,-28,-245],[-45,-50,-195],50], "dock": [[52,-62,-205],[33,-68,-223],45], "yard": [[-14,-58,-88],[-26,-65,-113],50], "yard2": [[62,-50,96],[79,-60,120],50], "crops": [[20,-58,-120],[4,-66,-140],50], "crops2": [[90,-48,195],[82,-60,165],50], "grove": [[-60,-38,-40],[-95,-60,-90],50], "bank": [[60,-60,-95],[90,-66,-60],55], "near": [[0,3.5,-10],[-30,-58,-75],14], "firs": [[0,3.5,-10],[-160,-55,-120],9], "plan": [[0,560,1],[0,-70,0],62], "moon": [[0,1.75,-8.6],[193,520,-840],16], "up": [[0,1.75,-8.6],[60,480,-700],80], "wide": [[0,1.75,-8.6],[-60,110,-800],78], "peak": [[0,1.75,-8.6],[-150,150,-790],36], "fall": [[0,3.5,-10],[334,-38,-476],14], "gorge": [[2,1.75,-8.6],[334,20,-476],50], "spike": [[250,-30,-400],[352,-55,-462],50], "pool": [[290,6,-430],[352,-20,-505],55], "glacier": [[0,1.75,-8.6],[-70,150,-740],15], "stream": [[0,3.5,-10],[372,0,-535],7], "ice": [[0,3.5,-10],[500,80,-760],12], "eastpeaks": [[3.0,1.65,-8.2],[800,150,-330],50], "westpeaks": [[-3.0,1.65,-8.2],[-800,150,-200],50], "back": [[-6.4,1.9,-6.0],[-40,18,70],70], "arch": [[0,1.65,2.6],[0,1.75,-8],70], "far": [[-1.6,1.75,-8.3],[-45,-50,-190],55], "east": [[3.0,1.65,-8.2],[150,-50,-150],60], "west": [[-3.0,1.65,-8.2],[-150,-55,-60],60], "village": [[0,3.5,-10],[-42,-54,-186],17], "bridge": [[0,3.5,-10],[36,-68,-183],13], "farms": [[0,3.5,-10],[-90,-62,-135],24], "lake": [[0,3.5,-10],[154,-68,-262],22], "farmb": [[0,3.5,-10],[-26,-66,-112],24], "south": [[0,60,-60],[0,-60,160],70], "top": [[0,230,-90],[0,-70,-140],75], "southeast": [[3.0,1.65,-6.9],[30,-9,14],75], "mill": [[-60,-40,-130],[-92,-55,-168],45], "circle": [[-110,-25,165],[-150,-46,200],45], "watch": [[195,-30,62],[230,-42,40],40], "boat": [[120,-52,-225],[156,-68,-262],50], "ruin": [[0,3.5,-10],[178,-52,-198],14], "junction": [[-60,-45,-40],[-66,-64,-100],55], "low": [[10,-58,-150],[40,-66,-190],55], "foot": [[-60,-30,-60],[0,-55,0],60]}
func land112(a) -> void:
	await calm(a[0], a[1] if a.size() > 1 else "clear"); main.get_node("Hud").hide(); await secs(1.5)
	for n in (a.slice(2) if a.size() > 2 else VIEWS.keys()): var v = VIEWS[n]; await cam33(V(v[0][0],v[0][1],v[0][2]), V(v[1][0],v[1][1],v[1][2]), v[2], "la_%s_%s" % [n, a[0]])
# at112 <clock> <weather> <views>: the same at any time of the day
func at112(a) -> void:
	await calm("day", a[1]); main.get_node("Hud").hide(); var C = root.get_node("Climate"); C.speed = 0; C.clock = float(a[0]); await secs(1.5)
	for n in a.slice(2): var v = VIEWS[n]; await cam33(V(v[0][0],v[0][1],v[0][2]), V(v[1][0],v[1][1],v[1][2]), v[2], "la_%s_%s" % [n, a[0]])
# moons112: six nights, one after another
func moons112(_a) -> void:
	await calm("night","clear"); main.get_node("Hud").hide(); await secs(1.5); var C = root.get_node("Climate"); C.speed = 0
	for n in 6: C.nights = [6,8,10,12,2,4][n]; await cam33(V(0,1.75,-8.6), V(0,1.75,-8.6)+main.get_node("RoomEnvironment")._direction(Vector2(13,31))*50.0, 14, "la_moon%d_night" % n)
# moon112 <night> <clock> <degrees> <weather> [x y on its face]: the moon on any night (18 harvest, 30 eclipse, 42 blue)
func moon112(a) -> void:
	await calm("night", a[3]); main.get_node("Hud").hide(); var C = root.get_node("Climate"); C.speed = 0; C.nights = int(a[0]); C.clock = float(a[1]); await secs(1.2); var R = main.get_node("RoomEnvironment"); var e := V(0,1.75,-8.6)
	var way: Vector3 = R.moon.way_to(Vector2(float(a[4]), float(a[5])) if a.size() > 5 else Vector2.ZERO, R._direction(R._along(R.MOON_PATH))); await cam33(e, e + way*50.0, float(a[2]), "la_m%s_%s_%s%s" % [a[0], a[1], a[2], "_"+a[4] if a.size() > 5 else ""])
# eye112 <night> <x> <y> <degrees>: the moon through the telescope, as the player sees it
func eye112(a) -> void:
	await calm("night", "clear"); var C = root.get_node("Climate"); C.speed = 0; C.nights = int(a[0]); C.clock = .8; await secs(1); var t = N("Telescope"); use("Telescope","Interactable"); await secs(2.5); t._lean.fov = float(a[3]); var R = main.get_node("RoomEnvironment")
	var w: Vector3 = R.moon.way_to(Vector2(float(a[1]), float(a[2])), t._dome.moon_direction()); t._turn_to(Vector2(atan2(-w.x, -w.z), asin(w.y))); await secs(2); await snap("eye_%s_%s" % [a[0], a[1]])
# lens112: leans into the telescope and quits from there
func lens112(_a) -> void:
	await calm("night", "clear"); use("Telescope","Interactable"); await secs(4)
# dream112: the moon in the sky of Star Tincture
func dream112(_a) -> void:
	await calm("night", "clear"); main.get_node("Hud").hide(); var T = root.get_node("Trips"); for trip in T.all: if trip.id == &"star_tincture": T.begin(trip)
	T.skip_stage(); T._process(.01); await secs(1); T._elapsed = .5*T.current.peak_seconds; await secs(3); var R = main.get_node("RoomEnvironment"); var e := V(0,1.75,-8.6); await cam33(e, e + R._direction(R._along(R.MOON_PATH))*50.0, 60, "la_dream")

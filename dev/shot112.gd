extends "shot50.gd"
# land112 <time> [weather] [views]: the valley as one sees it from the balcony, through the telescope and from above
const VIEWS := {"moon": [[0,1.75,-8.6],[193,520,-840],16], "up": [[0,1.75,-8.6],[60,480,-700],80], "wide": [[0,1.75,-8.6],[-60,110,-800],78], "peak": [[0,1.75,-8.6],[-150,150,-790],36], "fall": [[0,3.5,-10],[334,-38,-476],14], "gorge": [[2,1.75,-8.6],[334,20,-476],50], "back": [[-6.4,1.9,-6.0],[-40,18,70],70], "arch": [[0,1.65,2.6],[0,1.75,-8],70], "far": [[-1.6,1.75,-8.3],[-45,-50,-190],55], "east": [[3.0,1.65,-8.2],[150,-50,-150],60], "west": [[-3.0,1.65,-8.2],[-150,-55,-60],60], "village": [[0,3.5,-10],[-42,-54,-186],17], "bridge": [[0,3.5,-10],[36,-68,-183],13], "farms": [[0,3.5,-10],[-90,-62,-135],24], "lake": [[0,3.5,-10],[154,-68,-262],22], "farmb": [[0,3.5,-10],[-26,-66,-112],24], "south": [[0,60,-60],[0,-60,160],70], "top": [[0,230,-90],[0,-70,-140],75], "southeast": [[3.0,1.65,-6.9],[30,-9,14],75], "mill": [[-60,-40,-130],[-92,-55,-168],45], "circle": [[-110,-25,165],[-150,-46,200],45], "watch": [[195,-30,62],[230,-42,40],40], "boat": [[120,-52,-225],[156,-68,-262],50], "ruin": [[0,3.5,-10],[178,-52,-198],14], "junction": [[-60,-45,-40],[-66,-64,-100],55], "low": [[10,-58,-150],[40,-66,-190],55], "foot": [[-60,-30,-60],[0,-55,0],60]}
func land112(a) -> void:
	await calm(a[0], a[1] if a.size() > 1 else "clear"); main.get_node("Hud").hide(); await secs(1.5)
	for n in (a.slice(2) if a.size() > 2 else VIEWS.keys()): var v = VIEWS[n]; await cam33(V(v[0][0],v[0][1],v[0][2]), V(v[1][0],v[1][1],v[1][2]), v[2], "la_%s_%s" % [n, a[0]])
# moons112: six nights, one after another
func moons112(_a) -> void:
	await calm("night","clear"); main.get_node("Hud").hide(); await secs(1.5); var C = root.get_node("Climate"); C.speed = 0
	for n in 6: C.nights = [6,8,10,12,2,4][n]; await cam33(V(0,1.75,-8.6), V(0,1.75,-8.6)+main.get_node("RoomEnvironment")._direction(Vector2(13,31))*50.0, 14, "la_moon%d_night" % n)

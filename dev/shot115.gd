extends "shot112.gd"
const FOLK := ["baker","baker_girl","smith","apprentice","innkeeper","waitress","sexton","greengrocer","clothier","potter","cheesewife","old_man","old_woman","fisherman","washer","gardener","beekeeper","woodcutter","gossip","neighbor","boy","girl","watchman","miller","painter","sleeper","farmer_a","farmer_b","farmer_c","farmer_d","farmer_e","shepherd"]
const POSES := ["stand","walk","carry","lantern","shoulder","chat","sit","doze","lie","hoe","scythe","hammer","sweep","fish","wave","point","dig","throw","tend","chop","hang","drink","cheer","paint","knit","wind","fork","pick"]
const HELD := {2:"basket",3:"lantern",4:"hoe",9:"hoe",10:"scythe",11:"hammer",12:"broom",13:"rod",16:"shovel",17:"bowl",19:"axe",21:"tankard",23:"brush",24:"knitting",26:"fork"}
func one(n: String, at: Vector3, yaw := 0.0, pose := 0) -> MeshInstance3D:
	var m := MeshInstance3D.new(); m.mesh = load("res://assets/models/wizard_props/%s.res" % n); main.add_child(m); m.global_position = at; m.rotation.y = yaw; m.set_instance_shader_parameter("pose", float(pose)); m.set_instance_shader_parameter("late", at.x*.7)
	if pose == 1 or pose == 2: m.set_instance_shader_parameter("stride", 1.0); m.set_instance_shader_parameter("walked", 1.2)
	return m
# folk115 <time>: everybody in rows
func folk115(a) -> void:
	await calm(a[0], "clear"); main.get_node("Hud").hide(); await secs(1.0); var o := V(30,-30,-90)
	for i in FOLK.size(): one("villager_"+FOLK[i], o + V((i%11)*.62, -(i/11)*1.25, 0))
	await cam33(o+V(3.1,-1.0,5.2), o+V(3.1,-.80,0), 46, "folk1")
	await cam33(o+V(1.2,.75,2.6), o+V(1.2,.52,0), 40, "folk2")
# poses115 <time>: every pose, from the side
func poses115(a) -> void:
	await calm(a[0], "clear"); main.get_node("Hud").hide(); await secs(1.0); var o := V(30,-30,-90)
	for i in POSES.size():
		var at := o + V((i%10)*.85, -(i/10)*1.45, 0); var n = ["farmer_a","farmer_b"][i%2]; one("villager_"+n, at, 0.9, i)
		if HELD.has(i): one("folk_"+HELD[i], at, 0.9, i)
	await cam33(o+V(3.8,-1.0,6.4), o+V(3.8,-.95,0), 46, "poses1"); await secs(.6)
	await cam33(o+V(3.8,-1.0,6.4), o+V(3.8,-.95,0), 46, "poses2")
const BEASTS := ["sheep","sheep_pale","ram","sheep_dark","dog","dog_black","cow_red","cow_pied","cow_dun","doe","stag","hen_red","hen_white","hen_grey","cock","duck","drake","duck_white"]
func beasts115(a) -> void:
	await calm(a[0], "clear"); main.get_node("Hud").hide(); await secs(1.0); var o := V(30,-30,-90)
	for i in BEASTS.size():
		var hen: bool = i >= 11; var at := o + (V((i-11)*.7+.6, .9, 4.0) if hen else V((i%6)*1.5+(.8 if i>5 else 0.0), -(i/6)*2.7, 0)); one("beast_"+BEASTS[i], at, 0.9)
	await cam33(o+V(3.9,.2,9.4), o+V(3.9,-.7,0), 46, "beasts1")
	for m in main.get_children(): if m is MeshInstance3D: m.set_instance_shader_parameter("grazing", 1.0); m.set_instance_shader_parameter("stride", 1.0); m.set_instance_shader_parameter("walked", 1.3)
	await cam33(o+V(3.9,.2,9.4), o+V(3.9,-.7,0), 46, "beasts2")
# life115 <clock> <weather> <views>: the valley at one moment of its day; views as in shot112, and these
const LIFE := {"well": [[-30,-48,-176],[-42,-54,-191],42], "market": [[-49,-49.5,-174],[-43,-54,-190],48], "tavern": [[-46,-50,-186],[-52,-53.5,-199],42], "linden": [[-46,-50.5,-176],[-50.6,-54.3,-184.4],36], "ring": [[-44,-50,-172],[-44,-54.5,-184],36], "forge": [[-34,-51.5,-180],[-28,-53.8,-190],36], "bakery": [[-36,-50,-190],[-35,-53.5,-200],42], "cart": [[-49,-50.5,-163],[-55.5,-54.3,-170],34], "easel": [[-36,-51.5,-160],[-41.4,-54.2,-153.5],36], "dockman": [[55,-65.5,-226],[46,-68.8,-221],36], "sheep": [[-96,-59,-90],[-107,-65,-98],50], "cows": [[20,-56,-96],[8,-65,-85],50], "hens": [[-14,-62,-97],[-20,-66,-104],40], "ducks": [[34,-64,-206],[43.5,-69.7,-212],36], "deer": [[72,-52,-24],[90,-63,-45],40], "field": [[-112,-60,-138],[-119,-65,-150],50], "chop": [[-62,-51,-190],[-70,-54,-196],50], "millyard": [[-86,-58,-150],[-92,-62,-162],40], "church": [[-46,-51,-199],[-43,-54,-207],50], "tele": [[0,3.5,-10],[-43,-54,-188],9], "tele2": [[0,3.5,-10],[-52,-54,-196],7], "tele3": [[0,3.5,-10],[-107,-65,-98],9], "snow": [[-44,-51.5,-171],[-43,-54,-180],40], "round": [[-34,-51.5,-172],[-44,-54,-186],50], "hives": [[-68,-48,-196],[-79,-53,-205],40], "balcony": [[0,1.75,-8.6],[-45,-50,-190],38]}
func life115(a) -> void:
	await calm("day", a[1]); main.get_node("Hud").hide(); var C = root.get_node("Climate"); C.speed = 0; C.clock = float(a[0]); await secs(.3); root.get_node("Events").slow_changes_skipped.emit(); await secs(2.0)
	for n in a.slice(2):
		var v = LIFE[n] if LIFE.has(n) else VIEWS[n]; await cam33(V(v[0][0],v[0][1],v[0][2]), V(v[1][0],v[1][1],v[1][2]), v[2], "li_%s_%s" % [n, a[0]])
# show115: fireworks from close by, and everybody out of bed; dragon115: they point at it; isle115: on drifting land
func folk_() : return main.get_node("ValleyLife/ValleyFolk/Villagers")
func show115(_a) -> void:
	await calm("night","clear"); main.get_node("Hud").hide(); var C = root.get_node("Climate"); C.speed = 0; C.clock = .72; await secs(.5); root.get_node("Events").slow_changes_skipped.emit(); get_first_node_in_group("fireworks").begin(7, 14.0); await secs(1.0); folk_().settle(); await secs(9.0)
	for n in ["market","tele","street"]: var v = LIFE[n] if LIFE.has(n) else VIEWS[n]; await cam33(V(v[0][0],v[0][1],v[0][2]), V(v[1][0],v[1][1],v[1][2]), v[2], "li_%s_show" % n)
func dragon115(_a) -> void:
	await calm("day","clear"); main.get_node("Hud").hide(); var C = root.get_node("Climate"); C.speed = 0; C.clock = .13; await secs(.5); root.get_node("Events").slow_changes_skipped.emit(); await secs(1); folk_()._on_passer_near(&"dragon"); folk_()._wave(7); await secs(1.5)
	for n in ["market","well"]: var v = LIFE[n]; await cam33(V(v[0][0],v[0][1],v[0][2]), V(v[1][0],v[1][1],v[1][2]), v[2], "li_%s_dragon" % n)

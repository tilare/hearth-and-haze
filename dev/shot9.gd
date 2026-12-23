extends "shot8.gd"
# Stage 9 screenshots. One function per line of shots.sh.
func boot() -> void:
	await super(); out = ProjectSettings.globalize_path("res://dev/s9_")
func walls(a) -> void:
	await sky(a[0], a[1] if a.size() > 1 else "clear")
	for i in 8:
		var y := i * 45.0; var d := V(sin(deg_to_rad(y)),0,cos(deg_to_rad(y))); at(d*1.6, y, 6); await secs(.5); await snap("wall%d" % i)
func tops(_a) -> void:
	await sky("sunset","clear")
	for i in 4: at(V(0,0,0), i*90, 48); await secs(.4); await snap("top%d" % i)
	for i in 4: at(V(0,0,0), i*90, -38); await secs(.4); await snap("low%d" % i)
func light(a) -> void:
	for q in a:
		var t: PackedStringArray = q.split("+"); await sky(t[0], t[1]); at(V(1.9,0,2.6), 35, 2); await secs(1.6); await snap("l_"+q.replace("+","_")+"_n"); at(V(-1.6,0,-2.6), 215, 0); await secs(.5); await snap("l_"+q.replace("+","_")+"_s"); at(V(-.4,0,-6.6), -4, -4); await secs(.5); await snap("l_"+q.replace("+","_")+"_o")
func valley(_a) -> void:
	for t in ["morning","day","sunset","night"]:
		await sky(t,"clear"); at(V(-.4,0,-7.0), 12, -14); await secs(.8); await snap("v_"+t)
func close(_a) -> void:
	await sky("sunset","clear"); await secs(4)
	for q in [["portrait",V(3.0,1.8,.3),V(4.7,2.25,0)],["clock",V(3.7,1.9,-1.0),V(5.0,2.35,-1.9)],["tapestry",V(2.2,1.9,-1.6),V(4.3,2.8,-3.3)],["remedies",V(2.2,1.75,2.0),V(3.8,2.0,3.9)],["notice",V(1.3,1.5,3.6),V(2.0,1.6,5.0)],["rings",V(3.6,1.7,1.0),V(5.0,2.2,2.1)],["books1",V(-2.6,2.7,2.6),V(-3.8,3.05,3.9)],["books2",V(-3.4,2.75,.8),V(-5.2,3.05,.6)],["chart",V(-2.4,1.8,3.2),V(-3.3,2.1,4.3)],["moons",V(-3.0,1.9,2.4),V(-4.3,2.3,3.3)],["cloak",V(-3.9,1.6,.4),V(-5.4,1.6,.7)],["trapdoor",V(-2.4,1.2,1.7),V(-3.15,0,.7)],["chest",V(-2.4,1.2,-2.6),V(-3.4,.5,-3.4)],["mat",V(.2,1.3,-3.6),V(.4,0,-4.8)],["planets",V(.6,3.0,-2.2),V(0,3.75,-3.35)],["bat",V(-1.8,3.5,.9),V(-2.2,4.0,1.72)],["herbs",V(-2.6,3.3,-.6),V(-3.5,3.8,-1.7)],["socks",V(-1.0,1.7,-6.1),V(-2.3,1.75,-6.6)],["lemon",V(.9,1.5,-6.2),V(2.1,.8,-6.8)],["planter",V(-1.1,1.7,-7.0),V(-1.5,.85,-8.3)]]:
		eye(q[1],q[2]); await secs(.35); await snap("c_"+q[0])
	await sky("night","clear"); await secs(3); eye(V(.6,1.7,-7.2),V(1.62,2.1,-6.2)); await secs(.5); await snap("c_lantern")
func far(_a) -> void:
	await sky("day","clear"); await secs(1)
	for q in [["village",-14,-17,28],["river",18,-20,45],["mill",-28,-20,16],["ruin",35,-10,16],["lake",30,-14,22],["balloon",20,5,30]]:
		at(V(0,0,-8.2),-q[1],q[2]); pl.get_node("Head/Camera").fov = q[3]; pl.set_process(false); await secs(.5); pl.get_node("Head/Camera").fov = q[3]; await snap("f_"+q[0])
func balcony(a) -> void:
	for q in a:
		var t: PackedStringArray = q.split("+"); await sky(t[0], t[1]); await secs(1.5); var s: String = "b_"+q.replace("+","_")
		for e in [["out",V(0,1.6,-4.2),V(.3,1.4,-9)],["east",V(-1.7,1.6,-6.4),V(2.2,1.0,-7.0)],["west",V(1.6,1.6,-7.6),V(-2.4,1.6,-6.8)],["up",V(0,1.5,-8.4),V(0,2.9,-5.8)]]:
			eye(e[1],e[2]); await secs(.5); await snap(s+"_"+e[0])
func newwindow(a) -> void:
	for q in a:
		var t: PackedStringArray = q.split("+"); await sky(t[0], t[1]); await secs(1.2); var s: String = "w_"+q.replace("+","_")
		eye(V(.6,1.65,-.2),V(3.9,1.7,-3.2)); await secs(.5); await snap(s+"_a"); eye(V(2.6,1.65,-2.9),V(4.2,1.8,-4.2)); await secs(.5); await snap(s+"_b"); eye(V(.6,1.65,-1.0),V(5.0,2.4,-1.8)); await secs(.4); await snap(s+"_c")
func seated(a) -> void:
	for q in a:
		var t: PackedStringArray = q.split("+"); await sky(t[0], t[1]); await secs(1.0); var s: String = "s_"+q.replace("+","_")
		var r := root.get_node("Main/TowerRoom/Props"); var l = r.get_node("TableLantern")
		if not l.lit and t[0] == "night": l.get_node("Interactable").interact(); await secs(1.5)
		eye(V(.9,1.35,-6.0),V(2.0,.62,-7.0)); await secs(.5); await snap(s+"_chair")
		eye(V(1.75,1.25,-6.4),V(2.34,.75,-6.95)); await secs(.5); await snap(s+"_lantern")
		eye(V(0,1.6,-4.2),V(.3,1.4,-9)); await secs(.5); await snap(s+"_out")
		eye(V(-2.4,1.65,-6.4),V(1.5,1.6,-7.4)); await secs(.5); await snap(s+"_across")
func inchair(a) -> void:
	for q in a:
		var t: PackedStringArray = q.split("+"); await sky(t[0], t[1]); await secs(.5); var s: String = "s_"+q.replace("+","_")
		pl.set_physics_process(true); pl.set_process(true); root.get_node("Main/TowerRoom/Props/RockingChair/Interactable").interact(); await secs(4.0); await snap(s+"_seat")
func scope(a) -> void:
	for q in a:
		var t: PackedStringArray = q.split("+"); await sky(t[0], t[1]); await secs(.5); var s: String = "s_"+q.replace("+","_")
		pl.set_physics_process(true); pl.set_process(true); var sc = root.get_node("Main/TowerRoom/Props/Telescope"); var i := 0
		sc.get_node("Interactable").interact(); await secs(2.0)
		for v in [[10,45],[-10,-25],[80,20]]:
			i += 1; sc._turn_to(Vector2(deg_to_rad(v[0]),deg_to_rad(v[1]))); await secs(1.0); await snap(s+"_scope%d" % i)
func plan(_a) -> void:
	await sky("day","clear"); await secs(1); var cam := Camera3D.new(); main.add_child(cam); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = 6.6; cam.near = .01; cam.rotation = Vector3(-PI/2,0,0)
	var l := DirectionalLight3D.new(); main.add_child(l); l.rotation = Vector3(-PI/2,0,0); l.light_energy = .6
	for q in [["sw",V(-3.0,2.5,2.6)],["nw",V(-3.0,2.5,-2.8)],["ne",V(3.0,2.4,-3.0)]]:
		cam.position = q[1]; cam.current = true; await secs(.5); await snap("p_"+q[0])
	pl.get_node("Head/Camera").current = true; eye(V(-1.6,1.7,1.0),V(-5.2,1.6,1.8)); await secs(.5); await snap("p_wall"); eye(V(-1.2,1.6,1.6),V(-1.9,1.5,5.0)); await secs(.5); await snap("p_south"); eye(V(-2.2,1.6,-1.4),V(-5.2,1.3,-1.5)); await secs(.5); await snap("p_west")
func dry(a) -> void:
	for q in a:
		var t: PackedStringArray = q.split("+"); await sky(t[0], t[1]); await secs(1.5); var s: String = "d_"+q.replace("+","_"); var i := 0
		for e in [[V(0,1.6,-4.0),V(0,2.6,-8)],[V(-1.6,1.6,-6.6),V(1.2,3.3,-6.6)],[V(.2,1.6,-8.2),V(0,1.6,-3)],[V(0,1.6,-3.0),V(0,.2,-5.6)]]:
			i += 1; eye(e[0],e[1]); await secs(.7); await snap("%s_%d" % [s,i])
func K() -> Node: return root.get_node("Main/TowerRoom/Props/Kitchen")
func kitchen(a) -> void:
	await sky(a[0],"clear"); await secs(1.5); var s: String = "k_"+a[0]
	for e in [["wide",V(-1.3,1.65,.7),V(-5.2,1.35,1.4)],["stove",V(-3.7,1.6,1.2),V(-4.75,.85,2.0)],["counter",V(-3.9,1.6,.75),V(-5.1,1.0,.7)],["south",V(-1.0,1.65,1.9),V(-1.9,1.3,5.0)],["north",V(-2.3,1.65,-.4),V(-5.1,1.3,-1.3)],["arch",V(.2,1.65,-1.8),V(1.5,.9,-4.9)]]:
		eye(e[1],e[2]); await secs(.6); await snap(s+"_"+e[0])
	eye(V(-3.7,1.65,.7),V(-5.2,1.75,.7)); K().get_node("CabinetUse").interact(); await secs(1.4); await snap(s+"_open")
func pour(_a) -> void:
	await sky("sunset","clear"); await secs(1); eye(V(-3.65,1.55,1.05),V(-4.95,1.0,1.4)); K().get_node("Tin3").interact(); await secs(.45); await snap("k_pinch"); await secs(1.0); K()._skip(); await secs(3); await snap("k_sing"); K().get_node("KettleUse").interact(); await secs(1.7); await snap("k_pour"); await secs(4.0); await snap("k_cup"); Input.action_press("use_item"); var c = K()._cup; c.use(); await secs(1.2); await snap("k_sip"); c.stop_using()
func moods(a) -> void:
	await sky("night" if a[0] == "starflower" else "sunset","clear"); await secs(1); at(V(1.9,0,2.6), 35, 2); await snap("m_%s_0" % a[0])
	for i in 5: root.get_node("Events").tea_sipped.emit(load("res://tea/leaves/%s.tres" % a[0]), .2)
	await secs(7); await snap("m_%s_1" % a[0])
# Every smoke shape at several ages: smokes <time> [shapes...]
func smokes(a) -> void:
	await sky(a[0],"clear"); await secs(1.0); var m = pl.get_node("Head/Camera/Mouth"); m.unlock_all(); C.speed = 0
	var list: Array = a.slice(1) if a.size() > 1 else ["puff","ring","leapfrog","ship","jellyfish","dragon"]
	for id in list:
		eye(V(.6,1.6,2.2),V(-1.2,1.7,-3.0)); await secs(.4)
		m.blow(m.puff if id == "puff" else m.library.find(id), .8, Color("e8dcc8"), m.global_transform)
		for t in [.35,1.1,2.4,2.8,2.6]: await secs(t); await snap("sm_%s_%s_%d" % [a[0], id, [.35,1.1,2.4,2.8,2.6].find(t)])
		await secs(4)
func dragon(_a) -> void:
	await sky("sunset","clear"); await secs(1); C.speed = 0; var m = pl.get_node("Head/Camera/Mouth"); m.unlock_all(); eye(V(.6,1.6,2.2),V(-1.2,1.7,-3.0)); await secs(.3); var s = m.blow(m.library.find("dragon"), .8, Color("e8dcc8"), m.global_transform); await secs(1.6)
	for k in 3:
		var side: Vector3 = s.global_basis.x.normalized()*[1.0,.5,-.2][k] - s.global_basis.z.normalized()*[.2,.9,1.0][k] + V(0,.25,0); eye(s.global_position + side*1.0, s.global_position); await snap("dr_%d" % k); await secs(.35)
func outsmoke(_a) -> void:
	await sky("sunset","clear"); await secs(1); var m = pl.get_node("Head/Camera/Mouth"); m.unlock_all(); eye(V(.2,1.6,-6.6),V(-.6,1.7,-12)); await secs(.3)
	for id in ["ship","ring"]: m.blow(m.library.find(id), .9, Color("8fe6dc"), m.global_transform); await secs(2.0); await snap("os_"+id); await secs(1)
func bumpfire(_a) -> void:
	await sky("night","clear"); await secs(1); near("Fireplace",V(0,1.5,2.2),V(0,.7,0)); await secs(.4); await snap("bf_0"); root.get_node("Events").bumped.emit(N("Fireplace").get_node("Body"),V(0,0,0),V(2,0,0)); await secs(.35); await snap("bf_1")

extends "shot54.gd"
# The slim wizard, stage 1: SHOT=shot56 SIZE=1920x1080 bash dev/snap.sh. stand56 <time>, poses56 <time> [names], faces56 <time>, robes56 <time>, sizes56
var F: Array = []
func fig(p: Vector3, yaw: float, robe := "Panel", tr := "Moon"):
	var f = load("res://player/wizard/wizard_figure.tscn").instantiate(); main.add_child(f); f.global_position = p; f.rotation_degrees.y = yaw; f.robe = StringName(robe); f.trinket = StringName(tr); F.append(f); return f
# turns bones compared to how they rest, about the axes of the skeleton (it faces +Z, its left is +X), in degrees; parents first
func pose(f, turns: Dictionary, moves := {}) -> void:
	var s: Skeleton3D = f.skeleton; s.reset_bone_poses();
	var by := {}
	for k in turns:
		var r: Vector3 = turns[k]*PI/180.0
		if "*" in k:
			for side in ["l","r"]: by[k.replace("*",side)] = r if side == "l" else Vector3(r.x,-r.y,-r.z)
		else: by[k] = r
	for i in s.get_bone_count():
		var n := s.get_bone_name(i)
		if n in by:
			var pa := s.get_bone_parent(i); var g: Basis = s.get_bone_global_rest(i).basis; s.set_bone_pose_rotation(i, (s.get_bone_rest(i).basis*(g.inverse()*Basis.from_euler(by[n])*g)).get_rotation_quaternion())
		if n in moves: s.set_bone_pose_position(i, s.get_bone_rest(i).origin + (s.get_bone_global_rest(s.get_bone_parent(i)).basis.inverse() if s.get_bone_parent(i) >= 0 else Basis())*moves[n])
func pre(t: String) -> void:
	await calm(t, "clear"); at(V(-2.6,.02,2.6),0,0); pl.hide()
func stand56(a) -> void:
	await pre(a[0]); var f = fig(V(0,.02,.9), 0); var n: String = "_"+a[0]
	await cam33(V(0,1.25,-3.3), V(0,1.12,.9), 38, "m_front"+n); f.rotation_degrees.y = 140; await cam33(V(0,1.25,-3.3), V(0,1.12,.9), 38, "m_back"+n); f.rotation_degrees.y = 80; await cam33(V(0,1.25,-3.3), V(0,1.12,.9), 38, "m_side"+n)
	f.rotation_degrees.y = 15; await cam33(V(0,1.62,-.35), V(0,1.58,.9), 38, "m_face"+n); await cam33(V(.4,1.0,-.2), V(0,.95,.9), 42, "m_belt"+n); await cam33(V(.35,.7,-.1), V(.0,.3,.9), 40, "m_hem"+n); await cam33(V(-.75,.9,.45), V(-.22,.72,.85), 35, "m_hand"+n)
func robes56(a) -> void:
	await pre(a[0]); var i := 0; var n: String = "_"+a[0]
	for r in ["Panel","Coat","Walk","Night"]: fig(V(-1.35+.9*i,.02,.9), 0, r, ["Moon","Star","Bell","Mushroom"][i]); i += 1
	await cam33(V(0,1.35,-3.4), V(0,1.12,.9), 42, "m_robes"+n)
	for f in F: f.rotation_degrees.y = 180
	await cam33(V(0,1.35,-3.4), V(0,1.12,.9), 42, "m_rback"+n)
var SIT := {"upperleg.*":V3(-88,0,0),"lowerleg.*":V3(82,0,0),"lowerarm.*":V3(-38,0,0),"upperarm.*":V3(-14,0,6),"skirt_0_0":V3(-86,0,0),"skirt_1_0":V3(-86,0,0),"skirt_11_0":V3(-86,0,0),"skirt_2_0":V3(-70,0,12),"skirt_10_0":V3(-70,0,-12),"skirt_3_0":V3(-55,0,15),"skirt_9_0":V3(-55,0,-15),"skirt_4_0":V3(-60,0,0),"skirt_8_0":V3(-60,0,0),"skirt_5_0":V3(-72,0,0),"skirt_6_0":V3(-76,0,0),"skirt_7_0":V3(-72,0,0),"skirt_0_1":V3(8,0,0),"skirt_0_2":V3(70,0,0),"skirt_1_2":V3(70,0,0),"skirt_11_2":V3(70,0,0),"skirt_2_2":V3(60,0,0),"skirt_10_2":V3(60,0,0)}
static func V3(x, y, z) -> Vector3: return Vector3(x,y,z)
var POSES := {
	"up": {"upperarm.*":V3(0,0,145),"lowerarm.*":V3(0,0,18),"shoulder.*":V3(0,0,14)}, "front": {"upperarm.*":V3(-80,0,0),"lowerarm.*":V3(-10,0,0)}, "mouth": {"upperarm.r":V3(-48,0,-12),"lowerarm.r":V3(-92,-20,0),"index_0.r":V3(-20,0,0),"head":V3(0,18,0)},
	"step": {"upperleg.l":V3(-34,0,0),"lowerleg.l":V3(14,0,0),"upperleg.r":V3(26,0,0),"lowerleg.r":V3(26,0,0),"toes.r":V3(-20,0,0),"upperarm.l":V3(22,0,0),"upperarm.r":V3(-26,0,0),"skirt_0_0":V3(-20,0,0),"skirt_1_0":V3(-24,0,0),"skirt_2_0":V3(-14,0,0),"skirt_6_0":V3(18,0,0),"skirt_7_0":V3(20,0,0),"skirt_8_0":V3(12,0,0)},
	"turn": {"head":V3(-12,50,8),"neck":V3(0,12,0),"beard_0":V3(6,0,0),"hat_2":V3(0,0,20),"hat_3":V3(0,0,20),"trinket":V3(0,0,-25)}, "sit": SIT,
	"fist": {"index_0.*":V3(0,0,-50),"index_1.*":V3(0,0,-60),"index_2.*":V3(0,0,-30),"middle_0.*":V3(0,0,-50),"middle_1.*":V3(0,0,-60),"middle_2.*":V3(0,0,-30),"ring_0.*":V3(0,0,-50),"ring_1.*":V3(0,0,-60),"ring_2.*":V3(0,0,-30),"lowerarm.*":V3(-60,0,0)},
}
func poses56(a) -> void:
	await pre(a[0]); var f = fig(V(0,.02,.9), 25, a[1] if a.size() > 1 else "Panel"); var n: String = ("_"+a[1]) if a.size() > 1 else ""
	for k in POSES: pose(f, POSES[k]); await cam33(V(0,1.3,-2.6), V(0,1.15,.9), 36, "p_"+k+n)
	pose(f, SIT); f.rotation_degrees.y = 80; await cam33(V(0,1.3,-2.6), V(0,1.05,.9), 42, "p_sit2"+n)
	pose(f, POSES["fist"]); f.rotation_degrees.y = 25; await cam33(V(-.45,1.3,-.2), V(-.2,1.02,.45), 26, "p_fist2"+n); await cam33(V(.05,1.15,-.35), V(-.2,1.02,.45), 26, "p_fist3"+n); pose(f, {}); await cam33(V(-.9,.95,.3), V(-.24,.72,.75), 26, "p_hand"+n)
# the mouth: x how far it opens (0 shut), y how much the corners smile, z how round it is
func mouth(t: Dictionary, m: Dictionary, w: Vector3) -> void:
	var c := 1-minf(w.x*2.5,1.0); m["lip_low"] = V3(0,.0205*c,0); m["lip_up"] = V3(0,-.0145*c,0); t["jaw"] = V3(-3.8*c+9.7*w.x,0,0); t["beard_0"] = V3(3.0*c,0,0); m["corner.l"] = V3(.013*w.y-.022*w.z,.016*w.y,-.009*maxf(w.y,0.0)); m["corner.r"] = m["corner.l"]*V3(-1,1,1)
func face(f, d: Dictionary) -> void:
	var t := {}; var m := {}
	for k in d.get("t",{}): t[k] = d.t[k]
	for k in d.get("m",{}):
		if "*" in k: m[k.replace("*","l")] = d.m[k]; m[k.replace("*","r")] = d.m[k]*V3(-1,1,1)
		else: m[k] = d.m[k]
	mouth(t, m, d.get("mouth", V3(0,0,0))); pose(f, t, m); f.eyes.set_shader_parameter("red", d.get("red", 0.0))
var FACES := {"calm":{}, "happy":{"t":{"lid_up.*":V3(-3,0,0),"lid_low.*":V3(-26,0,0),"stache.*":V3(0,0,20),"brow.*":V3(0,0,4)},"m":{"brow.*":V3(0,.012,0)},"mouth":V3(.8,1,0)}, "surprised":{"t":{"lid_up.*":V3(-26,0,0),"lid_low.*":V3(12,0,0)},"m":{"brow.*":V3(0,.03,0),"hat":V3(0,.05,0)},"mouth":V3(.9,0,.8)},
		"sleepy":{"t":{"lid_up.*":V3(28,0,0),"lid_low.*":V3(-8,0,0),"brow.*":V3(0,0,-12)}}, "grumpy":{"mouth":V3(0,-1,.2),"t":{"lid_up.*":V3(16,0,14),"lid_low.*":V3(-14,0,0),"brow.*":V3(0,0,22),"stache.*":V3(0,0,-8)},"m":{"brow.*":V3(-.01,-.022,0)}}, "shut":{"t":{"lid_up.*":V3(41,0,0),"lid_low.*":V3(-31,0,0)}}, "stoned":{"mouth":V3(.18,.8,0),"red":1.0,"t":{"lid_up.*":V3(24,0,0),"lid_low.*":V3(-12,0,0),"stache.*":V3(0,0,12)}}}
func faces56(a) -> void:
	await pre(a[0]); var f = fig(V(0,.02,.9), 0)
	for k in FACES: face(f, FACES[k]); await cam33(V(.12,1.62,-.45), V(0,1.6,.9), 34, "f_"+k)
	face(f, {}); await cam33(V(-1.0,1.62,.3), V(0,1.58,.85), 34, "f_side")

# hands56: from open to a fist, both sides, near; curl(degrees at each joint, thumb)
func curl(f, by: float, thumb: float) -> void:
	var s: Skeleton3D = f.skeleton
	for side in ["l","r"]:
		var g := func(n) -> Transform3D: return s.get_bone_global_rest(s.find_bone(n+"."+side))
		var d: Vector3 = (g.call("hand").origin-g.call("lowerarm").origin).normalized(); var p := V3(-1 if side == "l" else 1,0,0); p = (p-d*p.dot(d)).normalized(); var ax := d.cross(p)
		for n in ["index","middle","ring","thumb"]:
			for j in 3:
				var i := s.find_bone("%s_%d.%s" % [n,j,side]); var r: Basis = s.get_bone_global_rest(i).basis; var a := ax if n != "thumb" else d*(1.0 if side == "l" else -1.0); var q := deg_to_rad(by if n != "thumb" else thumb)
				s.set_bone_pose_rotation(i, (s.get_bone_rest(i).basis*(r.inverse()*Basis(a,q)*r)).get_rotation_quaternion())
func hands56(a) -> void:
	await pre(a[0]); var f = fig(V(0,.02,.9), 0); var k := 0
	for q in [[-22,0],[15,10],[45,25],[70,40]]:
		pose(f, {"lowerarm.*":V3(-70,0,0),"upperarm.*":V3(0,0,20)}); curl(f, q[0], q[1]); await process_frame; var s: Skeleton3D = f.skeleton; var h: Vector3 = s.global_transform*s.get_bone_global_pose(s.find_bone("middle_0.r")).origin
		await cam33(h+V(-.35,.05,-.12), h, 34, "h_a%d" % k); await cam33(h+V(.33,.12,-.12), h, 34, "h_b%d" % k); await cam33(h+V(0,.12,-.35), h, 34, "h_c%d" % k); k += 1

# beside56 <time>: today's wizard and the slim one at the same eye height; and four of each
func beside56(a) -> void:
	await pre(a[0]); var W = load("res://player/wizard/wizard_body.tscn"); fig(V(.75,.02,.9), 0); var o = W.instantiate(); o.layers = 1; main.add_child(o); o.global_position = V(-.75,.02,.9); o.scale = V3(1,1,1)*1.03; await secs(.6); await cam33(V(0,1.35,-3.0), V(0,1.15,.9), 42, "w_beside"); o.hide(); F[0].hide()
	var all := []; for i in 4: var q = W.instantiate(); q.layers = 1; main.add_child(q); q.global_position = V(-1.2+.8*i,.02,.9+.35*(i%2)); q.scale = V3(1,1,1)*1.03; all.append(q)
	await secs(.6); await cam33(V(0,1.6,-1.9), V(0,1.25,.9), 65, "w_four_old"); for q in all: q.hide()
	for i in 4: fig(V(-1.2+.8*i,.02,.9+.35*(i%2)), 0, ["Night","Panel","Coat","Walk"][i], ["Star","Moon","Bell","Mushroom"][i])
	await cam33(V(0,1.6,-1.9), V(0,1.25,.9), 65, "w_four_new")

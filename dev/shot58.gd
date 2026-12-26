extends "viewer56.gd"
# The slim wizard, the second round of faults and his hands: SHOT=shot58 SIZE=1000x1000 bash dev/snap.sh.
# seat58 <robe> <seats>: seated as in the viewer, from three sides
func settle58(n: int) -> void:
	for k in n:
		if seat_: ride()
		mo.velocity = V(0,0,0); mo.on_floor = true; mo.advance(1.0/60.0)
func seat58(a) -> void:
	await pre("day"); me = walker(a[0], V(0,.02,.9), 0); walk_ = CharacterBody3D.new(); main.add_child(walk_); c33 = null
	for n in a.slice(1):
		for s in main.find_children("*","Node3D",true,false): if is_seat(s) and String(s.get_parent().name).begins_with(n): seat_ = s; sit(s); mo.fresh = true; break
		for k in 60: ride()
		settle58(240); var o: Vector3 = me.to_global(V(0,mo.seat_height+.28,0)); var b := Basis(Vector3.UP, yaw)
		await cam33(o+b*V(1.5,.30,-.6), o, 50, "s_%s_%s_1" % [n,a[0]]); await cam33(o+b*V(-.8,.5,-1.8), o, 44, "s_%s_%s_2" % [n,a[0]]); await cam33(o+b*V(-1.1,1.4,1.4), o, 44, "s_%s_%s_3" % [n,a[0]])
		if n == "Hammock": await cam33(o+b*V(-1.0,.35,-.5), o+b*V(0,-.05,-.35), 44, "s_%s_%s_1" % [n,a[0]]); await cam33(o+b*V(-.75,.0,-.95), o+b*V(0,-.12,-.75), 36, "s_%s_%s_4" % [n,a[0]])
# faults58 <time>: neck of the coat, side of the face, arms in the mantle
func faults58(a) -> void:
	await pre(a[0]); var f = walker("Coat", V(0,.02,.9), 0); for k in 60: mo.advance(1.0/60.0)
	await cam33(V(.25,1.0,1.75), V(0,1.42,.9), 34, "a_neck1"); await cam33(V(-.35,.85,1.6), V(0,1.42,.9), 34, "a_neck2"); await cam33(V(0,1.3,1.6), V(0,1.45,.9), 30, "a_neck3")
	mo.act(&"look"); mo.advance(.016); await cam33(V(-.9,1.58,.75), V(0,1.58,.75), 24, "a_side1"); await cam33(V(-.75,1.6,.25), V(0,1.58,.75), 24, "a_side2"); await cam33(V(-.7,1.35,.5), V(0,1.58,.75), 24, "a_side3"); await cam33(V(-.8,1.9,.6), V(0,1.6,.75), 24, "a_side4")
	f.robe = &"Night"; mo.fresh = true; for k in 60: mo.advance(1.0/60.0)
	await cam33(V(.95,1.2,1.7), V(0,1.05,.9), 42, "a_arm1"); await cam33(V(-1.2,1.2,1.1), V(0,1.05,.9), 42, "a_arm2")
	mo.velocity = V(0,0,-2.1); for k in 80: f.global_position.z += .035 if k < 40 else -.035; mo.advance(1.0/60.0)
	for i in 4:
		for k in 8: f.global_position += mo.velocity/60.0; mo.advance(1.0/60.0)
		var o: Vector3 = f.global_position; await cam33(o+V(.85,1.2,.95), o+V(0,1.0,0), 42, "a_warm%d" % i); await cam33(o+V(-1.1,1.95,.2), o+V(0,1.98,0), 24, "a_hat%d" % i)

extends "shot24.gd"
# The armchair, the hammock and the floor by the kitchen.
func seats(_a) -> void:
	await sky("day","clear"); await secs(.6); var a = N("Armchair"); var h = N("Hammock"); var k = N("Kitchen")
	for q in [["f",a,V(.75,1.45,1.9),V(0,.6,0)],["s",a,V(1.9,1.2,.5),V(0,.6,0)],["b",a,V(-1.3,1.5,-1.6),V(0,.6,0)],["hf",h,V(.9,1.55,2.3),V(0,.75,0)],["hs",h,V(-2.4,1.5,1.5),V(0,.7,0)],["hc",h,V(.2,1.45,1.15),V(-.7,.75,0)],["k",k,V(1.4,1.75,2.6),V(.2,.0,.4)]]:
		eye(q[1].to_global(q[2]), q[1].to_global(q[3])); await secs(.35); await snap("seat_"+q[0])
	eye(V(-1.2,1.65,.4),V(3.0,.6,-.6)); await secs(.35); await snap("seat_room")
	for q in [["ea",a.get_node("Eye")],["eh",h.get_node("Visual/Sling/Eye")]]: eye(q[1].global_position, q[1].global_position - q[1].global_basis.z*2 - Vector3.UP*.9); await secs(.35); await snap("seat_"+q[0])
func words(a) -> void:
	await sky("sunset","clear"); await secs(.5); pl.set_physics_process(true); pl.global_position = V(-.4,.02,1.8); pl.get_node("Head").rotation = Vector3(-.03,-.3,0); var T = root.get_node("Trips"); var b = pl.get_node("%Breakthrough"); T.begin(T.all.filter(func(t): return t.id == &"toad_venom")[0]); T._elapsed = 29.9; await secs(1.2)
	var mid: Array[TripPlace] = [b.find(StringName(a[0])),b.find(StringName(a[1])),b.find(StringName(a[2]))]; b.set_route(mid); b._place.set_shader_parameter("palette", float(a[3]))
	for i in 4: T._elapsed = [25.0,56.0,87.0,121.0][i]; b._stop = -1; await secs(.2); b._understood = true; b._reveal(b._next_revelation(b.route[i+1])); await secs(3.0); await snap("w_"+b.route[i+1].id)
func lapcat(_a) -> void:
	await sky("night","clear"); await secs(.5); var a = N("Armchair"); eye(a.to_global(V(.5,1.45,1.35)),a.to_global(V(0,.68,0))); await secs(.3); await snap("ch_close")
	var c = N("Cat"); c.set_process(false); c.global_transform = a.get_node("CatLap").global_transform.orthonormalized(); a._cushion.scale.y = a.DENT; await secs(.4); await snap("ch_cat"); eye(a.to_global(V(-1.1,.95,.9)),a.to_global(V(-.3,.62,.05))); await secs(.3); await snap("ch_throw")
	var h = N("Hammock"); eye(h.to_global(V(.4,1.35,1.0)),h.to_global(V(.75,.92,0))); await secs(.3); await snap("ch_pillow"); eye(h.to_global(V(-.4,1.2,1.05)),h.to_global(V(-.85,.8,0))); await secs(.3); await snap("ch_foot")
	var T = root.get_node("Trips"); T.begin(T.all.filter(func(t): return t.id == &"toad_venom")[0]); T._elapsed = 11.0; eye(a.to_global(V(.3,1.3,1.5)),a.to_global(V(0,.8,0))); await secs(1.5); await snap("ch_face")

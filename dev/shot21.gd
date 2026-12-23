extends "shot18.gd"
# The ward across the arch.
func wardcast(_a) -> void:
	await sky("sunset","clear"); await secs(.6); eye(V(.3,1.62,-3.0),V(0,1.65,-5.75)); var w = N("ArchWard"); await secs(.3); w.get_node("Interactable").interact(); await frames(.4, 3.2, .2, "wc")
	while pl.get_node("Head/Camera/Wand")._spell: await process_frame
	await secs(1.0); w.get_node("Interactable").interact(); await frames(.5, 1.1, .06, "wp")
func up(_a) -> void:
	var w = N("ArchWard"); w.up = true; w._settle(); w.get_node("%Film")
func wardlook(_a) -> void:
	await up(0); await sky("day","clear"); eye(V(.6,1.65,-1.5),V(0,1.6,-5.75)); await secs(1); await snap("wl0"); eye(V(1.9,1.6,-4.3),V(-.3,1.6,-5.75)); await secs(.5); await snap("wl1")
	await sky("night","clear"); eye(V(.6,1.65,-1.5),V(0,1.6,-5.75)); await secs(1); await snap("wl2"); eye(V(-2.4,1.6,-7.2),V(0,1.5,-5.75)); await secs(.5); await snap("wl3")
	await sky("day","rain"); eye(V(.4,1.65,-3.6),V(0,1.6,-5.75)); await secs(3); await snap("wl4"); await sky("day","autumn_wind"); await secs(2); for i in 3: N("ArchWard")._send_leaf(); await secs(.45)
	await secs(.8); await snap("wl5"); await sky("sunset","clear"); eye(V(.2,1.6,-5.1),V(0,1.5,-5.75)); await secs(.5); eye(V(.2,1.6,-5.6),V(0,1.4,-9)); await secs(.05); eye(V(.2,1.6,-6.4),V(0,1.4,-5.75)); await secs(.5); await snap("wl6")
func wardsmoke(_a) -> void:
	await up(0); await sky("sunset","clear"); eye(V(0,1.6,-4.4),V(0,1.6,-5.75)); await secs(.4); var lib = tr.library if "library" in tr else load("res://smoke/smoke_library.tres"); var d = lib.shapes[1] if "shapes" in lib else null
	print(d); var s = d.scene.instantiate(); s.data = d; main.add_child(s); s.launch(Transform3D(Basis.IDENTITY, V(0,1.55,-4.8)), .8); eye(V(.9,1.7,-3.9),V(0,1.55,-5.75)); await frames(.4, 2.6, .2, "ws")
func stone(_a) -> void:
	await sky("day","clear"); var sp = main.get_world_3d().direct_space_state
	for x in [-1.2,-1.3,-1.4,-1.5,-1.6,-1.7,-1.8]:
		var r = sp.intersect_ray(PhysicsRayQueryParameters3D.create(V(x,1.3,-7.2),V(x,1.3,-4),1)); var q = sp.intersect_ray(PhysicsRayQueryParameters3D.create(V(x,1.3,-4),V(x,1.3,-7),1)); print("x %.1f outside %s %s  inside %s" % [x, r.get("position"), r.get("normal"), q.get("position")])
	eye(V(-.4,1.6,-3.6),V(-1.37,1.26,-5.3)); await secs(.6); await snap("rs0"); eye(V(-.7,1.6,-7.6),V(-1.5,1.3,-5.9)); await secs(.4); await snap("rs1")
	eye(V(.5,1.65,-2.2),V(0,1.5,-5.75)); await secs(.4); await snap("rs2"); await sky("night","clear"); eye(V(-.4,1.6,-3.6),V(-1.37,1.26,-5.3)); await secs(.6); await snap("rs3"); eye(V(-.7,1.6,-7.6),V(-1.5,1.3,-5.9)); await secs(.4); await snap("rs4")
	await up(0); await secs(.4); await snap("rs5")

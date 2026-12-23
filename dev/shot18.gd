extends "shot14.gd"
# The cat: being stroked, close up and on the lap. Run through CAT=1 in shots.sh or by name.
func boot() -> void:
	await super()
	print("booted")
func stroke(a) -> void:
	await sky("day","clear"); await secs(.6); var c = N("Cat"); c.set("_move_in", 999.0)
	pl.set_process(true); pl.set_physics_process(true); c.get_node("Interactable").interact()
	for i in 14:
		await secs(.16); await snap("st%02d" % i)
		if i == 8: c.stroke()
func lap(a) -> void:
	await sky("day","clear"); await secs(.6); var c = N("Cat"); pl.set_process(true); pl.set_physics_process(true)
	N("Armchair").get_node("Interactable").interact(); await secs(1.6); await snap("lap_rest"); c._floor_use.enabled = false; c.global_transform = c._lap.global_transform.orthonormalized(); c._curl_up()
	var h = pl.get_node("Head"); var it = pl.get_node("Head/Camera/Interactor"); await secs(.3)
	for p in [-7,-12,-16,-20,-30,-40,-55,-70]:
		h.rotation.x = deg_to_rad(p); await secs(.2); print("pitch ", p, " focus ", it.focused.id if it.focused else "none")
	h.rotation.x = deg_to_rad(-22); await secs(.4); await snap("lap_22"); h.rotation.x = deg_to_rad(-48); await secs(5); await snap("lap_48"); c._lap_use.interact()
	for i in 11:
		await secs(.16); await snap("lp%02d" % i)
func spots(_a) -> void:
	await sky("day","clear"); await secs(.6); var c = N("Cat"); var i := 0
	for s in c._spots():
		c._settle_at(s); pl.set_process(true); pl.set_physics_process(true); pl.global_position = s.global_position*V(.6,0,.6)+V(0,.05,0); await secs(.2)
		c.get_node("Interactable").interact(); await secs(2.05); await snap("sp%d" % i); i += 1; c._lean.leave(); await secs(.9)
func rock(_a) -> void:
	await sky("sunset","clear"); await secs(.6); var c = N("Cat"); pl.set_process(true); pl.set_physics_process(true)
	main.find_child("RockingChair",true,false).get_node("Interactable").interact(); await secs(1.6); c._floor_use.enabled = false; c.global_transform = c._lap.global_transform.orthonormalized(); c._curl_up(); await secs(.3); pl.get_node("Head").rotation.x = deg_to_rad(-40)
	c._lap_use.interact(); for i in 3: await secs(.55); await snap("rk%d" % i)
func room(_a) -> void:
	await sky("day","clear"); await secs(3); eye(V(-3.2,1.65,1.5),V(1.5,1.3,-1.8)); await secs(.5); await snap("dust1"); await sky("night","clear"); await secs(3); eye(V(3.4,1.65,1.8),V(-1.5,1.4,-1.5)); await secs(.5); await snap("dust2")
func crate(_a) -> void:
	await sky("day","clear"); await secs(.6); var c = N("Cat"); c._settle_at(main.find_child("CatSpots",true,false).get_node("Crate")); eye(V(-1.2,1.7,2.9),c.global_position); await secs(.5); await snap("cr0")
	pl.set_process(true); pl.set_physics_process(true); c.get_node("Interactable").interact(); await secs(1.2); await snap("cr1"); await secs(.85); await snap("cr2")
func fire(_a) -> void:
	await sky("day","clear"); await secs(1); near("Fireplace",V(0,1.45,2.0),V(0,.6,-.3))
	for i in 6: await secs(.13); await snap("f%d" % i)
	near("Fireplace",V(-.9,1.2,1.0),V(0,.5,-.4)); await secs(.3); await snap("f6"); near("Fireplace",V(1.6,1.6,3.2),V(0,.8,-.3)); await secs(.3); await snap("f7")
func frames(from: float, to: float, step: float, name: String) -> void:
	var n := 0; var i := 0; var last := roundi(to*60)
	while n <= last:
		if n >= roundi(from*60) and (n-roundi(from*60)) % roundi(step*60) == 0: await snap("%s%02d" % [name, i]); i += 1
		await process_frame; n += 1
# Runs at a fixed 60 frames a second (see pics.sh), so slow pictures do not stall the movement.
func cast(_a) -> void:
	await sky("sunset","clear"); await secs(1); near("Fireplace",V(.1,1.6,1.75),V(0,.75,-.4)); var f = N("Fireplace"); await secs(.4)
	f.toggle(); await frames(.5, 2.0, .1, "gu")
	while f._busy: await process_frame
	await secs(1.0); f.toggle(); await frames(.35, 1.85, .1, "sp_")

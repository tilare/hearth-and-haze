extends "shot83.gd"
# The soda fountain of the club: fizz110 the place from near and far, mix110 <shares of a drink ...> her at work, eyes110 how the player sees all of it
func fizz110(_a: Array) -> void:
	var c = await still83()
	await c74(V(1.13,.175,.20), V(1.32,.135,.212), 60, "fz_near"); await c74(V(1.20,.145,.17), V(1.30,.120,.185), 55, "fz_jar"); await c74(V(.95,.20,.02), V(1.33,.14,.16), 60, "fz_bar"); await c74(V(.35,.18,-.25), V(1.33,.14,.15), 50, "fz_floor"); await c74(V(1.20,.15,.27), V(1.31,.125,.235), 50, "fz_right")
func mix110(a: Array) -> void:
	var c = await still83(); var d = c._bar._bliss; var f = c._bar._fizzer; var cam := Camera3D.new(); main.add_child(cam); cam.near = .004; cam.far = 8; cam.fov = 40; cam.look_at_from_position(c.to_global(V(1.17,.180,.15)), c.to_global(V(1.325,.137,.212)), Vector3.UP); cam.cull_mask = pl.get_viewport_camera().cull_mask & ~64; cam.environment = c._air; cam.make_current(); await secs(1.0); d._next = 0; d._drop()
	for u in a:
		while f._share >= 0.0 and f._share < float(u): await process_frame
		Engine.time_scale = .001; await snap("mx_%s" % str(u).replace(".", "")); Engine.time_scale = 1.0
func eyes110(_a: Array) -> void:
	var c = await still83(); var d = c._bar._bliss; var g = d._glass; d._next = 4; await eyes52(c.to_global(V(1.185,.004,.212)), c.to_global(V(1.33,.135,.212)), "ey_before")
	d.take(); var n := 0
	while not g.held and n < 9: await secs(.62); await snap("ey_%d" % n); n += 1
	await secs(1.0); await snap("ey_held"); g.raised = true; g._gulp_in = 99.0; await secs(.9); await snap("ey_lips")

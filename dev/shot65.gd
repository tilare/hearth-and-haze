extends "shot64.gd"
# The seat of the bathing suit from behind and from the side, standing and moving: SHOT=shot65, back65
func back65(_a) -> void:
	await pre("day"); N("Cat").hide(); var f = walker("Swim", V(0,.02,.9), 0)
	for q in [["stand",V(0,0,0),0.0,60],["walk",V(0,0,-1.4),0.0,70],["walkb",V(0,0,-1.4),0.0,83],["run",V(0,0,-3.2),0.0,74],["sneak",V(0,0,-.9),1.0,80]]:
		mo.fresh = true; mo.velocity = q[1]; mo.crouch = q[2]; f.global_position = V(0,.02,.9)-q[1]*(q[3]/60.0)
		for k in q[3]: f.global_position += q[1]/60.0; mo.advance(1.0/60.0)
		var o: Vector3 = V(0,.95 if q[0] != "sneak" else .7,.9); var i := 0
		for d in [V(0,.05,1.0),V(.7,.1,.75),V(1.0,.0,.0),V(-.6,.5,.75)]: i += 1; await cam33(o+d*.9, o, 44, "bk_%s_%d" % [q[0],i])
# The hat in motion from its right side and all around: hat65 <walk|run|side|turn>
func hat65(a) -> void:
	await pre("day"); N("Cat").hide(); var f = walker("Panel", V(0,.02,.9), 0); var v: Vector3 = {"walk": V(0,0,-1.4), "run": V(0,0,-3.2), "side": V(1.2,0,0), "turn": V(0,0,-1.4)}[a[0]]
	var l := OmniLight3D.new(); root.add_child(l); l.position = V(1.2,2.4,.2); l.light_energy = 1.2; l.omni_range = 5
	mo.fresh = true; mo.velocity = v; f.global_position = V(0,.02,.9)-v
	for k in 60: f.global_position += v/60.0; mo.advance(1.0/60.0)
	for i in 8:
		for k in 5:
			mo.advance(1.0/60.0)
			if a[0] == "turn": f.rotation.y += .05*(1 if i < 4 else -1)
		var o: Vector3 = f.global_position+V(0,1.95,0); var b := Basis(V(0,1,0), f.rotation.y); var n := 0
		for d in [V(1.0,.05,-.1),V(-1.0,.05,-.1),V(0,.05,-1.0),V(0,.1,1.0)]: n += 1; await cam33(o+b*d*1.1, o, 40, "ht_%s_%d_%d" % [a[0],n,i])

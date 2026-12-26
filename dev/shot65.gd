extends "shot64.gd"
# The seat of the bathing suit from behind and from the side, standing and moving: SHOT=shot65, back65
func back65(_a) -> void:
	await pre("day"); N("Cat").hide(); var f = walker("Swim", V(0,.02,.9), 0)
	for q in [["stand",V(0,0,0),0.0,60],["walk",V(0,0,-1.4),0.0,70],["walkb",V(0,0,-1.4),0.0,83],["run",V(0,0,-3.2),0.0,74],["sneak",V(0,0,-.9),1.0,80]]:
		mo.fresh = true; mo.velocity = q[1]; mo.crouch = q[2]; f.global_position = V(0,.02,.9)-q[1]*(q[3]/60.0)
		for k in q[3]: f.global_position += q[1]/60.0; mo.advance(1.0/60.0)
		var o: Vector3 = V(0,.95 if q[0] != "sneak" else .7,.9); var i := 0
		for d in [V(0,.05,1.0),V(.7,.1,.75),V(1.0,.0,.0),V(-.6,.5,.75)]: i += 1; await cam33(o+d*.9, o, 44, "bk_%s_%d" % [q[0],i])

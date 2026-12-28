extends "shot61.gd"
# Hands and wrists of the wizard from close up: SHOT=shot73 bash dev/snap.sh
# hands73 <robe> [seat]: both hands standing and seated, from the front, above, outside and inside
func hands73(a) -> void:
	await pre("day"); N("Cat").hide(); me = walker(a[0], V(0,.02,.9), 0); walk_ = CharacterBody3D.new(); main.add_child(walk_); var s: Skeleton3D = me.skeleton
	for st in ["stand", a[1] if a.size() > 1 else "HearthCushion"]:
		if st != "stand":
			for x in main.find_children("*","Node3D",true,false): if is_seat(x) and String(x.get_parent().name).begins_with(st): sit(x); mo.fresh = true; break
			await secs(1.6); seated59(200)
		var t: Transform3D = s.global_transform.orthonormalized(); var i := 0
		for side in ["l","r"]:
			var h: Vector3 = s.global_transform*s.get_bone_global_pose(s.find_bone("hand."+side)).origin; var k := 1.0 if side == "l" else -1.0
			for p in [V(0,.12,.42),V(0,.42,.12),V(.40*k,.14,.10),V(.25*k,.30,-.22)]: i += 1; await cam33(h+t.basis*p, h, 34, "hd_%s_%s_%d" % [a[0], st.left(2), i])

# why73 <none|shadow|plain|back> [robe]: the right wrist in a seat as it is, without shadows, in one plain color, or that without back faces
func why73(a) -> void:
	await pre("day"); N("Cat").hide(); me = walker(a[1] if a.size() > 1 else "Panel", V(0,.02,.9), 0); walk_ = CharacterBody3D.new(); main.add_child(walk_); var s: Skeleton3D = me.skeleton
	for x in main.find_children("*","Node3D",true,false): if is_seat(x) and String(x.get_parent().name).begins_with("HearthCushion"): sit(x); mo.fresh = true; break
	await secs(1.6); seated59(200)
	if a[0] == "shadow": for l in main.find_children("*","Light3D",true,false): l.shadow_enabled = false
	if a[0] == "plain" or a[0] == "back":
		for m in me.find_children("*","MeshInstance3D",true,false):
			if m.name == "Body": var sm := StandardMaterial3D.new(); sm.vertex_color_use_as_albedo = false; sm.cull_mode = BaseMaterial3D.CULL_BACK if a[0] == "back" else BaseMaterial3D.CULL_DISABLED; m.material_override = sm
	var t: Transform3D = s.global_transform.orthonormalized(); var h: Vector3 = s.global_transform*s.get_bone_global_pose(s.find_bone("hand.r")).origin
	await secs(.5); await cam33(h+t.basis*V(0,.42,.12), h, 20, "why_%s" % a[0])

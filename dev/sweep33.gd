extends "shot32.gd"
# sweep: how much room the clothes in the wardrobe take, resting and in a full turn; by height
func skinned(b: Node3D) -> PackedVector3Array:
	var mi: MeshInstance3D = b._mesh; var im := mi.bake_mesh_from_current_skeleton_pose(); var out: PackedVector3Array = []
	for s in im.get_surface_count():
		var m = mi.get_surface_override_material(s); if not m: m = mi.mesh.surface_get_material(s)
		if m is ShaderMaterial and m.shader == b.NOBODY: continue
		for v in im.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]: out.append(mi.transform_to(v) if mi.has_method("transform_to") else mi.global_transform*v)
	return out
func sweep(_a) -> void:
	var w = N("Wardrobe"); E27().lean_requested.emit(w.get_node("LeanIn")); await secs(2.0); var b = w._nobody; var S: Skeleton3D = b._skeleton
	print("BONES ", range(S.get_bone_count()).map(func(i): return S.get_bone_name(i)))
	var inv: Transform3D = w.global_transform.affine_inverse(); var rows := {}
	for t in 12:
		w._turn_goal = t*TAU/12; w._turned = t*TAU/12; await secs(.25); var c: Vector3 = inv*b.global_position
		for v in skinned(b):
			var q := inv*v; var h := int(q.y/.1); var r := Vector2(q.x-c.x,q.z-c.z).length(); var o = rows.get(h,[0.0,0.0,0.0]); rows[h] = [maxf(o[0],r),maxf(o[1],absf(q.x)),maxf(o[2],c.z-q.z)]
	var ks := rows.keys(); ks.sort()
	for k in ks: print("SWEEP y %.1f radius %.3f  side %.3f  depth %.3f" % [k*.1, rows[k][0], rows[k][1], rows[k][2]])
	print("CENTER ", inv*b.global_position)
	for a in [.2,.75,1.0,1.2]:
		w._doors.kill(); w._place_doors(a); await secs(.3); var lo := V(9,9,9); var hi := -lo
		for v in skinned(b): lo = lo.min(inv*v); hi = hi.max(inv*v)
		print("DOORS %.2f clothes %s to %s; the door's edge at z %.3f, x %.3f" % [a, lo, hi, .238+.352*sin(a), .352-.352*cos(a)])

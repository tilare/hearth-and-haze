extends "shot58.gd"
# gap58.gd: how far the seated wizard is above the seat, from his posed meshes, along the seat: bash dev/run.sh gap58 gap58 <robe> <seats>
func gap58(a) -> void:
	await secs(.3); me = walker(a[0], V(0,.02,.9), 0); walk_ = CharacterBody3D.new(); main.add_child(walk_); pl.global_position = V(0,-20,0); pl.process_mode = 4
	for n in a.slice(1):
		for s in main.find_children("*","Node3D",true,false): if is_seat(s) and String(s.get_parent().name).begins_with(n): seat_ = null; sit(s); mo.fresh = true; break
		settle58(200); me.skeleton.force_update_all_bone_transforms(); await process_frame; await process_frame; await process_frame
		for part in me.skeleton.find_children("*","MeshInstance3D",true,false):
			if not part.visible or "Trinket" in part.name or "Eye" in part.name: continue
			var m: ArrayMesh = part.bake_mesh_from_current_skeleton_pose(); var low := {}; var to: Transform3D = me.skeleton.global_transform.affine_inverse()*part.global_transform
			for v in m.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
				var p: Vector3 = to*v; if absf(p.x) > .16: continue
				var u: float = mo.surface(p.z); if u == -INF or u > mo.seat_height+.6: continue
				var k := roundi(p.z/.1); low[k] = minf(low.get(k,9.0), p.y-u)
			var l := ""; for k in range(-8,9): l += "%5.0f" % (low[k]*100) if k in low else "    ."
			print("GAP %-8s %-14s %s" % [n, part.name, l])
	quit()

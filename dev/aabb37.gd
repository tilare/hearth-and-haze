extends SceneTree
func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		var m: Mesh = load("res://"+a)
		for i in m.get_surface_count():
			var mat = m.surface_get_material(i); var v: PackedVector3Array = m.surface_get_arrays(i)[0]; var b := AABB(v[0],Vector3.ZERO); for p in v: b = b.expand(p)
			print(a.get_file()," ",i," ",mat.resource_path.get_file() if mat else "-"," ",b, " n", v.size())
			if mat and mat.resource_path.contains("flame_core"):
				var c: Array = []
				for p in v:
					var hit := false
					for q in c: if Vector2(q.position.x+q.size.x*.5-p.x,q.position.z+q.size.z*.5-p.z).length() < .05 and absf(q.get_center().y-p.y) < .12: q = q
					var k := -1
					for j in c.size(): if c[j].get_center().distance_to(p) < .07: k = j
					if k < 0: c.append(AABB(p,Vector3.ZERO))
					else: c[k] = c[k].expand(p)
				print("FLAMES ", c)
	quit()

extends SceneTree
# Where every mesh of a scene lies and what it is made of: dump86 <scene> ... (sizes in the space of the scene)
func _initialize() -> void:
	for s in OS.get_cmdline_user_args():
		var n: Node = load("res://" + s + ".tscn").instantiate(); print("== ", s, "  ", n.get_class())
		for m in [n] + n.find_children("*", "Node3D", true, false):
			var t: Transform3D = Transform3D(); var p: Node = m
			while p and p != n:
				if p is Node3D: t = p.transform * t
				p = p.get_parent()
			var line := "%s <%s> at %.3v" % [n.get_path_to(m), m.get_class().left(6), t.origin]
			if not t.basis.is_equal_approx(Basis()): line += " r%.0v s%.2v" % [t.basis.get_euler() * 57.3, t.basis.get_scale()]
			if m is MeshInstance3D and m.mesh:
				var b: AABB = t * m.get_aabb(); var k: Array = []
				for i in m.mesh.get_surface_count(): var q = m.get_active_material(i); k.append(q.resource_path.get_file().get_basename() if q else "-")
				line += "  BOX %.3v .. %.3v  %s%s" % [b.position, b.end, k, "  override" if m.material_override else ""]
			elif m is CollisionShape3D and m.shape is BoxShape3D: line += "  SHAPE %.3v" % m.shape.size
			if m.scene_file_path and m != n: line += "  INST " + m.scene_file_path
			print(line)
		n.free()
	quit()

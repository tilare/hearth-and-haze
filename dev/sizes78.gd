extends SceneTree
# Measures of the painted models, at the size of somebody small: <engine> --headless -s sizes78.gd -- <names in wizard_props>
func _initialize() -> void:
	for n in OS.get_cmdline_user_args():
		var p := "res://assets/models/wizard_props/%s.res" % n
		if ResourceLoader.exists(p):
			var m: ArrayMesh = load(p); var a := m.get_aabb(); print("M %-16s x %.2f..%.2f y %.2f..%.2f z %.2f..%.2f  small %.3f %.3f %.3f  tris %d surf %d" % [n, a.position.x, a.end.x, a.position.y, a.end.y, a.position.z, a.end.z, a.size.x*.09, a.size.y*.09, a.size.z*.09, m.get_faces().size()/3, m.get_surface_count()])
	quit()

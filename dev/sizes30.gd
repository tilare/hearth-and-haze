extends SceneTree
func _initialize() -> void:
	for f in ["long_pipe","joint","teacup","tankard","watering_can","fishing_rod","lute","letter"]:
		var r = load("res://items/%s.tscn" % f).instantiate(); print("== ", f); _p(r, r, Transform3D.IDENTITY)
	quit()
func _p(n, r, t) -> void:
	for c in n.get_children():
		if c is Node3D and not str(c.name) in ["Hand","Motes"]:
			var u: Transform3D = t * c.transform
			if c is MeshInstance3D and c.mesh: var b: AABB = u * c.mesh.get_aabb(); print("  %s  min %s max %s" % [c.name, b.position.snapped(Vector3.ONE*.001), b.end.snapped(Vector3.ONE*.001)])
			_p(c, r, u)

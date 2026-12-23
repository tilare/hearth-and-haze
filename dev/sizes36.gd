extends SceneTree
# Sizes of everything in some scenes, in the space of the scene: sizes36 <scene paths>
func _initialize() -> void:
	for f in OS.get_cmdline_user_args():
		var r: Node = load("res://"+f+".tscn").instantiate(); print("== ",f); walk(r, r, Transform3D.IDENTITY, "")
	quit()
func walk(n: Node, r: Node, t: Transform3D, p: String) -> void:
	if n is Node3D and n != r: t = t*(n as Node3D).transform
	var q := p if n == r else (p+"/"+String(n.name) if p else String(n.name))
	if n.scene_file_path.ends_with(".gltf"):
		var b := box(n, Transform3D.IDENTITY); var w := t*b; print("SIZE GLTF %s  %s  own c %s s %s  scene c %s s %s  T %s" % [q, n.scene_file_path.get_file(), b.get_center().snapped(Vector3.ONE*.001), b.size.snapped(Vector3.ONE*.001), w.get_center().snapped(Vector3.ONE*.001), w.size.snapped(Vector3.ONE*.001), (n as Node3D).transform]); return
	if n is MeshInstance3D and n.mesh: var w: AABB = t*n.mesh.get_aabb(); print("SIZE %s  c %s s %s  %s" % [q, w.get_center().snapped(Vector3.ONE*.001), w.size.snapped(Vector3.ONE*.001), "" if not n.visible else ""])
	if n.scene_file_path.ends_with(".tscn") and n != r: return
	for c in n.get_children(): walk(c, r, t, q)
func box(n: Node, t: Transform3D) -> AABB:
	var a := AABB(); var first := true
	for c in n.find_children("*","MeshInstance3D",true,false):
		var x := Transform3D.IDENTITY; var m: Node = c
		while m != n: x = (m as Node3D).transform*x; m = m.get_parent()
		var b: AABB = x*(c as MeshInstance3D).mesh.get_aabb(); a = b if first else a.merge(b); first = false
	return a

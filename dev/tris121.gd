extends SceneTree
# Where the triangles are: per thing of the room, drawn finely or with coarser versions (LOD), and how large they are.
func _initialize() -> void: run()
func run() -> void:
	var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); await process_frame; await process_frame
	var rows: Array = []; var lod := 0; var nolod := 0; var lodt := 0; var nolodt := 0
	for n in main.find_children("*","GeometryInstance3D",true,false):
		var m: Mesh = null; var k := 1
		if n is MeshInstance3D: m = n.mesh
		elif n is MultiMeshInstance3D and n.multimesh: m = n.multimesh.mesh; k = n.multimesh.visible_instance_count if n.multimesh.visible_instance_count >= 0 else n.multimesh.instance_count
		if not m or not m is ArrayMesh: continue
		var t := 0; var has := false
		for s in m.get_surface_count():
			var d: Dictionary = RenderingServer.mesh_get_surface(m.get_rid(), s); t += int(d.get("index_count", d.vertex_count) if d.get("index_count",0) else d.vertex_count)/3; has = has or not (d.get("lods", []) as Array).is_empty()
		var size: float = (m.get_aabb().size * n.global_basis.get_scale()).length()
		if has: lod += 1; lodt += t*k
		else: nolod += 1; nolodt += t*k
		rows.append([t*k, t, k, has, size, n.is_visible_in_tree(), n.cast_shadow, str(main.get_path_to(n))])
	print("with LOD: %d things, %d tris; without: %d things, %d tris" % [lod, lodt, nolod, nolodt])
	var by := {}
	for r in rows:
		var p: PackedStringArray = r[7].split("/"); var key := "/".join(p.slice(0, 3)); if not by.has(key): by[key] = [0,0,0]
		if r[5]: by[key][0] += r[0]; by[key][1] += 1; by[key][2] += 0 if r[3] else r[0]
	var keys := by.keys(); keys.sort_custom(func(a,b): return by[a][0] > by[b][0])
	for k in keys.slice(0,45): print("GROUP %-52s %8d tris, %4d things, without LOD %8d" % [k, by[k][0], by[k][1], by[k][2]])
	rows.sort_custom(func(a,b): return a[0]/maxf(a[4],.02) > b[0]/maxf(b[4],.02))
	for r in rows.filter(func(r): return r[5] and not r[7].contains("Valley") and not r[7].contains("Landscape")).slice(0,25): print("DENSE %7d tris %.2f m lod %s shadow %d %s" % [r[0], r[4], r[3], r[6], r[7]])
	quit()

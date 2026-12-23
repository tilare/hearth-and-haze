extends SceneTree
# Lists what throws shadows, the heaviest first, with the lamps it counts for.
func _initialize() -> void:
	var main = load("res://main.tscn").instantiate(); root.add_child(main); for i in 5: await process_frame
	var L := []; var sum := [0,0,0]; var n0 := [0,0,0]
	for n in main.find_children("*","GeometryInstance3D",true,false):
		if (n.cast_shadow == 0 and not "none" in OS.get_cmdline_user_args()) or not n.is_visible_in_tree(): continue
		var t := 0
		if n is MeshInstance3D and n.mesh:
			for i in n.mesh.get_surface_count(): t += (n.mesh.surface_get_array_index_len(i) if n.mesh is ArrayMesh else 3000)/3
		var c: Vector3 = (n.global_transform*n.get_aabb()).get_center(); var big: bool = n.layers & (1<<10) != 0; var still: bool = n.layers & (1<<11) != 0
		L.append([t, n.mesh.get_surface_count() if n is MeshInstance3D and n.mesh else 1, big, still, str(main.get_path_to(n))]); sum[0] += t; n0[0] += 1
		if big: sum[1] += t; n0[1] += 1
		if still: sum[2] += t; n0[2] += 1
	L.sort_custom(func(a,b): return a[0] > b[0]); print("CAST all/large/still ", sum, n0)
	for q in L.slice(0,400): print("CAST ", q)
	quit()

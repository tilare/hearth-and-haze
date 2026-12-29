extends SceneTree
# tri87  what the triangles of the room are spent on, largest first
func _initialize():
	var main = load("res://main.tscn").instantiate(); root.add_child(main); await process_frame
	var by := {}; var tot := 0; var hid := 0
	for m in main.find_children("*","MeshInstance3D",true,false):
		var p := str(m.get_path())
		if not m.mesh is ArrayMesh or "Railway/Below" in p or "MouseClub" in p or "SmallDoor" in p: continue
		var n := str(m.name); var out := false
		for q in ["Robe_","Legs_","Boots_","Trinket_","Sleeve_"]: if n.begins_with(q) and not m.visible: out = true
		if out: continue
		var t := 0; for i in m.mesh.get_surface_count(): t += m.mesh.surface_get_array_index_len(i)/3
		var k: String = m.mesh.resource_path.get_file() if m.mesh.resource_path.begins_with("res://assets") else p.get_slice("/root/Main/",1).left(70)
		by[k] = by.get(k,0)+t; tot += t; if not m.is_visible_in_tree(): hid += t
	var ks = by.keys(); ks.sort_custom(func(a,b): return by[a]>by[b])
	print("all ",tot," hidden ",hid); for k in ks.slice(0,60): print(by[k]," ",k)
	quit()

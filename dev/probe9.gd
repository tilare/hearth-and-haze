extends SceneTree
func _initialize() -> void: run()
func box(n: Node) -> AABB:
	var b := AABB(); var first := true
	for m in ([n] if n is VisualInstance3D else []) + n.find_children("*","VisualInstance3D",true,false):
		if not (m is MeshInstance3D or m is CSGShape3D) or not m.is_visible_in_tree(): continue
		var a: AABB = m.global_transform * m.get_aabb(); b = a if first else b.merge(a); first = false
	return b
func f(v: Vector3) -> String: return "(%.2f %.2f %.2f)" % [v.x,v.y,v.z]
func run() -> void:
	print("AREA ", ClassDB.class_exists("AreaLight3D"))
	if ClassDB.class_exists("AreaLight3D"): for p in ClassDB.class_get_property_list("AreaLight3D", true): print("  ", p.name)
	var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); for i in 20: await process_frame
	var tr = main.get_node("TowerRoom")
	for p in tr.get_node("Props").get_children() + tr.get_node("Decor").get_children() + tr.get_node("FloatingCandles").get_children() + tr.get_node("Window").get_children(): var b := box(p); print(p.name, " at ", f(p.global_position), " rot %.0f" % p.global_rotation_degrees.y, " box ", f(b.position), " to ", f(b.end))
	for q in ["Shell/Inner","Shell/Outer","Shell/ArchCut","Shell/WindowCut","Roof/Inner","Structure/RingBeam","Structure/TieBeam","Structure/TieBeam2","Structure/TieBeam3","Structure/CollarBeam","BalconyFloor/Slab"]: var n = tr.get_node(q); var b2 := box(n); print(q, " ", f(n.global_position), " r ", n.get("radius"), " h ", n.get("height"), " box ", f(b2.position), f(b2.end))
	for l in main.find_children("*","Light3D",true,false): print("LIGHT ", main.get_path_to(l), " ", l.light_color.to_html(false), " e ", l.light_energy, " range ", l.get("omni_range"), " sh ", l.shadow_enabled, " vis ", l.is_visible_in_tree(), " at ", f(l.global_position))
	for s in main.find_children("*","",true,false):
		if s.get_script() and s.get_script().resource_path.ends_with("cat_spot.gd"): print("CATSPOT ", s.get_path(), f(s.global_position))
	var e: Environment = main.get_node("RoomEnvironment/WorldEnvironment").environment
	for k in ["tonemap_mode","tonemap_exposure","tonemap_white","ssao_enabled","ssao_intensity","glow_enabled","glow_intensity","glow_strength","glow_bloom","sdfgi_enabled","sdfgi_energy","adjustment_enabled","adjustment_contrast","adjustment_saturation","ambient_light_source","ambient_light_sky_contribution","volumetric_fog_enabled","volumetric_fog_density"]: print(k, " ", e.get(k))
	var la = main.get_node("RoomEnvironment/Landscape"); for q in ["Valley","TowerBase","TowerHill","Pines1","Pines2","Village","Village/Hill","Village/House"]: var n = la.get_node(q); var b3 := box(n); print(q, " ", f(n.global_position), " ", n.get("mesh"), " box ", f(b3.position), f(b3.end), " n ", n.multimesh.instance_count if n is MultiMeshInstance3D else "")
	quit()

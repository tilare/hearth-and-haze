extends SceneTree
# A quick look at single scenes in even light: studio <scene> <node or .> <out name> <yaws,comma> [pitch] [closeness] [method=value ...]
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); var w := Node3D.new(); root.add_child(w)
	var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_COLOR; e.environment.background_color = Color(.16,.15,.2); e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.environment.ambient_light_color = Color(.55,.55,.75); e.environment.ambient_light_energy = .5; e.environment.tonemap_mode = Environment.TONE_MAPPER_AGX; e.environment.ssao_enabled = true; e.environment.ssao_radius=.15; w.add_child(e)
	for q in [[Vector3(-38,38,0),Color(1,.86,.68),1.9],[Vector3(-20,-120,0),Color(.6,.7,1),.8]]:
		var l := DirectionalLight3D.new(); l.rotation_degrees = q[0]; l.light_color = q[1]; l.light_energy = q[2]; l.shadow_enabled = q[2] > 1; l.directional_shadow_max_distance = 12; w.add_child(l)
	var s: Node3D = load("res://"+a[0]).instantiate(); s.process_mode = Node.PROCESS_MODE_DISABLED; w.add_child(s); var t: Node3D = s.get_node(a[1]); t.show()
	await process_frame
	for x in a.slice(6):
		var k: PackedStringArray = x.split("="); var n: Node = s.get_node(k[0].get_slice(":",0)); n.set_indexed(k[0].get_slice(":",1), str_to_var(k[1]))
	for i in 3: await process_frame
	t.show()
	var b := AABB(); var first := true
	for m in t.find_children("*","MeshInstance3D",true,false)+([t] if t is MeshInstance3D else []):
		if m.is_visible_in_tree() and m.mesh: if m.get_aabb().size.length() > 1.5: print(m.get_path(), m.get_aabb())
		if m.is_visible_in_tree() and m.mesh and m.get_aabb().size.length() < 9: var q: AABB = m.global_transform*m.get_aabb(); b = q if first else b.merge(q); first = false
	print("BOX ", b)
	var fl := MeshInstance3D.new(); fl.mesh = PlaneMesh.new(); fl.mesh.size = Vector2(4,4); fl.position.y = b.position.y-.001; var fm := StandardMaterial3D.new(); fm.albedo_color = Color(.3,.22,.17); fl.material_override = fm; w.add_child(fl)
	var c := Camera3D.new(); w.add_child(c); c.make_current(); c.fov = 26; c.near=.01; var i := 0; var r := b.size.length()*.5; var close := float(a[5]) if a.size() > 5 else 1.0; var pitch := float(a[4]) if a.size() > 4 else 15.0
	for y in a[3].split(","):
		c.global_transform = Transform3D(Basis.from_euler(Vector3(deg_to_rad(-pitch),deg_to_rad(float(y)),0)), b.get_center()); c.global_position += c.global_basis.z*r/sin(deg_to_rad(13))*.9*close
		for k in 5: await process_frame
		root.get_texture().get_image().save_png("res://dev/s9_st_%s_%d.png" % [a[2],i]); i += 1
	quit()

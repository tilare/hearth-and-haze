extends SceneTree
# Models of the club alone in even light: bash dev/view74.sh <columns> <mesh[:yaw[:pitch[:closeness[:dance[:beat[:cup]]]]]]>... into dev/a.jpg
func _initialize() -> void:
	root.size = Vector2i(640, 640); var w := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(.12,.11,.15); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(.8,.8,.9); e.ambient_light_energy = .55; e.tonemap_mode = Environment.TONE_MAPPER_AGX; e.tonemap_exposure = 1.15; e.glow_enabled = true; e.glow_intensity = .7; e.glow_hdr_threshold = 1.1; w.environment = e; root.add_child(w)
	var cam := Camera3D.new(); cam.near = .002; cam.fov = 30; root.add_child(cam); var sun := DirectionalLight3D.new(); sun.light_energy = 1.1; sun.rotation = Vector3(-.8,.6,0); root.add_child(sun); cam.make_current()
	RenderingServer.global_shader_parameter_set(&"club_beat", Vector4(3.2,.7,.8,1)); await process_frame; var i := 0
	for a in OS.get_cmdline_user_args():
		var q := a.split(":"); var m := MeshInstance3D.new(); m.mesh = load("res://assets/models/wizard_props/%s.res" % q[0]); root.add_child(m); var b := m.get_aabb(); var yaw := float(q[1]) if q.size() > 1 and q[1] else 25.0; var pitch := float(q[2]) if q.size() > 2 and q[2] else 15.0; var close := float(q[3]) if q.size() > 3 and q[3] else 1.0
		if q.size() > 4: m.set_instance_shader_parameter("dance", float(q[4])); RenderingServer.global_shader_parameter_set(&"club_beat", Vector4(float(q[5]) if q.size() > 5 else 3.2,.7,.8,1))
		if q.size() > 6: var cu := MeshInstance3D.new(); cu.mesh = load("res://assets/models/wizard_props/mousecup_%s.res" % q[6]); m.add_child(cu); for x in [m, cu]: x.set_instance_shader_parameter("dance", float(q[4])); x.set_instance_shader_parameter("holding", 1.0)
		m.set_instance_shader_parameter("walked", 1.2)
		cam.position = b.get_center() + Basis.from_euler(Vector3(deg_to_rad(-pitch), deg_to_rad(yaw), 0)).z * b.size.length() * 2.0 * close; cam.look_at(b.get_center()); for k in 5: await process_frame
		root.get_texture().get_image().save_png("res://dev/isolated/v74_%02d.png" % i); m.queue_free(); i += 1; var t := 0; for s in m.mesh.get_surface_count(): t += m.mesh.surface_get_array_index_len(s)/3
		print(q[0], " ", t, " ", b.size)
	quit()

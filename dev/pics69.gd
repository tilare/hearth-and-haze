extends SceneTree
# Photographs things without a background for the Grimoire: pics69 <names>, or all. Raw pictures go to dev/isolated/pics69/;
# dev/pics69.py trims them, paints what is no object, and puts them into grimoire/pictures/. Run both with dev/pics69.sh
# name: [scene, nodes shown (comma), yaw, pitch, nodes hidden (comma), setup]
const T := {
	"pipe": ["items/long_pipe.tscn", ".", 60, 14, "Hand", ""], "joint": ["items/joint.tscn", ".", 62, 28, "Hand", "joint"],
	"plain_puff": ["smoke/shapes/puff.tscn", ".", 20, 5, "", "smoke:c9a6c8"], "ring": ["smoke/shapes/ring.tscn", ".", 28, 8, "", "smoke:9fb6d8"], "leapfrog": ["smoke/shapes/leapfrog.tscn", ".", 48, 10, "", "smoke:d9a58e"],
	"ship": ["smoke/shapes/ship.tscn", ".", 68, 8, "", "smoke:93b4c8"], "jellyfish": ["smoke/shapes/jellyfish.tscn", ".", 20, 4, "", "smoke:c39ad6"], "dragon": ["smoke/shapes/dragon.tscn", ".", 140, 18, "", "smoke:d99a72"],
	"cat_petted": ["props/cat.tscn", "Visual", 25, 14, "", ""], "toad": ["props/toad.tscn", "Visual", 20, 10, "", ""], "skull": ["props/skull.tscn", "Visual/Head", -20, 8, "", ""], "ravens_post": ["props/raven_perch.tscn", "Raven/Model", 35, 8, "", ""],
	"egg": ["props/mysterious_egg.tscn", "Visual", 20, 22, "", ""], "first_fish": ["fishing/models/goldfish.tscn", ".", 60, 5, "", ""], "saw_dragon": ["climate/passers_by.tscn", "Dragon", 205, 38, "", ""], "saw_witch": ["climate/passers_by.tscn", "Witch", 250, 5, "", ""],
	"small_door": ["props/small_door.tscn", "Visual/SmallWizard", 15, 5, "", ""],
	"beer": ["items/tankard.tscn", ".", 40, 24, "Hand", "beer"], "tea": ["items/teacup.tscn", ".", 35, 28, "Hand", "tea"], "moon_caps": ["props/apothecary_table.tscn", "Visual/MoonCaps", 15, 20, "", ""], "star_tincture": ["props/star_tincture.tscn", ".", 10, 8, "", ""],
	"prism_tabs": ["props/apothecary_table.tscn", "Visual/TabTin", 25, 35, "", ""], "toad_venom": ["props/apothecary_table.tscn", "Visual/VenomVial", 20, 10, "", ""], "sobered": ["props/brass_bell.tscn", "Visual", 30, 5, "", ""],
	"orb": ["props/orb_alcove.tscn", "Visual/Part,Visual/Orb", 0, 6, "", ""], "in_bloom": ["props/moody_plant.tscn", "Visual", 20, 14, "", "bloom"],
	"watcher": ["stars/watcher.tscn", ".", 12, 6, "", "", 7.2, 5.6],
	"hot_tub": ["props/hot_tub.tscn", "Visual/Tub,Visual/Stove,Visual/Things,Visual/Water,Visual/Duck", 30, 24, "", ""], "tub_plain": ["props/hot_tub.tscn", "Visual/Tub,Visual/Water", 30, 16, "", ""],
	"first_boot": ["fishing/models/left_boot.tscn", ".", 60, 10, "", ""], "keepsake": ["fishing/models/bottled_message.tscn", ".", 30, 8, "", ""], "rod": ["fishing/models/tiny_rod.tscn", ".", 30, 8, "", ""], "bottle_ship": ["props/bottle_ship.tscn", "Visual", 12, 10, "Visual/Whale,Visual/Island", ""],
	"jar_universe": ["props/jar_universe.tscn", "Visual/Jar", 0, 8, "", ""], "little_land": ["props/little_land.tscn", "Visual", 20, 16, "", ""], "mandrake": ["props/specimens.tscn", "Visual/Jars/MandrakeJar/Awake", 10, 5, "", ""], "storm_fed": ["props/bottled_storm.tscn", "Visual", 0, 6, "", "storm"],
	"train_called": ["props/railway.tscn", "@train", 140, 16, "", ""], "dressed": ["props/wardrobe.tscn", "Visual", 22, 6, "", "wardrobe"], "mirror_frame": ["props/mirror.tscn", "Visual/Frame,Visual/HatAndCloak", 12, 4, "", ""], "polite_glass": ["props/hourglass.tscn", "Visual", 20, 10, "Visual/Foot,Visual/SandGlow,Visual/Sparkle", ""],
	"lullaby": ["props/fireplace.tscn", "Visual", 18, 8, "", "hearth", 0, 1.62], "raven2": ["props/raven_perch.tscn", "Raven/Model", -50, 4, "", "caw"], "toad2": ["props/toad.tscn", "Visual/Torso,Visual/Head", -25, 12, "", ""], "unfinished_nap": ["props/hammock.tscn", "Visual", 30, 14, "", ""],
	"crystals": ["props/crystals.tscn", "Visual", 12, 14, "", ""], "records": ["props/record_player.tscn", "Visual", 25, 12, "", "records"], "moving_pictures": ["props/magic_lantern.tscn", "Visual/Model,Visual/Panes,Visual/Lens", 40, 5, "", "", 0, .62],
	"bliss_bombs": ["items/bliss_glass.tscn", ".", 28, 14, "", "bliss"],
	"squeakeasy": ["", "@mouse_dj", 24, 6, "", ""],
	"danced": ["", "@dance", 200, 4, "", ""], "other": ["", "@bust", 192, 4, "", ""], "note_a": ["", "@note_pair", 12, 0, "", ""], "note_b": ["", "@note_eighth", 12, 0, "", ""], "note_c": ["", "@note_clef", 12, 0, "", ""], "lute": ["items/lute.tscn", ".", 25, 5, "Hand", ""],
}
func meshes(t: Node) -> Array: return t.find_children("*", "MeshInstance3D", true, false) + ([t] if t is MeshInstance3D else [])
func _initialize() -> void:
	var names := OS.get_cmdline_user_args(); var out := "res://dev/isolated/pics69"; DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	await process_frame
	for name in (Array(names) if names.size() else T.keys()):
		var q: Array = T[name]; var vp := SubViewport.new(); vp.size = Vector2i(1400, 1400); vp.transparent_bg = true; vp.own_world_3d = true; vp.msaa_3d = Viewport.MSAA_4X; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; root.add_child(vp)
		var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_CLEAR_COLOR; e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.environment.ambient_light_color = Color(.8, .74, .78); e.environment.ambient_light_energy = .8; e.environment.tonemap_mode = Environment.TONE_MAPPER_AGX; vp.add_child(e)
		var yaw := float(q[2])
		for l in [[Vector3(-38, yaw+38, 0), Color(1, .88, .7), 2.2], [Vector3(-15, yaw-70, 0), Color(.7, .75, 1), .9]]:
			var d := DirectionalLight3D.new(); d.rotation_degrees = l[0]; d.light_color = l[1]; d.light_energy = l[2]; d.shadow_enabled = l[2] > 1; d.directional_shadow_max_distance = 30 if name == "watcher" else 14; vp.add_child(d)
		var s: Node3D; var shown: Array = []
		if q[1].begins_with("@note"): s = MeshInstance3D.new(); s.mesh = load("res://assets/models/wizard_props/%s.res" % q[1].substr(1)); var m := StandardMaterial3D.new(); m.albedo_color = Color("7b3a6e"); m.roughness = .5; s.material_override = m; vp.add_child(s); shown = [s]
		elif q[1].begins_with("@mouse"): s = MeshInstance3D.new(); s.mesh = load("res://assets/models/wizard_props/%s.res" % q[1].substr(1)); s.set_instance_shader_parameter("dance", 6.0); RenderingServer.global_shader_parameter_set(&"club_beat", Vector4(3.2,.7,.8,1)); vp.add_child(s); shown = [s]
		elif q[1] in ["@dance", "@bust"]:
			s = load("res://player/wizard/wizard_figure.tscn").instantiate(); vp.add_child(s); var mo = load("res://player/wizard/wizard_motion.gd").new(); mo.figure = s; vp.add_child(mo); mo.restless = false; mo.set_process(false); var now := [4.0]; mo.music = func(): return Vector2(now[0], 1.7)
			if q[1] == "@dance": mo.dance = StringName(OS.get_environment("DANCE") if OS.get_environment("DANCE") else "fever")
			for k in 186: now[0] += .031; mo.advance(1.0/60.0)
			shown = [s]
		else:
			s = load("res://" + q[0]).instantiate(); s.process_mode = 4 if not q[5] in ["bloom", "hearth", "storm"] else 0; vp.add_child(s)
			for i in 3: await process_frame
			s.process_mode = Node.PROCESS_MODE_DISABLED
			if q[1] == "@train":
				var cars = s.find_children("*", "RailCar", true, false); print("cars ", cars); shown = cars.slice(0, 3); var x := 0.0
				for c in shown: c.global_transform = Transform3D(Basis.IDENTITY.scaled(Vector3.ONE), Vector3(0, 0, x)); x += .2
			else: shown = Array(q[1].split(",")).map(func(p): return s if p == "." else s.get_node(p))
		await setup(name, s, str(q[5])); var hidden: Array = Array(q[4].split(",", false)).map(func(p): return s.get_node_or_null(p))
		for n in s.find_children("*", "Node3D", true, false):
			if not shown.any(func(t): return n == t or n.is_ancestor_of(t) or t.is_ancestor_of(n)): n.hide()
			elif not n is MeshInstance3D and (n is GPUParticles3D or n is Label3D and not n.is_visible_in_tree()): n.hide()
		for n in hidden: if n: n.hide()
		for t in shown: var up: Node = t; while up != vp: up.show(); up = up.get_parent()
		for n in s.find_children("*TripHum*", "", true, false) + s.find_children("Own", "", true, false): n.hide()
		var b := AABB(); var first := true
		for t in shown: for m in meshes(t): if m.is_visible_in_tree() and m.mesh and m.name != "Drink": m.layers = 1; var g: AABB = m.global_transform * m.mesh.get_aabb(); b = g if first else b.merge(g); first = false
		if q.size() > 6: b = AABB(b.position + Vector3(0, q[6], 0), Vector3(b.size.x, q[7], b.size.z))
		var c := Camera3D.new(); vp.add_child(c); c.make_current(); c.fov = 22; c.near = .01; c.far = 500; var r := b.size.length() * .5
		c.global_transform = Transform3D(Basis.from_euler(Vector3(deg_to_rad(-float(q[3])), deg_to_rad(yaw), 0)), b.get_center()); c.global_position += c.global_basis.z * r / sin(deg_to_rad(11)) * 1.05
		for k in 8: await process_frame
		vp.get_texture().get_image().save_png(out.path_join(name + ".png")); print("%-16s %s" % [name, b.size]); vp.queue_free(); await process_frame
	quit()
func setup(name: String, s: Node, what: String) -> void:
	var kind := what.get_slice(":", 0)
	if kind == "smoke":
		for m in meshes(s):
			if m.material_override or m.get_active_material(0):
				var k = (m.material_override if m.material_override else m.get_active_material(0)).duplicate(); m.material_override = k
				for p in [["form", 1.0], ["dissolve", 0.0], ["age", 3.0], ["thickness", 190.0], ["tint", Color(what.get_slice(":", 1))]]: k.set_shader_parameter(p[0], p[1])
	if name == "tea": s.fill = .9
	if name == "leapfrog": for m in meshes(s): if m.material_override: m.material_override.set_shader_parameter("hoop_a", Vector2(-.13, .68)); m.material_override.set_shader_parameter("hoop_b", Vector2(.13, 1.3))
	if kind == "bliss":
		s.shape = &"star"; s.mixed = 1.0; s.fizz = .9; s._liquid.set_shader_parameter("dyed", 1.0); s._liquid.set_shader_parameter("fizz", .9)
		for t in [["heart", Vector3(-.052,.012,.030), Vector3(-72,10,0)], ["star", Vector3(.052,.014,.036), Vector3(-66,-15,0)], ["cat", Vector3(.004,.012,.062), Vector3(-70,20,0)]]:
			var m := MeshInstance3D.new(); m.mesh = load("res://assets/models/wizard_props/bliss_%s.res" % t[0]); m.position = t[1]; m.rotation_degrees = t[2]; m.scale = Vector3.ONE * 1.0; s.add_child(m)
	if kind == "beer": s.fill = 1.0; s.set("foam", 1.0)
	if kind == "bloom": s.process_mode = 0; s.growth = 1.0; s._bloomed = true; s.set("moisture", 1.0); s.set("water", .8); s.set("mood", 1.0)
	if kind == "caw": s.get_node("Raven/Model/Head/LowerBeak").rotation.x += .45; s.get_node("Raven/Model/Head").rotation.x -= .15
	if kind == "hearth" or kind == "bloom" or kind == "storm": s.process_mode = 0; for i in 60: await process_frame
	if kind != "": s.process_mode = 4

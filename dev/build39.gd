extends "build31.gd"
# The hot tub, the portal the line goes into, their words, and the plants of Wisecaps where nothing else stands.
func _initialize() -> void:
	for f in DirAccess.get_files_at("res://materials"):
		if f.ends_with(".tres"): M[f.get_basename()] = load("res://materials/" + f)
	rng.seed = 39; run39()
func run39() -> void:
	for step in ["tub39","portal39","words39","dump39","fungi39"]:
		if step in OS.get_cmdline_user_args(): await call(step)
	print("BUILD39 DONE"); quit()
func disc39(r: float, rings: int, seg: int) -> ArrayMesh:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); st.set_normal(V(0,1,0)); st.add_vertex(V(0,0,0))
	for i in range(1,rings+1):
		for j in seg: var g := TAU*j/seg; st.set_normal(V(0,1,0)); st.add_vertex(V(cos(g),0,sin(g))*r*i/rings)
	for j in seg: st.add_index(0); st.add_index(1+j); st.add_index(1+(j+1)%seg)
	for i in range(1,rings):
		for j in seg:
			var a := 1+(i-1)*seg+j; var b := 1+(i-1)*seg+(j+1)%seg; var c := a+seg; var d := b+seg
			for q in [a,c,b,b,c,d]: st.add_index(q)
	return st.commit()
func body39(root: Node, name: String, list: Array) -> StaticBody3D:
	var b := StaticBody3D.new(); add(root, b, name); b.collision_mask = 0
	for q in list:
		var c := CollisionShape3D.new()
		if q[0] is Vector3: var x := BoxShape3D.new(); x.size = q[0]; c.shape = x
		else: var y := CylinderShape3D.new(); y.radius = q[0].x; y.height = q[0].y; c.shape = y
		add(b, c, "Shape", q[1])
	return b
func round_area(a: Area3D, r: float, h: float, at: Vector3) -> void:
	var s: CollisionShape3D = a.get_node("Shape"); var y := CylinderShape3D.new(); y.radius = r; y.height = h; s.shape = y; s.position = at
func holder39(p: Node, name: String, at := Vector3.ZERO) -> MeshInstance3D: var n := MeshInstance3D.new(); add(p, n, name, at); return n
func tub39() -> void:
	var a := start("HotTub", "props/hot_tub.gd"); var root: Node = a[0]; var v: Node = a[1]; var Y := .80
	holder39(v, "Tub"); var stove := holder39(v, "Stove", V(-1.57,0,0)); holder39(v, "Things"); var be := holder39(v, "Bench", V(-1.355,0,1.72)); be.rotation.y = deg_to_rad(133.8)
	var e := holder39(stove, "Ember"); uniq(e); e.material_override = M["ember"].duplicate(); e.material_override.resource_local_to_scene = true; e.cast_shadow = 0
	var w := holder39(v, "Water", V(0,Y,0)); uniq(w); w.mesh = disc39(1.185, 30, 72); w.material_override = shaded("props/tub_water.gdshader", {}); w.cast_shadow = 0; w.gi_mode = 0
	var d: Node3D = uniq(add(v, Node3D.new(), "Duck", V(.38,Y,-.12))); holder39(d, "Model")
	var o := OmniLight3D.new(); o.set_script(script_of("room/flicker_light.gd")); o.light_color = Color("ff8a3c"); o.light_energy = 1.3; o.omni_range = 3.2; o.set("amount", .16); uniq(add(v, o, "StoveLight", V(-1.55,.40,.42)))
	uniq(light39(v, "WaterLight", V(-.15,.98,0), "ffb676", 1.0, 3.0, false))
	var steam := parts(v, "Steam", V(0,Y+.10,0), {amount=64, life=4.2, radius=.62, v=[.05,.16], spread=18.0, gravity=V(.03,.055,-.01), size=.5, smin=.45, smax=1.0, turb=.22, curve=[[0,.35],[.4,.85],[1,1.25]], colors=[Color(1,1,1,0),Color(1,1,1,.56),Color(1,1,1,0)]})
	var q := QuadMesh.new(); q.size = Vector2(1,1); steam.draw_pass_1 = q; steam.material_override = shaded("props/tub_steam.gdshader", {}); steam.process_material.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_RING; var pm: ParticleProcessMaterial = steam.process_material; pm.emission_ring_axis = V(0,1,0); pm.emission_ring_radius = 1.02; pm.emission_ring_inner_radius = 0.0; pm.emission_ring_height = .05
	parts(v, "ChimneySmoke", V(-1.64,2.40,0), {amount=22, life=4.0, radius=.04, v=[.16,.30], spread=12.0, gravity=V(.05,.10,-.02), size=.07, glow=false, alpha=true, turb=.35, curve=[[0,.5],[.5,1.4],[1,2.4]], colors=[Color(.62,.60,.64,.30),Color(.62,.60,.66,0)]})
	parts(v, "Spray", V(0,Y,0), {amount=60, life=.8, once=true, explode=.92, radius=.18, v=[1.0,2.6], spread=48.0, gravity=V(0,-7.5,0), size=.020, glow=false, alpha=true, curve=[[0,1],[1,.4]], colors=[Color(.80,.92,.95,.75),Color(.80,.92,.95,0)]})
	for n in ["Steam","ChimneySmoke","Spray"]: v.get_node(n).visibility_aabb = AABB(V(-2.5,-1.5,-2.5),V(5,6,5))
	# hollow: staves in a ring around a floor, and steps that are walked up (groups of player.gd)
	var ring := [[Vector2(1.18,.18),V(0,.09,0)],[Vector2(.25,2.3),V(-1.57,1.15,0)],[V(.34,.58,.34),V(1.64,.29,.62)]]; body39(root, "Body", ring)
	for g in [["Rim",range(24).filter(func(i): return i not in [0,1,23])],["Entry",[23,0,1]]]:
		var b := body39(root, g[0], g[1].map(func(i): return [V(.34,.95,.13),V(sin(TAU*i/24)*1.185,.475,cos(TAU*i/24)*1.185)])); b.add_to_group("steps", true)
		for k in g[1].size(): b.get_child(k).rotation.y = TAU*g[1][k]/24
		if g[0] == "Entry": b.add_to_group("way_out", true)
	body39(root, "Steps", [[V(.86,.2275,.27),V(0,.114,1.77)],[V(.80,.4475,.25),V(0,.224,1.55)],[V(.74,.6675,.27),V(0,.334,1.37)]]).add_to_group("steps", true)
	var bb := body39(root, "BenchBody", [[V(1.10,.46,.40),V(0,.23,0)]]); bb.position = V(-1.355,0,1.72); bb.rotation.y = deg_to_rad(133.8)
	# where one can sit: three pillows, a towel on the edge, the bench
	var ws := Node3D.new(); add(root, ws, "WaterSeats"); var k := 0
	for w9 in [V(-.65,0,.76),V(-.55,0,-.83),V(.95,0,.30)]:
		k += 1; var n: Vector3 = w9.normalized(); var look := rad_to_deg(atan2(n.x,n.z)); place39(ws, "Seat%d" % k, "tub_seat_%d" % k, "Sit in the water", V(.46,.30,.44), n*1.12+V(0,.99,0), look, n*.76+V(0,1.27,0), look, n*.42+V(0,.18,0), -4)
	var e2: Vector3 = V(.45,0,-.89).normalized(); var l2 := rad_to_deg(atan2(e2.x,e2.z)); place39(root, "EdgeSeat", "tub_edge", "Sit on the edge", V(.46,.26,.40), e2*1.17+V(0,1.0,0), l2, e2*1.12+V(0,1.68,0), l2, e2*.50+V(0,.18,0), -8)
	var fw := V(.72,0,-.69); place39(root, "BenchSeat", "terrace_bench", "Sit on the bench", V(1.2,.50,.50), V(-1.355,.32,1.72), 133.8, V(-1.355,1.17,1.72)+fw*.05, rad_to_deg(atan2(-fw.x,-fw.z)), V(-1.355,.02,1.72)+fw*.55, -5)
	area(root, "StoveUse", "tub_stove", "Put out the tub's stove", V(.60,.80,.62), V(-1.57,.40,.02)).reach = 2.6
	area(root, "DuckUse", "tub_duck", "Squeeze the duck", V(.20,.30,.20), V(.38,Y,-.12)).reach = 2.4
	root.get_node("DuckUse/Shape").position = V(0,.10,0)
	sound(root, "Bubbles", "effects/tub_bubbles", "Outside", V(0,Y,0), -50.0, 1.3); root.get_node("Bubbles").autoplay = true; root.get_node("Bubbles").max_distance = 9.0; root.get_node("Bubbles").max_db = -10.0
	for s in [["SplashSound","tub_splash",-9.0],["WadeSound","tub_wade",-11.0],["Squeak","duck_squeak",-12.0],["LightSound","stove_light",-10.0],["SnuffSound","fire_snuff",-15.0]]: sound(root, s[0], "effects/"+s[1], "Effects", V(-1.57,.4,0) if "ff" in s[0] or "Light" in s[0] else V(0,Y,0), s[2]); root.get_node(s[0]).max_db = -4.0
	save(root, "props/hot_tub.tscn")
func place39(p: Node, name: String, id: String, prompt: String, size: Vector3, at: Vector3, turn: float, eye: Vector3, look: float, exit: Vector3, pitch: float) -> void:
	var s := Node3D.new(); s.set_script(script_of("interaction/seat.gd")); add(p, s, name); var i := area(s, "Use", id, prompt, size, at); i.reach = 2.6; i.get_node("Shape").rotation.y = deg_to_rad(turn)
	s.set("eye", add(s, Marker3D.new(), "Eye", eye, V(0,look,0))); s.set("exit", add(s, Marker3D.new(), "Exit", exit)); s.set("interactable", i); s.set("yaw_limit", PI); s.set("rest_pitch", deg_to_rad(pitch))
func portal39() -> void:
	var root := edit("props/fishing_spot.tscn")
	if root.has_node("Portal"): var old := root.get_node("Portal"); root.remove_child(old); old.free()
	var p := Node3D.new(); p.set_script(script_of("fishing/portal.gd")); uniq(add(root, p, "Portal"))
	var s := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2.ONE*2*1.25*1.35; s.mesh = q; s.material_override = shaded("fishing/portal.gdshader", {}); s.cast_shadow = 0; s.gi_mode = 0; uniq(add(p, s, "Surface"))
	uniq(light39(p, "PortalLight", V(0,.2,1.0), "5fe0d6", 0.0, 7.0, false))
	parts(p, "Spill", V(0,-1.16,0), {amount=34, life=1.5, radius=.1, v=[.0,.15], spread=60.0, gravity=V(0,-3.2,0), size=.017, glow=false, alpha=true, curve=[[0,1],[1,.5]], colors=[Color(.62,.98,.94,.85),Color(.45,.85,.9,0)]})
	var pm: ParticleProcessMaterial = p.get_node("Spill").process_material; pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX; pm.emission_box_extents = V(.42,.05,.02)
	parts(p, "Splash", V(0,0,.05), {amount=70, life=.9, once=true, explode=.95, radius=.12, dir=V(0,.35,1), v=[.8,2.6], spread=50.0, gravity=V(0,-5.5,0), size=.026, glow=false, alpha=true, curve=[[0,1],[1,.3]], colors=[Color(.75,1,.97,.9),Color(.5,.9,.95,0)]})
	for n in ["Spill","Splash"]: p.get_node(n).visibility_aabb = AABB(V(-3,-5,-3),V(6,8,6))
	sound(p, "Hum", "effects/portal_hum", "Effects", V(0,0,0), -55.0, 5.0)
	for k in [["OpenSound","portal_open",-6.0],["CloseSound","portal_close",-9.0],["SplashSound","portal_splash",-7.0]]: sound(p, k[0], "effects/"+k[1], "Effects", V(0,0,0), k[2], 6.0)
	for n in p.get_children():
		if n is AudioStreamPlayer3D: n.max_db = -4.0; uniq(n); n.owner = root
		if n is GeometryInstance3D: n.layers = 4
	save(root, "props/fishing_spot.tscn")
func words39() -> void:
	entry_8("water_portal", 5, 45, "A Hole with Water in It", "The rod by the railing does not need a river. Swing back, let go, and stand clear of the air.", "The Wizard cast a line at nothing, and the nothing opened. Behind it everything is water, including the weather. This explains the boots.", "portal_opened")
	entry_8("hot_tub", 5, 46, "Wizard Soup", "Follow the balcony west until the roof gives up. Something round is steaming there.", "The Wizard sat in hot water of their own free will and stayed there. They kept the hat on. The duck kept its hat on as well, and neither of them mentioned it.", "tub_soaked")
	entry_8("tub_splash", 5, 47, "The Other Way In", "The tub has steps. They are a suggestion.", "The Wizard entered the bath from above. Some of the water has since been reported in the valley, moving downward with great purpose.", "tub_splash")
	say8("skull", [["tub_soaked","Bone does not wrinkle in water. I have been told it is one of my better sides."],["tub_splash","I heard that from here. I do not have ears."],["portal_opened","That is a hole. In the air. And you put string in it."],["duck_squeezed","Do that again. Slower."]])
	say8("toad", [["tub_soaked","Warm, round, bubbling. I have been in a few of those. They were adding carrots."],["tub_splash","Knees together next time. I say this as a professional."],["portal_opened","All water, no shore. Lovely to visit. Nowhere to sit."],["duck_squeezed","We do not speak, that duck and I."]])
	say8("raven", [["portal_opened","New hole. I flew around it. It has no back."],["tub_soaked","You boil yourself. For fun. And I eat bins, and that is strange."],["duck_squeezed","That is not a real bird. I checked. With my beak."]])
	say8("reflection", [["tub_soaked","You are clean. I had to look twice, and I am you."],["portal_opened","Another hole in the air. I live in one. Knock first."],["tub_splash","Graceful. From this side it looked like laundry falling down the stairs."],["insult","You have been in hot water all your life, and only now you sit down in it."]])
func light39(p: Node, name: String, at: Vector3, color: String, energy: float, reach: float, shadow: bool) -> OmniLight3D:
	var o := OmniLight3D.new(); o.light_color = Color(color); o.light_energy = energy; o.omni_range = reach; o.shadow_enabled = shadow; add(p, o, name, at); return o

func kind39(n: Node) -> String:
	var f: String = n.get_script().resource_path.get_file() if n.get_script() else ""
	return {"lean_in.gd":"lean","seat.gd":"seat","interactable.gd":"use","cat_spot.gd":"cat"}.get(f,"")
## Every solid thing in the room as triangles in the space of the world, for fungi39.py.
func hull39(s: Shape3D) -> PackedVector3Array:
	var mesh: Mesh = null
	if s is ConcavePolygonShape3D: return s.get_faces()
	if s is BoxShape3D: mesh = BoxMesh.new(); mesh.size = s.size
	elif s is CylinderShape3D: mesh = CylinderMesh.new(); mesh.top_radius = s.radius; mesh.bottom_radius = s.radius; mesh.height = s.height
	elif s is SphereShape3D: mesh = SphereMesh.new(); mesh.radius = s.radius; mesh.height = s.radius*2
	elif s is CapsuleShape3D: mesh = CapsuleMesh.new(); mesh.radius = s.radius; mesh.height = s.height
	elif s is ConvexPolygonShape3D: mesh = s.get_debug_mesh(); print("CONVEX, only its lines")
	return mesh.get_faces() if mesh else PackedVector3Array()
func dump39() -> void:
	var m: Node = load("res://main.tscn").instantiate(); root.add_child(m); for i in 40: await process_frame
	var out := FileAccess.open("res://dev/isolated/room39.bin", FileAccess.WRITE); var names := []; var count := 0
	for n in m.get_node("TowerRoom").find_children("*","VisualInstance3D",true,false):
		var mesh: Mesh = null; var t: Transform3D
		if n is MeshInstance3D: mesh = n.mesh
		elif n is CSGShape3D and n.is_root_shape() and str(n.name) != "Floor": mesh = n.get_meshes()[1]
		elif n is MultiMeshInstance3D: continue
		if not mesh: continue
		t = n.global_transform; if t.origin.z < -7: continue
		if absf(t.basis.determinant()) < 1e-9:
			# things not found yet are shrunk to nothing or hidden: show them at full size
			t.basis = Basis()
		var pts := PackedVector3Array()
		for i in mesh.get_surface_count():
			if mesh is ArrayMesh and mesh.surface_get_primitive_type(i) != Mesh.PRIMITIVE_TRIANGLES: continue
			var a := mesh.surface_get_arrays(i); var ps: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			if a[Mesh.ARRAY_INDEX]: for k in a[Mesh.ARRAY_INDEX]: pts.append(t*ps[k])
			else: for k in ps: pts.append(t*k)
		names.append([str(m.get_path_to(n)), pts.size()]); count += pts.size(); out.store_buffer(pts.to_byte_array())
	# what one bumps into is coarser than what one sees
	for c in m.get_node("TowerRoom").find_children("*","CollisionShape3D",true,false):
		var b: Node = c.get_parent(); var where := str(m.get_path_to(b))
		if not b is StaticBody3D or not b.collision_layer & 1 or not c.shape or "Floor" in where or "ApothecaryTable" in where or "Lute" in where: continue
		var pts := PackedVector3Array(); for k in hull39(c.shape): pts.append(c.global_transform*k)
		names.append(["BODY:"+where, pts.size()]); count += pts.size(); out.store_buffer(pts.to_byte_array())
	var views := []
	for n in m.find_children("*","Node3D",true,false):
		var w := kind39(n)
		if w in ["lean","seat","use"]:
			var g: Transform3D = (n.eye.global_transform if w == "seat" else n.global_transform); var p: Vector3 = n.get_child(0).global_position if w == "use" and n.get_child_count() else g.origin
			views.append([w, str(m.get_path_to(n)), p.x,p.y,p.z, -g.basis.z.x,-g.basis.z.y,-g.basis.z.z] + ([n.exit.global_position.x, n.exit.global_position.z] if w == "seat" else []))
		elif w == "cat": views.append(["cat", str(n.name), n.global_position.x,n.global_position.y,n.global_position.z,0,0,0])
	var sd: Node3D = m.get_node("TowerRoom/Props/SmallDoor"); var f := sd.global_transform; views.append(["door","SmallDoor",f.origin.x,f.origin.y,f.origin.z,f.basis.z.x,f.basis.z.y,f.basis.z.z])
	FileAccess.open("res://dev/isolated/room39.json", FileAccess.WRITE).store_string(JSON.stringify([names, views])); print("DUMP ", names.size(), " meshes ", count/3, " triangles")
## Puts mushrooms and ferns where fungi39.py found room for them, and vines on the beams (not where the sheet of the
## magic lantern hangs or its lamp stands). Beams lie along their own Z; the vines are made for one meter of it.
func fungi39() -> void:
	var r := edit("trips/trip_room.tscn"); var fs: Node = r.get_node("Fungi"); var vs: Node = r.get_node("Vines")
	for c in fs.get_children() + vs.get_children(): c.get_parent().remove_child(c); c.free()
	var spots: Array = JSON.parse_string(FileAccess.get_file_as_string("res://dev/fungi39.json"))
	for s in spots:
		var fern: bool = "fern" in s.mesh; var n := Node3D.new(); add(fs, n, "Fern" if fern else "Fungus", V(s.x,s.y,s.z)); n.basis = Basis.from_euler(V(s.rx,s.ry,s.rz)); if fern: n.add_to_group("grove_fern", true)
		var g := MeshInstance3D.new(); g.mesh = load("res://assets/models/wizard_props/grove_%s.res" % s.mesh); add(n, g, "Model"); g.scale = V(s.h,s.h,s.h); g.cast_shadow = 0
		g.material_override = load("res://materials/grove%s.tres" % ("_leaf" if fern else {"honey":"","violet":"_violet","pale":"_pale"}[s.mesh.get_slice("_",1)]))
	var beams := []; var dice := RandomNumberGenerator.new(); dice.seed = 39
	for k in 12: var a := TAU*(k+1)/12.0; beams.append([V(5.196681*sin(a),4.2,-5.196681*cos(a)), -a, [-.66,.62], .132]) # the ring
	for z in [-1.7,1.7]: beams.append([V(0,4.35,z), PI/2, [-3.9,-2.8,-1.75,-.7,.55,1.7,2.75,3.8], .1325])
	var i := 0
	for b in beams: for along in b[2]:
		i += 1; var n := Node3D.new(); n.basis = Basis(Vector3.UP, b[1]); var at: Vector3 = b[0] + n.basis*V(0,b[3]-.008,along+dice.randf_range(-.12,.12))
		if i % 4 == 0 or (absf(at.z+1.7) < .1 and at.x > 1.3) or (absf(at.z-1.7) < .1 and absf(at.x-1.95) < .9): n.free(); continue
		add(vs, n, "Vine", at); var g := MeshInstance3D.new(); g.mesh = load("res://assets/models/wizard_props/grove_vine_%d.res" % (i%2)); add(n, g, "Model"); g.cast_shadow = 0; g.material_override = load("res://materials/grove_vine.tres"); if i % 3 == 0: g.rotation.y = PI
	print("VINES ", vs.get_child_count()); save(r, "trips/trip_room.tscn")

extends "build2.gd"
# Stage 3: smoke meshes and shapes, held items, table, pipe stand, bell, book, HUD, pause menu, player.
const Q := "res://assets/models/quaternius_fantasy_props/"
var SM := {}

func _initialize() -> void:
	for f in DirAccess.get_files_at("res://materials"):
		if f.ends_with(".tres"):
			M[f.get_basename()] = load("res://materials/" + f)
	mat("skin", "d79a78"); mat("beer", "d98a1f", 0.3, 0.0, "d98a1f", 0.12); mat("ash", "8f8a90"); mat("foam", "f4ead2")
	smoke_meshes(); smoke_shapes(); weeds(); new_records(); items(); p_table(); p_pipe_stand(); p_bell(); p_book(); ui3(); player3(); world3()
	print("BUILD3 DONE")
	quit()

# ---------- mesh toolkit
class Sculpt:
	var st := SurfaceTool.new()
	var group := 0
	func _init() -> void:
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
	func tri(a: Array, b: Array, c: Array) -> void:
		for p in [a, b, c]:
			st.set_smooth_group(group)
			st.set_color(p[1])
			st.add_vertex(p[0])
	## f(u, v) returns [position, color]; center(u, v) is the inside of a closed shape.
	func grid(nu: int, nv: int, f: Callable, center: Callable) -> void:
		for i in nu:
			for j in nv:
				var u0 := float(i)/nu; var u1 := float(i+1)/nu; var v0 := float(j)/nv; var v1 := float(j+1)/nv
				var a: Array = f.call(u0,v0); var b: Array = f.call(u1,v0); var c: Array = f.call(u1,v1); var d: Array = f.call(u0,v1)
				var n: Vector3 = (c[0]-a[0]).cross(d[0]-b[0])
				var out: Vector3 = (a[0]+b[0]+c[0]+d[0])*.25 - center.call((u0+u1)/2,(v0+v1)/2)
				if n.dot(out) > 0:
					tri(a,c,b); tri(a,d,c)
				else:
					tri(a,b,c); tri(a,c,d)
	## A thin surface seen from both sides.
	func sheet(nu: int, nv: int, f: Callable) -> void:
		for side in 2:
			group += 1
			for i in nu:
				for j in nv:
					var u0 := float(i)/nu; var u1 := float(i+1)/nu; var v0 := float(j)/nv; var v1 := float(j+1)/nv
					var a: Array = f.call(u0,v0); var b: Array = f.call(u1,v0); var c: Array = f.call(u1,v1); var d: Array = f.call(u0,v1)
					if side == 0:
						tri(a,b,c); tri(a,c,d)
					else:
						tri(a,c,b); tri(a,d,c)
		group += 1
	func ellipsoid(c: Vector3, r: Vector3, col := Color(0,0,0)) -> void:
		grid(14, 9, func(u,v): return [c + Vector3(cos(u*TAU)*sin(v*PI)*r.x, cos(v*PI)*r.y, sin(u*TAU)*sin(v*PI)*r.z), col], func(_u,_v): return c)
	## path(t) returns [position, radius, color].
	func tube(nu: int, sides: int, path: Callable) -> void:
		var f := func(u, v):
			var p: Array = path.call(u)
			var q: Vector3 = path.call(minf(u+.01,1.0))[0] - path.call(maxf(u-.01,0.0))[0]
			var x := q.normalized().cross(Vector3(.13,.97,.2)).normalized()
			var y := q.normalized().cross(x)
			return [p[0] + (x*cos(v*TAU) + y*sin(v*TAU))*p[1], p[2]]
		grid(nu, sides, f, func(u,_v): return path.call(u)[0])
	func done(name: String) -> void:
		st.generate_normals()
		st.index()
		var m := st.commit()
		ResourceSaver.save(m, "res://smoke/meshes/%s.res" % name, ResourceSaver.FLAG_COMPRESS)

func smoke_meshes() -> void:
	var s := Sculpt.new()
	s.grid(56, 14, func(u,v): return [V((.2+.046*cos(v*TAU))*cos(u*TAU), (.2+.046*cos(v*TAU))*sin(u*TAU), .046*sin(v*TAU)), Color(0,0,0)], func(u,_v): return V(.2*cos(u*TAU), .2*sin(u*TAU), 0))
	s.done("ring")
	s = Sculpt.new()
	for b in [[0,0,0,.075],[.07,.02,-.03,.055],[-.065,-.015,.02,.06],[.01,.06,.03,.05],[-.01,-.05,-.05,.055]]:
		s.ellipsoid(V(b[0],b[1],b[2]), V(b[3],b[3],b[3]))
	s.done("puff")
	ship(); jellyfish(); dragon()
	for k in [["puff",0,9.0,.42],["ring",1,1.0,.95],["ship",2,11.0,.95],["jellyfish",3,11.0,.85],["dragon",4,12.0,1.0]]:
		var m := ShaderMaterial.new()
		m.shader = load("res://smoke/smoke.gdshader")
		m.set_shader_parameter("motion", k[1]); m.set_shader_parameter("noise_scale", k[2]); m.set_shader_parameter("density", k[3])
		ResourceSaver.save(m, "res://smoke/meshes/smoke_%s.tres" % k[0])
		SM[k[0]] = load("res://smoke/meshes/smoke_%s.tres" % k[0])

func ship() -> void:
	var s := Sculpt.new()
	var top := func(t): return .012 + .05*t*t + (.035*t if t > 0 else 0.0)
	var wid := func(t): return .075*pow(maxf(1.0-pow(absf(t),2.6 if t < 0 else 5.0),0.0),.75) + .002
	s.grid(22, 10, func(u,v):
		var t: float = u*2-1
		return [V(cos(PI*v)*wid.call(t), top.call(t) - sin(PI*v)*.085*(1-.5*t*t), t*.25), Color(0,0,0)],
		func(u,_v): return V(0, top.call(u*2-1), (u*2-1)*.25))
	s.sheet(16, 2, func(u,v):
		var t: float = (u*2-1)*.98
		return [V((v*2-1)*wid.call(t), top.call(t)-.012, t*.25), Color(0,0,0)])
	for m in [[-.09,.36],[.09,.42]]:
		s.tube(4, 6, func(t): return [V(0,-.02+t*m[1],m[0]), .007-.003*t, Color(0,0,0)])
	s.tube(3, 6, func(t): return [V(0,.05+.05*t,-.23-.11*t), .006-.003*t, Color(0,0,0)])
	# square sails, braced round so they show from the side
	for q in [[-.09,.13,.13,.115],[-.09,.26,.085,.09],[.09,.13,.15,.13],[.09,.275,.10,.10]]:
		var yaw := deg_to_rad(52)
		s.sheet(10, 8, func(u,v):
			var x: float = (u-.5)*2*q[2]*(1.0-.14*v)
			var w: float = sin(PI*u)*sin(PI*clampf(v*.92+.04,0,1))
			return [V(x*cos(yaw), q[1]-q[3]*.5+v*q[3], q[0]+x*sin(yaw)) + V(.25,0,-1).normalized()*(.03*w-.008), Color(w,0,.1*q[1])])
	s.sheet(8, 4, func(u,v): return [V(.006*sin(PI*u), lerpf(lerpf(.10,.32,v),.09,u), lerpf(-.1,-.33,u)), Color(sin(PI*u)*.5,0,.4)])
	s.sheet(8, 2, func(u,v): return [V(.012*sin(u*7),.385+v*.03*(1-u*.7),.09+u*.1), Color(0,u*.35,.2)])
	s.done("ship")

func jellyfish() -> void:
	var s := Sculpt.new()
	var bellf := func(u: float, k: float):
		var a := u*deg_to_rad(108)
		return [sin(a)*.135*k, cos(a)*.125*k]
	s.grid(24, 12, func(u,v):
		var r: Array = bellf.call(v,1.0)
		var frill: float = 1.0 + .06*sin(u*TAU*8)*v*v
		return [V(cos(u*TAU)*r[0]*frill, r[1], sin(u*TAU)*r[0]*frill), Color(v*v,0,0)], func(_u,_v): return V(0,-.01,0))
	s.group += 1
	s.grid(24, 8, func(u,v):
		var r: Array = bellf.call(v,.86)
		return [V(cos(u*TAU)*r[0], r[1]-.004, sin(u*TAU)*r[0]), Color(v*v,0,0)], func(u,_v): return V(cos(u*TAU),0,sin(u*TAU)))
	for i in 10:
		var a := i*TAU/10
		s.tube(14, 5, func(t): return [V(cos(a)*lerpf(.118,.09,t), -.03-t*(.26+.07*(i%3)), sin(a)*lerpf(.118,.09,t)), lerpf(.0085,.002,t), Color(1.0-t,t,i*.137)])
	for i in 4:
		var a := i*TAU/4+.4
		s.tube(14, 7, func(t): return [V(cos(a)*.035, .02-t*.24, sin(a)*.035), (.022*(1-t)+.004)*(1.0+.35*sin(t*26)), Color(.2,t*.8,.3+i*.21)])
	s.done("jellyfish")

func dragon() -> void:
	var s := Sculpt.new()
	var spine := func(t: float):
		var z := lerpf(-.2,.34,t)
		var y := .075*smoothstep(.38,.06,t) + .02*sin(t*9.0) - .02*t
		var r := .02 + .034*exp(-pow((t-.36)/.13,2.0)) - .017*smoothstep(.5,1.0,t)
		return [V(0,y,z), maxf(r*(1.0-smoothstep(.93,1.0,t)*.8),.002), Color(0,t,0)]
	s.tube(34, 10, spine)
	var h: Vector3 = spine.call(0.0)[0]
	s.ellipsoid(h+V(0,.008,-.012), V(.03,.026,.036)); s.ellipsoid(h+V(0,-.002,-.048), V(.017,.013,.03)); s.ellipsoid(h+V(0,-.014,-.036), V(.013,.007,.026))
	for x in [-1,1]:
		s.tube(5, 6, func(t): return [h+V(x*(.014+.014*t),.026+.036*t,.004+.045*t), .0075*(1-t)+.001, Color(0,0,0)])
		s.ellipsoid(h+V(x*.02,.017,-.026), V(.006,.006,.006))
		# wings: a leading edge with three scalloped fingers behind it
		s.sheet(14, 7, func(u,v):
			var reach: float = .17*(1.0-.5*u) * (.8+.2*absf(cos(u*PI*3.0)))
			return [V(x*(.025+u*.29), .045+.09*sin(u*PI*.62)-.02*v, -.06+.075*u*u-.02*sin(u*PI)+v*reach), Color(u*u*.9+.1*u,.33,0)])
		s.tube(9, 6, func(t): return [V(x*(.02+t*.295), .046+.09*sin(t*PI*.62), -.062+.075*t*t-.02*sin(t*PI)), .0085*(1-t)+.002, Color(t*t*.9+.1*t,.33,0)])
		for z in [-.035,.075]:
			s.tube(6, 6, func(t): return [V(x*(.03+.018*sin(t*PI)), .0-t*.075, z+.03*sin(t*PI*.9)), .014*(1-t)+.006, Color(0,.35,0)])
	for i in 9:
		var t := .1+i*.095
		var p: Array = spine.call(t)
		s.tube(3, 5, func(q): return [p[0]+V(0,p[1]*.8+q*.026*(1-t*.6),q*.012), .008*(1-q)*(1-t*.5)+.0008, Color(0,t,0)])
	s.sheet(6, 3, func(u,v):
		var e: Array = spine.call(.97)
		return [e[0]+V((v-.5)*.075*sin(u*PI*.85+.25),0,u*.075-.01), Color(0,1.0,0)])
	s.done("dragon")

func soft_quad(size: float, alpha: float) -> QuadMesh:
	var q := QuadMesh.new()
	q.size = Vector2(size,size)
	var m := StandardMaterial3D.new()
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; m.billboard_keep_scale = true; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.vertex_color_use_as_albedo = true
	m.albedo_color = Color(1,1,1,alpha); m.roughness = 1.0; m.metallic_specular = 0.0; m.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT_WRAP; m.disable_receive_shadows = true
	m.proximity_fade_enabled = true; m.proximity_fade_distance = .08
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0,.45,1]); g.colors = PackedColorArray([Color(1,1,1,1),Color(1,1,1,.45),Color(1,1,1,0)])
	var t := GradientTexture2D.new()
	t.gradient = g; t.fill = GradientTexture2D.FILL_RADIAL; t.fill_from = Vector2(.5,.5); t.fill_to = Vector2(1,.5); t.width = 48; t.height = 48
	m.albedo_texture = t
	q.material = m
	return q
func wisps(parent: Node, name: String, pos: Vector3, amount: int, life: float, size: float, alpha: float, ring: float, spread: float, up: float) -> GPUParticles3D:
	var g := parts(parent, name, pos, {amount=amount, life=life, radius=spread, v=[.0,.035], spread=180.0, gravity=V(0,up,0), turb=.12, size=.01, smin=.6, smax=1.4, curve=[[0,.35],[.3,.9],[1,1.6]], colors=[Color(1,1,1,1),Color(1,1,1,0)]})
	g.draw_pass_1 = soft_quad(size, alpha)
	g.local_coords = false
	if ring > 0:
		var pm: ParticleProcessMaterial = g.process_material
		pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_RING; pm.emission_ring_axis = V(0,0,1); pm.emission_ring_radius = ring; pm.emission_ring_inner_radius = ring*.8; pm.emission_ring_height = .02
	g.unique_name_in_owner = false
	return g

func smoke_shapes() -> void:
	var defs := [
		["puff","Puff",0,"puff",3.4,[.7,1.5],[.75,.5],false,"",""],
		["ring","Ring",1,"ring",12.0,[.42,1.45],[2.0,1.05],true,"",""],
		["leapfrog","Ring Through a Ring",2,"ring",13.0,[.6,1.35],[1.4,.95],false,"The large and patient goes ahead. The small and hasty finds the door in it.","The rings have agreed to take turns."],
		["ship","Sailing Ship",3,"ship",15.0,[.75,1.7],[1.2,.85],false,"A circle, given to the open sky, comes home with sails.","Crewed entirely by smoke. Morale is excellent."],
		["jellyfish","Jellyfish",4,"jellyfish",15.0,[.8,1.7],[.9,.65],false,"Lie down between two posts. Breathe in until there is no more in. Now let the sea out.","It has no brain and no plans. An inspiration."],
		["dragon","Tiny Dragon",5,"dragon",16.0,[.8,1.6],[1.4,1.0],false,"Feed a ring to the thing that eats logs. Something will be hatched, and offended.","It is very small and must not be told."]]
	var lib: Resource = load("res://smoke/smoke_library.gd").new()
	var list: Array[SmokeShapeData] = []
	for d in defs:
		var root := Node3D.new()
		root.name = d[0].to_pascal_case() + "Smoke"
		root.set_script(script_of("smoke/smoke_shape.gd")); root.set("kind", d[2])
		var m: Node = add(root, Node3D.new(), "Model")
		for i in (2 if d[0] == "leapfrog" else 1):
			var n := MeshInstance3D.new()
			n.mesh = load("res://smoke/meshes/%s.res" % d[3]); n.material_override = SM[d[3]]
			n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
			add(m, n, "Mesh")
		if d[0] == "puff": wisps(root, "Wisps", V(0,0,0), 22, 2.0, .2, .16, 0, .09, .03)
		else: wisps(root, "Wisps", V(0,0,0), 44, 2.8, .17, .2, .2 if d[3] == "ring" else 0.0, .1, .015)
		save(root, "smoke/shapes/%s.tscn" % d[0])
		var r: Resource = load("res://smoke/smoke_shape_data.gd").new()
		r.id = StringName(d[0]); r.title = d[1]; r.scene = load("res://smoke/shapes/%s.tscn" % d[0]); r.lifetime = d[4]
		r.sizes = Vector2(d[5][0],d[5][1]); r.speeds = Vector2(d[6][0],d[6][1]); r.unlocked_at_start = d[7]; r.riddle = d[8]; r.unlock_remark = d[9]
		ResourceSaver.save(r, "res://smoke/shapes/%s.tres" % d[0])
		if d[0] != "puff": list.append(load("res://smoke/shapes/%s.tres" % d[0]))
	lib.shapes = list
	ResourceSaver.save(lib, "res://smoke/smoke_library.tres")

func weeds() -> void:
	for w in [["old_tidewater","Old Tidewater","Tastes of rain on a lake you have never visited.","8fe6dc"],["widows_plum","Widow's Plum","Sweet, dark, and slightly ahead of you in conversation.","c48ad6"],
			["emberleaf","Emberleaf","Warm all the way down. Popular with dragons.","f0ab5c"],["mossback","Mossback","Slow-cured under a sleeping troll. He still is.","a3cf87"]]:
		var d: Resource = load("res://pipeweed/pipeweed_data.gd").new()
		d.title = w[1]; d.remark = w[2]; d.smoke_color = Color(w[3])
		ResourceSaver.save(d, "res://pipeweed/%s.tres" % w[0])

func new_records() -> void:
	for r in [["the_old_tower_inn.wav","The Old Tower Inn","medieval, by RandomMind","Our local. Nobody has ever found the door.","a8764a"],["cathedral_in_the_forest.ogg","Cathedral in the Forest","ambient, by congusbongus","The congregation is mostly deer.","4fe0d0"],
			["kings_feast.wav","King's Feast","medieval, by RandomMind","You were not invited. You were, however, sent the record.","6b3560"],["ambient_relaxing_loop.ogg","Ambient Relaxing Loop","ambient, by isaiah658","Does exactly what it says. Suspicious.","ead9b8"]]:
		var d: Resource = load("res://records/record_data.gd").new()
		d.title = r[1]; d.style = r[2]; d.remark = r[3]; d.label_color = Color(r[4]); d.stream = load("res://assets/audio/music/" + r[0])
		ResourceSaver.save(d, "res://records/%s.tres" % r[0].get_basename())
	var p: Node = load("res://props/record_player.tscn").instantiate(PackedScene.GEN_EDIT_STATE_MAIN)
	var list: Array[RecordData] = []
	for n in ["the_lute_of_least_resistance","moss_listening","the_old_tower_inn","cathedral_in_the_forest","tavern_after_everyone_left","the_tower_dreams_of_being_a_tree","kings_feast","ambient_relaxing_loop"]:
		list.append(load("res://records/%s.tres" % n))
	var gain := {ambient_relaxing_loop=3.0, cathedral_in_the_forest=-.5, kings_feast=5.0, moss_listening=-6.5, tavern_after_everyone_left=-3.5, the_lute_of_least_resistance=2.5, the_old_tower_inn=2.0, the_tower_dreams_of_being_a_tree=-6.5}
	for n in gain:
		var d: Resource = load("res://records/%s.tres" % n)
		d.volume_db = gain[n]
		ResourceSaver.save(d, "res://records/%s.tres" % n)
	p.set("records", list)
	save(p, "props/record_player.tscn")

# ---------- held items
func gltf(parent: Node, file: String, pos: Vector3, rot := Vector3.ZERO, scl := 1.0, name := "") -> Node3D:
	var n: Node3D = load(Q + file + ".gltf").instantiate()
	add(parent, n, name if name != "" else file.to_pascal_case(), pos, rot)
	n.scale = V(scl,scl,scl)
	return n
## A chunky fist around a point, with a robe sleeve leading away along `arm`.
func hand(root: Node, pos: Vector3, rot: Vector3, arm: Vector3, thumb := true) -> void:
	var h: Node = add(root, Node3D.new(), "Hand", pos, rot)
	mi(h, box(.045,.092,.085), "skin", V(.03,0,.012), Vector3.ZERO, Vector3.ONE, "Palm")
	for i in 4:
		mi(h, box(.05,.021,.03), "skin", V(.012,-.034+i*.0228,-.036), V(0,14,0), Vector3.ONE, "Knuckle"); mi(h, box(.022,.02,.046), "skin", V(-.018,-.034+i*.0228,-.018), V(0,-8,0), Vector3.ONE, "Finger")
	if thumb:
		mi(h, box(.05,.024,.026), "skin", V(-.004,.05,.012), V(0,20,-12), Vector3.ONE, "Thumb")
	var a := arm.normalized()
	var w := V(.03,-.01,.05)
	var sl := mi(h, cyl(.095,.34,.062,8), "plum", w + a*.24, Vector3.ZERO, Vector3.ONE, "Sleeve")
	sl.basis = Basis(Quaternion(Vector3.DOWN, a))
	var cu := mi(h, cyl(.07,.035,.07,8), "amber", w + a*.075, Vector3.ZERO, Vector3.ONE, "Cuff")
	cu.basis = Basis(Quaternion(Vector3.DOWN, a))
	var wr := mi(h, cyl(.034,.09,.032,7), "skin", w + a*.03, Vector3.ZERO, Vector3.ONE, "Wrist")
	wr.basis = Basis(Quaternion(Vector3.DOWN, a))
	for c in h.get_children():
		c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
func item(name: String, script: String, props: Dictionary) -> Node3D:
	var r := Node3D.new()
	r.name = name; r.set_script(script_of(script))
	for k in props:
		r.set(k, props[k])
	return r

func items() -> void:
	var t := item("Tankard", "items/tankard.gd", {hint="Hold left mouse to drink     Right mouse to put away", rest_position=V(.27,-.32,-.5), rest_degrees=V(4,20,0), mouth_position=V(.0,-.17,-.2), mouth_degrees=V(42,6,0), raise_seconds=.4})
	gltf(t, "Mug", V(0,0,0), Vector3.ZERO, .9, "Mug")
	var b: Node = uniq(add(t, Node3D.new(), "Beer", V(0,.1,0)))
	mi(b, cyl(.056,.012,-1,12), "beer", V(0,-.006,0)); mi(b, cyl(.057,.01,.05,10), "foam", V(0,.004,0), Vector3.ZERO, Vector3.ONE, "Foam")
	for i in 5: mi(b, ball(.014+.004*(i%2),6,4), "foam", V(cos(i*1.26)*.032,.01,sin(i*1.26)*.032), Vector3.ZERO, V(1,.6,1), "Froth")
	hand(t, V(.112,.082,.0), V(0,0,0), V(.35,-.62,.72))
	sound(t, "GulpSound", "effects/beer_gulp", "Effects", Vector3.ZERO); sound(t, "SighSound", "effects/beer_sigh", "Effects", Vector3.ZERO, -6.0)
	save(t, "items/tankard.tscn")

	var j := item("Joint", "items/joint.gd", {hint="Hold left mouse to draw, release to exhale     Right mouse to put away", rest_position=V(.155,-.155,-.36), rest_degrees=V(24,34,0), mouth_position=V(.0,-.1,-.2), mouth_degrees=V(10,20,-30), raise_seconds=.45})
	mi(j, cyl(.0045,.022,.0045,8), "amber", V(0,0,-.011), V(-90,0,0), Vector3.ONE, "Filter")
	var pa: Node = uniq(add(j, Node3D.new(), "Paper", V(0,0,-.02)))
	mi(pa, cyl(.0045,.075,.0085,8), "cream", V(0,0,-.0375), V(-90,0,0))
	ember(j, V(0,0,-.095), .0075)
	call("pinch", j)
	smoke_bits(j)
	save(j, "items/joint.tscn")

	var p := item("LongPipe", "items/long_pipe.gd", {hint="Hold left mouse to draw, release to exhale     Mouse wheel for a smoke shape     Right mouse to put away", rest_position=V(.13,-.2,-.3), rest_degrees=V(-4,-24,0), mouth_position=V(.012,-.075,-.1), mouth_degrees=V(0,-9,0), raise_seconds=.5})
	p.set("weed", load("res://pipeweed/old_tidewater.tres"))
	var prev := Vector3.ZERO
	for i in 9:
		var k := (i+1)/9.0
		var q := V(0,-.085*k*k,-.52*k)
		beam(p, prev, q + (q-prev).normalized()*.004, .0115 + .004*k, "wood_light" if i != 0 else "brass", "Stem"); prev = q
	mi(p, cyl(.021,.085,.034,9), "leather", V(0,-.052,-.535), V(8,0,0), Vector3.ONE, "Bowl"); mi(p, cyl(.036,.012,-1,9), "brass", V(0,-.012,-.541), V(8,0,0), Vector3.ONE, "Rim"); mi(p, cyl(.029,.006,-1,9), "ink", V(0,-.0045,-.542), V(8,0,0), Vector3.ONE, "Inside")
	ember(p, V(0,-.002,-.542), .026, true)
	hand(p, V(.006,-.085,-.5), V(8,14,24), V(.42,-.5,.8), false)
	smoke_bits(p)
	p.get_node("Curl").position = V(0,.01,-.542)
	save(p, "items/long_pipe.tscn")

func ember(root: Node, pos: Vector3, r: float, flat := false) -> void:
	var m := ShaderMaterial.new()
	m.shader = load("res://materials/flat.gdshader")
	m.set_shader_parameter("albedo", Color("4a3b3a")); m.set_shader_parameter("roughness", 1.0); m.set_shader_parameter("emission", Color("ff5a1c")); m.set_shader_parameter("emission_energy", 0.0)
	var n := MeshInstance3D.new()
	n.mesh = ball(r, 8, 5); n.material_override = m
	uniq(add(root, n, "Ember", pos))
	n.scale = V(1,.22,1) if flat else V(1,1,.9)
func smoke_bits(root: Node) -> void:
	sound(root, "DrawSound", "effects/smoke_draw", "Effects", Vector3.ZERO, -50.0)
	var c := wisps(root, "Curl", V(0,0,-.1), 18, 2.6, .035, .13, 0, .003, .09)
	c.emitting = false
	uniq(c)
func home(root: Node, name: String, file: String, pos: Vector3, rot: Vector3, inter: Node) -> void:
	var h := Node3D.new()
	h.set_script(script_of("interaction/item_home.gd"))
	uniq(add(root, h, name, pos, rot))
	var it: Node3D = load("res://items/%s.tscn" % file).instantiate()
	add(h, it, file.to_pascal_case())
	h.set("item", it)
	if inter: h.set("interactable", inter)

# ---------- props
func p_table() -> void:
	var a := start("ApothecaryTable", "props/apothecary_table.gd")
	var root: Node = a[0]
	var v: Node = a[1]
	mi(v, box(2.2,.09,.8), "wood", V(0,.775,0)); mi(v, box(2.0,.05,.62), "wood_dark", V(0,.25,0))
	for x in [-1,1]:
		for z in [-.3,.3]: mi(v, box(.11,.73,.11), "wood_dark", V(x*.98,.365,z))
	mi(v, box(.5,.05,.5), "wood_dark", V(-.74,.845,-.15)); kk(v, "keg", V(-.74,.868,-.15), .27, "Keg"); call("tap", v, V(-.74,1.118,.075))
	gltf(v, "Potion_4", V(.4,.82,-.2), Vector3.ZERO, 1.0, "StarTincture"); gltf(v, "SmallBottles_1", V(.62,.82,-.24), V(0,-12,0)); gltf(v, "Bottle_1", V(-.27,.82,-.26)); gltf(v, "Potion_2", V(-.4,.82,-.22), Vector3.ZERO, .9)
	gltf(v, "Pouch_Large", V(.45,.275,.02), V(0,-20,0)); gltf(v, "Book_Stack_1", V(-.35,.275,.0), V(0,14,0)); gltf(v, "Scroll_1", V(.05,.275,.1), V(0,30,0))
	mi(v, box(.34,.018,.24), "brass", V(.02,.829,.18), Vector3.ZERO, Vector3.ONE, "RollingTray")
	for s in [-1,1]:
		mi(v, box(.012,.022,.25), "brass", V(.02+s*.17,.84,.18)); mi(v, box(.34,.022,.012), "brass", V(.02,.84,.18+s*.12))
	for i in 6: mi(v, ball(.013+.004*(i%3),6,3), "leaf", V(-.09+.022*(i%3),.846,.14+.03*(i/3)), V(0,i*40,0))
	mi(v, box(.075,.004,.035), "cream", V(.1,.841,.22), V(0,12,0), Vector3.ONE, "Papers")
	mi(v, cyl(.05,.018,.062,9), "clay", V(.29,.829,.2), Vector3.ZERO, Vector3.ONE, "Ashtray"); uniq(mi(v, cyl(.044,.026,.012,7), "ash", V(.29,.845,.2), Vector3.ZERO, Vector3.ONE, "Ash"))
	for m in [[-.03,-.2,.16],[.08,-.25,.11],[-.11,-.24,.09],[.04,-.16,.07]]:
		mi(v, cyl(.018,m[2],.014,6), "cream", V(m[0],.82+m[2]/2,m[1]), Vector3.ZERO, Vector3.ONE, "MoonCapStem"); mi(v, cyl(.055,.05,.012), "teal_glow", V(m[0],.83+m[2],m[1]), Vector3.ZERO, Vector3.ONE, "MoonCap")
	mi(v, box(.13,.035,.09), "lilac", V(.5,.838,.2), V(0,-15,0), Vector3.ONE, "TabTin"); mi(v, box(.134,.01,.094), "brass", V(.5,.858,.2), V(0,-15,0))
	var rr: Node = uniq(add(v, Node3D.new(), "BeerRings"))
	for p in [[-.33,.31],[-.2,.24],[-.45,.33],[-.12,.33],[.66,.05],[-.24,.35]]: mi(rr, torus(.052,.058,16), "wood_dark", V(p[0],.8195,p[1]), Vector3.ZERO, V(1,.12,1), "Ring")
	uniq(add(v, Node3D.new(), "PourSpot", V(-.74,.822,.195), V(0,-20,0)))
	solids(root, [[V(2.2,.82,.8),V(0,.41,0)],[V(.5,.6,.5),V(-.74,1.12,-.17)]])
	area(root, "Keg", "keg", "Pour a beer", V(.56,.66,.66), V(-.74,1.15,-.1))
	var ti := area(root, "TankardSpot", "tankard", "Take the tankard", V(.22,.24,.22), V(-.33,.93,.2))
	area(root, "Tray", "rolling_tray", "Roll a joint", V(.36,.14,.26), V(.02,.88,.18))
	area(root, "MoonCaps", "moon_caps", "Consider the Moon Caps", V(.28,.24,.18), V(-.02,.93,-.21))
	area(root, "StarTincture", "star_tincture", "Consider the Star Tincture", V(.2,.28,.2), V(.4,.95,-.2))
	area(root, "PrismTabs", "prism_tabs", "Consider the Prism Tabs", V(.2,.12,.16), V(.5,.87,.2))
	home(root, "TankardHome", "tankard", V(-.33,.822,.2), V(0,-35,0), ti); home(root, "JointHome", "joint", V(.06,.852,.18), V(0,65,0), null)
	parts(v, "Sparkle", V(.03,.95,.18), {amount=30, life=1.1, once=true, explode=.3, radius=.07, v=[.05,.3], spread=180.0, gravity=V(0,.2,0), size=.006, colors=[Color(1.6,4,2.2),Color(3,2.4,1)]})
	sound(root, "RollSound", "effects/roll_paper", "Effects", V(0,.9,.2))
	save(root, "props/apothecary_table.tscn")

func p_pipe_stand() -> void:
	var a := start("PipeStand", "props/pipe_stand.gd")
	var root: Node = a[0]
	var v: Node = a[1]
	var list: Array[PipeweedData] = []
	for n in ["old_tidewater","widows_plum","emberleaf","mossback"]: list.append(load("res://pipeweed/%s.tres" % n))
	root.set("weeds", list)
	mi(v, box(.86,.07,.42), "wood", V(0,.965,0)); mi(v, box(.76,.9,.34), "wood_dark", V(0,.48,0)); mi(v, box(.32,.5,.03), "wood", V(-.18,.5,.18)); mi(v, box(.32,.5,.03), "wood", V(.18,.5,.18))
	for s in [-1,1]: mi(v, ball(.016,6,4), "brass", V(s*.045,.52,.2))
	var js: Node = uniq(add(v, Node3D.new(), "Jars"))
	var cols := ["2f9f97","7d3f86","d9943f","5e8c57"]
	for i in 4:
		var j: Node = add(js, Node3D.new(), "Jar", V(-.3+i*.2,0,-.1))
		var m: ShaderMaterial = M["leaf"].duplicate()
		m.set_shader_parameter("albedo", Color(cols[i])); m.set_shader_parameter("emission", Color(cols[i])); m.set_shader_parameter("emission_energy", .12)
		mi(j, cyl(.056,.1,-1,9), "leaf", V(0,1.055,0), Vector3.ZERO, Vector3.ONE, "Weed").material_override = m
		mi(j, cyl(.068,.17,-1,9), "glass", V(0,1.085,0), Vector3.ZERO, Vector3.ONE, "Glass").cast_shadow = 0
		mi(j, cyl(.058,.045,.052,9), "wood_light", V(0,1.19,0), Vector3.ZERO, Vector3.ONE, "Cork"); mi(j, box(.055,.04,.004), "cream", V(0,1.07,.068), Vector3.ZERO, Vector3.ONE, "Label")
	for x in [-.27,.27]:
		mi(v, cyl(.012,.4,-1,6), "wood_light", V(x,1.2,.12)); mi(v, box(.014,.014,.05), "brass", V(x,1.385,.14)); mi(v, box(.014,.03,.014), "brass", V(x,1.4,.165))
	solids(root, [[V(.86,1.0,.42),V(0,.5,0)]])
	for i in 4: area(root, "Jar%d" % (i+1), "pipeweed_%s" % ["old_tidewater","widows_plum","emberleaf","mossback"][i], "Pack the pipe with %s" % list[i].title, V(.185,.23,.2), V(-.3+i*.2,1.11,-.1))
	var pi := area(root, "PipeSpot", "long_pipe", "Take the long pipe", V(.72,.16,.12), V(0,1.41,.14))
	home(root, "PipeHome", "long_pipe", V(.3,1.402,.14), V(0,90,0), pi)
	sound(root, "PackSound", "effects/pipe_pack", "Effects", V(0,1.1,0))
	save(root, "props/pipe_stand.tscn")

func p_bell() -> void:
	var a := start("BrassBell", "props/brass_bell.gd")
	var root: Node = a[0]
	var v: Node = a[1]
	mi(v, box(.1,.32,.04), "wood_dark", V(0,.05,.02)); mi(v, box(.04,.04,.34), "iron", V(0,.16,.17))
	var b: Node = uniq(add(v, Node3D.new(), "Bell", V(0,.14,.28)))
	mi(b, cyl(.012,.08,-1,5), "iron", V(0,-.03,0)); mi(b, cyl(.115,.06,.095,9), "brass", V(0,-.24,0)); mi(b, cyl(.095,.14,.045,9), "brass", V(0,-.14,0)); mi(b, ball(.025,6,4), "iron", V(0,-.28,0)); mi(b, cyl(.006,.18,-1,4), "plum", V(0,-.38,0))
	var wm := StandardMaterial3D.new()
	wm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; wm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; wm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; wm.albedo_color = Color(1.0,.8,.45,.5); wm.cull_mode = BaseMaterial3D.CULL_DISABLED
	var w := MeshInstance3D.new()
	w.mesh = torus(.48,.5,48); w.material_override = wm; w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	uniq(add(v, w, "Wave", V(0,-.05,.28)))
	area(root, "Interactable", "sober_bell", "Ring the brass bell", V(.4,.6,.5), V(0,-.08,.2))
	sound(root, "RingSound", "effects/brass_bell", "Effects", V(0,0,.28), 0.0, 7.0)
	save(root, "props/brass_bell.tscn")

func p_book() -> void:
	var a := start("SelfTurningBook", "props/self_turning_book.gd")
	var root: Node = a[0]
	var v: Node = a[1]
	root.set("library", load("res://smoke/smoke_library.tres"))
	mi(v, box(.46,.07,.4), "wood_dark", V(0,.035,0)); mi(v, box(.12,.95,.12), "wood", V(0,.5,0)); mi(v, box(.6,.04,.44), "wood", V(0,1.02,0), V(22,0,0))
	for s in [-1,1]:
		mi(v, box(.26,.03,.35), "plum", V(s*.13,1.055,.0), V(22,0,s*5)); mi(v, box(.24,.03,.32), "cream", V(s*.125,1.082,.0), V(22,0,s*5))
	var tilt: Node = add(v, Node3D.new(), "Spine", V(0,1.1,0), V(22,0,0))
	var pg: Node = uniq(add(tilt, Node3D.new(), "Page"))
	mi(pg, box(.225,.003,.3), "cream", V(.115,0,0))
	var ti := Timer.new()
	ti.one_shot = true
	uniq(add(root, ti, "Timer"))
	solids(root, [[V(.5,1.05,.45),V(0,.52,0)]])
	area(root, "Interactable", "self_turning_book", "Read the self-turning book", V(.66,1.35,.58), V(0,.68,0))
	save(root, "props/self_turning_book.tscn")

# ---------- interface, player, world
func ui3() -> void:
	var h: Node = load("res://ui/hud.tscn").instantiate(PackedScene.GEN_EDIT_STATE_MAIN)
	for n in ["Shape","Controls"]:
		if not h.has_node(n): lab(h, n, 24 if n == "Shape" else 20)
	anchor(h.get_node("Shape"), [.2,.62,.8,.68]); anchor(h.get_node("Controls"), [.1,.93,.9,.98])
	save(h, "ui/hud.tscn")
	var p := CanvasLayer.new()
	p.name = "PauseMenu"; p.layer = 10; p.process_mode = Node.PROCESS_MODE_ALWAYS
	p.set_script(script_of("ui/pause_menu.gd"))
	var dim: ColorRect = add(p, ColorRect.new(), "Dim")
	dim.color = Color(.09,.05,.13,.62)
	anchor(dim,[0,0,1,1])
	var ce: CenterContainer = add(p, CenterContainer.new(), "Center")
	anchor(ce,[0,0,1,1])
	var vb: VBoxContainer = add(ce, VBoxContainer.new(), "Menu")
	vb.custom_minimum_size = Vector2(640,0)
	vb.add_theme_constant_override("separation", 14)
	lab(vb,"Title",44,false).text = "Chilling, Paused"
	var bt := func(n, name, text):
		n.add_theme_font_size_override("font_size", 24)
		if text != "": n.text = text
		uniq(add(vb, n, name))
	bt.call(Button.new(), "Resume", "Resume"); bt.call(Button.new(), "Sober", "Sober up now")
	for s in [["Sensitivity","Mouse sensitivity",.2,3.0],["HeadSway","Head sway",0,1.0],["Music","Music",0,1.0],["Ambience","Ambience",0,1.0],["Effects","Effects",0,1.0],["Voices","Voices",0,1.0]]:
		var row: HBoxContainer = add(vb, HBoxContainer.new(), s[0] + "Row")
		var l := lab(row, "Label", 24, false)
		l.text = s[1]; l.custom_minimum_size = Vector2(240,0); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		var sl := HSlider.new()
		sl.min_value = s[2]; sl.max_value = s[3]; sl.step = .05
		sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL; sl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		uniq(add(row, sl, s[0]))
		var val := lab(row, "Value", 24, false)
		val.custom_minimum_size = Vector2(90,0); val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	bt.call(CheckButton.new(), "HeadBob", "Head bob")
	var o := OptionButton.new()
	o.add_item("Quality: High"); o.add_item("Quality: Max Beauty")
	bt.call(o, "Quality", ""); bt.call(Button.new(), "Quit", "Quit")
	save(p, "ui/pause_menu.tscn")

func flat_sound(parent: Node, name: String, file: String, db := 0.0) -> void:
	var a := AudioStreamPlayer.new()
	a.stream = load("res://assets/audio/effects/%s.wav" % file); a.bus = "Effects"; a.volume_db = db
	uniq(add(parent, a, name))
func player3() -> void:
	var p: Node = load("res://player/player.tscn").instantiate(PackedScene.GEN_EDIT_STATE_MAIN)
	var cam: Node = p.get_node("Head/Camera")
	for n in ["Mouth","Hands"]:
		if cam.has_node(n): cam.get_node(n).free()
	if p.has_node("Buzz"): p.get_node("Buzz").free()
	var m := Node3D.new()
	m.set_script(script_of("player/smoke_tricks.gd"))
	add(cam, m, "Mouth", V(0,-.05,-.3))
	m.set("library", load("res://smoke/smoke_library.tres")); m.set("puff", load("res://smoke/shapes/puff.tres")); m.set("player", p)
	flat_sound(m, "ExhaleSound", "smoke_exhale", -3.0); flat_sound(m, "UnlockSound", "shape_unlocked"); flat_sound(m, "ThreadSound", "smoke_thread", -4.0)
	var h := Node3D.new()
	h.set_script(script_of("player/hands.gd"))
	add(cam, h, "Hands")
	h.set("tricks", m)
	flat_sound(h, "TakeSound", "item_take", -4.0); flat_sound(h, "ReturnSound", "item_return", -6.0)
	var b := CanvasLayer.new()
	b.layer = 0; b.set_script(script_of("player/buzz.gd"))
	add(p, b, "Buzz")
	b.set("player", p)
	var c := ColorRect.new()
	var sm := ShaderMaterial.new()
	sm.shader = load("res://player/buzz.gdshader")
	c.material = sm; c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	anchor(c, [0,0,1,1])
	uniq(add(b, c, "Filter"))
	save(p, "player/player.tscn")

func world3() -> void:
	var f: Node = load("res://props/fireplace.tscn").instantiate(PackedScene.GEN_EDIT_STATE_MAIN)
	var v: Node = f.get_node("Visual")
	for n in ["Books","Candle2","Candle1","MantelFlame","MantelFlame2"]:
		if v.has_node(n): v.get_node(n).free()
	if true:
		for c in v.get_children():
			if c is MeshInstance3D and c.position.y > 1.6 and c.position.y < 1.9 and absf(c.position.x) > .6: c.free()
		gltf(v, "BookGroup_Small_1", V(-.75,1.58,-.02), Vector3.ZERO, .8, "Books"); gltf(v, "Candle_2", V(.95,1.58,-.03)); gltf(v, "Candle_1", V(.78,1.58,.0), V(0,70,0))
		mi(v, cyl(.018,.07,0,5), "flame_core", V(.95,1.86,-.03), Vector3.ZERO, Vector3.ONE, "MantelFlame").cast_shadow = 0
		mi(v, cyl(.016,.06,0,5), "flame_core", V(.78,1.735,.0), Vector3.ZERO, Vector3.ONE, "MantelFlame").cast_shadow = 0
	save(f, "props/fireplace.tscn")
	var t: Node = load("res://room/tower_room.tscn").instantiate(PackedScene.GEN_EDIT_STATE_MAIN)
	var d: Node = t.get_node("Decor")
	if not d.has_node("Chandelier"):
		var ch := gltf(d, "Chandelier", V(0,4.47,0))
		var seen := []
		for m in ch.find_children("*","MeshInstance3D",true,false):
			for s in m.mesh.get_surface_count():
				if "Props" in str(m.mesh.surface_get_material(s).resource_name):
					for p in m.mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]:
						var hit := false
						for q in seen:
							if Vector2(q.x/q.w-p.x,q.z/q.w-p.z).length() < .12:
								q.x += p.x; q.z += p.z; q.w += 1; q.y = maxf(q.y,p.y); hit = true; break
						if not hit: seen.append({x=p.x,y=p.y,z=p.z,w=1.0})
		print("chandelier candles ", seen.size())
		for q in seen:
			mi(d, cyl(.016,.065,0,5), "flame_core", V(q.x/q.w,4.47+q.y+.03,q.z/q.w), Vector3.ZERO, Vector3.ONE, "ChandelierFlame").cast_shadow = 0
		light(d, "ChandelierLight", V(0,3.55,0), "ffbe7a", 1.3, 5.5, false, .1)
		t.get_node("FloatingCandles").get_child(5).position = V(2.0,3.7,.9)
		gltf(d, "BookGroup_Medium_1", polar(222,5.15)+V(0,0,0), V(0,-222,0), .8); gltf(d, "Scroll_2", polar(203,5.1)+V(0,.03,0), V(0,40,0))
	save(t, "room/tower_room.tscn")
	var mn: Node = load("res://main.tscn").instantiate(PackedScene.GEN_EDIT_STATE_MAIN)
	mn.get_node("DebugKeys").set("tricks", mn.get_node("Player/Head/Camera/Mouth"))
	save(mn, "main.tscn")

func kk(parent: Node, file: String, pos: Vector3, scl: float, name: String) -> Node3D:
	var n: Node3D = load("res://assets/models/kaykit_dungeon/" + file + ".gltf").instantiate()
	add(parent, n, name, pos)
	n.scale = V(scl,scl,scl)
	return n

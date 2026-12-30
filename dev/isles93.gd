extends SceneTree
# Gets the land ready to break into islands (trips/islands.gdshaderinc). Run it again after building the valley or the
# room's land anew (made36.sh does) or after changing the seeds: bash dev/isles93.sh
# Every point gets an anchor in UV2: mountains, hills and whatever stands up move as a whole; flat ground is cut finely and breaks.
const DIR := "res://assets/models/wizard_props/"
const FINE := 9.0
var seeds: Array[Vector4] = []
var margin := 12.0
func warp(p: Vector2) -> Vector2: return p + Vector2(sin(p.y*.045+1.0), sin(p.x*.041+2.3))*9.0 + Vector2(sin(p.y*.118+p.x*.05), sin(p.x*.131-p.y*.04))*4.5
func find(p: Vector2) -> Vector3:
	var q := warp(p); var a := 1e9; var b := 1e9; var i1 := 0; var i2 := 0
	for i in seeds.size():
		var d := q.distance_to(Vector2(seeds[i].x, seeds[i].y)) - seeds[i].z
		if d < a: b = a; i2 = i1; a = d; i1 = i
		elif d < b: b = d; i2 = i
	return Vector3(i1, i2, b-a)
func seed_of(p: Vector2) -> Vector2: var s := seeds[int(find(p).x)]; return Vector2(s.x, s.y) if s.x*s.x+s.y*s.y > 0 else Vector2(.01,.01)
func _initialize():
	var src := FileAccess.get_file_as_string("res://trips/islands.gdshaderinc"); var r := RegEx.create_from_string("vec4\\((-?[\\d.]+), (-?[\\d.]+), (-?[\\d.]+), (-?[\\d.]+)\\)")
	for m in r.search_all(src): seeds.append(Vector4(float(m.get_string(1)), float(m.get_string(2)), float(m.get_string(3)), float(m.get_string(4))))
	print("SEEDS ", seeds.size())
	var peaks: Array = []   # highest point of every mountain, and its anchor
	for base in ["mountains_near", "mountains_far", "mountains_south", "mountains_south_far", "mountain_snow", "mountains_south_snow", "valley_land", "valley_south"]:
		var files: Array = Array(ResourceLoader.list_directory(DIR)).filter(func(f): return RegEx.create_from_string("^"+base+"_s\\d\\.res$").search(f) != null)
		do(files.map(func(f): return DIR+f), base, peaks)
	do(["res://assets/models/wizard_props/valley_boat.res"], "boat", peaks)
	# shore and water keep a copy of their own
	if not FileAccess.file_exists(DIR+"valley_water.res"):
		var v = load("res://room/valley.tscn").instantiate(); for p in [["Shore","valley_shore"],["Water","valley_water"]]: ResourceSaver.save(v.get_node(p[0]).mesh.duplicate(true), DIR+p[1]+".res"); 
		v.free()
	do([DIR+"valley_shore.res"], "shore", peaks); do([DIR+"valley_water.res"], "water", peaks)
	ground(); keels(); quit()
func do(files: Array, base: String, peaks: Array) -> void:
	var meshes := files.map(func(f): return ResourceLoader.load(f, "", ResourceLoader.CACHE_MODE_IGNORE)); var up: Array[int] = []; var ids := {}; var all := []   # one search over all slices, since slices cut through things
	var root_of := func(n: int) -> int:
		while up[n] != n: up[n] = up[up[n]]; n = up[n]
		return n
	for m: ArrayMesh in meshes:
		var per := []
		for i in m.get_surface_count():
			var a := m.surface_get_arrays(i); var v: PackedVector3Array = a[0]; var x: PackedInt32Array = a[12] if a[12] else PackedInt32Array(range(v.size())); var id := PackedInt32Array(); id.resize(v.size())
			var mat: String = m.surface_get_material(i).resource_path if m.surface_get_material(i) else ""
			for k in v.size():
				var key := [Vector3i((v[k]*50).round()), mat]
				if not ids.has(key): ids[key] = up.size(); up.append(up.size())
				id[k] = ids[key]
			for k in range(0, x.size()-2, 3):
				var p: int = root_of.call(id[x[k]])
				for j in 2:
					var q: int = root_of.call(id[x[k+1+j]]); if q != p: up[q] = p
			per.append([a, x, id])
		all.append(per)
	var box := {}; var top := {}
	for per in all:
		for s in per:
			for k in s[2].size():
				var c: int = root_of.call(s[2][k]); var w: Vector3 = s[0][0][k]
				if box.has(c): box[c] = box[c].expand(w); top[c] = w if w.y > top[c].y else top[c]
				else: box[c] = AABB(w, Vector3.ZERO); top[c] = w
	var anchor := {}; var whole := 0
	for c in box:
		var b: AABB = box[c]; var mid := Vector2(b.get_center().x, b.get_center().z); var wide := maxf(b.size.x, b.size.z)
		if "snow" in base:
			var best := 1e9
			for p in peaks:
				var d := Vector2(p[0].x, p[0].z).distance_to(Vector2(top[c].x, top[c].z)); if d < best: best = d; anchor[c] = p[1]
		elif base.begins_with("mountains"): anchor[c] = seed_of(mid); peaks.append([top[c], anchor[c]]); whole += 1
		elif b.size.y > 5.0 and wide > 40.0: anchor[c] = seed_of(mid); whole += 1; print("  hill ", b.get_center().round(), " wide ", int(wide), " on ", int(find(mid).x), " edge ", int(find(mid).z))
		elif wide < 13.0 and base not in ["water","shore"]: anchor[c] = mid
	var i0 := 0
	for m: ArrayMesh in meshes:
		var im := ImporterMesh.new()
		for i in m.get_surface_count():
			var s = all[i0][i]; var a: Array = s[0]; var x: PackedInt32Array = s[1]; var uv := PackedVector2Array(); var v: PackedVector3Array = a[0]; var flat := false; uv.resize(v.size())
			for k in v.size():
				var c: int = root_of.call(s[2][k]); if anchor.has(c): uv[k] = anchor[c]
				else: uv[k] = Vector2(v[k].x, v[k].z); flat = true
			a[Mesh.ARRAY_TEX_UV2] = uv; a[12] = x
			if flat: a = finer(a, func(k: int) -> bool: return not anchor.has(root_of.call(s[2][k])))
			im.add_surface(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, m.surface_get_material(i), m.surface_get_name(i))
		if not base in ["water","shore"]: im.generate_lods(40, 0, [])
		var out := im.get_mesh(); out.resource_name = m.resource_name; ResourceSaver.save(out, files[i0], ResourceSaver.FLAG_COMPRESS); i0 += 1
	print("ANCHORS ", base, " files ", files.size(), " parts ", box.size(), " whole ", whole)
# Halves long edges of flat ground until none is longer than FINE
func finer(a: Array, is_flat: Callable) -> Array:
	var v: PackedVector3Array = a[0]; var n: PackedVector3Array = a[1]; var t = a[2]; var c = a[3]; var uv: PackedVector2Array = a[5]; var x: PackedInt32Array = a[12]; var todo: Array = []; var done := PackedInt32Array(); var mids := {}
	for k in range(0, x.size()-2, 3):
		if is_flat.call(x[k]): todo.append(Vector3i(x[k], x[k+1], x[k+2]))
		else: done.append_array([x[k], x[k+1], x[k+2]])
	while todo:
		var q: Vector3i = todo.pop_back(); var l := [v[q.x].distance_to(v[q.y]), v[q.y].distance_to(v[q.z]), v[q.z].distance_to(v[q.x])]; var w := l.find(l.max())
		if l[w] <= FINE: done.append_array([q.x, q.y, q.z]); continue
		var p := [q.x, q.y, q.z]; var i: int = p[w]; var j: int = p[(w+1)%3]; var o: int = p[(w+2)%3]; var key := Vector2i(mini(i,j), maxi(i,j))
		if not mids.has(key):
			mids[key] = v.size(); v.append((v[i]+v[j])/2); if n: n.append((n[i]+n[j]).normalized())
			if t: for e in 4: t.append(t[i*4+e])
			if c: c.append((c[i]+c[j])/2)
			uv.append((uv[i]+uv[j])/2)
		todo.append(Vector3i(i, mids[key], o)); todo.append(Vector3i(mids[key], j, o))
	a[0] = v; a[1] = n; a[2] = t; a[3] = c; a[5] = uv; a[12] = done
	if a[4]: a[4] = null
	return a
# The ground under everything, in place of the one flat disc, which cannot break
func ground() -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var step := FINE*.95; var R := 720.0; var h := step*sqrt(3.0)/2; var rows := int(R/h)+1; var cols := int(R/step)+1; var id := {}; var c := 0
	for r in range(-rows, rows+1):
		for q in range(-cols, cols+1):
			var p := Vector2((q + (.5 if posmod(r,2) else 0.0))*step, r*h); if p.length() > R: continue
			st.set_normal(Vector3.UP); st.set_color(Color(.5,.5,.5,.5)); st.set_uv2(p if p.length() > .1 else Vector2(.01,.01)); st.set_tangent(Plane(1,0,0,1)); st.add_vertex(Vector3(p.x,0,p.y)); id[Vector2i(q,r)] = c; c += 1
	for k: Vector2i in id:
		var o := 1 if posmod(k.y,2) else 0; var e := k+Vector2i(1,0); var s := k+Vector2i(o,1); var u := k+Vector2i(o,-1)
		if id.has(e) and id.has(s): for j in [id[k], id[e], id[s]]: st.add_index(j)
		if id.has(e) and id.has(u): for j in [id[k], id[u], id[e]]: st.add_index(j)
	var m := st.commit(); m.surface_set_material(0, load("res://materials/valley.tres")); m.resource_name = "isle_ground"; ResourceSaver.save(m, DIR+"isle_ground.res", ResourceSaver.FLAG_COMPRESS); print("GROUND ", c)
# Rock below every island: from the edge that is left down to a few crooked roots
func keels() -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var noise := FastNoiseLite.new(); noise.frequency = .02; noise.fractal_octaves = 3; var A := 72; var base := 0
	for i in seeds.size():
		var s := Vector2(seeds[i].x, seeds[i].y); var rim := PackedFloat32Array(); var mean := 0.0
		for a in A:
			var d := Vector2.from_angle(TAU*a/A); var l := 4.0
			while l < 260.0:
				var f := find(s+d*l); if int(f.x) != i or f.z < margin*2.0 + 1.5 or (s+d*l).length() > 712.0: break
				l += 1.0
			rim.append(l); mean += l/A
		var deep := clampf(mean*.85, 34, 105); var RINGS := 13
		for k in RINGS+1:
			var t := float(k)/RINGS
			for a in A:
				var g := TAU*a/A; var d := Vector2.from_angle(g); var soft := 0.0
				for o in range(-3,4): soft += rim[posmod(a+o,A)]/7
				var l: float = lerpf(rim[a], soft, t)*pow(maxf(1.0-pow(t,1.35),0.0), .72); var at := s + d*l
				var rough := noise.get_noise_3d(at.x*1.6, t*160.0, at.y*1.6); var root := noise.get_noise_2d(at.x*1.1+500, at.y*1.1)
				l *= 1.0 + rough*.42*smoothstep(0.0,.25,t); at = s+d*l
				var y := -deep*(1.0-pow(1.0-t,1.15))*(1.0+root*.9*smoothstep(.1,.7,t))*(.55+.45*l/maxf(rim[a],1.0) if t < .2 else 1.0)
				var tone := lerpf(.62,.30,t)*(1.0+rough*.9); var col := Color(tone*1.05,tone*.92,tone*.95,.5); if t < .10: col = Color(.52,.44,.34,.5)
				st.set_color(col); st.set_uv2(s if s.length() > .1 else Vector2(.01,.01)); st.set_tangent(Plane(1,0,0,1)); st.add_vertex(Vector3(at.x, y-.25, at.y))
		for k in RINGS:
			for a in A:
				var p := base+k*A+a; var q := base+k*A+(a+1)%A; for j in [p, p+A, q, q, p+A, q+A]: st.add_index(j)
		base += (RINGS+1)*A
	st.generate_normals(); var m := st.commit(); m.surface_set_material(0, load("res://materials/mountain.tres")); m.resource_name = "isle_keels"; ResourceSaver.save(m, DIR+"isle_keels.res", ResourceSaver.FLAG_COMPRESS); print("KEELS ", base)

extends RefCounted
# Collects shapes per material and merges them into one mesh with a surface per material.
var M: Dictionary
var data := {}
var at := Transform3D.IDENTITY

func _init(m: Dictionary) -> void:
	M = m
func to(t: Transform3D) -> void:
	at = t
func xf(pos: Vector3, rot := Vector3.ZERO, scl := Vector3.ONE) -> Transform3D:
	return Transform3D(Basis.from_euler(rot * PI / 180.0) * Basis.from_scale(scl), pos)
func slot(m: String) -> Array:
	if not M.has(m): printerr("NO MATERIAL ", m)
	if not data.has(m): data[m] = [PackedVector3Array(), PackedVector3Array(), PackedInt32Array()]
	return data[m]
func put(m: String, mesh: Mesh, pos := Vector3.ZERO, rot := Vector3.ZERO, scl := Vector3.ONE) -> void:
	put_at(m, mesh, xf(pos, rot, scl))
func put_at(m: String, mesh: Mesh, t: Transform3D) -> void:
	var d := slot(m); var w := at * t; var nb := w.basis.inverse().transposed()
	for s in mesh.get_surface_count():
		var a := mesh.surface_get_arrays(s); var base: int = d[0].size()
		var vs: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var ns: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
		for i in vs.size():
			d[0].append(w * vs[i]); d[1].append((nb * ns[i]).normalized())
		for i in a[Mesh.ARRAY_INDEX]: d[2].append(base + i)
func tri(m: String, a: Vector3, b: Vector3, c: Vector3) -> void:
	var d := slot(m); var n := (at.basis * (b - a).cross(c - a)).normalized()
	for q in [[a, b, c, -n], [a, c, b, n]]:
		for i in 3:
			d[2].append(d[0].size()); d[0].append(at * (q[i] as Vector3)); d[1].append(q[3])
func box(m: String, size: Vector3, pos := Vector3.ZERO, rot := Vector3.ZERO) -> void:
	var b := BoxMesh.new(); b.size = size; put(m, b, pos, rot)
func cyl(m: String, r: float, h: float, pos := Vector3.ZERO, rot := Vector3.ZERO, top := -1.0, sides := 10, scl := Vector3.ONE) -> void:
	var c := CylinderMesh.new(); c.bottom_radius = r; c.top_radius = r if top < 0 else top; c.height = h; c.radial_segments = sides; c.rings = 0
	put(m, c, pos, rot, scl)
func ball(m: String, r: float, pos := Vector3.ZERO, scl := Vector3.ONE, sides := 9, rings := 5, rot := Vector3.ZERO) -> void:
	var b := SphereMesh.new(); b.radius = r; b.height = r * 2; b.radial_segments = sides; b.rings = rings
	put(m, b, pos, rot, scl)
func ring(m: String, i: float, o: float, pos := Vector3.ZERO, rot := Vector3.ZERO, seg := 16, sides := 5, scl := Vector3.ONE) -> void:
	var t := TorusMesh.new(); t.inner_radius = i; t.outer_radius = o; t.rings = seg; t.ring_segments = sides
	put(m, t, pos, rot, scl)
# a rod between two points
func rod(m: String, a: Vector3, b: Vector3, r: float, r2 := -1.0, sides := 6) -> void:
	var c := CylinderMesh.new(); c.bottom_radius = r; c.top_radius = r if r2 < 0 else r2; c.height = a.distance_to(b); c.radial_segments = sides; c.rings = 0
	var y := (b - a).normalized(); var bs := Basis()
	if absf(y.y) < .9999: bs = Basis(Quaternion(Vector3.UP, y))
	put_at(m, c, Transform3D(bs, (a + b) * .5))
func rope(m: String, pts: Array, r: float, sides := 5) -> void:
	for i in pts.size() - 1: rod(m, pts[i], pts[i + 1], r, -1.0, sides)
# flat shape from x,y pairs, seen from both sides
func flat(m: String, xy: Array, z: float, off := Vector2.ZERO) -> void:
	var p := PackedVector2Array()
	for i in range(0, xy.size(), 2): p.append(Vector2(xy[i], xy[i + 1]) + off)
	var t := Geometry2D.triangulate_polygon(p)
	if t.is_empty(): printerr("BAD SHAPE ", m, xy)
	for i in range(0, t.size(), 3):
		tri(m, Vector3(p[t[i]].x, p[t[i]].y, z), Vector3(p[t[i + 1]].x, p[t[i + 1]].y, z), Vector3(p[t[i + 2]].x, p[t[i + 2]].y, z))
func disc(m: String, r: float, z: float, off: Vector2, n := 14) -> void:
	var a := []
	for i in n: a += [cos(i * TAU / n) * r, sin(i * TAU / n) * r]
	flat(m, a, z, off)
func star(m: String, r: float, z: float, off: Vector2, points := 5) -> void:
	var a := []
	for i in points * 2:
		var q := r if i % 2 == 0 else r * .45; var g := PI / 2 + i * PI / points
		a += [cos(g) * q, sin(g) * q]
	flat(m, a, z, off)
func mesh() -> ArrayMesh:
	var am := ArrayMesh.new()
	for m in data:
		var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = data[m][0]; a[Mesh.ARRAY_NORMAL] = data[m][1]; a[Mesh.ARRAY_INDEX] = data[m][2]
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); am.surface_set_material(am.get_surface_count() - 1, M[m])
	return am

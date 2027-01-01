extends SceneTree
# Writes the real shape of everything held, for dev/hands/fit.py: bash dev/hands/fit.sh. Headless.
const THINGS := {"tankard":["res://items/tankard.tscn","."],"teacup":["res://items/teacup.tscn","."],"glass":["res://items/bliss_glass.tscn","."],"joint":["res://items/joint.tscn","."],"pipe":["res://items/long_pipe.tscn","."],"can":["res://items/watering_can.tscn","."],
	"rod":["res://items/fishing_rod.tscn","."],"letter":["res://items/letter.tscn","."],"lute":["res://items/lute.tscn","."],"wand":["res://player/wand.tscn","Grip"],"book":["res://grimoire/grimoire.tscn","Book"]}
const OUT := ["Arm","Own","Line","Lure","Float","Tip","Beer","BeerTop","Lace","Tea","Drink","Dregs","Motes","TripHum"]
func _initialize() -> void:
	var all := {}
	for n in THINGS:
		var s: Node = load(THINGS[n][0]).instantiate(); var top: Node3D = s.get_node(THINGS[n][1]) if THINGS[n][1] != "." else s; var parts := []
		walk(top, Transform3D.IDENTITY, parts, true)
		all[n] = {"parts":parts}
		if s is Node3D and "rest_position" in s: all[n]["poses"] = [pose(s.rest_position, s.rest_degrees), pose(s.mouth_position, s.mouth_degrees)]
		s.free()
	var f := FileAccess.open("res://dev/isolated/held59.json", FileAccess.WRITE); f.store_string(JSON.stringify(all)); f.close(); print("DUMPED ", all.keys()); quit()
func pose(p: Vector3, d: Vector3) -> Array: var b := Basis.from_euler(d*(PI/180.0)); return [b.x.x,b.y.x,b.z.x,p.x, b.x.y,b.y.y,b.z.y,p.y, b.x.z,b.y.z,b.z.z,p.z]
func walk(n: Node, t: Transform3D, parts: Array, top := false) -> void:
	if String(n.name) in OUT: return
	if n is Node3D and not top: t = t * n.transform
	if n is MeshInstance3D and n.mesh:
		var v := []; var idx := []; var o := 0
		for i in n.mesh.get_surface_count():
			var a: Array = n.mesh.surface_get_arrays(i); var p: PackedVector3Array = a[0]
			for q in p: q = t*q; v.append_array([snappedf(q.x,1e-5),snappedf(q.y,1e-5),snappedf(q.z,1e-5)])
			var k = a[Mesh.ARRAY_INDEX]
			if k == null or k.is_empty(): k = range(p.size())
			for q in k: idx.append(o+q)
			o += p.size()
		parts.append({"name":String(n.name),"v":v,"f":idx})
	for c in n.get_children(): walk(c, t, parts)

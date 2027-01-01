extends SceneTree
# Turns dev/hands/grips.json into player/wizard/grips/*.tres, seen from the node of the arm in each scene. Headless, by fit.sh.
const THINGS := {"tankard":["res://items/tankard.tscn","."],"joint":["res://items/joint.tscn","."],"pipe":["res://items/long_pipe.tscn","."],"wand":["res://player/wand.tscn","Grip"],"pet":["res://props/petting_hand.tscn","Arm"]}
func _initialize() -> void:
	var all: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://dev/hands/grips.json")); DirAccess.make_dir_recursive_absolute("res://player/wizard/grips")
	for n in all:
		if not THINGS.has(n): continue
		var s: Node = load(THINGS[n][0]).instantiate(); var top: Node3D = s.get_node(THINGS[n][1]) if THINGS[n][1] != "." else s; var own: Node3D = s.find_child("Arm" if n == "pet" else "Own", true, false); var t := Transform3D.IDENTITY; var k: Node = own
		while k != top: t = (k as Node3D).transform*t; k = k.get_parent()
		var g: Dictionary = all[n]; var b: Array = g.basis; var place := Transform3D(Basis(v(b[0]),v(b[1]),v(b[2])), v(g.origin)); var back := t.affine_inverse(); var r := HandGrip.new()
		# the hand swivels around the place it was fitted at, and the node of the arm lies there
		r.place = back*place; r.axis = (back.basis*v(g.axis)).normalized(); r.play = g.play; r.closed = PackedFloat32Array(g.closed); r.open = PackedFloat32Array(g.open)
		print("GRIP ", n, " node is off by ", snappedf((t.origin-v(g.at)).length(), .0001), " saved ", error_string(ResourceSaver.save(r, "res://player/wizard/grips/%s.tres" % n))); s.free()
	quit()
func v(a: Array) -> Vector3: return Vector3(a[0], a[1], a[2])

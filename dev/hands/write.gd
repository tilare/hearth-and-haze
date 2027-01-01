extends SceneTree
# Turns dev/hands/grips.json into player/wizard/grips/*.tres, seen from the node of the arm in each scene. Headless, by fit.sh.
# file: grip, scene, what the grip is measured from, the node of the arm, whether it is the mirror image: a left hand
const THINGS := {"tankard":["tankard","res://items/tankard.tscn",".","Hand/Own",false],"joint":["joint","res://items/joint.tscn",".","Hand/Own",false],"pipe":["pipe","res://items/long_pipe.tscn",".","Hand/Own",false],"wand":["wand","res://player/wand.tscn","Grip","Grip/Own",false],"pet":["pet","res://props/petting_hand.tscn","Arm","Arm",false],
	"teacup":["teacup","res://items/teacup.tscn",".","Hand/Own",false],"glass":["glass","res://items/bliss_glass.tscn",".","Hand/Own",false],"can":["can","res://items/watering_can.tscn",".","Hand/Own",false],"rod":["rod","res://items/fishing_rod.tscn",".","Hand/Own",false],"letter":["letter","res://items/letter.tscn",".","Hand/Own",false],
	"book_r":["book","res://grimoire/grimoire.tscn","Book","Book/RightHalf/Hand/Own",false],"book_l":["book","res://grimoire/grimoire.tscn","Book","Book/LeftHalf/Hand/Own",true],"strum":["strum","res://items/lute.tscn",".","Hand/RightHand/Own",false],"neck":["neck","res://items/lute.tscn",".","Hand/LeftHand/Own",true],"below":["below","res://items/lute.tscn",".","Hand/LeftHand/Below",true],
	"free_r":["free","",".",".",false],"free_l":["free","",".",".",true]}
func _initialize() -> void:
	var all: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://dev/hands/grips.json"))
	DirAccess.make_dir_recursive_absolute("res://player/wizard/grips")
	for n in THINGS:
		if all.has(THINGS[n][0]): write(n, THINGS[n], all[THINGS[n][0]])
	quit()
func write(n: String, w: Array, g: Dictionary) -> void:
	var s: Node = load(w[1]).instantiate() if w[1] else Node3D.new()
	var top: Node3D = s.get_node(w[2]) if w[2] != "." else s
	var own: Node3D = s.get_node(w[3])
	var t := Transform3D.IDENTITY
	var k: Node = own
	while k != top:
		t = (k as Node3D).transform*t
		k = k.get_parent()
	var b: Array = g.basis
	var place := Transform3D(Basis(v(b[0]),v(b[1]),v(b[2])), v(g.origin))
	var at := v(g.at)
	var ax := v(g.axis)
	var shut := PackedFloat32Array(g.closed)
	var wide := PackedFloat32Array(g.open)
	if w[4]:
		var m := Transform3D(Basis.from_scale(Vector3(-1,1,1)), Vector3.ZERO)
		place = m*place*m
		at.x = -at.x
		ax.x = -ax.x
		for i in range(0, shut.size(), 4):
			for j in [i+1, i+2]:
				shut[j] = -shut[j]
				wide[j] = -wide[j]
	# the hand swivels around the place it was fitted at, and the node of the arm lies there
	var back := t.affine_inverse()
	var r := HandGrip.new()
	r.place = back*place
	r.axis = (back.basis*ax).normalized()
	r.play = g.play
	r.closed = shut
	r.open = wide
	print("GRIP ", n, " node is off by ", snappedf((t.origin-at).length(), .0001), " saved ", error_string(ResourceSaver.save(r, "res://player/wizard/grips/%s.tres" % n)))
	s.free()
func v(a: Array) -> Vector3: return Vector3(a[0], a[1], a[2])

extends "res://dev/shot86.gd"
# What was made anew after that. see87 <time> <node:height of look:distance:degrees around it, 0 is its front:height of camera:field of view> ...
# The front of a prop is its +Z; the node is looked for by name in the whole tree.
func see87(a) -> void:
	await ready86(a[0]); var i := 0
	for q in a.slice(1):
		var s: PackedStringArray = q.split(":"); var n: Node3D = main.find_child(s[0], true, false)
		if n == null: print("no node ", s[0]); continue
		var o := n.global_transform.orthonormalized()
		var g := deg_to_rad(float(s[3])); var to := o * V(0, float(s[1]), 0); var d := float(s[2]); i += 1
		if float(s[1]) == 0.0 and n is VisualInstance3D: to = n.global_transform * (n as VisualInstance3D).get_aabb().get_center()
		var from := to + o.basis * V(sin(g)*d, 0, cos(g)*d); from.y = to.y + float(s[4])
		await cam33(from, to, float(s[5]), "s7_%s%d_%s" % [s[0], i, a[0]])
# eye87 <time> <name:from:to:field of view> ...  the same with places in the room, x,y,z
func eye87(a) -> void:
	await ready86(a[0])
	for q in a.slice(1):
		var s: PackedStringArray = q.split(":"); var v := func(t: String) -> Vector3: var c := t.split_floats(","); return V(c[0], c[1], c[2])
		await cam33(v.call(s[1]), v.call(s[2]), float(s[3]), "s7_%s_%s" % [s[0], a[0]])

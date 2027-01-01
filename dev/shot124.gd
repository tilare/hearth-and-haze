extends "res://dev/shot112.gd"
# sun124 <clock> <degrees> <weather> [compass height]: the sky toward the sun, or toward a place of its own
func sun124(a) -> void:
	await calm("day", a[2]); var C = root.get_node("Climate"); C.speed = 0; C.clock = float(a[0]); await secs(1.5); var R = main.get_node("RoomEnvironment"); var e := V(0,1.75,-8.9); var s: Vector2 = R._along(R.SUN_PATH)
	if a.size() > 4: s = Vector2(float(a[3]), float(a[4]))
	await cam33(e, e + R._direction(s)*50.0, float(a[1]), "su_%s_%s_%s%s" % [a[0], a[1], a[2], "_"+a[3] if a.size() > 4 else ""])
# water125 <night> <clock> <name:from:to:field of view> ...  water under sun or moon from anywhere, x,y,z
func water125(a) -> void:
	await calm("day", "clear"); var C = root.get_node("Climate"); C.speed = 0; C.nights = int(a[0]); C.clock = float(a[1]); await secs(2.0)
	for q in a.slice(2):
		var s: PackedStringArray = q.split(":"); var v := func(t: String) -> Vector3: var c := t.split_floats(","); return V(c[0], c[1], c[2])
		await cam33(v.call(s[1]), v.call(s[2]), float(s[3]), "wa_%s_%s_%s" % [a[0], a[1], s[0]])
# gleam125 <clock>: brass and glass in the room, without and with the mirrored evening
func gleam125(a) -> void:
	await calm("sunset", "clear"); var C = root.get_node("Climate"); C.speed = 0; C.clock = float(a[0]); await secs(2.0); var R = main.get_node("RoomEnvironment"); R.set_process(false); var now: Vector4 = Vector4(R.GLEAM.r, R.GLEAM.g, R.GLEAM.b, 0)
	for on in [0, 1]:
		RenderingServer.global_shader_parameter_set(&"evening_light", now * on)
		for q in [["table", V(1.9,1.35,2.6), V(3.1,.95,3.6), 50], ["shelf", V(2.0,1.75,2.6), V(3.6,1.75,3.9), 42], ["kettle", V(-3.6,1.5,.6), V(-5.0,1.0,1.6), 45], ["hour", V(-1.3,1.4,-3.3), V(-1.86,1.1,-4.48), 45], ["horn", V(-2.0,1.5,2.0), V(-3.9,1.2,3.0), 45], ["orrery", V(.6,1.7,1.6), V(0,3.3,0), 60]]: await cam33(q[1], q[2], q[3], "gl_%s_%d" % [q[0], on])

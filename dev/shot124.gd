extends "res://dev/shot112.gd"
# sun124 <clock> <degrees> <weather> [compass height]: the sky toward the sun, or toward a place of its own
func sun124(a) -> void:
	await calm("day", a[2]); var C = root.get_node("Climate"); C.speed = 0; C.clock = float(a[0]); await secs(1.5); var R = main.get_node("RoomEnvironment"); var e := V(0,1.75,-8.9); var s: Vector2 = R._along(R.SUN_PATH)
	if a.size() > 4: s = Vector2(float(a[3]), float(a[4]))
	await cam33(e, e + R._direction(s)*50.0, float(a[1]), "su_%s_%s_%s%s" % [a[0], a[1], a[2], "_"+a[3] if a.size() > 4 else ""])

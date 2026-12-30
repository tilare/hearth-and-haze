extends "res://dev/shot92.gd"
# Kitchen, mirror, hammock, bottles and rod made anew. SHOT=shot94 bash dev/snap.sh
func from94(o: Transform3D, a: Vector3, b: Vector3, f: float, n: String) -> void: await cam33(o*a, o*b, f, n)
# the cabinet open, the stove lit: kitchen94 <time>
func kitchen94(a) -> void:
	await calm(a[0], "clear"); var k = N("Kitchen"); k.perform(&"cabinet", [true], false); await secs(1.5); var o: Transform3D = k.global_transform
	await from94(o, V(.45,1.85,1.35), V(.67,1.85,-.2), 55, "k4_1"); await from94(o, V(1.1,1.95,.75), V(.75,1.86,-.2), 48, "k4_2"); k.perform(&"choose", [1], false); await secs(5.0); await from94(o, V(-.6,.95,1.5), V(-.62,.60,.2), 50, "k4_3"); await from94(o, V(-.15,.75,1.05), V(-.45,.52,.3), 42, "k4_4")
# mirror, hammock and armchair from near: rest94 <time>
func rest94(a) -> void:
	await calm(a[0], "clear"); N("Cat").hide(); var m: Transform3D = N("Mirror").global_transform.orthonormalized(); var h: Transform3D = N("Hammock").global_transform.orthonormalized(); var c: Transform3D = N("Armchair").global_transform.orthonormalized()
	await from94(m, V(-.5,1.5,2.6), V(0,1.15,0), 58, "r4_m1"); await from94(m, V(-.35,1.95,.95), V(-.1,2.0,0), 58, "r4_m2"); await from94(m, V(-1.0,.75,1.2), V(-.1,.45,0), 58, "r4_m3")
	await from94(h, V(.3,1.7,2.9), V(0,.8,0), 60, "r4_h1"); await from94(h, V(1.1,1.5,1.1), V(.7,.85,0), 60, "r4_h2"); await from94(h, V(-1.0,1.35,1.2), V(-.75,.65,0), 60, "r4_h3")
	await from94(c, V(-.9,1.35,1.6), V(0,.6,0), 52, "r4_c1"); await from94(c, V(.65,1.15,.95), V(.3,.62,.2), 55, "r4_c2"); await from94(c, V(.25,1.6,.7), V(0,1.0,-.35), 60, "r4_c3")
# the same from very near: near94 <time>
func near94(a) -> void:
	await calm(a[0], "clear"); N("Cat").hide(); var m: Transform3D = N("Mirror").global_transform.orthonormalized(); var h: Transform3D = N("Hammock").global_transform.orthonormalized(); var c: Transform3D = N("Armchair").global_transform.orthonormalized()
	await from94(m, V(.1,1.95,.75), V(.0,2.1,0), 50, "n4_1"); await from94(m, V(-.75,.45,.75), V(-.3,.2,0), 50, "n4_2"); await from94(h, V(1.35,1.35,.75), V(1.05,1.0,0), 50, "n4_3"); await from94(h, V(.9,.45,1.2), V(.55,.2,0), 50, "n4_4"); await from94(h, V(0,1.1,.9), V(0,.55,.1), 55, "n4_5"); await from94(c, V(.1,1.3,.5), V(0,1.1,-.35), 60, "n4_6")
# bottles, perch, and the rod in its holder: small94 <time>
func small94(a) -> void:
	await calm(a[0], "clear"); var t: Transform3D = N("ApothecaryTable").global_transform.orthonormalized(); var p: Transform3D = N("RavenPerch").global_transform.orthonormalized(); var r: Transform3D = N("FishingSpot").global_transform.orthonormalized()
	await from94(t, V(-.3,1.2,.5), V(-.33,.95,-.25), 45, "s4_1"); await from94(t, V(.6,1.0,.2), V(.62,.87,-.24), 45, "s4_2")
	await from94(p, V(-.45,1.65,.75), V(-.05,1.4,.05), 50, "s4_3"); await from94(p, V(.35,1.0,.7), V(0,.75,.05), 50, "s4_4")
	await from94(r, V(.45,1.45,.75), V(0,1.1,.12), 50, "s4_5"); await from94(r, V(.25,1.5,.55), V(0,1.25,.05), 40, "s4_6"); await from94(r, V(-.5,1.0,.75), V(0,.97,.12), 45, "s4_7"); await from94(r, V(1.5,1.7,1.9), V(0,1.6,-.4), 55, "s4_8")
# the moths, dozing and at work: moths94 <time>
func moths94(a) -> void:
	await calm(a[0], "clear"); var l = N("MagicLantern"); var h: Transform3D = l.get_node("Hanging").global_transform.orthonormalized(); await from94(h, V(-.75,-.15,1.0), V(-1.25,.10,0), 38, "m4_1"); await from94(h, V(.95,-.2,.9), V(1.27,.10,0), 38, "m4_2"); l.perform(&"set", [true, false], false); await secs(.9)
	await from94(h, V(-.75,-.15,1.0), V(-1.25,.10,0), 38, "m4_3"); await from94(h, V(-.6,-.5,3.4), V(0,-.1,0), 50, "m4_4")
# from very near: tiny94 <time>
func tiny94(a) -> void:
	await calm(a[0], "clear"); var t: Transform3D = N("ApothecaryTable").global_transform.orthonormalized(); var p: Transform3D = N("RavenPerch").global_transform.orthonormalized(); var r: Transform3D = N("FishingSpot").global_transform.orthonormalized()
	await from94(t, V(-.36,1.05,.12), V(-.36,.95,-.25), 45, "t4_1"); await from94(t, V(.62,.93,.05), V(.62,.875,-.24), 42, "t4_2"); await from94(p, V(-.2,1.62,.40), V(-.12,1.44,0), 50, "t4_3"); await from94(p, V(.25,1.2,.45), V(0,1.05,.05), 50, "t4_4"); await from94(r, V(.2,1.42,.22), V(0,1.24,.04), 45, "t4_5"); await from94(r, V(-.22,1.2,.5), V(0,1.0,.2), 45, "t4_6")

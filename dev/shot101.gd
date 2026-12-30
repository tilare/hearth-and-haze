extends "shot87.gd"
# Armchair, doorway and bar. SHOT=shot101: near101 parts of the armchair from close by; sill101 <time>; bar101
func near101(a) -> void:
	await ready86(a[0] if a.size() else "day"); var c: Node3D = main.find_child("Armchair", true, false); var g := func(p: Vector3) -> Vector3: return c.to_global(p)
	await cam33(g.call(V(.25,1.45,.45)), g.call(V(0,1.25,-.45)), 42, "n1_crest"); await cam33(g.call(V(-.45,1.55,-1.0)), g.call(V(-.25,1.15,-.48)), 42, "n1_crestback"); await cam33(g.call(V(.75,.30,1.0)), g.call(V(.30,.17,.40)), 42, "n1_legs"); await cam33(g.call(V(.85,.25,-1.0)), g.call(V(.35,.12,-.42)), 42, "n1_hind"); await cam33(g.call(V(-.30,.95,1.05)), g.call(V(-.40,.62,.42)), 42, "n1_scroll"); await cam33(g.call(V(0,1.18,.04)), g.call(V(.35,.60,.55)), 75, "n1_eyes")
func sill101(a) -> void:
	await ready86(a[0]); var n: String = "s1_" + a[0] + "_"
	await cam33(V(0,1.6,-3.7), V(0,0,-5.8), 60, n+"in"); await cam33(V(.5,.9,-4.9), V(0,0,-5.6), 60, n+"near"); await cam33(V(-.5,.55,-5.0), V(-1.15,.02,-5.6), 60, n+"left"); await cam33(V(.5,.55,-5.0), V(1.15,.02,-5.6), 60, n+"right"); await cam33(V(0,1.3,-7.4), V(0,0,-5.6), 60, n+"out"); await cam33(V(-.9,.14,-5.1), V(.6,0,-5.8), 60, n+"low")
func bar101(_a) -> void:
	await in74("night"); await skip74(0, 20)
	await c74(V(1.12,.20,.20), V(1.30,.11,.075), 50, "b1_keg"); await c74(V(1.40,.16,.02), V(1.285,.105,.09), 60, "b1_kegback"); await c74(V(1.32,.22,-.06), V(1.50,.20,-.12), 50, "b1_bottles"); await c74(V(1.36,.31,.30), V(1.50,.29,.32), 60, "b1_bottles2"); await c74(V(1.10,.24,.42), V(1.50,.22,-.30), 45, "b1_along"); await c74(V(1.10,.24,-.45), V(1.50,.22,.25), 45, "b1_along2")
# The README's picture among the mushrooms
func tiny101(_a) -> void:
	await ready86("night"); main.get_node("Hud").hide(); pl.get_node("Head/Camera/Hands").hide(); var T = root.get_node("Trips"); T.begin(T.all.filter(func(t): return str(t.id) == "wisecaps")[0]); T.make_small(); T._elapsed = 60.0; await secs(6.0)
	await cam33(V(.3,.28,1.0), V(3.2,.75,.0), 74, "m1_a"); await cam33(V(.2,.28,-1.2), V(3.0,.75,.9), 74, "m1_b"); await cam33(V(.9,.25,2.6), V(2.6,.7,-.6), 74, "m1_c"); await cam33(V(3.4,.28,-1.6), V(1.8,.7,1.6), 74, "m1_d")

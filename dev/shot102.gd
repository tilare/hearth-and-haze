extends "shot87.gd"
# Wisecaps. SHOT=shot102: room102 <time> <share of the peak> <wave 0..1> [names]; odd102 <time>; tree102 <time> <along ...>; eyes102 <seconds ...>; stare102 <time>; dose102 <time>; bell102
func wise102(share: float, wave: float) -> void:
	T = root.get_node("Trips"); var t = T.all.filter(func(x): return str(x.id) == "wisecaps")[0]; T.begin(t); T.skip_stage(); await secs(.1); T._elapsed = t.peak_seconds*share; var G = main.find_child("GreatTree", true, false); G._begins = -1.0
	T.set_process(false); T.stage = 2; T.strength = lerpf(t.wave_rest, 1.0, wave); T.wave = wave; T._peak_reached = share; T._update_shaders(); await secs(1.5)
const VIEWS := [["door",Vector3(.2,1.6,-3.6),Vector3(-.3,1.2,4.5),75],["hearth",Vector3(-1.6,1.6,1.2),Vector3(4.6,1.2,-.2),72],["kitchen",Vector3(2.2,1.6,-1.0),Vector3(-4.8,1.0,1.3),72],["arch",Vector3(0,1.6,3.0),Vector3(0,1.4,-5.6),75],["up",Vector3(-1.2,1.6,2.4),Vector3(1.6,4.6,-2.0),75],["floor",Vector3(-3.2,.95,-.6),Vector3(-4.6,.1,-2.6),60]]
func room102(a) -> void:
	await ready86(a[0]); await wise102(float(a[1]), float(a[2]))
	for v in VIEWS:
		if a.size() > 3 and not v[0] in a.slice(3): continue
		await cam33(v[1], v[2], v[3], "g_%s_%s_%s" % [v[0], a[0], a[2]])
func odd102(a) -> void:
	await ready86(a[0]); await wise102(.2, 0); T._elapsed = 60.0; await secs(5.0)
	await cam33(V(-3.9,1.3,-.6), V(-5.3,.12,-.4), 50, "g_odd_"+a[0]); await cam33(V(-4.95,.16,-.25), V(-5.358,.05,-.1), 40, "g_oddnear_"+a[0]); await cam33(V(-4.4,.144,-.45), V(-5.3,.12,-.35), 60, "g_oddlow_"+a[0])
func tree102(a) -> void:
	await ready86(a[0]); await wise102(.45, .7); var G = main.find_child("GreatTree", true, false)
	for k in a.slice(1):
		G._begins = .45 - float(k)*G.SECONDS/T.current.peak_seconds; await secs(.6)
		await cam33(V(-2.9,1.6,3.1), V(.5,2.0,-.4), 82, "g_tree_%s_%s" % [a[0], k]); await cam33(V(.9,1.6,.7), V(-.6,3.2,-.9), 80, "g_under_%s_%s" % [a[0], k])
func eyes102(a) -> void:
	await ready86("night"); await wise102(.5, .6); var E = main.find_child("ClosedEyes", true, false); E.set_process(false); E.show(); E._look.set_shader_parameter("strength", .9)
	for k in a: E._look.set_shader_parameter("closed", float(k)); await secs(1.2); await cam33(V(1.9,1.2,1.5), V(4.6,.8,0), 72, "g_eyes_"+k)
func stare102(a) -> void:
	await ready86(a[0]); await wise102(.3, .3); var L = main.find_child("LivingRoom", true, false)
	L.set_process(false); var spot := V(-3.9,1.7,-3.6); RenderingServer.global_shader_parameter_set("trip_stare", Vector4(spot.x,spot.y,spot.z,1.0)); await cam33(V(-1.0,1.6,-1.0), spot, 70, "g_stare_"+a[0])
	spot = V(.9,.02,-2.8); RenderingServer.global_shader_parameter_set("trip_stare", Vector4(spot.x,spot.y,spot.z,1.0)); await cam33(V(0,1.6,-.9), spot, 70, "g_starefloor_"+a[0])
func dose102(a) -> void:
	await ready86(a[0]); var t = main.find_child("ApothecaryTable", true, false); var D = main.find_child("WisecapsDose", true, false); var g := func(p: Vector3) -> Vector3: return t.to_global(p)
	await cam33(g.call(V(-.05,1.25,.55)), g.call(V(0,.94,-.2)), 45, "g_dose0_"+a[0]); D._lift(1.0); D._pull(1.0); await cam33(g.call(V(-.05,1.25,.55)), g.call(V(0,.98,-.2)), 50, "g_dose1_"+a[0])
func near102(a) -> void:
	await ready86(a[0]); await wise102(.2, .1); var i := 0
	for f in main.find_child("Fungi", true, false).get_children():
		if (f.is_in_group("grove_fern") and f.get_child(0).scale.x > .7) or f.get_child(0).scale.x > .8:
			i += 1; if i > 6: return
			var p: Vector3 = f.global_position; var o := -V(p.x,0,p.z).normalized(); await cam33(p + o*1.1 + V(0,.9,0), p + V(0,.25,0), 55, "g_near%d" % i)
# the picture of README.md
func readme102(a) -> void:
	await ready86(a[0]); await wise102(.2, .55); await cam33(V(-1.9,1.35,2.2), V(2.6,.7,-1.6), 74, "g_r1"); await cam33(V(1.4,1.1,-2.4), V(-4.2,.8,1.6), 72, "g_r2"); await cam33(V(-.4,1.0,1.4), V(-3.6,1.0,-3.4), 72, "g_r3"); await cam33(V(-1.6,1.2,-1.6), V(1.2,.9,-5.2), 72, "g_r4")

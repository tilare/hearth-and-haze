extends "shot21.gd"
# The small spells: stove, balcony lantern, magic lantern.
func small0(_a) -> void:
	await sky("night","clear"); await secs(.5); var k = N("Kitchen"); eye(k.to_global(V(.3,1.62,1.5)),k.to_global(V(.1,.85,0))); await secs(.4); await snap("sm0"); eye(k.to_global(V(-.6,1.0,1.4)),k.to_global(V(-.75,.45,0))); await secs(.4); await snap("sm1")
	var l = main.find_child("TableLantern",true,false); print("lantern ", l.global_position); var c = main.find_child("RockingChair",true,false); print("chair eye ", c.get_node("Seat").eye.global_position); eye(c.get_node("Seat").eye.global_position, l.get_node("%LanternFlame").global_position); await secs(.4); await snap("sm2")
	var m = N("MagicLantern"); var a = N("Armchair").get_node("Seat").eye.global_position; eye(a, m.get_node("CordUse").global_position); await secs(.4); await snap("sm3"); eye(V(-.6,1.65,-.2),m.get_node("%Lens").global_position); await secs(.4); await snap("sm4"); print("cord ", m.get_node("CordUse").global_position, " lens ", m.get_node("%Lens").global_position, " chair ", a)
func smallstove(_a) -> void:
	await sky("night","clear"); await secs(.5); var k = N("Kitchen"); eye(k.to_global(V(.25,1.62,1.75)),k.to_global(V(-.15,.75,0))); await secs(.3); k.get_node("Tin2").interact(); await frames(.35, 2.0, .15, "ss")
func smallwick(_a) -> void:
	await sky("night","clear"); await secs(.5); var l = main.find_child("TableLantern",true,false); var c = main.find_child("RockingChair",true,false); eye(c.get_node("Seat").eye.global_position+V(-.1,.05,.1), l.get_node("%LanternFlame").global_position+V(0,.1,0)); await secs(.3); l.get_node("Interactable").interact(); await frames(.35, 1.5, .1, "sw"); await secs(.8); l.get_node("Interactable").interact(); await frames(.3, .8, .08, "sx")
func smallleap(_a) -> void:
	await sky("night","clear"); await secs(.5); var m = N("MagicLantern"); var a = N("Armchair").get_node("Seat").eye.global_position; eye(a, m.get_node("CordUse").global_position+V(.5,.3,0)); await secs(.3); m.get_node("CordUse").interact(); await frames(.4, 3.3, .2, "sl")
func tea(_a) -> void:
	await sky("day","clear"); await secs(.5); var k = N("Kitchen"); eye(k.to_global(V(-.35,1.5,.62)),k.to_global(V(-.42,1.09,-.02))); await secs(.3); k.get_node("Tin2").interact(); await frames(.2, 3.8, .24, "te")
func places(a) -> void:
	await sky("sunset","clear"); await secs(.5); pl.set_physics_process(true); pl.global_position = V(-.4,.02,1.8); pl.get_node("Head").rotation = Vector3(-.03,-.3,0); var T = root.get_node("Trips"); var b = pl.get_node("%Breakthrough"); T.begin(T.all.filter(func(t): return t.id == &"toad_venom")[0]); T._elapsed = 29.9; await secs(1.2)
	var mid: Array[TripPlace] = [b.find(StringName(a[0])),b.find(StringName(a[1])),b.find(StringName(a[2]))]; b.set_route(mid); b._place.set_shader_parameter("palette", float(a[3]))
	var i := 0
	for q in [22.0,38.0,54.0,70.0,86.0,101.0]: T._elapsed = q; await secs(1.2); b._forget_thought(); await secs(.1); await snap("pl_%s%d" % [mid[i/2].id, i%2]); i += 1
	T._elapsed = 30.0; b._stop = -1; await secs(3.4); await snap("pl_thought_"+a[0])

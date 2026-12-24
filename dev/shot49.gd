extends "shot48.gd"
# What visitors do with the things that live here: rod49 <time>  bath49 <time>  beam49  lap49 <time>  film49 (needs the internet). SHOT=shot49 bash dev/snap.sh
func guest47(called: String, worn: Dictionary, feet: Vector3, yaw: float, more := {}) -> Node:
	var g = super(called, worn, feet, yaw, more); var all = root.get_node("Party")._guests; g.id = 100 + all.size(); all[g.id] = g; return g
func rod49(a) -> void:
	await calm(a[0], "clear"); var o := outfits(); var R = N("FishingSpot"); var rod = R._rod; at(V(-1.2,.02,-6.6),0,0)
	guest47("Vera", o[1], V(1.0,0,-8.0), -.35, {"held": R._home, "variety": "3 ", "amount": 1.0, "eyes": V(1.0,1.6,-8.0)}); R._home.set_taken(true); rod.portal.open(V(1.0,1.6,-8.0), Basis(Vector3.UP,-.35)*V(0,0,-1)); await secs(2.5)
	await cam33(V(-1.2,1.9,-6.4),V(1.9,1.1,-10.0),62,"rod_wait_"+a[0]); await cam33(V(4.6,2.0,-7.2),V(1.6,1.5,-10.0),66,"rod_near_"+a[0])
	stood[0][1].variety = "6 " + str(load("res://fishing/catch_library.gd").of_kind(2)[0].id); stood[0][1].amount = 0.0; await secs(1.5); await cam33(V(3.6,1.6,-10.2),V(1.2,1.6,-8.9),66,"rod_fish_"+a[0])
func bath49(a) -> void:
	await calm(a[0], "clear"); var o := outfits(); var T = N("HotTub"); at(V(-1.0,.02,-6.6),0,0); var s = T.get_node("WaterSeats").get_children()
	for i in 2: on48(["Vera","Vito"][i], o[i], s[i])
	var f: Vector3 = T.to_global(V(.1,.18,.3)); guest47("Vic", o[2], f, 1.2, {"eyes": f+V(0,1.6,0)}); await secs(3.0); var m: Vector3 = T.global_position
	await cam33(m+V(1.9,2.2,1.9),m+V(0,.9,0),58,"bath_"+a[0]); await cam33(m+V(.2,2.9,.6),m+V(0,.8,0),60,"bath_top_"+a[0])
func beam49(_a) -> void:
	await calm("night", "clear"); var o := outfits(); var l = N("MagicLantern"); l.perform(&"set", [true, true], true); await secs(3.5); at(V(2.2,.02,.19),0,0); pl.set_process(false)
	for i in 2: guest47(["Vera","Vito"][i], o[i], [V(1.75,0,.45),V(2.5,0,-.35)][i], -.6)
	await secs(2.0); await cam33(V(1.3,1.9,-.9),V(3.3,2.2,-2.0),66,"beam"); print("HEADS ", l._sheet_material.get_shader_parameter("heads"))
func lap49(a) -> void:
	await calm(a[0], "clear"); root.get_node("Party").is_there = true; var o := outfits(); var s = N(a[1]) if N(a[1]) else null; if not s: s = main.find_child(a[1], true, false)
	var seat = s.find_children("*", "", true, false).filter(func(x): return "eye" in x and "exit" in x)[0]; on48("Vera", o[0], seat); await secs(1.5); var c = N("Cat"); c._lap_in = -30.0; at(V(-2,.02,3.5),2.5,0); await secs(2.5); print("LAP ", c.on_lap, " of ", c._lap_of, " offered ", c._lap_use.enabled)
	var e: Vector3 = seat.eye.global_position; var f := Basis(Vector3.UP, seat.facing_yaw()); await cam33(e+f*V(.6,.1,-1.7),e+f*V(0,-.45,0),50,"lap_"+a[1]); await cam33(e+f*V(1.5,-.05,-.5),e+f*V(0,-.4,-.1),50,"lap2_"+a[1])
func film49(_a) -> void:
	await calm("night", "clear"); var l = N("MagicLantern"); var p = l.get_node("Picture"); l._leads = false; p.follow("aqz-KE-bpKQ", 60.0, true); l.perform(&"set", [true, true], false); var t := 0.0
	while t < 60 and not (p.film == "aqz-KE-bpKQ" and p.playing and absf(p.film_at - p._goal_now()) < 1.5): await secs(1); t += 1; if int(t) % 5 == 0: print("FILM t%d %s at %.1f goal %.1f playing %s ad %s" % [t, p.film, p.film_at, p._goal_now(), p.playing, p.in_ad])
	print("FILM together after ", t, " at %.1f goal %.1f" % [p.film_at, p._goal_now()]); await secs(5); print("FILM apart %.2f" % (p.film_at - p._goal_now()))
	p.follow("aqz-KE-bpKQ", 200.0, true); await secs(8); print("FILM after a jump, apart %.2f playing %s" % [p.film_at - p._goal_now(), p.playing]); p.follow("aqz-KE-bpKQ", 210.0, false); await secs(3); print("FILM paused %s apart %.2f" % [not p.playing, p.film_at - p._goal_now()])
	p.follow("aqz-KE-bpKQ", 210.0, true); await secs(4); print("FILM on again %s" % p.playing); p.follow("", 0.0, false); await secs(2); print("FILM they are choosing, stopped %s" % (not p.playing)); p.follow("YE7VzlLtp-4", 30.0, true); await secs(18); print("FILM another %s playing %s apart %.2f ad %s" % [p.film, p.playing, p.film_at - p._goal_now(), p.in_ad])

extends "res://dev/shot87.gd"
# sheet100 <time>: the sheet on its ropes, rolled up and with a film (needs the internet), from the room, the armchair, below it, the arch and leaning in
func sheet100(a) -> void:
	await ready86(a[0]); var t: String = a[0]; var l = N("MagicLantern"); var h: Node3D = l.get_node("Hanging"); var seat: Node3D = N("Armchair").get_node("Eye"); var middle: Vector3 = l.get_node("SheetUse").global_position
	await cam33(V(-.9,1.75,1.5), V(3.0,2.0,-1.5), 72, "s0_up_"+t); await cam33(h.to_global(V(-.55,.35,1.0)), h.to_global(V(-1.05,.55,0)), 60, "s0_rope_"+t); await cam33(V(.9,2.1,1.0), V(1.95,2.15,1.7), 55, "s0_lamp_"+t)
	l.get_node("Picture").address = "https://www.youtube.com/watch?v=aqz-KE-bpKQ"; l._switch(true, false, false); await secs(14.0)
	await cam33(V(-.9,1.75,1.5), V(3.0,2.0,-1.5), 72, "s0_room_"+t); await cam33(seat.global_position, seat.global_position+N("Armchair").global_basis.z, 80, "s0_seat_"+t); await cam33(seat.global_position, middle, 70, "s0_film_"+t)
	await cam33(V(1.9,1.62,-.2), V(3.0,1.35,-2.6), 75, "s0_below_"+t); await cam33(V(.2,1.65,-3.6), V(3.4,1.5,-1.4), 72, "s0_arch_"+t); await cam33(h.to_global(V(.3,-1.0,.9)), h.to_global(V(.9,-1.2,0)), 60, "s0_hem_"+t); await cam33(l.get_node("LeanIn").global_position, middle, 54, "s0_lean_"+t)
	quit()

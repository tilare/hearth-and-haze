extends "res://dev/shot87.gd"
# rings90 <time>: the marks of beer on the table. eyes90 as eye87
func rings90(a) -> void:
	await ready86(a[0]); var T = N("ApothecaryTable"); for r in T.get_node("Visual/BeerRings").get_children(): r.show()
	await cam33(T.to_global(V(0,1.7,.9)), T.to_global(V(0,.85,0)), 60, "s7_rings"); await cam33(T.to_global(V(-.1,1.25,.6)), T.to_global(V(-.1,.85,.1)), 45, "s7_rings2")
func whatis90(a) -> void:
	await ready86("day"); var p := V(float(a[0]),float(a[1]),float(a[2]))
	for m in main.find_children("*","GeometryInstance3D",true,false):
		if not m.is_visible_in_tree(): continue
		var b: AABB = m.global_transform*m.get_aabb()
		if b.grow(.15).has_point(p) and b.size.length() < 4.0: print("NEAR ", main.get_path_to(m), " ", b)
	quit()
func sign90(a) -> void:
	await ready86(a[0]); var k = main.find_child("PubSign",true,false); print("SIGN vis ", k.visible); k.show(); await cam33(V(2.4,1.7,.6),V(4.5,2.75,2.45),30,"s7_sign"); await cam33(V(2.6,1.7,3.2),V(4.3,2.6,2.5),36,"s7_sign2")

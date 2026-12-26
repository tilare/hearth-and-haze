extends "shot30.gd"
# How things are held, as the player sees it: view <class>: own eyes at rest and in use, then before the mirror.
func wristbend(S: Skeleton3D, x: String) -> float:
	var h := S.find_bone("hand."+x); var l := S.find_bone("lowerarm."+x); var o := 1.0 if x == "l" else -1.0
	var hb := S.get_bone_global_pose(h).basis*S.get_bone_global_rest(h).basis.inverse(); var lb := S.get_bone_global_pose(l).basis*S.get_bone_global_rest(l).basis.inverse()
	return rad_to_deg((hb*Vector3(o,0,0)).angle_to(lb*Vector3(o,0,0)))
func wristroll(S: Skeleton3D, x: String) -> float:
	var h := S.find_bone("hand."+x); var l := S.find_bone("lowerarm."+x); var o := 1.0 if x == "l" else -1.0
	var hb := (S.get_bone_global_pose(h).basis*S.get_bone_global_rest(h).basis.inverse()).orthonormalized(); var lb := (S.get_bone_global_pose(l).basis*S.get_bone_global_rest(l).basis.inverse()).orthonormalized()
	var q := Basis(Quaternion((hb*Vector3(o,0,0)).normalized(), (lb*Vector3(o,0,0)).normalized()))*hb; return rad_to_deg((q*Vector3.UP).signed_angle_to(lb*Vector3.UP, (lb*Vector3(o,0,0)).normalized()))
var seenb := {}; var seenr := {}
# Free places: around the hearth and the corner between lute and hammock
func places31(_a) -> void:
	main.get_node("Hud").hide(); await sky("day","clear")
	at(V(1.2,.02,-2.4), -35, -12); await snap("pl_0")
	at(V(3.0,.02,-.2), -60, -14); await snap("pl_1")
	at(V(2.9,.02,-.1), -90, -5); await snap("pl_2")
	at(V(2.9,.02,-.1), -115, -14); await snap("pl_3")
func P31() -> Node: return main.get_node("PassersBy")
func jar(a) -> void:
	main.get_node("Hud").hide(); await sky("day","clear"); at(V(.9,.02,-2.9), -48, -14); await snap("j_room"); at(V(1.7,.02,-3.6), -60, -20); await snap("j_near")
	var j = N("JarUniverse"); j.stars = 12; E27().lean_requested.emit(j.get_node("LeanIn")); await secs(1.6); await snap("j_0"); j.tap(); await secs(.5); await snap("j_star"); j._go(1); await secs(.45); await snap("j_way"); await secs(2.5); await snap("j_1"); j._go(1); await secs(3.0); await snap("j_2"); j.tap(); await secs(.3); await snap("j_2tap")
func egg(_a) -> void:
	main.get_node("Hud").hide(); await sky("night","clear"); var e = N("MysteriousEgg"); at(V(2.6,.02,.6), -100, -14); await snap("e_room"); at(V(3.3,.02,.85), -98, -48); await snap("e_dark"); e.glow(); await secs(1.0); await snap("e_glow"); e.wiggle(); await secs(.35); await snap("e_wiggle")
# passer <dragon|witch> <along> <time> <fov>: from the balcony, then close by, then from the rug
func passer(a) -> void:
	main.get_node("Hud").hide(); await sky(str(a[2]),"clear"); seed(int(a[4]) if a.size() > 4 else 3); at(V(-.2,.02,-7.6), 0, 6); var p = P31(); p.send(StringName(a[0])); p._along = float(a[1]); await secs(.25)
	var f: Node3D = p._flyers[p.who]; var cam: Camera3D = pl._camera; var way := (f.global_position-cam.global_position).normalized(); at(V(-.2,.02,-7.6), -rad_to_deg(atan2(way.x,-way.z)), rad_to_deg(asin(way.y))); await secs(.1); await snap("p_%s_%s" % [a[0],a[1]])
	cam.fov = float(a[3]); await secs(.05); way = (f.global_position-cam.global_position).normalized(); at(V(-.2,.02,-7.6), -rad_to_deg(atan2(way.x,-way.z)), rad_to_deg(asin(way.y))); await secs(.05); cam.fov = float(a[3]); await snap("p_%s_%s_near" % [a[0],a[1]])
func eggnear(_a) -> void:
	main.get_node("Hud").hide(); await sky("night","clear"); var e = N("MysteriousEgg"); pl._camera.fov = 24; at(V(3.2,.02,.9), -95, -50); await secs(.1); pl._camera.fov = 24; pl._camera.look_at(e.global_position+V(0,.2,0)); await snap("en_dark"); e.glow(); await secs(1.0); pl._camera.look_at(e.global_position+V(0,.2,0)); pl._camera.fov = 24; await snap("en_glow")
func window31(_a) -> void:
	print("WINDOW ", root.size, " screen ", DisplayServer.screen_get_size(), " texture ", root.get_texture().get_size(), " camera ", pl._camera.keep_aspect, " ", pl._camera.fov); at(V(1.7,.02,-3.6), -60, -20); await snap("win"); E27().lean_requested.emit(N("JarUniverse").get_node("LeanIn")); N("JarUniverse").level = 2; await secs(3.0); await snap("win2")

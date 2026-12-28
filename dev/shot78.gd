extends "shot76.gd"
# The ground floor of the small house, in meters of somebody small. SHOT=shot78 bash dev/snap.sh
# home78 <time>: rooms; near78 <time>: things from close up; tiny78 <time>: the even smaller door
func house78(x: float, y: float, z: float) -> Vector3: return V(x*.09, .007+y*.09, z*.09)
func look78(a: Array, b: Array, fov: float, n: String) -> void: await c74(house78(a[0],a[1],a[2]), house78(b[0],b[1],b[2]), fov, "hm_"+n, "SmallDoor")
func enter78(time: String) -> Node:
	await calm(time, "clear"); main.get_node("Hud").hide(); await shrunk(); var h = main.get_node("TowerRoom/Props/SmallDoor"); pl.global_position = h.to_global(V(-.04,.01,.2)); await secs(.3); h._interactable.interact(); await secs(3.5); pl.global_position = h.to_global(house78(.3,.05,-4.0)); await secs(3.0); return h
func home78(a) -> void:
	await enter78(a[0])
	await look78([-.4,1.6,.9],[.1,1.2,-4],80,"door"); await look78([-1.5,1.6,-.2],[1.6,1.0,-3.2],80,"right"); await look78([1.2,1.6,-4.6],[-1.6,1.0,-.6],80,"back"); await look78([.6,1.6,-3.4],[-2.0,.9,-5.6],80,"stairs"); await look78([-1.95,1.6,-3.0],[-1.95,1.0,-6],80,"foot"); await look78([-1.0,1.7,-4.2],[1.8,1.0,-3.4],80,"kitchen"); await look78([-.6,1.6,-1.2],[-2.2,.8,-1.7],80,"bed"); await look78([0,1.6,-1.6],[.9,1.1,1.0],80,"table"); await look78([.2,1.6,-3.9],[1.4,1.0,-1.0],80,"hearth")
func near78(a) -> void:
	await enter78(a[0])
	await look78([-.2,1.3,-1.5],[1.9,.9,-1.45],55,"nfire"); await look78([-.4,1.4,-2.4],[2.0,1.1,-3.8],60,"nkitchen"); await look78([-1.0,1.3,-2.6],[-2.0,.6,-1.2],60,"nbed"); await look78([.2,1.35,-.3],[1.2,.9,.6],60,"ntable"); await look78([.3,1.5,-.5],[-1.7,1.0,.5],60,"nhooks"); await look78([-.1,1.5,-3.6],[-2.3,.7,-3.0],60,"nspool"); await look78([-1.95,1.65,-5.6],[1.0,2.6,-5.7],80,"nclimb"); await look78([.9,3.0,-5.7],[-2.0,.9,-5.7],80,"ndown"); await look78([-.4,1.2,-3.6],[-.4,2.6,-2.6],70,"nlamp")
func tiny78(a) -> void:
	var h = await enter78(a[0]); var s = h._home.get_node("SmallerDoor")
	await look78([.3,1.3,-3.6],[.6,.4,-5.1],50,"t_shut"); s._interactable.interact(); await secs(3.2); print("TINY open ", s._is_open, " at ", s._wizard.position, " said ", s._knocks)
	await look78([.3,1.3,-3.6],[.6,.4,-5.1],50,"t_open"); await look78([.55,.75,-4.0],[.6,.35,-5.1],45,"t_low"); await look78([.75,.42,-4.55],[.52,.28,-5.1],50,"t_face"); await look78([.56,.35,-4.98],[.56,.25,-5.7],80,"t_room"); await look78([1.1,.6,-4.3],[.5,.3,-5.1],45,"t_side")
	pl.global_position = h.to_global(house78(.50,.05,-4.0)); pl.get_node("Head").global_rotation = Vector3(-.55, h.global_rotation.y, 0); main.get_node("Hud").show(); s._interactable.interact(); await secs(1.0); await snap("hm_t_own")

extends "shot6.gd"
# Stage 7 screenshots. One function per line of shots.sh.
func boot() -> void:
	await super(); out = ProjectSettings.globalize_path("res://dev/s7_")
func N(n: String) -> Node: return main.get_node(P+n)
func V(x: float, y: float, z: float) -> Vector3: return Vector3(x,y,z)
func eye(from: Vector3, to: Vector3) -> void:
	pl.set_process(false); var h = pl.get_node("Head"); h.global_position = from; h.look_at(to)
func at(p: Vector3, yaw: float, pitch: float) -> void:
	pl.set_process(true); super(p, yaw, pitch)
func near(n: String, off: Vector3, aim: Vector3) -> void:
	var p: Node3D = N(n); eye(p.to_global(off), p.to_global(aim))
func looks(_a) -> void:
	near("Cat",V(.55,.6,1.0),V(0,.15,0)); await secs(.6); await snap("cat_sleep"); N("Cat").awake = 9; await secs(1.6); await snap("cat_awake"); near("Cat",V(-1.0,.7,-.5),V(0,.1,0)); await secs(.3); await snap("cat_back")
	near("Skull",V(.15,.38,.75),V(.05,.14,0)); await secs(1.5); await snap("skull"); near("Toad",V(.3,.95,1.2),V(0,.5,0)); await secs(.8); await snap("toad"); near("Toad",V(-1.2,1.1,.5),V(-.1,.4,0)); await secs(.3); await snap("toad_side")
func plant(_a) -> void:
	var p = N("MoodyPlant"); near("MoodyPlant",V(.6,1.1,1.5),V(.1,.5,0))
	for q in [["dry",.0,.2],["young",.6,.15],["mid",.6,.6],["bloom",.6,.999]]:
		p.water = q[1]; p.growth = q[2]; p._droop = p._wanted_droop(); await secs(.5); await snap("plant_"+q[0])
	near("MoodyPlant",V(.2,1.25,.75),V(0,.95,0)); await secs(.3); await snap("flower")
	await sky("night","clear"); await secs(.6); await snap("flower_night"); near("MoodyPlant",V(.5,1.45,1.35),V(0,.4,0)); use("MoodyPlant","CanUse"); await secs(1.2); await snap("can_held"); Input.action_press("use_item"); await secs(1.4); await snap("can_pour"); Input.action_release("use_item")
func raven(_a) -> void:
	var r = N("RavenPerch"); eye(V(-.5,1.6,-5.7), V(-1.3,1.45,-7.3)); await secs(.3); await snap("perch"); r.crumbs = 1.0; r._show_crumbs(); r.call_raven(); eye(V(-.5,1.6,-5.7), V(-3,3,-12))
	for i in 3: await secs(1.45); await snap("fly%d" % i)
	eye(V(-.6,1.6,-5.9), V(-1.3,1.5,-7.3)); await secs(1.65); await snap("land"); await secs(1.4); await snap("raven_talk")
	while r.state != 3: await process_frame
	await secs(1.2); eye(V(-.5,1.75,-6.6), V(-1.3,1.45,-7.3)); await secs(.2); await snap("raven_eat")
	while r._parcel == null: await process_frame
	await secs(1.8); await snap("raven_gift"); r._tray.interact(); await secs(1.5); await snap("letter")
func post(_a) -> void:
	var sh = N("TrinketShelf"); var Pr = root.get_node("Progress"); var RP = load("res://characters/raven_post.gd")
	for t in RP.trinkets(): E.trinket_taken.emit(t, V(-1.3,1.2,-7.3)); await secs(.05)
	for l in RP.letters(): Pr.discover(l.progress_id())
	for i in 4: sh._buttons += 1
	sh._show_buttons(); sh._refresh_letters(); await secs(3.8); at(V(-3.6,0,-.5), 85, 0); await secs(.3); await snap("shelf"); use("TrinketShelf","Interactable"); await secs(1.6); await snap("shelf_lean"); await act("shape_next"); await act("shape_next"); await secs(.9); await snap("shelf_lean2"); await act("put_away"); await secs(1); use("TrinketShelf","Rack"); await secs(1.4); await snap("l0")
	for i in 7: await act("shape_next"); await secs(.2); await snap("l%d" % (i+1))
func pet(_a) -> void:
	at(V(2.3,0,-.2), -100, -40); use("Cat","Interactable"); await secs(1.05); await snap("pet1"); await secs(.45); await snap("pet2"); await secs(1.0); await snap("pet3"); await act("put_away"); await secs(1)
	use("Armchair","Interactable"); await secs(1.6); N("Cat")._lap_in = -99.0; await secs(.35); await snap("lap_hop"); await secs(.7); pl.get_node("Head").rotation_degrees.x = -58; await secs(.8); await snap("lap1"); use("Cat","LapInteractable"); await secs(.55); await snap("lap2"); await secs(.4); await snap("lap3")
func spots(_a) -> void:
	for s in get_nodes_in_group("cat_spots"):
		N("Cat")._settle_at(s); N("Cat").set_process(false); var p: Node3D = s; eye(p.to_global(V(.7,1.0,1.7)), p.to_global(V(0,.1,0))); await secs(.35); await snap("spot_"+str(s.name)); eye(N("Cat/LeanIn").global_position, p.to_global(V(0,.16,.02))); await secs(.1); await snap("lean_"+str(s.name))
func talk(_a) -> void:
	at(V(1.2,0,2.7), 215, -14); await secs(.4); use("Skull","Interactable"); await secs(1.0); await snap("talk1"); await secs(3); N("Toad/Talker").say("Was I a wizard? Was the pond a moat? We can both do this all evening."); await secs(3.2); await snap("talk2"); at(V(-2,0,0), 200, 0); N("Toad/Talker").say("They took my name off the door. If there was a door."); await secs(2.4); await snap("talk_far"); at(V(1.2,0,1.2), 60, 0); N("Skull/Talker").say("Four. It had edges. I will give it edges."); await secs(1.6); await snap("talk_away")

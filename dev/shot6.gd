extends "shot4.gd"
var E; var T
func boot() -> void:
	out = ProjectSettings.globalize_path("res://dev/s6_")
	main = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0; AudioServer.set_bus_mute(0, true)
	await process_frame
	C = root.get_node("Climate"); C.speed = 0; E = root.get_node("Events"); T = root.get_node_or_null("Trips")
	pl = main.get_node("Player"); pl.set_physics_process(false); pl.physics_interpolation_mode = 2; tr = pl.get_node("Head/Camera/Mouth")
	var S = root.get_node("Settings"); S._loading = true; S.quality = 0
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	await secs(.6)
func run() -> void:
	await boot()
	var a := OS.get_cmdline_user_args()
	await call(a[0], a.slice(1)); quit()
func mug(_a) -> void:
	at(Vector3(.4,0,1.4), -60, -4); use("ApothecaryTable","Keg"); await secs(6.5); await snap("mug1")
	var tk = pl.get_node("Head/Camera/Hands").home.item; var cam := Camera3D.new(); main.add_child(cam); cam.fov = 40; cam.near = .01
	var c: Vector3 = tk.global_position + tk.global_basis * Vector3(.08,.09,0)
	var i := 0
	for d in [Vector3(-.1,.12,.35),Vector3(.35,.1,.1),Vector3(0,.35,.12)]:
		cam.look_at_from_position(c + pl.get_node("Head/Camera").global_basis * d, c); cam.current = true; await snap("mugc%d" % i); i += 1
	cam.current = false; pl.get_node("Head/Camera").current = true
	Input.action_press("use_item"); await secs(.9); await snap("mug2"); Input.action_release("use_item")
func peak(id: String) -> void:
	for t in T.all:
		if str(t.id) == id: T.begin(t)
	T._elapsed = 49.5; await secs(1.2); T._elapsed = 45.0
func views(n: String) -> void:
	at(Vector3(.4,0,1.4), -60, -4); await secs(.7); await snap(n+"_hearth"); at(Vector3(1.5,0,-1.5), 125, 2); await secs(.6); await snap(n+"_west"); at(Vector3(-1.2,0,2.6), -20, 28); await secs(.6); await snap(n+"_up"); at(Vector3(.2,0,-2.6), 180, -14); await secs(.6); await snap(n+"_south")
func trip(a) -> void:
	await sky("sunset" if a.size() < 2 else a[1], "clear")
	pl.set_physics_process(true)
	if a[0] == "prism_tabs": use("RecordPlayer","Interactable"); await secs(3)
	await peak(a[0])
	if a[0] == "moon_caps":
		await secs(1.0); pl.set_physics_process(false); S0 = pl._eye_height()
	pl.set_physics_process(false); await views(a[0])
var S0 := 1.6
func at(p: Vector3, yaw: float, pitch: float) -> void:
	pl.global_position = p; pl.get_node("Head").position = Vector3(0,S0,0); pl.get_node("Head").global_rotation_degrees = Vector3(pitch, yaw, 0)
func orb(a) -> void:
	var o = main.get_node(P+"OrbAlcove"); at(Vector3(-.45,0,3.3), 187, -12); await secs(.3); await snap("orb_idle"); o.get_node("Interactable").interact(); await secs(1.2)
	for v in o.visions:
		if a.size() and not str(v.id) in a: continue
		if o._tween: o._tween.kill()
		o._show_vision(v); o._set_clarity(1.0); await secs(.5); await snap("v_"+str(v.id))
func normal(_a) -> void: await views("sober")
func close(_a) -> void:
	Pr6(); at(Vector3(1.45,0,2.2), 218, -28); await secs(.4); await snap("table")
	E.venom_given.emit(Vector3(1.35,.7,4.4)); await secs(1.1); await snap("vial_flight"); await secs(1.6)
	pl.get_node("Head").global_position = Vector3(2.0,1.35,3.0); pl.get_node("Head").rotation_degrees = Vector3(-38,215,0); await secs(.2); await snap("vial")
	use("ApothecaryTable","MoonCaps"); await secs(.75); await snap("dose")
	await secs(1); T.begin(T.all[2]); await peak("toad_venom")
	for q in [["RecordPlayer",.42,1.3],["ApothecaryTable",1.05,1.5],["Armchair",.9,1.4],["Telescope",1.1,1.2],["TrinketShelf",.3,1.0],["SelfTurningBook",.6,1.1],["Hourglass",.5,1.1],["Lute",.5,1.0]]:
		var n: Node3D = main.get_node(P+q[0]); var h = pl.get_node("Head"); h.global_position = n.global_position + n.global_basis*Vector3(.25,q[1]+.25,q[2]); h.look_at(n.global_position + Vector3.UP*q[1]); await secs(.35); await snap("f_"+q[0])
func Pr6() -> void: pass
func moving(_a) -> void:
	await sky("night","clear"); use("RecordPlayer","Interactable"); await secs(3.2); await peak("prism_tabs"); await secs(4)
	at(Vector3(-1.5,0,.2), 118, -14); await secs(1.2); await snap("ripple1"); await secs(.6); await snap("ripple2")
	for i in 40: at(Vector3(-.5,0,1.5), -10-i*2.2, 12); await process_frame
	await snap("trail1")
	T._elapsed = 179.9; await secs(.3); T._elapsed = 32.0; await secs(.4); await snap("afterglow")
	E.buzz_added.emit(&"joint",.9); T._elapsed = 10.0; await secs(3); await snap("both"); E.sober_requested.emit(); await secs(1.0); await snap("sober_half"); await secs(1.8); await snap("sober_done"); main.get_node("PauseMenu").set_open(true); await create_timer(.3).timeout; await snap("menu"); main.get_node("PauseMenu").set_open(false); main.get_node("DebugMenu").set_open(true); await secs(.2); await snap("debug")

func hands(_a) -> void:
	at(Vector3(.4,0,1.4), -60, -4); use("PipeStand","Jar1"); await secs(1.2); use("PipeStand","PipeSpot"); await secs(2.4); await snap("pipe1"); Input.action_press("use_item"); await secs(1.2); await snap("pipe2"); Input.action_release("use_item"); await secs(1.5)
	var tk = pl.get_node("Head/Camera/Hands").home.item; var cam := Camera3D.new(); main.add_child(cam); cam.fov = 45; cam.near = .01; var i := 0
	for d in [Vector3(-.1,.12,.4),Vector3(-.4,.1,.1),Vector3(0,.4,.12)]:
		var c: Vector3 = tk.global_position; cam.look_at_from_position(c + pl.get_node("Head/Camera").global_basis * d, c); cam.current = true; await snap("pipec%d" % i); i += 1
func scope(_a) -> void:
	await peak("toad_venom"); var n: Node3D = main.get_node(P+"Telescope"); var h = pl.get_node("Head"); var i := 0
	for d in [Vector3(.3,1.5,1.7),Vector3(1.5,1.5,.6),Vector3(-1.5,1.4,.4),Vector3(.2,1.6,-1.8)]:
		h.global_position = n.global_position + n.global_basis*d; h.look_at(n.global_position+Vector3.UP*1.15); await secs(.35); await snap("scope%d" % i); i += 1

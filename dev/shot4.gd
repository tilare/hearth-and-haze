extends SceneTree
var out := ProjectSettings.globalize_path("res://dev/s4_")
var pl; var main: Node; var tr; var C; var P := "TowerRoom/Props/"
# --windowed is not enough: the project's own fullscreen wins over it, on the user's screen
func aside() -> void:
	var size := OS.get_environment("SIZE"); root.mode = Window.MODE_WINDOWED; root.size = Vector2i(int(size.get_slice("x",0)), int(size.get_slice("x",1))) if size else Vector2i(1280,720); root.position = Vector2i(-5000,200)
func _initialize() -> void: aside(); run()
func secs(s: float) -> void: await create_timer(s).timeout
func snap(n: String) -> void:
	await process_frame; await process_frame
	var im := root.get_texture().get_image(); var wide := mini(im.get_width(), im.get_height()*16/9); var high := wide*9/16; im = im.get_region(Rect2i((im.get_width()-wide)/2, (im.get_height()-high)/2, wide, high)); im.resize(960,540,Image.INTERPOLATE_LANCZOS); im.save_png(out+n+".png")
func at(p: Vector3, yaw: float, pitch: float) -> void:
	pl.global_position = p; pl.get_node("Head").position = Vector3(0,1.6,0); pl.get_node("Head").global_rotation_degrees = Vector3(pitch, yaw, 0)
func cl() -> void:
	var h = pl.get_node("Head"); h.global_position = Vector3(2.62,1.32,2.28); h.look_at(Vector3(3.33,.98,2.83))
func use(n: String, i: String) -> void: main.get_node(P+n+"/"+i).interact()
func act(a: String) -> void:
	var e := InputEventAction.new(); e.action = a; e.pressed = true; root.push_input(e); await process_frame
func sky(t: String, w: String) -> void:
	C.clock = C.find_time(t).center; C._update_phase(); C.set_weather(C.find_weather(w)); C._air_mix = .999
	await process_frame; await process_frame; root.get_node("Events").slow_changes_skipped.emit()
func run() -> void:
	var a := OS.get_cmdline_user_args()
	main = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0; AudioServer.set_bus_mute(0, true)
	await process_frame
	C = root.get_node("Climate"); C.speed = 0
	pl = main.get_node("Player"); pl.set_physics_process(false); pl.physics_interpolation_mode = 2; tr = pl.get_node("Head/Camera/Mouth")
	var S = root.get_node("Settings"); S._loading = true; S.quality = 0
	if a[0] == "sky":
		await secs(.5)
		for q in a.slice(1):
			var t: PackedStringArray = q.split("+"); await sky(t[0], t[1]); at(Vector3(-.4,0,-6.6), -4, 7); await secs(9.0 if t[1] == "blizzard" else 2.4)
			if t[1] == "thunderstorm":
				main.get_node("WeatherEffects")._strike_in = 99; main.get_node("WeatherEffects").strike(); await secs(.11)
			await snap(q); at(Vector3(-.4,0,-6.9), 0, -24); await secs(.4); await snap(q+"_down"); at(Vector3(1.6,0,1.2), 32, 4); await secs(1.1); await snap(q+"_in")
	if a[0] == "props":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		at(Vector3(-2.2,0,1.6), 128, -18); await secs(.8); await snap("crate0")
		use("RecordPlayer","Crate/Interactable"); await secs(1.6); await snap("crate1"); for i in 3: await act("shape_next")
		await secs(.8); await snap("crate2"); await act("move_right"); await secs(.8); await snap("crate3"); await act("put_away"); await secs(1)
		at(Vector3(-1.0,0,-2.6), 24, -10); await secs(.3); use("Hourglass","Interactable"); await secs(1.2); await snap("glass1"); await act("shape_next"); await act("shape_next"); await act("shape_next"); await act("move_right"); await secs(.6); await snap("glass2"); await act("use_item"); await secs(.75); await snap("glass3"); await secs(4)
	if a[0] == "items":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		cl(); await secs(.5); await snap("keg"); use("ApothecaryTable","Keg"); await secs(.87); await snap("pour1"); await secs(.8); await snap("pour2"); await secs(.9); await snap("pour3"); await secs(1.5)
		at(Vector3(.4,0,1.4), -60, -4); use("ApothecaryTable","Tray"); await secs(4.5); await snap("joint1"); Input.action_press("use_item"); await secs(1.8); await snap("joint2"); Input.action_release("use_item"); await secs(.8); await snap("joint3")
		return quit()
		use("PipeStand","PipeSpot"); await secs(2); Input.action_press("use_item"); await secs(1.6); Input.action_release("use_item"); await secs(1.0); await snap("puff")
		main.get_node("PauseMenu").set_open(true); await secs(.3); await snap("menu"); main.get_node("PauseMenu").set_open(false); main.get_node("DebugMenu").set_open(true); await secs(.3); await snap("debug")
	quit()

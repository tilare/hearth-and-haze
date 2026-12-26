extends "shot57.gd"
# The slim wizard to walk around with, started by wizard.bat. He is in the real room, on a temporary save.
const HELP := "W A S D  walk      Shift  hurry      Space  jump      C  crouch      E  sit down or get up, near any seat\nG  next gesture      F  next face      B  talk      M  dance      1 2 3 4  robe      T  trinket      R  other clothes      L  time of day\nN  next thing in his hands      U  hold to use it      Q  next spell with the wand\nDrag  turn around him      Wheel  nearer or further      O  today's wizard beside him      H  hide this      Esc  close"
const THINGS := ["","Tankard","Teacup","LongPipe","Joint","WateringCan","FishingRod","Letter","Lute","book"]
const L7 := ["calm","happy","surprised","sleepy","grumpy","after a joint"]
var orbit := Vector2(.35, .10); var away := 3.0; var me; var label: Label; var walk_: CharacterBody3D; var yaw := 0.0; var seat_; var speed_ := V(0,0,0); var gi := 0; var fi := 0; var ti := 0; var li := 1; var old; var talking := false; var eye_y := 1.15; var note := ""; var ni := 0; var qi := 0; var up_ := 0.0; var slow := 0.0
func aside() -> void:
	root.mode = Window.MODE_WINDOWED; root.size = Vector2i(1600,900); root.title = "The new wizard"
func viewer(_a) -> void:
	root.get_node("Settings").quality = 1; await pre("day"); main.get_node("Hud").hide(); pl.process_mode = Node.PROCESS_MODE_DISABLED; for n in ["PauseMenu","DebugMenu"]: main.get_node(n).process_mode = Node.PROCESS_MODE_DISABLED
	pl.global_position = V(0,-20,0); root.move_to_center(); Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	walk_ = CharacterBody3D.new(); var c := CollisionShape3D.new(); c.shape = CapsuleShape3D.new(); c.shape.radius = .24; c.shape.height = 1.6; c.position.y = .82; walk_.add_child(c); walk_.collision_layer = 0; walk_.collision_mask = 1|8; main.add_child(walk_); walk_.global_position = V(0,.05,.9)
	me = walker("Panel", V(0,.02,.9), 0); mo.restless = true; var layer := CanvasLayer.new(); root.add_child(layer); label = Label.new(); layer.add_child(label); label.position = Vector2(24,20); label.add_theme_font_size_override("font_size", 17); label.add_theme_color_override("font_outline_color", Color(0,0,0,.8)); label.add_theme_constant_override("outline_size", 6)
	c33 = Camera3D.new(); root.add_child(c33); c33.near = .02; c33.fov = 45; c33.cull_mask = pl.get_node("Head/Camera").cull_mask & ~64; c33.make_current(); root.window_input.connect(_got)
	if "once" in OS.get_cmdline_user_args(): await tour(); return
	while true: await secs(60)
# what "once" does: a little of everything, for a test and pictures
var keys_ := {}
func tour() -> void:
	await secs(1.0); await snap("viewer"); keys_[KEY_W] = true; await secs(.8); await snap("viewer2"); keys_.clear(); print("WALKED %.2f" % V(0,.02,.9).distance_to(walk_.global_position))
	for n in ["Armchair","Hammock","Stool","HearthCushion","RockingChair","WindowSeat","TubSeat"]:
		for s in main.find_children("*","Node3D",true,false): if is_seat(s) and String(s.get_parent().name).begins_with(n): seat_ = null; sit(s); orbit = Vector2(.8,.25); away = 2.6; await secs(2.5); await snap("seat_"+n); break
	rise(); me.global_position = V(0,.02,.9); walk_.global_position = V(0,.05,.9); orbit = Vector2(.5,.12); away = 2.6
	for i in 10: press(KEY_N); await secs(2.6 if THINGS[ni] == "Joint" else 1.2); await snap("hold_%d" % i); keys_[KEY_U] = true; await secs(.9); await snap("hold_%du" % i); keys_.clear(); await secs(.3)
	press(KEY_N); await secs(1); 
	for i in 6: press(KEY_Q); await secs(.7); await snap("spell_%d" % i); await secs(2.2)
	for i in 3: press(KEY_R); await secs(.5); await snap("clothes_%d" % i)
	keys_[KEY_W] = true; await secs(.7); await snap("hold_walk"); keys_.clear(); print("TOUR DONE")
func any_clothes() -> Array[WizardClothing]:
	var c: Array[WizardClothing] = []; for n in 7: c.append(WizardClothing.of_slot(n).pick_random())
	return c
func press(k: Key) -> void: var e := InputEventKey.new(); e.physical_keycode = k; e.pressed = true; _got(e)
func down(k: Key) -> bool: return keys_.has(k) or Input.is_physical_key_pressed(k)
func is_seat(s) -> bool: return s.get_script() != null and s.get_script().resource_path == "res://interaction/seat.gd"
func sit(s) -> void:
	seat_ = s; yaw = s.facing_yaw(); mo.fresh = false
func ride() -> void:
	load("res://player/wizard/wizard_seats.gd").place(seat_, me, mo, floor_under(seat_.eye.global_position)); walk_.global_position = me.global_position
func floor_under(p: Vector3) -> float:
	var q := PhysicsRayQueryParameters3D.create(p+V(0,-.2,0)-V(sin(yaw),0,cos(yaw))*.75, p+V(0,-2.2,0)-V(sin(yaw),0,cos(yaw))*.75, 1); var r: Dictionary = main.get_world_3d().direct_space_state.intersect_ray(q); return r.position.y if r else 0.0
func _process(delta: float) -> bool:
	if not label: return false
	delta = minf(delta, .05); var want := V(0,0,0)
	if seat_: ride()
	else:
		want = V(float(down(KEY_D))-float(down(KEY_A)),0,float(down(KEY_S))-float(down(KEY_W))).normalized(); want = Basis(Vector3.UP, orbit.x+PI)*want; var low_ := down(KEY_C) or down(KEY_CTRL); mo.crouch = 1.0 if low_ else 0.0
		want *= 1.1 if low_ else 3.5 if down(KEY_SHIFT) else 2.1; var y := walk_.velocity.y; speed_ = speed_.lerp(want, 1.0-exp(-10.0*delta)); walk_.velocity = V(speed_.x, y-9.8*delta, speed_.z)
		if want.length() > .1: yaw = lerp_angle(yaw, atan2(-want.x,-want.z), 1.0-exp(-9.0*delta))
	if not seat_: me.global_position = walk_.global_position; me.rotation = V(0,yaw,0)
	mo.velocity = walk_.get_real_velocity() if not seat_ else V(0,0,0); mo.on_floor = walk_.is_on_floor() or seat_ != null
	var cam: Vector3 = c33.global_position - me.global_position; var side := angle_difference(yaw, atan2(-cam.x,-cam.z)); mo.look = Vector2(side, 0.0) if absf(side) < 1.1 else Vector2.ZERO; mo.talk = maxf(0.0, sin(Time.get_ticks_msec()*.013)*.6*(.6+.4*sin(Time.get_ticks_msec()*.0031))) if talking else 0.0
	hands59(); for t in [gh.wand, gh.book] if gh else []: if t: t.set_process(false); t._process(delta)
	up_ = move_toward(up_, 1.0 if down(KEY_U) and THINGS[ni] not in ["","Lute","book"] else 0.0, delta*2.2); mo.held.lift = up_; if gh and gh.item: gh.item.lift = up_; mo.held.left = gs.amount
	if up_ > .95 and THINGS[ni] in ["Tankard","Teacup"]: gs.amount = maxf(gs.amount-delta*.12, 0.0)
	if THINGS[ni] in ["book","Letter"]: mo.look = Vector2(0,.3)
	var t0 := Time.get_ticks_usec(); mo.advance(delta); slow = lerpf(slow, (Time.get_ticks_usec()-t0)/1000.0, .05)
	eye_y = lerpf(eye_y, 1.15 if not seat_ else .95, .05); var at_: Vector3 = me.global_position + V(0,eye_y,0); var d := Basis.from_euler(Vector3(-orbit.y, orbit.x, 0)) * V(0,0,-away); d.y = away*sin(orbit.y); c33.global_position = at_ + d; c33.look_at(at_)
	var bits: String = {"Panel":"Moon Panel","Coat":"The Coat","Walk":"Out for a Walk","Night":"Night Mantle"}[str(me.robe)]; label.text = HELP + "\n\nRobe: %s      Trinket: %s      Face: %s      %s" % [bits, me.trinket, L7[fi], note]; return false
func _physics_process(_delta: float) -> bool:
	if label and not seat_: walk_.move_and_slide()
	return false
func _got(e: InputEvent) -> void:
	if e is InputEventMouseMotion and e.button_mask & 3: orbit += Vector2(-e.relative.x, e.relative.y)*.006; orbit.y = clampf(orbit.y, -.35, 1.2)
	if e is InputEventMouseButton and e.pressed:
		if e.button_index == 4: away = maxf(away*.9, .5)
		if e.button_index == 5: away = minf(away*1.1, 5.0)
	if e is InputEventKey and e.pressed and not e.echo:
		match e.physical_keycode:
			KEY_1, KEY_2, KEY_3, KEY_4: me.robe = StringName(["Panel","Coat","Walk","Night"][e.physical_keycode-KEY_1])
			KEY_R: me.wear(any_clothes())
			KEY_T: ti = (ti+1) % 5; me.trinket = StringName(["Moon","Star","Bell","Crystal","Mushroom"][ti])
			KEY_F: fi = (fi+1) % L7.size(); mo.cheer = float(fi == 1); mo.surprise = float(fi == 2); mo.tired = 1.0 if fi == 3 else .55 if fi == 5 else 0.0; mo.anger = float(fi == 4); mo.tipsy = float(fi == 5); if fi == 5: mo.cheer = .5
			KEY_G: var all: Array = mo.GESTURES.keys(); mo.act(all[gi]); note = "Gesture: %s" % all[gi]; gi = (gi+1) % all.size()
			KEY_N: ni = (ni+1) % THINGS.size(); mo.held.lift = 0.0; give59(THINGS[ni]); note = "Holds: %s" % ["nothing","tankard","tea","pipe","joint","watering can","rod","letter","lute","Grimoire"][ni]
			KEY_Q: var w: Array = ["spark","gust","ward","poke","ember","pinch"]; hands59_ready(); gh.cast(StringName(w[qi]), me.global_position+me.global_basis*V(0,1.1,-3)); mo.held.wand = gh.wand; note = "Spell: %s" % w[qi]; qi = (qi+1) % w.size()
			KEY_B: talking = not talking
			KEY_M: mo.dance = 1.0 - mo.dance
			KEY_SPACE:
				if seat_: rise()
				elif walk_.is_on_floor(): walk_.velocity.y = 3.3
			KEY_E:
				if seat_: rise()
				else: near_seat()
			KEY_L: li = (li+1) % 4; sky(["morning","day","sunset","night"][li], "clear")
			KEY_H: label.visible = not label.visible
			KEY_O:
				if old: old.queue_free(); old = null
				else: old = load("res://player/wizard/wizard_body.tscn").instantiate(); old.layers = 1; main.add_child(old); old.global_position = me.global_position + me.global_basis.x*1.1; old.rotation.y = yaw
			KEY_ESCAPE: quit()
func rise() -> void:
	var p: Vector3 = seat_.exit.global_position; seat_ = null; mo.posture = 0; walk_.global_position = p; walk_.velocity = V(0,0,0); speed_ = V(0,0,0)
func near_seat() -> void:
	var best; for s in main.find_children("*","Node3D",true,false): if is_seat(s) and not s.for_the_tiny and (best == null or s.eye.global_position.distance_to(walk_.global_position) < best.eye.global_position.distance_to(walk_.global_position)): best = s
	if best and best.eye.global_position.distance_to(walk_.global_position) < 2.2: sit(best); note = "Sitting. E or Space gets up."
	else: note = "No seat near enough."
# What he holds: a second one of the real thing, as for visitors
var gh: Node3D; var gs
func give59(n: String) -> void:
	hands59_ready()
	gs.held = null; gs.reading = n == "book"; gs.raised = false; gs.amount = 1.0; gs.variety = ""
	if n == "Teacup": brew(); gs.variety = "dusk_chamomile"
	if n == "Letter": gs.variety = "nephew"
	if n == "Joint": N("ApothecaryTable").get_node("Tray").interact(); await secs(2.0)
	if n not in ["book","wand",""]: gs.held = hold(n)
	hands59(); mo.held.squeeze = .42 if n == "LongPipe" else 1.0
	mo.held.wand = null; if n == "wand": gh.cast(&"spark", me.global_position+V(0,1,-3))
	var t: Node3D = gh.item if gs.held else gh.book if n == "book" else null
	if gs.held: t.set_process(false); mo.held.left = 1.0
	mo.held.take(t); if n == "wand": mo.held.wand = gh.wand
func hands59_ready() -> void:
	if not gh: gh = load("res://net/guest_hands.gd").new(); main.add_child(gh); gs = load("res://player/wizard/wizard_state.gd").new(); hands59()
func hands59() -> void:
	if not gh: return
	gs.eyes = me.global_position+me.global_basis*V(0,1.6,0); gs.yaw = me.global_rotation.y; gh.update(gs, 1.0/60.0)
func hold59(n: int) -> void:
	for k in n: hands59(); mo.advance(1.0/60.0)

extends "shot56.gd"
# The slim wizard to look at, started by wizard.bat. Drag: around him. Wheel: nearer. Keys: see HELP.
const HELP := "Drag  turn around him      Wheel  nearer or further      Right drag  up and down\n1 2 3 4  robe      T  trinket on the hat      F  face      P  pose      L  time of day      O  today's wizard beside him      H  hide this      Esc  close"
var orbit := Vector2(.35, .10); var away := 3.0; var tall := 1.15; var fi := 0; var pi_ := 0; var ti := 0; var li := 1; var old; var me; var label: Label; var from := []; var mix_ := 1.0; var mouth_from := V3(1,1,1); var mouth_to := V3(.001,.001,.001); var red := 0.0; var blink := 3.0; var goal := []
func aside() -> void:
	root.mode = Window.MODE_WINDOWED; root.size = Vector2i(1600,900); root.title = "The new wizard"
func viewer(_a) -> void:
	root.get_node("Settings").quality = 1; await pre("day"); main.get_node("Hud").hide(); pl.process_mode = Node.PROCESS_MODE_DISABLED; for n in ["PauseMenu","DebugMenu"]: main.get_node(n).process_mode = Node.PROCESS_MODE_DISABLED
	root.move_to_center(); Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; me = fig(V(0,.02,.9), 0); var layer := CanvasLayer.new(); root.add_child(layer); label = Label.new(); layer.add_child(label); label.position = Vector2(24,20); label.add_theme_font_size_override("font_size", 18); label.add_theme_color_override("font_outline_color", Color(0,0,0,.8)); label.add_theme_constant_override("outline_size", 6)
	c33 = Camera3D.new(); root.add_child(c33); c33.near = .02; c33.fov = 40; c33.cull_mask = pl.get_node("Head/Camera").cull_mask & ~64; c33.make_current(); root.window_input.connect(_got); change()
	if "once" in OS.get_cmdline_user_args(): await secs(1.0); await snap("viewer"); return
	while true: await secs(60)
func _process(delta: float) -> bool:
	if label:
		var at_ := V(0, tall, .9); var d := Basis.from_euler(Vector3(-orbit.y, orbit.x, 0)) * V(0,0,-away); d.y = absf(away)*sin(orbit.y); c33.global_position = at_ + d; c33.look_at(at_)
		var s: Skeleton3D = me.skeleton; mix_ = minf(mix_ + delta/.4, 1.0); var k := smoothstep(0.0, 1.0, mix_); blink -= delta; var shut := maxf(0.0, 1.0 - absf(blink)/.09) if L7[fi] != "shut" else 0.0
		if blink < -.1: blink = randf_range(2.0, 6.0)
		for i in goal.size():
			s.set_bone_pose_rotation(i, (from[i][0] as Quaternion).slerp(goal[i][0], k)); s.set_bone_pose_position(i, (from[i][1] as Vector3).lerp(goal[i][1], k))
			if shut > 0.0 and i in lid: s.set_bone_pose_rotation(i, s.get_bone_pose_rotation(i).slerp(lid[i], shut))
		s.set_bone_pose_scale(s.find_bone("mouth"), mouth_from.lerp(mouth_to, k))
	return false
const L7 := ["calm","happy","surprised","sleepy","grumpy","shut","stoned"]
var lid := {}
func now() -> Array:
	var s: Skeleton3D = me.skeleton; var a := []; for i in s.get_bone_count(): a.append([s.get_bone_pose_rotation(i), s.get_bone_pose_position(i)])
	return a
func change() -> void:
	var before := now(); mouth_from = me.skeleton.get_bone_pose_scale(me.skeleton.find_bone("mouth")); face(me, FACES["shut"]); lid = {}; for n in ["lid_up.l","lid_up.r","lid_low.l","lid_low.r"]: var i: int = me.skeleton.find_bone(n); lid[i] = me.skeleton.get_bone_pose_rotation(i)
	var names := ["stand"] + POSES.keys(); var f: Dictionary = FACES[L7[fi]].duplicate(true); var p: Dictionary = {} if pi_ == 0 else POSES[names[pi_]]; var t: Dictionary = p.duplicate(); t.merge(f.get("t", {})); f["t"] = t; face(me, f); mouth_to = f.get("mouth", V3(.001,.001,.001)); goal = now(); from = before; mix_ = 0.0
	label.text = HELP + "\n\nRobe: %s      Trinket: %s      Face: %s      Pose: %s" % [{"Panel":"Moon Panel","Coat":"The Coat","Walk":"Out for a Walk","Night":"Night Mantle"}[str(me.robe)], str(me.trinket), {"stoned":"after a joint","shut":"eyes shut"}.get(L7[fi], L7[fi]), {"up":"arms up","front":"reaching","mouth":"hand to the face","step":"a step","turn":"looking aside","sit":"sitting","fist":"hands closed"}.get(names[pi_], names[pi_])]
func _got(e: InputEvent) -> void:
	if e is InputEventMouseMotion:
		if e.button_mask & 1: orbit += Vector2(-e.relative.x, e.relative.y)*.006; orbit.y = clampf(orbit.y, -.35, 1.2)
		if e.button_mask & 2: tall = clampf(tall + e.relative.y*.002, .1, 2.2)
	if e is InputEventMouseButton and e.pressed:
		if e.button_index == 4: away = maxf(away*.9, .5)
		if e.button_index == 5: away = minf(away*1.1, 4.2)
	if e is InputEventKey and e.pressed and not e.echo:
		var robes := ["Panel","Coat","Walk","Night"]; var tr_ := ["Moon","Star","Bell","Crystal","Mushroom"]
		match e.physical_keycode:
			KEY_1, KEY_2, KEY_3, KEY_4: me.robe = StringName(robes[e.physical_keycode-KEY_1])
			KEY_T: ti = (ti+1) % 5; me.trinket = StringName(tr_[ti])
			KEY_F: fi = (fi+1) % L7.size()
			KEY_P: pi_ = (pi_+1) % (POSES.size()+1)
			KEY_L: li = (li+1) % 4; sky(["morning","day","sunset","night"][li], "clear")
			KEY_H: label.visible = not label.visible
			KEY_O: other()
			KEY_ESCAPE: quit()
		change()
func other() -> void:
	if old: old.queue_free(); old = null; return
	old = load("res://player/wizard/wizard_body.tscn").instantiate(); old.layers = 1; main.add_child(old); old.global_position = V(1.15,.02,.9)

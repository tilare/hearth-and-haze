extends "build21.gd"
# The small spells: two sounds in the wand, the stove, the balcony lantern, the magic lantern.
func _initialize() -> void:
	for f in DirAccess.get_files_at("res://materials"):
		if f.ends_with(".tres"): M[f.get_basename()] = load("res://materials/" + f)
	for step in ["small24","stove24","wick24","leap24"]:
		if step in OS.get_cmdline_user_args(): call(step)
	print("BUILD24 DONE"); quit()
func gone(r: Node, names: Array) -> void:
	for n in names: if r.has_node(n): r.get_node(n).free()
func small24() -> void:
	var w := edit("player/wand.tscn"); gone(w, ["%EmberSound","%PinchSound"]); near_sound(w, "EmberSound", "wand_ember", -4.0); near_sound(w, "PinchSound", "wand_pinch", -5.0); save(w, "player/wand.tscn")
func stove24() -> void:
	var k := edit("props/kitchen.tscn"); var v: Node = k.get_node("Visual"); gone(k, ["%Firebox","%StoveSound"]); var at := V(-.815,.50,.345)
	var f := un(v, "Firebox", at); var hues := [Color(2.6,1.5,.4,1),Color(2.0,.45,.08,1)]
	uniq(parts(f, "StoveSparks", V(0,0,0), {amount=26, life=.6, once=true, explode=.9, radius=.05, dir=V(0,.5,1), spread=50.0, gravity=V(0,-1.6,0), v=[.3,.9], colors=hues, size=.004}))
	sound(k, "StoveSound", "effects/stove_light", "Effects", at, -5.0, 3.0); k.get_node("StoveSound").max_db = -3.0; save(k, "props/kitchen.tscn")
func wick24() -> void:
	var l := edit("props/table_lantern.tscn"); l.get_node("LightSound").stream = load("res://assets/audio/effects/wick_light.wav"); l.get_node("SnuffSound").stream = load("res://assets/audio/effects/wick_out.wav")
	l.get_node("LightSound").volume_db = -2.0; l.get_node("SnuffSound").volume_db = -3.0
	for n in ["LightSound","SnuffSound"]: l.get_node(n).max_db = 0.0
	save(l, "props/table_lantern.tscn")
func leap24() -> void:
	var m := edit("props/magic_lantern.tscn"); gone(m, ["%Leap","%LeapSound"]); var p := un(m, "Leap"); p.set("top_level", true)
	var b := mi(p, ball(.016,10,7), "amber", V(0,0,0), Vector3.ZERO, Vector3.ONE, "Bead"); b.material_override = hot18(3.2); b.cast_shadow = 0
	var l := OmniLight3D.new(); l.light_color = Color(1,.66,.32); l.light_energy = 1.1; l.omni_range = 2.8; l.shadow_enabled = false; add(p, l, "LeapLight")
	uniq(streak(p, "LeapTail", .32, .030, Color(2.2,1.1,.35)))
	sound(m, "LeapSound", "effects/light_leap", "Effects", V(0,2.05,.3), -9.0, 4.0); m.get_node("LeapSound").max_db = -5.0; save(m, "props/magic_lantern.tscn")

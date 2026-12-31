extends "test12.gd"
# The settings: saving, presets, upscaling, the page, keys, texts.
var S
func page() -> Node: return main.get_node("PauseMenu")._settings_page
func written() -> ConfigFile: var c := ConfigFile.new(); c.load(S.PATH); return c
func reload_from(text: String) -> void: var f := FileAccess.open(S.PATH, FileAccess.WRITE); f.store_string(text); f.close(); S._ready()
func open_page(tab: String) -> void:
	var m = main.get_node("PauseMenu"); m.set_open(true); m.get_node("%OpenSettings").pressed.emit(); page().open_tab(StringName(tab)); await process_frame
func other(setting) -> Variant:
	if setting.kind == 1: return not S.value_of(setting.key)
	if setting.kind == 0: return setting.low if S.value_of(setting.key) != setting.low else setting.high
	for c in setting.choices: if c[0] != S.value_of(setting.key): return c[0]
	return S.value_of(setting.key)
func t_setup() -> void:
	S = root.get_node("Settings"); var G = load("res://autoload/graphics.gd"); ok(S.all.size() == 39, "%d settings" % S.all.size()); var names := {}
	for s in S.all:
		names[s.key] = 1; if not s.title or not s.help.ends_with(".") or s.tab not in S.TABS or s.fit(s.fallback) != s.fallback: ok(false, "incomplete: %s" % s.key)
	ok(names.size() == S.all.size(), "each its own name")
	# everything survives; details last, or a preset would overwrite them
	var want := {}
	for s in S.all: if s.key not in [&"quality", &"window_mode"]: S.put(s.key, other(s)); want[s.key] = S.value_of(s.key)
	await create_timer(.8).timeout; ok(S.quality == 4, "a change of one's own is Custom"); for s in S.all: S._values[s.key] = s.fallback
	S._ready(); var lost := []; for k in want: if S.value_of(k) != want[k]: lost.append(k)
	ok(lost.is_empty() and S.quality == 4, "all of it saved and read again %s" % str(lost))
	# one tab, and all
	S.reset(&"Sound"); ok(S.get_volume(&"Music") == .8 and S.text_size != 1.0 and S.shadows != 2, "one tab back to the first day"); S.reset(&"Graphics"); ok(S.quality == 0 and S.upscaler == 0 and S.text_size != 1.0, "another"); S.reset(); var odd := []; for s in S.all: if S.value_of(s.key) != s.fallback: odd.append(s.key)
	ok(odd.is_empty(), "and all of them %s" % str(odd))
	# files from before, and broken ones
	reload_from("[audio]\nMaster=0.5\nMusic=0.25\n[comfort]\nhead_bob=false\ntrip_intensity=0.6\n[controls]\nmouse_sensitivity=1.7\n[video]\nquality=1\nfield_of_view=90.0\nfullscreen=false\n")
	ok(S.get_volume(&"Master") == .5 and S.get_volume(&"Music") == .25 and not S.head_bob and S.trip_intensity == .6 and S.mouse_sensitivity == 1.7 and S.field_of_view == 90.0, "a file from before carries over"); ok(S.quality == 1 and S.bounce == 3 and S.reflections and S.value_of(&"window_mode") == 2 and S.upscaler == 0, "with Max Beauty and its window")
	reload_from("[audio]\nMusic=\"loud\"\n[video]\nquality=99\nfield_of_view=500.0\nupscaler=\"yes\"\n[graphics]\nshadows=17\n[keys]\njump=\"nonsense\"\nhurry=\"key 4194305\"\n")
	ok(S.get_volume(&"Music") == .8 and S.quality == 0 and S.field_of_view == 95.0 and S.upscaler == 0 and S.shadows == 2 and InputMap.action_get_events("jump").size() == 1 and InputMap.action_get_events("hurry")[0].physical_keycode == KEY_SHIFT, "nonsense does no harm"); S.reset()
	# high and max beauty are what they always were
	var env: Environment = main.get_node("RoomEnvironment")._environment; var calls := [0]; S.quality_changed.connect(func(): calls[0] += 1)
	ok(env.sdfgi_enabled and env.ssao_enabled and not env.ssil_enabled and not env.ssr_enabled and env.volumetric_fog_enabled and root.msaa_3d == 1 and root.positional_shadow_atlas_size == 4096 and root.scaling_3d_scale == 1.0 and G.PASSAGE_STEPS[S.smoke] == 54 and G.MIRROR_SCALE[S.mirror] == 1.0 and G.VOLUME_DETAIL[S.smoke] == 1.0, "High as ever")
	S.quality = 1; ok(calls[0] == 1, "told once"); ok(env.ssil_enabled and env.ssr_enabled and root.msaa_3d == 2 and root.positional_shadow_atlas_size == 4096 and G.PASSAGE_STEPS[S.smoke] == 80 and G.MIRROR_SCALE[S.mirror] == .7 and G.VOLUME_DETAIL[S.smoke] == 1.0, "Max Beauty as ever")
	S.quality = 2; ok(root.msaa_3d == 0 and root.screen_space_aa == 2 and not env.ssao_enabled and root.positional_shadow_atlas_size == 2048, "Low"); S.quality = 3; ok(env.ssao_enabled and S.bounce == 1, "Medium")
	S.put(&"bounce", 0); ok(S.quality == 4 and not env.sdfgi_enabled, "no bounced light, Custom"); S.put(&"bounce", 1); ok(S.quality == 3, "back to what Medium is"); S.put(&"haze", 0); ok(not env.volumetric_fog_enabled, "no haze")
	# upscaling
	S.quality = 1; S.put(&"upscaler", 1); ok(root.scaling_3d_mode == 2 and is_equal_approx(root.scaling_3d_scale, .667) and root.msaa_3d == 0 and S.quality == 1, "FSR 2 in place of MSAA, and still Max Beauty"); S.put(&"upscale_quality", 3); ok(root.scaling_3d_scale == .5, "half"); S.put(&"sharpness", 1.0); ok(root.fsr_sharpness == 0.0, "sharpest")
	S.put(&"upscaler", 2); ok(G.upscaler() == (2 if G.has_dlss() else 1), "without DLSS it is FSR 2"); S.put(&"upscaler", 0); ok(root.scaling_3d_scale == 1.0 and root.msaa_3d == 2 and root.scaling_3d_mode == 0, "off again")
	# Reflex and Frame Generation: nothing to run them on here, so nothing may change
	S.put(&"frame_generation", true); S.put(&"reflex", 2); S.put(&"upscaler", 2); S.put(&"fps_limit", 90); ok(not G.makes_frames() and G.shown_per_frame() == 1 and G.frames_problem() != "" and not G.frames_wait() and Engine.max_fps == 90, "without the card the limit still holds"); S.reset(); ok(Engine.max_fps == 0, "none again")
	S.put(&"brightness", 1.3); ok(env.adjustment_enabled and is_equal_approx(env.adjustment_brightness, 1.3), "brighter"); S.put(&"brightness", 1.0); ok(not env.adjustment_enabled, "costs nothing at 100")
	# in the background
	S.put(&"fps_limit", 120); S.put(&"fps_away", 30); S.put(&"mute_away", true); ok(Engine.max_fps == 120, "limit"); S.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT); ok(Engine.max_fps == 30 and AudioServer.is_bus_mute(0) and S.get_loudness(&"Master") == 0.0, "calm and silent behind another window"); S.notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN); ok(Engine.max_fps == 120 and not AudioServer.is_bus_mute(0) and S.get_loudness(&"Master") == 1.0, "and back"); S.put(&"mute_away", false); S.put(&"fps_limit", 0); S.put(&"fps_away", 0); ok(Engine.max_fps == 0, "no limit")
func t_page() -> void:
	S = root.get_node("Settings"); await open_page("Display"); var p = page(); ok(p._pages[&"Display"].visible and not p._pages[&"Sound"].visible, "Display first"); await key(KEY_E); ok(p.tab == &"Graphics" and p._tabs[&"Graphics"].button_pressed and not p._tabs[&"Display"].button_pressed, "E goes on"); await key(KEY_Q); await key(KEY_Q); ok(p.tab == &"Comfort", "Q goes back, all the way around")
	for s in S.all: if not p._controls.has(s.key): ok(false, "no row for %s" % s.key)
	var tall := 0.0; for t in p._pages: p.open_tab(t); await process_frame; tall = maxf(tall, p._pages[t].get_combined_minimum_size().y)
	ok(tall <= p._body.size.y + 1, "every tab fits without scrolling: %d of %d" % [tall, p._body.size.y]); ok(p._panel.size.y < 1080, "on the screen %d" % p._panel.size.y)
	p.open_tab(&"Graphics"); ok(p.control(&"frame_generation").disabled and p.control(&"reflex").disabled and p._rows[&"frame_generation"].visible != p._rows[&"install"].visible, "pale without the card, one row for the two"); ok(p.control(&"upscale_quality").disabled and not p.control(&"antialiasing").disabled, "pale without upscaling"); p.control(&"upscaler").item_selected.emit(2); await process_frame; ok(S.upscaler == 1 and not p.control(&"upscale_quality").disabled and p.control(&"antialiasing").disabled and p.control(&"sharpness").editable, "FSR 2 from the list"); var r: Control = p._rows[&"antialiasing"]; hover(r); await create_timer(.15).timeout; ok(not p._tip.visible, "no tooltip in passing"); await create_timer(.5).timeout; ok(p._tip.visible and "Upscaling" in p._tip_text.text, "a tooltip says why: " + p._tip_text.text)
	hover(p._rows[&"mirror"]); await create_timer(.1).timeout; ok(not p._tip.visible, "gone on the way"); await create_timer(.6).timeout; ok(p._tip.visible and Rect2(Vector2.ZERO, p.get_viewport_rect().size).encloses(p._tip.get_global_rect()) and not p._tip.get_global_rect().has_point(p._pointer), "the next one, on the screen, beside the pointer"); var c0 := InputEventMouseButton.new(); c0.button_index = MOUSE_BUTTON_RIGHT; c0.pressed = true; c0.position = root.get_final_transform() * p._pointer; root.push_input(c0); await create_timer(.6).timeout; ok(not p._tip.visible, "a click sends it away"); hover(p.get_node("%Tabs")); await create_timer(.6).timeout; ok(not p._tip.visible, "nothing to say there")
	p.control(&"shadows").item_selected.emit(0); await process_frame; ok(p.control(&"quality").text == "Custom" and S.shadows == 0, "Custom"); p.control(&"reflections").toggled.emit(true); ok(S.reflections, "a switch"); p.get_node("%ResetTab").pressed.emit(); await process_frame; ok(p.control(&"quality").text == "High" and S.upscaler == 0 and S.shadows == 2, "reset")
	# the question after changing the window
	p.open_tab(&"Display"); p.control(&"window_mode").item_selected.emit(2); await process_frame; ok(p._keep.visible and not p._panel.visible and S.value_of(&"window_mode") == 2, "asked"); p.get_node("%KeepYes").pressed.emit(); ok(p._panel.visible and S.value_of(&"window_mode") == 2 and not p.control(&"window_height").disabled, "kept")
	p.control(&"window_mode").item_selected.emit(1); await create_timer(9.0).timeout; ok(S.value_of(&"window_mode") == 1, "time to think"); await create_timer(1.6).timeout; ok(S.value_of(&"window_mode") == 2 and p._panel.visible, "back by itself"); p.control(&"window_mode").item_selected.emit(0); await act("pause"); ok(S.value_of(&"window_mode") == 2 and p.is_visible_in_tree() and p._panel.visible, "Esc says no, and stays on the page")
	await act("pause"); ok(paused and not p.is_visible_in_tree(), "Esc back to the menu"); await act("pause"); ok(not paused, "and out"); S.reset()
func hover(c: Control) -> void: var m := InputEventMouseMotion.new(); m.position = root.get_final_transform() * (c.get_global_rect().position + Vector2(40, 12)); m.global_position = m.position; root.push_input(m)
func press(p, action: String, event: InputEvent) -> void:
	p.key_button(StringName(action)).pressed.emit(); event.pressed = true; root.push_input(event); await process_frame
func letter(code: int) -> InputEventKey: var e := InputEventKey.new(); e.physical_keycode = code; e.keycode = code; return e
func t_keys() -> void:
	S = root.get_node("Settings"); var N2 = load("res://ui/key_names.gd"); await open_page("Controls"); var p = page(); ok(p.key_button(&"interact").text == "E" and p.key_button(&"use_item").text == "Left mouse", "as they are")
	hover(p.key_button(&"grimoire").get_parent()); await create_timer(.6).timeout; ok(p._tip.visible and "trade places" in p._tip_text.text, "a tooltip for keys")
	await press(p, "interact", letter(KEY_F)); ok(N2.of_action(&"interact") == "F" and p.key_button(&"interact").text == "F", "F now"); await press(p, "grimoire", letter(KEY_F)); ok(N2.of_action(&"grimoire") == "F" and N2.of_action(&"interact") == "G", "taken: they trade places")
	await press(p, "jump", letter(KEY_ESCAPE)); ok(p._waiting == &"" and p.is_visible_in_tree() and N2.of_action(&"jump") == "Space", "Esc leaves it"); await press(p, "jump", letter(KEY_3)); ok(p._waiting == &"jump" and p._tip.visible and "meaning of its own" in p._tip_text.text, "3 is the lute's"); await press(p, "jump", letter(KEY_E)); ok(N2.of_action(&"jump") == "E" and p.tab == &"Controls", "E is free, and does not turn the tab")
	var b := InputEventMouseButton.new(); b.button_index = MOUSE_BUTTON_MIDDLE; await press(p, "crouch", b); ok(N2.of_action(&"crouch") == "Middle mouse", "a mouse button"); await create_timer(.8).timeout; ok(written().get_value("keys","interact") == "key %d" % KEY_G and not written().has_section_key("keys","hurry"), "written down, only what changed")
	S._ready(); ok(N2.of_action(&"interact") == "G" and N2.of_action(&"crouch") == "Middle mouse", "read again"); var c = main.get_node("PauseMenu")._controls_page; var caps := []; for l in c.find_children("*","Label",true,false): caps.append(l.text)
	ok("Middle mouse" in caps and "Ctrl" not in caps, "the list of keys knows"); main.get_node("PauseMenu").set_open(false)
	var H = main.get_node("Hud"); ok(H._seat_hint.text == "[E]  Get up" and "[F]" in H._note.text, "hints know: %s, %s" % [H._seat_hint.text, H._note.text]); var a = N("Armchair").get_node("Interactable"); H._on_focus_changed(a); ok(H._prompt.text.begins_with("[G]  "), H._prompt.text)
	var one: Array = H._prompt._pieces(); ok(one.size() == 2 and one[0][1] and one[0][0] == "G" and not one[1][1] and is_equal_approx(one[0][2], H._prompt._cap_height(H._prompt.get_theme_font("font"), 21, load("res://ui/theme.tres").get_stylebox("normal","KeyLabel"))) and H._prompt.visible_characters == 0, "drawn as a square key and words"); ok(H._note._pieces().back()[1] and H._note._pieces().size() == 2, "a key at the end, too")
	pl.global_position = V3(0,.02,1); var before: Array = said.duplicate(); N("PipeStand").get_node("PipeSpot").interact(); await secs(1.5); var j := letter(KEY_E); j.pressed = true; Input.parse_input_event(j); await secs(.15); ok(pl.global_position.y > .1, "E jumps %.2f" % pl.global_position.y); j = letter(KEY_E); Input.parse_input_event(j); await secs(.1); S.reset(&"Controls"); ok(N2.of_action(&"interact") == "E" and N2.of_action(&"jump") == "Space" and N2.of_action(&"crouch") == "Ctrl" and InputMap.action_get_events("use_item").size() == 1, "all back")
	# every text names actions, never keys
	var bad := []; var find := RegEx.create_from_string("(?i)(left|right) mouse|mouse wheel|\\[(E|G|A|D|Space)\\]|A / D"); var stack := ["res://"]; var count := 0
	while stack:
		var d: String = stack.pop_back(); for sub in DirAccess.get_directories_at(d): if sub not in ["dev","addons","launcher",".godot","tools",".git"]: stack.append(d.path_join(sub))
		for f in DirAccess.get_files_at(d):
			if f == "key_names.gd" or f.get_extension() not in ["gd","tscn","tres"]: continue
			var t := FileAccess.get_file_as_string(d.path_join(f)); if t.length() > 400000: continue
			count += 1; for line in t.split("\n"): if "\"" in line and not line.strip_edges().begins_with("#") and find.search(line): bad.append(f + ": " + line.left(80))
	ok(bad.is_empty() and count > 300, "no fixed key in %d files %s" % [count, str(bad)])
	var holes := []; for n in main.find_children("*","",true,false): for prop in ["hint","controls_hint"]: if prop in n and n.get(prop) is String and "{" in N2.fill(n.get(prop)): holes.append(n.name)
	ok(holes.is_empty(), "every hint can be filled %s" % str(holes))
func t_texts() -> void:
	S = root.get_node("Settings"); var H = main.get_node("Hud"); var small: int = H._prompt.get_theme_font_size("font_size"); S.put(&"text_size", 1.5); ok(small == 24 and H._prompt.get_theme_font_size("font_size") == 36 and H._controls.get_theme_font_size("font_size") == 30, "half as large again")
	var t = N("Skull")._talker; pl.global_position = N("Skull").global_position + V3(0,-1,0) + N("Skull").global_basis.z * 2; t.say("Well."); await secs(.5); var big: float = t._label.global_basis.get_scale().x; S.put(&"text_size", 1.0); await secs(.3); ok(big / t._label.global_basis.get_scale().x > 1.4, "the skull too %.2f" % (big / t._label.global_basis.get_scale().x))
	E.remarked.emit("A remark."); await secs(.3); var plate = H._remark.get_children().filter(func(c): return c is Panel)[0]; ok(not plate.visible, "no plate"); S.put(&"text_backing", true); await secs(.2); ok(plate.visible and plate.size.x < 300 and plate.size.x > 80 and absf(plate.position.x + plate.size.x*.5 - H._remark.size.x*.5) < 2, "a plate as large as the words %s" % plate.size); ok(not H._shape.get_child(0).visible, "none without words"); S.put(&"show_fps", true); await secs(.1); ok(main.get_node("FrameRate").visible and "fps" in main.get_node("FrameRate/Number").text, "frames per second"); S.reset(); ok(not main.get_node("FrameRate").visible, "gone")
# What friends on Discord read, without Discord.
func t_discord() -> void:
	S = root.get_node("Settings"); var D = root.get_node("Presence"); var P = root.get_node("Party"); C = root.get_node("Climate"); ok(S.discord and not D.is_wanted() and D._discord == null, "nothing is told from a test")
	var a: Dictionary = D.describe(); ok(a.assets.large_image.begins_with("https://cdn.discordapp.com/app-icons/" + D.APP_ID), "with its picture"); ok(a.details == D.IDLE and a.state == "%s, %s" % [C.phase.title, C.weather.title.to_lower()] and not a.has("party"), "%s / %s" % [a.details, a.state])
	N("Armchair").get_node("Interactable").interact(); await secs(1.5); ok(D.describe().details == "In the armchair by the fire", "in the chair"); pl.get_up(); await secs(1.5); ok(D.describe().details == D.IDLE, "and up")
	var used := {}; for seat in main.find_children("*","Node3D",true,false): if "yaw_limit" in seat: var k := "seated:" + String(seat.get_parent().name).to_snake_case(); var hit := false; for b in D.SEATS: if k.begins_with(b): hit = true; used[b] = 1
	ok(used.size() == D.SEATS.size(), "every place named is a seat: %s" % str(D.SEATS.keys().filter(func(b): return not used.has(b)))); current_scene = main; ok(D.is_wanted(), "but from a game"); S.put(&"discord", false); ok(not D.is_wanted(), "unless switched off"); current_scene = null; S.put(&"discord", true)
	P.members[1] = {}; P.members[2] = {}; P.code = "ABCD"; a = D.describe(); ok(a.party.size == [2, 4] and not "ABCD" in str(a), "two of four, and never the code"); P.members.clear(); P.code = ""
# F1, Forget everything: as on the first day.
func t_anew() -> void:
	var Pr = root.get_node("Progress"); var P = root.get_node("Party"); var K = root.get_node("Codex"); S = root.get_node("Settings"); C = root.get_node("Climate"); var D = main.get_node("DebugMenu"); S.put(&"head_bob", false)
	D.press("Fill the Grimoire"); D.press("Add all fish"); D.press("Unlock all shapes"); C.set_weather(C.find_weather(&"snowfall")); var w = N("Wardrobe"); w.chosen[0] = 1; w._wear(); K.seated_seconds = 50.0; await secs(1.0); Pr.save()
	D.press("Forget everything"); await secs(.2); ok(P.stage == 0 and Pr.count("fish/goldfish") > 0, "one click only asks"); D.press("Really? Click once more"); await create_timer(3.0).timeout; await secs(1.0)
	ok(not is_instance_valid(D) and P.stage == 0, "a new room"); main = get_nodes_in_group("player")[0].owner; var file := ConfigFile.new(); file.load("user://progress.cfg")
	ok(file.get_value("progress","found").is_empty() or file.get_value("progress","found").size() < 6, "nothing found: %s" % str(file.get_value("progress","found"))); ok(K.entries.filter(func(e): return K.is_found(e)).size() < 3, "the Grimoire is empty"); ok(N("Aquarium").fish.is_empty() and Pr.count("fish/goldfish") == 0 and not K.holds(&"fish"), "no fish"); ok(N("Wardrobe").chosen[0] == 0 and load("res://player/wizard/wizard_figure.gd").worn == &"Panel", "the first clothes"); ok(C.weather.id == &"clear" and C.phase.id == &"sunset", "a clear sunset: %s %s" % [C.weather.id, C.phase.id]); ok(K.seated_seconds < 5.0, "never sat"); ok(not S.head_bob, "settings stay")
	ok(FileAccess.file_exists("user://progress_before_reset.cfg"), "a copy for whoever regrets it"); var old := ConfigFile.new(); old.load("user://progress_before_reset.cfg"); ok(int(old.get_value("counts","fish/goldfish",0)) > 0, "with everything in it")
	P.stage = 2; main.get_node("DebugMenu").press("Forget everything"); ok(not main.get_node("DebugMenu")._columns.find_children("*","Button",true,false).any(func(b): return b.text == "Really? Click once more"), "not while others may come in"); P.stage = 0
# F1, Unlock and Start over: post, fish and Grimoire, there and gone again.
func t_undo() -> void:
	var Pr = root.get_node("Progress"); var K = root.get_node("Codex"); var D = main.get_node("DebugMenu"); var sh = N("TrinketShelf"); var g = N("Aquarium"); var twice := func(b: String) -> void: D.press(b); D.press("Really? Click once more")
	D.press("Add all letters and trinkets"); await secs(.2); ok(sh._shown.size() == 8 and sh._letter.count() == 8 and sh._rack.enabled, "all the post"); ok(Pr.has("codex/shelf_full") and Pr.has("codex/ravens_post"), "and what the Grimoire says to it"); D.press("Add all letters and trinkets"); await secs(.1); ok(sh._shown.size() == 8, "nothing twice")
	var RP = load("res://characters/raven_post.gd"); ok(RP.next(0) == RP.BUTTON, "only buttons are left"); E.trinket_taken.emit(RP.trinkets()[0], V3(0,1,-7)); await secs(.1); ok(sh._shown.size() == 8, "nor from the tray")
	D.press("Forget letters and trinkets"); ok(sh._shown.size() == 8, "one click only asks"); D.press("Really? Click once more"); await secs(.2); ok(sh._shown.is_empty() and sh._letter.count() == 0 and not sh._rack.enabled and sh._slots.get_children().all(func(s): return s.get_child_count() == 0), "shelf and rack empty at once"); ok(RP.next(0) is LetterData, "it begins again")
	D.press("Add all fish"); await secs(.3); var most: int = g.fish.size(); ok(most > 10 and K.holds(&"fish"), "fish"); g._lean.active = true; twice.call("Remove all fish"); await secs(.4); ok(g.fish.is_empty() and Pr.count("fish/goldfish") == 0 and not K.holds(&"fish") and g._water.find_children("*","",true,false).all(func(x): return not x.has_method("startle")), "no fish"); g._lean.active = false; D.press("Add all fish"); await secs(.3); ok(g.fish.size() == most, "all of them again")
	D.press("Fill the Grimoire"); D.press("Unlock all shapes"); E.happened.emit(&"beer_finished"); for e in K.entries: K.mark_seen(e)
	twice.call("Reset the Grimoire"); await secs(.2); K._catch_up(); K._check(&""); var left: Array = K.entries.filter(func(e): return K.is_found(e) or K.is_seen(e)).map(func(e): return e.id); ok(left.is_empty(), "an empty book, also after the next start: %s" % str(left)); E.happened.emit(&"letter"); ok(Pr.has("codex/ravens_post"), "and it fills again")

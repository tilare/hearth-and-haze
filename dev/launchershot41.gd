extends SceneTree
# Photographs the launcher off the screen, in every state: launchershot41.gd, started by launchershots.sh
const Repo = preload("res://repo.gd")
var win: Control
func snap(n: String) -> void: await create_timer(.35).timeout; await process_frame; root.get_texture().get_image().save_png(OS.get_environment("SHOTS")+"/la_"+n+".png"); print("SHOT ", n)
func _initialize() -> void:
	var S := Repo.State; await process_frame; win = load("res://launcher.tscn").instantiate(); root.add_child(win); root.position = Vector2i(-5000,200); var t := Time.get_ticks_msec(); await snap("checking"); await create_timer(1.6).timeout
	while win.known.state == S.CHECKING: await process_frame
	print("LOOK took ", Time.get_ticks_msec()-t, " ms"); await create_timer(.5).timeout; await snap("real_"+win._time_of_day())
	if OS.get_cmdline_user_args().has("--sizes"):
		for s in [Vector2i(768,432), Vector2i(1900,720), Vector2i(1000,1000), Vector2i(1920,1080)]: root.size = s; await create_timer(.3).timeout; await snap("size_%dx%d" % [s.x, s.y])
	if OS.get_cmdline_user_args().has("--update"):
		# presses the button, for real
		var said := []; var last := ""; print("BEFORE ", win.known)
		if win._main_button.text != "Update": print("NOTHING TO UPDATE"); quit(); return
		win._main_button.pressed.emit(); t = Time.get_ticks_msec(); var n := 0
		while win.working or win.known.state == S.CHECKING:
			await create_timer(.1).timeout
			var now: String = win._status.text+" | "+win._detail.text
			if now != last: said.append("%.1f s  %s" % [(Time.get_ticks_msec()-t)/1000.0, now]); last = now; n += 1; if n in [2,4,6]: await snap("update%d" % n)
		print("\n".join(said)); print("AFTER ", win.known); await create_timer(1).timeout; await snap("updated")
	if OS.get_cmdline_user_args().has("--play"):
		win.repo.godot = "C:/Windows/System32/where.exe"; print("PLAY"); win._main_button.pressed.emit(); await create_timer(8).timeout; print("STILL OPEN"); quit(); return
	if OS.get_cmdline_user_args().has("--all"):
		var k := {build=54, newest=57, behind=3, ahead=2, files=PackedStringArray(["room/tower_room.tscn","props/cat.tscn","main.tscn"]), branch="idea", trouble="batch response: This repository exceeded its LFS budget. The account responsible should purchase more data packs"}
		for n in S: if n not in ["CHECKING","UPDATING"]: win.known = k.merged({state=S[n]}); win._show_state(); await snap(n.to_lower())
		win._unfolded.merge({"incoming":true,"unread":true,"earlier":true}, true); win._write_notes(); await snap("unfolded"); win._unfolded.clear(); win._write_notes(); await process_frame; await process_frame; win._notes.get_v_scroll_bar().value = 9999; await snap("bottom"); win._unread = PackedStringArray([win._entries[0].id]); win._write_notes(); win._notes.get_v_scroll_bar().value = 0; await snap("unread")
		win.working = true; win._show_progress(0, 126000000, 356000000); await snap("downloading"); win._show_progress(2,0,0); await snap("preparing"); win.working = false
	quit()

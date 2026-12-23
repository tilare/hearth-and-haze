extends "shot9.gd"
# The magic lantern, bottled stars, chessboard and meteors. "show" needs the internet and the CEF add-on.
const FILM := "https://www.youtube.com/watch?v=WhWc3b3KhnY"
func chess(_a) -> void:
	await sky("night","clear"); await secs(1); near("Chessboard",V(.05,.62,.50),V(0,.28,0)); await secs(.6); await snap("chess1"); near("Chessboard",V(-.9,1.3,1.1),V(0,.2,0)); await secs(.4); await snap("chess2"); eye(V(-.6,1.6,1.4),V(.7,.3,3.9)); await secs(.4); await snap("chess3")
func bottle(_a) -> void:
	await sky("night","clear"); await secs(1); var b: Node3D = N("ApothecaryTable").get_node("Visual/StarTincture"); var p := b.global_position
	for i in 2:
		eye(p+[V(-.14,.20,-.34),V(-.45,.55,-1.0)][i],p+V(0,.09,0)); await secs(.6); await snap("bottle%d" % i)
func meteors(_a) -> void:
	await sky("night","meteor_shower"); at(V(-.4,0,-7.4), 0, 14); await secs(1); await snap("met1"); await secs(.6); await snap("met2"); var w = main.get_node("WeatherEffects"); w.send_meteor(); await secs(.9); await snap("met3"); at(V(0,0,-1.5),0,8); w.send_meteor(); await secs(.8); await snap("met4")
	pl.set_physics_process(true); N("Hourglass").get_node("Interactable").interact(); await secs(1.5); await snap("met_dial")
func rolled(_a) -> void:
	await sky("sunset","clear"); await secs(1); eye(V(2.02,1.22,1.25),V(3.4,2.3,-2.08)); await secs(.5); await snap("ml_off"); eye(V(2.4,1.6,.2),V(1.0,2.3,1.7)); await secs(.4); await snap("ml_stand"); eye(V(-1.8,1.6,-.6),V(2.4,1.9,-.6)); await secs(.4); await snap("ml_room")
func show(_a) -> void:
	await sky("night","clear"); await secs(.5); pl.set_physics_process(true); pl.set_process(true); var l = N("MagicLantern"); var p = l.get_node("Picture"); p.address = FILM
	N("Armchair").get_node("Interactable").interact(); await secs(1.5); l.get_node("CordUse").interact(); await secs(1.9); await snap("ml_blank"); var t := 0.0
	while not p.playing and t < 22: await secs(.5); t += .5
	print("PLAYING ", p.playing, " after ", t); await secs(6); eye(V(2.02,1.22,1.25),V(3.4,2.3,-2.08)); await secs(.5); await snap("ml_chair"); print("color ", p.color); p._page.ipc_message.connect(func(m): if str(m).begins_with("AUDIO"): print(m)); p._run("window.sendIpcMessage('AUDIO '+JSON.stringify({rate:wizAudio.sampleRate,state:wizAudio.state,base:wizAudio.baseLatency,out:wizAudio.outputLatency,t:wizAudio.currentTime,under:wizAudio.playbackStats&&[wizAudio.playbackStats.underrunEvents,wizAudio.playbackStats.underrunDuration,wizAudio.playbackStats.totalDuration]}))"); print("hearing ", p._hearing)
	pl.set_process(true); l.get_node("SheetUse").interact(); await secs(2.5); await snap("ml_lean"); for i in 12: motion(-30,-14); await process_frame
	await secs(.4); await snap("ml_lean2"); print("lean state ", pl.state, " mouse ", p.cursor)
	var e := InputEventMouseButton.new(); e.button_index = 2; e.pressed = true; root.push_input(e); await secs(2.0); print("back in the chair ", pl.state)
	pl.get_up(); await secs(1.2); eye(V(-1.8,1.6,-.6),V(2.4,1.7,-.6)); await secs(.5); await snap("ml_room_on"); pl.set_process(false); eye(V(2.2,1.60,.19),V(3.45,2.2,-2.06)); await secs(.4); await snap("ml_shadow")
func hat(_a) -> void:
	await sky("night","clear"); await secs(.5); pl.set_process(false); var l = N("MagicLantern"); l.running = true; l._drop = 1.0; eye(V(2.2,1.75,.19),V(3.45,2.2,-2.06)); await secs(2); await snap("hat1"); eye(V(2.75,1.75,-.9),V(3.45,2.2,-2.06)); await secs(.4); await snap("hat2")
	eye(V(-1.8,1.6,-.6),V(2.4,1.7,-.6)); await secs(.4); await snap("hat_room"); eye(V(-.3,1.6,1.6),V(2.2,1.7,0)); pl.get_node("Head/Camera/Mouth").exhale(.9,Color.WHITE); var s = root.get_tree() if false else null
	for q in main.find_children("*","SmokeShape",true,false): q.global_position = V(2.0,1.78,.55)
	await secs(1.0); await snap("hat_smoke")
func big(_a) -> void:
	await sky("night","meteor_shower"); await secs(1); eye(V(-.6,1.6,-8.6),V(-.6,14,-60)); main.get_node("WeatherEffects").send_meteor()
	for i in 4: await secs(.3); await snap("big%d" % i)
func fix15(_a) -> void:
	await sky("night","clear"); await secs(1); eye(V(2.4,1.6,.2),V(1.0,2.6,1.7)); await secs(.4); await snap("f_hang"); eye(V(1.6,1.5,.4),V(3.5,3.9,-2.0)); await secs(.4); await snap("f_ropes"); eye(V(-.4,1.6,-.6),V(-2.4,.3,-2.4)); await secs(.4); await snap("f_board"); eye(V(-1.6,1.7,.6),V(1.4,1.0,2.6)); await secs(.4); await snap("f_area")
func sound(_a) -> void:
	await sky("night","clear"); await secs(.5); var l = N("MagicLantern"); var p = l.get_node("Picture"); p.address = FILM; l.get_node("CordUse").interact()
	while not p.playing: await secs(.2)
	p._page.ipc_message.connect(func(m): if str(m).begins_with("AUDIO"): print(m)); p._run("window.sendIpcMessage('AUDIO '+JSON.stringify({rate:wizAudio.sampleRate,state:wizAudio.state,base:wizAudio.baseLatency,out:wizAudio.outputLatency,t:wizAudio.currentTime,under:wizAudio.playbackStats&&[wizAudio.playbackStats.underrunEvents,wizAudio.playbackStats.underrunDuration,wizAudio.playbackStats.totalDuration]}))")
	for i in 4: await secs(5); p._run("window.sendIpcMessage('AUDIO '+JSON.stringify({rate:wizAudio.sampleRate,state:wizAudio.state,base:wizAudio.baseLatency,out:wizAudio.outputLatency,t:wizAudio.currentTime,under:wizAudio.playbackStats&&[wizAudio.playbackStats.underrunEvents,wizAudio.playbackStats.underrunDuration,wizAudio.playbackStats.totalDuration]}))")
	await secs(.4)
func opening(_a) -> void:
	await sky("sunset","clear"); await secs(.5); var o = main.get_node("Opening"); o.begin(); await secs(1.9); await snap("o1"); await secs(3.2); await snap("o2"); o._leave_title(); await secs(.8); await snap("o3"); await secs(1.7); await snap("o4"); await secs(1.2); await snap("o5"); await secs(1.2); await snap("o6"); await secs(1.6); await snap("o7"); print("OPENING ", o.stage, " camera ", root.get_viewport().get_camera_3d().get_path())
func pages(_a) -> void:
	await sky("night","clear"); await secs(.5); var m = main.get_node("PauseMenu"); m.set_open(true); await create_timer(.3).timeout; await snap("m1"); m._show_page(m._settings_page, m._resume); await create_timer(.2).timeout; await snap("m2"); m._show_page(m._controls_page, m._resume); await create_timer(.2).timeout; await snap("m3"); m._night.show(); m._night.modulate.a = 1; m._goodbye.text = m.GOODBYES[3]; await create_timer(.2).timeout; await snap("m4"); paused = false
func orbhaze(a) -> void:
	for t in ["day","sunset","night","morning"]:
		await sky(t, a[1] if a.size() > 1 else "clear"); await secs(1.2); eye(V(-.45,1.6,3.75),V(.1,1.5,-5.5)); await secs(1.0); await snap("oh_%s_%s" % [a[0], t])
func venom(_a) -> void:
	await sky("sunset","clear"); await secs(.5); pl.set_physics_process(true); pl.global_position = V(-.4,.02,1.8); pl.get_node("Head").rotation = Vector3(-.05,-.3,0); var T = root.get_node("Trips"); T.begin(T.all.filter(func(t): return t.id == &"toad_venom")[0])
	for q in [["b1",11.0],["b2",15.5],["b3",18.0]]: T._elapsed = q[1]; await secs(.5); await snap("tv_"+q[0])
	T._elapsed = 29.9; await secs(1.5)
	for q in [["flower",4.0],["passage1",30.0],["passage2",44.0],["court1",75.0],["court2",92.0],["light",130.0]]: T._elapsed = q[1]; await secs(1.5); await snap("tv_"+q[0])
	T._elapsed = 85.0; await secs(.3); pl.set_process(false); pl.get_node("Head").look_at(N("BrassBell").global_position); await secs(.6); pl.set_process(true); T._elapsed = 134.9; await secs(1); T._elapsed = 19.0; await secs(.4); await snap("tv_back1"); T._elapsed = 28.0; await secs(3); await snap("tv_back2")
	print("VENOM state ", pl.adrift, " eye ", pl.get_node("Head").position.y, " layers ", pl._camera.cull_mask)

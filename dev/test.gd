extends SceneTree
var fails := 0
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m)
	if not c: fails += 1
func ticks(n: int) -> void:
	for i in n: await physics_frame
func _initialize() -> void: run()
func run() -> void:
	var part := OS.get_cmdline_user_args()[0]
	var main: Node = load("res://main.tscn").instantiate()
	root.add_child(main)
	await ticks(60)
	var pl: CharacterBody3D = main.get_node("Player")
	ok(pl.is_on_floor() and absf(pl.position.y) < .06, "lands on floor y=%.3f" % pl.position.y)
	Input.action_press("hurry"); Input.action_press("move_forward")
	var worst := 0.0; var worstb := 0.0
	if part == "walls":
		# walls: walk hurried in every direction from centre
		for d in range(0, 360, 10):
			pl.position = Vector3(-.3,.05,0); pl.velocity = Vector3.ZERO; pl.rotation.y = deg_to_rad(d); pl.reset_physics_interpolation()
			await ticks(200)
			if pl.position.y < -.3: ok(false, "fell at %d" % d)
			if pl.position.z > -5.0: worst = maxf(worst, Vector2(pl.position.x, pl.position.z).length())
		ok(worst < 5.3, "stays inside walls, max radius %.2f" % worst)
	if part == "balcony":
		for d in range(-100, 101, 10):
			for j in [false, true]:
				pl.position = Vector3(0,.05,-6.6); pl.velocity = Vector3.ZERO; pl.rotation.y = deg_to_rad(d)
				if j: Input.action_press("jump")
				await ticks(150)
				Input.action_release("jump")
				worstb = maxf(worstb, minf(Vector2(pl.position.x, pl.position.z+5.9).length(), Vector2(pl.position.x+4.73, pl.position.z+7.123).length()+.96))
				if pl.position.y < -.3: ok(false, "fell off balcony at %d" % d)
		ok(worstb < 3.05, "balcony limit holds, max radius %.2f" % worstb)
	if part == "moves":
		# through the arch
		pl.position = Vector3(0,.05,-3.5); pl.rotation.y = 0; await ticks(100)
		ok(pl.position.z < -6.5, "walks through arch z=%.2f" % pl.position.z)
		Input.action_release("move_forward"); Input.action_release("hurry")
		# jump height onto stool, then table
		pl.position = Vector3(0,.05,0); pl.velocity = Vector3.ZERO; await ticks(20)
		Input.action_press("jump"); await ticks(2); Input.action_release("jump")
		var top := 0.0
		for i in 60:
			await physics_frame
			top = maxf(top, pl.position.y)
		ok(top > .48, "jump apex %.2f" % top)
		# crouch and headroom
		var b := StaticBody3D.new(); var cs := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = Vector3(1,.2,1); cs.shape = bx; b.add_child(cs); main.add_child(b)
		pl.position = Vector3(0,.05,0); Input.action_press("crouch"); await ticks(20)
		b.position = Vector3(0,1.35,0); await ticks(3); Input.action_release("crouch"); await ticks(20)
		ok(pl.crouching, "stays crouched under low obstacle")
		b.position = Vector3(50,0,0); await ticks(20); ok(not pl.crouching, "stands when clear"); b.queue_free()
		# the same key as a toggle
		var St := root.get_node("Settings"); St.toggle_crouch = true
		Input.action_press("crouch"); await ticks(5); Input.action_release("crouch"); await ticks(20); ok(pl.crouching, "toggle: stays down")
		Input.action_press("crouch"); await ticks(5); Input.action_release("crouch"); await ticks(20); ok(not pl.crouching, "toggle: up again")
		Input.action_press("crouch"); await ticks(5); Input.action_release("crouch"); await ticks(5); Input.action_press("jump"); await ticks(5); Input.action_release("jump"); await ticks(20); ok(not pl.crouching, "toggle: a jump stands up")
		St.toggle_crouch = false; await ticks(60)
	Input.action_release("move_forward"); Input.action_release("hurry")
	if part == "props":
		# interactables
		var ids := {}; var seen: Array = []
		root.get_node("Events").interacted.connect(func(id): seen.append(id))
		var space := pl.get_world_3d().direct_space_state
		var cap := CapsuleShape3D.new(); cap.radius = .28; cap.height = 1.7
		var list := main.find_children("*", "Area3D", true, false).filter(func(a): return "prompt" in a)
		for a in list:
			if ids.has(a.id): ok(false, "duplicate id " + a.id)
			ids[a.id] = true
			if a.id == &"" or a.prompt == "": ok(false, "blank on " + str(a.get_parent().name))
			var t: Vector3 = a.get_node("Shape").global_position; var spots := 0; var spot := Vector3.ZERO
			for i in 24:
				for r in [.7,1.0,1.3,1.55]:
					var q := Vector3(t.x+sin(i*TAU/24)*r, .03, t.z+cos(i*TAU/24)*r)
					var tub: Node3D = main.get_node("TowerRoom/Props/HotTub")
					if Vector2(q.x-tub.position.x, q.z-tub.position.z).length() < .8: q.y = .2
					if absf(q.x) > 1.2 and Vector2(q.x,q.z).length() > 5.15 and Vector2(q.x,q.z).length() < 6.4 and q.z > -5.6: continue # inside the hollow wall
					var s := PhysicsShapeQueryParameters3D.new(); s.shape = cap; s.transform.origin = q+Vector3.UP*.86; s.collision_mask = 1
					if not space.intersect_shape(s,1).is_empty(): continue
					if (q.z < -5.6 or Vector2(q.x,q.z).length() > 6.4) and space.intersect_ray(PhysicsRayQueryParameters3D.create(q+Vector3.UP, q-Vector3.UP*.3, 1)).is_empty(): continue # over the valley
					var eye := q+Vector3.UP*1.6
					var rq := PhysicsRayQueryParameters3D.create(eye, eye+(t-eye).normalized()*2.2, 3); rq.collide_with_areas = true
					var h := space.intersect_ray(rq)
					if h and h.collider == a: spots += 1; spot = q
			if a.id == &"stool" and main.get_node("TowerRoom/Props/Cat").global_position.distance_to(t) < .8: continue # the cat had it first
			if str(a.id).begins_with("train_seat") or str(a.id).begins_with("club_") or a.id in [&"small_neighbor", &"smaller_door"]: continue # only for the tiny, see test16
			if a.id == &"storm": continue # only in a thunderstorm, before the eyes, see storm in test17
			if a.id == &"cat_lap": pl.respawn(); continue # only while the cat is on a seated player
			ok(spots > 0, "%s reachable from %d spots" % [a.id, spots])
			if spots:
				pl.position = spot; pl.velocity = Vector3.ZERO
				var dir := t-(spot+Vector3.UP*1.6); pl.rotation.y = atan2(-dir.x,-dir.z); pl.get_node("Head").position.y = 1.6; pl.get_node("Head").rotation.x = atan2(dir.y, Vector2(dir.x,dir.z).length())
				await ticks(4)
				for i in 90: # a kitchen in use is busy for a moment
					if a.enabled: break
					await ticks(1)
				await ticks(2)
				var ev := InputEventAction.new(); ev.action = "interact"; ev.pressed = true; root.push_input(ev)
				await ticks(1)
				if a.enabled and (seen.is_empty() or seen[-1] != a.id): ok(false, "E did not trigger %s, seen %s, looking at %s from %s" % [a.id, str(seen[-1]) if seen else "", str(pl.get_node("Head/Camera/Interactor").focused), str(pl.position)])
			pl.respawn(); await ticks(300 if a.id in [&"record_player", &"keg"] else 60); root.get_node("Events").put_away_requested.emit(); await ticks(70); if root.get_node("Trips").is_active(): root.get_node("Events").sober_requested.emit(); await ticks(150)
		ok(list.size() == 118, "118 interactables, found %d" % list.size())
		# pause
		var ev := InputEventAction.new(); ev.action = "pause"; ev.pressed = true; root.push_input(ev); await process_frame
		ok(paused and main.get_node("PauseMenu").visible, "Esc pauses")
		root.push_input(ev); await process_frame; ok(not paused, "Esc resumes")
	print("FAILS ", fails); quit()

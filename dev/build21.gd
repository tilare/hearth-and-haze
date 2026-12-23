extends "build18.gd"
# The ward across the arch: its scene, its spell in the wand, its words, its place in the room.
func _initialize() -> void:
	for f in DirAccess.get_files_at("res://materials"):
		if f.ends_with(".tres"): M[f.get_basename()] = load("res://materials/" + f)
	rng.seed = 21
	for step in ["ward21","spell21","words21","room21"]:
		if step in OS.get_cmdline_user_args(): call(step)
	print("BUILD21 DONE"); quit()
const WARD_AT := Vector3(0,0,-5.75)
func ward21() -> void:
	var root := Node3D.new(); root.name = "ArchWard"; root.set_script(script_of("props/arch_ward.gd"))
	var q := QuadMesh.new(); q.size = Vector2(2.4,3.4); q.subdivide_width = 12; q.subdivide_depth = 16
	var f := MeshInstance3D.new(); f.mesh = q; f.material_override = shaded("props/arch_ward.gdshader"); f.cast_shadow = 0; f.extra_cull_margin = .1; uniq(add(root, f, "Film", V(0,1.7,0)))
	# signs on the faces of the arch stones, from the left foot over the crown to the right
	var r := un(root, "Runes"); var rm := shaded("props/ward_rune.gdshader"); var spots := []
	for i in 6: spots.append([V(-1.37,.18+.36*i,0), 0.0])
	for i in 9:
		var a := PI - PI*i/8.0; spots.append([V(cos(a)*1.36, 2.2+sin(a)*1.36, 0), rad_to_deg(a)-90.0])
	for i in 6: spots.append([V(1.37,1.98-.36*i,0), 0.0])
	for i in spots.size():
		# the ends of the crown lie half behind the stones below them
		if i in [1,3,4,6,14,16,19]: continue
		var s := QuadMesh.new(); s.size = Vector2(.17,.17); var n := MeshInstance3D.new(); n.mesh = s; n.material_override = rm; n.cast_shadow = 0
		var p: Vector3 = spots[i][0]; p.z = (.505 + .012) if absf(spots[i][1]) > .01 or (i > 6 and i < 14) else (.525 + .012)
		add(r, n, "Rune", p, V(0,0,spots[i][1])); n.set_instance_shader_parameter("sign_seed", float(i)+1.0)
	un(root, "Aim", V(0,1.5,0))
	var l := un(root, "Leaves"); var bm := BoxMesh.new(); bm.size = V(.085,.004,.06)
	for i in 4: mi(l, bm, ["leaf_orange","leaf_red","leaf_gold","leaf_orange"][i], V(0,1,0), Vector3.ZERO, Vector3.ONE, "Leaf")
	# the touchstone: the fourth stone of the left jamb
	for t in [[root,"Touchstone",V(-1.37,1.26,.539)]]:
		var s := QuadMesh.new(); s.size = Vector2(.30,.30); var n := MeshInstance3D.new(); n.mesh = s; n.material_override = rm; n.cast_shadow = 0; uniq(add(t[0], n, t[1], t[2])); n.set_instance_shader_parameter("sign_seed", 9.0); n.set_instance_shader_parameter("power", .26)
	area(root, "Interactable", "arch_ward", "Cast a ward across the arch", V(.36,.40,.26), V(-1.37,1.26,.43))
	sound(root, "SpreadSound", "effects/ward_spread", "Effects", V(0,1.6,0), 0.0, 4.0); sound(root, "PopSound", "effects/ward_pop", "Effects", V(0,1.6,0), 1.0, 4.0); sound(root, "CrossSound", "effects/ward_cross", "Effects", V(0,1.4,0), -3.0, 3.0)
	for n in ["SpreadSound","PopSound","CrossSound"]: root.get_node(n).max_db = 0.0
	save(root, "props/arch_ward.tscn")
func teal21(energy: float) -> StandardMaterial3D:
	var m := hot18(energy); m.albedo_color = Color(.45,1,.92); m.emission = Color(.2,.95,.82); return m
func spell21() -> void:
	var w := edit("player/wand.tscn"); var tip: Node = w.get_node("%Tip")
	for n in ["%WardGlow","%Drop","%WardSound","%PokeSound"]:
		if w.has_node(n): w.get_node(n).free()
	var g := un(tip, "WardGlow"); var b := mi(g, ball(.012,10,6), "amber", V(0,0,0), Vector3.ZERO, Vector3.ONE, "Bead"); b.material_override = teal21(2.6); b.cast_shadow = 0
	var d := un(w, "Drop"); b = mi(d, ball(.022,10,7), "amber", V(0,0,0), Vector3.ZERO, Vector3.ONE, "Bead"); b.material_override = teal21(2.8); b.cast_shadow = 0
	uniq(streak(d, "DropTail", .16, .034, Color(.3,1.5,1.3)))
	near_sound(w, "WardSound", "wand_ward", -2.0); near_sound(w, "PokeSound", "wand_poke", -3.0); save(w, "player/wand.tscn")
func words21() -> void:
	entry_11("polite_door",22,"The Polite Door","The arch lets everything in and never asks. The glowing stone beside it knows some manners.","The Wizard hung a bubble in the doorway. The wind knocked, was not admitted, and wrote its name on the outside.","ward_raised")
	var e: Resource = load("res://codex/entries/polite_door.tres"); e.section = 5; ResourceSaver.save(e, "res://codex/entries/polite_door.tres")
	for q in [["skull", [["ward_raised","A bubble. Eight out of ten. It would be nine, but it is keeping a draft from me, and I was fond of the draft."],["ward_popped","I had just got used to the quiet. I am very good at quiet."],["ward_smoke","It hit the window and became a better ring. Minus one for the accident. Plus two for the accident."],["chat","I tried to hear the wind through that film. Then I remembered about my ears.","ward"]]],
		["toad", [["ward_raised","So. The outside is a picture now. I have lived in smaller pictures."],["ward_popped","Pop. Everything that shines ends in pop. I say this as an amphibian."],["ward_crossed","You walk through it like it is nothing. It noticed. Those always notice."],["chat","I made one of those once. Over a whole pond. It was somebody's birthday. I will not say whose.","ward"]]],
		["raven", [["ward_raised","Invisible wall! Known enemy! I have met it before, at speed!"],["ward_popped","Ha! It blinked first!"],["ward_smoke","The smoke fell for it too. Amateur."]]]]:
		var p := "res://characters/data/%s.tres" % q[0]; var c: Resource = load(p); var lines: Array[SpokenLine] = []; var had := {}
		for l in c.lines: lines.append(l); had[l.text] = 1
		for w in q[1]:
			if had.has(w[1]): continue
			var l: Resource = load("res://characters/spoken_line.gd").new(); l.topic = StringName(w[0]); l.text = w[1]
			var n: Array[StringName] = []
			for x in w.slice(2): n.append(StringName(x))
			l.needs = n; lines.append(l)
		c.lines = lines; print(q[0], " ", ResourceSaver.save(c, p))
# As text, because of the MultiMeshes there.
func room21() -> void:
	var p := "res://room/tower_room.tscn"; var s := FileAccess.get_file_as_string(p)
	if s.contains("arch_ward.tscn"): return
	s = s.insert(s.find("[ext_resource"), '[ext_resource type="PackedScene" path="res://props/arch_ward.tscn" id="arch_ward_21"]\n')
	s = s.insert(s.find('[node name="Lute" parent="Props"'), '[node name="ArchWard" parent="Props" instance=ExtResource("arch_ward_21")]\ntransform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, %s)\n\n' % WARD_AT.z)
	var f := FileAccess.open(p, FileAccess.WRITE); f.store_string(s); f.close()

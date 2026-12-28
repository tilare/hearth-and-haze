extends "viewer56.gd"
# Measures the outline of every seat from its real meshes and writes them into player/wizard/wizard_seats.gd: RUN_TIMEOUT=200 bash dev/run.sh seats58 seats58
# Run it again after changing a seat. Heights compared to the eyes, every 5 cm from 0.70 m behind them to 1.55 m ahead.
const NOT := ["TripHum","Water","Steam","Haze","Film","Ring","Duck","Puffs","Cloud","Stand"]
func outline(s, half := .10) -> Array:
	var tiny: float = load("res://player/player.gd").TINY_SIZE if s.for_the_tiny else 1.0; if s.for_the_tiny: half = .13
	var e: Transform3D = s.eye.global_transform; var into := Transform3D(Basis(Vector3.UP, s.facing_yaw()+PI).scaled(V(tiny,tiny,tiny)), e.origin).affine_inverse(); var tops := {}; var whole: Node = s.owner if s.owner else s.get_parent(); if s.for_the_tiny: whole = whole.get_node("Hall")
	for m in whole.find_children("*","MeshInstance3D",true,false):
		if not m.mesh or (tiny == 1.0 and not m.is_visible_in_tree()) or NOT.any(func(w): return w in String(m.name)) or tiny < 1.0 and not String(m.name) in ["Lounge","Gallery","Bar","JarThings","Hall"]: continue
		var to: Transform3D = into*m.global_transform; var f: PackedVector3Array = m.mesh.get_faces()
		for i in range(0,f.size(),3):
			var a := to*f[i]; var b := to*f[i+1]; var c := to*f[i+2]
			if minf(a.x,minf(b.x,c.x)) > half or maxf(a.x,maxf(b.x,c.x)) < -half or minf(a.y,minf(b.y,c.y)) > .25: continue
			for u in 9:
				for w in 9-u:
					var p := a+(b-a)*(u/8.0)+(c-a)*(w/8.0)
					if absf(p.x) <= half and p.y < .25: var k := roundi(p.z/.05); tops[k] = maxf(tops.get(k,-9.0), p.y)
	var l := []; for k in range(-14,32): l.append(snappedf(tops.get(k,-9.0), .01))
	return l
func key_of(s) -> String:
	var o: Node = s.owner if s.owner else s.get_parent(); return "%s/%s" % [o.scene_file_path.get_file().get_basename(), s.get_parent().get_path_to(s) if s.get_parent() == o else o.get_path_to(s)]
func seats58(_a) -> void:
	await secs(.5); var rows := {}
	# Cushions give way, so they are measured with somebody on them.
	for s in main.find_children("*","Node3D",true,false): if is_seat(s) and not s.for_the_tiny: s.occupied = true
	await secs(3)
	for s in main.find_children("*","Node3D",true,false): if is_seat(s) and (not s.for_the_tiny or "mouse_club" in key_of(s)) and not "Water" in key_of(s) and not key_of(s) in rows: rows[key_of(s)] = outline(s)
	var t := ""; var ks := rows.keys(); ks.sort(); for k in ks: t += "\t\"%s\": %s,\n" % [k, str(rows[k]).replace("-9.0","NO").replace(" ","")]; print("SEAT ", k, " ", str(rows[k]).replace("-9.0","."))
	var p := ProjectSettings.globalize_path("res://player/wizard/wizard_seats.gd"); var x := FileAccess.get_file_as_string(p); var a := x.find("const OUTLINES"); var b := x.find("}\n", a); a = x.find("{\n", a)+2
	var o := FileAccess.open(p, FileAccess.WRITE); o.store_string(x.substr(0,a)+t.replace(",",", ").replace(", \n",",\n")+x.substr(b)); o.close(); quit()

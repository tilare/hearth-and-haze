extends SceneTree
# Points on the surfaces of everything around the seats on the balcony, for dev/seats51.py: run headless, writes isolated/seats51.json
func _initialize() -> void:
	var r: Node3D = load("res://room/tower_room.tscn").instantiate(); root.add_child(r); await process_frame; await process_frame
	var out := {}
	for k in [["rock","Props/RockingChair",true],["table","Props/TableLantern",true],["chair","Props/GardenChair",true],["lemon","Balcony/LemonTree",false],["rail","Balcony/Railing",false],["posts","Balcony/Cover",false],["line","Balcony/WashingLine",false],["sock1","Balcony/Sock1",false],["sock2","Balcony/Sock2",false],["sock3","Balcony/Sock3",false],["wall","Outside",false],["scope","Props/Telescope",false],["planter","Balcony/Planter2",false],["rod","Props/FishingSpot",false]]:
		var n: Node3D = r.get_node(k[1]); var own := n.global_transform.affine_inverse() if k[2] else Transform3D.IDENTITY; var pts := []; var all := n.find_children("*","MeshInstance3D",true,false); all.append(n)
		for m in all:
			if not m is MeshInstance3D or not m.mesh or m.name == "Surface" or m.name == "Roof" and k[0] == "wall": continue
			var t: Transform3D = own*m.global_transform
			for s in m.mesh.get_surface_count():
				var a: Array = m.mesh.surface_get_arrays(s); var v: PackedVector3Array = a[0]; var ix: PackedInt32Array = a[12] if a[12] else PackedInt32Array(range(v.size()))
				for i in range(0, ix.size(), 3):
					var p := t*v[ix[i]]; var q := t*v[ix[i+1]]; var w := t*v[ix[i+2]]; if not k[2] and (p.x < .2 or p.x > 4.0 or p.z > -4.8 or p.z < -9.6 or p.y > 2.4 or p.y < -.1): continue
					var c := clampi(ceili(maxf(p.distance_to(q), maxf(q.distance_to(w), p.distance_to(w)))/.03), 1, 40)
					for x in c+1: for y in c+1-x: var o := p+(q-p)*x/c+(w-p)*y/c; pts.append([snappedf(o.x,.001),snappedf(o.y,.001),snappedf(o.z,.001)])
		out[k[0]] = pts; print(k[0]," ",pts.size())
	var f := FileAccess.open("res://dev/isolated/seats51.json", FileAccess.WRITE); f.store_string(JSON.stringify(out)); f.close(); quit()

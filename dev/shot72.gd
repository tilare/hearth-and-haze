extends "shot71.gd"
# Folded legs on a cushion of the chessboard: SHOT=shot72 bash dev/snap.sh
# robe72 <time> <robe 0-3> [layers|strips]: from the opposite cushion, above, both sides, behind and close, without the board
# layers: robe blue, trim yellow, deep green, cream white, lining red (white from its back), other backs dark; strips: the twelve strips of the skirt and heights every 10 cm
func robe72(a) -> void:
	await calm(a[0], "clear"); main.get_node("Hud").hide(); pl.hide(); b = N("Chessboard"); var W = load("res://player/wizard/wizard_clothing.gd"); var i := int(a[1])
	var g = on48("A", {0: str(W.of_slot(0)[i].id)}, b._black, 0); await secs(4.0); for x in b.get_node("Visual").get_children(): x.visible = String(x.name).begins_with("Cushion")
	if a.size() > 2:
		for f in g.find_children("*", "", true, false):
			if f.has_method("lay_over"):
				var s := Shader.new(); s.code = f.cloth.shader.code.replace("varying flat vec2 share;", "varying flat vec2 share;\nvarying flat int which;").replace("\tshare = shares[id];", "\tshare = shares[id];\n\twhich = id;")
				var k: int = s.code.rfind("}")
				s.code = s.code.left(k) + "\tALBEDO = which == 2 ? vec3(1.0, 0.0, 0.0) : which == 0 ? vec3(0.1, 0.2, 1.0) : which == 1 ? vec3(1.0, 0.8, 0.0) : which == 3 ? vec3(0.0, 0.8, 0.1) : which == 5 ? vec3(1.0) : which == 6 ? vec3(1.0, 0.3, 0.0) : which == 4 ? vec3(0.0, 0.8, 0.8) : which == 7 ? vec3(0.8, 0.0, 0.8) : vec3(0.3);\n\tif (!FRONT_FACING) { ALBEDO = which == 2 || which == 6 ? vec3(1.0, 1.0, 1.0) : ALBEDO * 0.35; }\n\tEMISSION = ALBEDO * (0.55 + 0.45 * NORMAL.z);\n\tALBEDO = vec3(0.0);\n\tSPECULAR = 0.0;\n}\n"
				if a[2] == "strips": s.code = s.code.left(s.code.rfind("\tEMISSION")) + """	if (true) {
		float strip = fract(atan(own_place.x, own_place.y - 1.0) / 6.2831853) * 12.0;
		int near = int(round(strip)) % 12;
		vec3 c = near == 2 || near == 10 ? vec3(0.1, 0.2, 1.0) : near == 3 || near == 9 ? vec3(0.0, 0.8, 0.1) : near == 4 || near == 8 ? vec3(1.0, 0.8, 0.0) : near == 5 || near == 7 ? vec3(1.0, 0.1, 0.0) : near == 6 ? vec3(0.8, 0.0, 0.8) : vec3(0.7);
		ALBEDO = c * (fract(own_place.z * 10.0) < 0.15 ? 0.3 : 1.0) * (FRONT_FACING ? 1.0 : 0.35);
	}
	EMISSION = ALBEDO * (0.55 + 0.45 * NORMAL.z); ALBEDO = vec3(0.0); SPECULAR = 0.0;
}
"""
				f.cloth.shader = s
	var e: Vector3 = b._white.eye.global_position; var t: Transform3D = b._black.global_transform; var o: Vector3 = b._black.eye.global_position - V(0,.72,0); var away: Vector3 = (e - o).slide(Vector3.UP).normalized(); var side := away.cross(Vector3.UP); var n := "q_%d_" % i + (str(a[2])[0] if a.size() > 2 else "c")
	await cam33(e, o + away*.15, 46, n+"0"); await cam33(o + V(0,1.15,0) + away*.45, o + away*.12, 52, n+"1"); await cam33(o + away*.5 + side*.9 + V(0,.6,0), o, 45, n+"2"); await cam33(o + away*.5 - side*.9 + V(0,.6,0), o, 45, n+"3")
	await cam33(o - away*.95 + side*.45 + V(0,.35,0), o, 45, n+"4"); await cam33(o - away*.95 - side*.45 + V(0,.35,0), o, 45, n+"5"); await cam33(o + side*.35 + away*.35 + V(0,.75,0), o + side*.32, 45, n+"6"); await cam33(o - side*.35 + away*.35 + V(0,.75,0), o - side*.32, 45, n+"7")

extends "build14.gd"
# The hand that strokes the cat.
func _initialize() -> void:
	for f in DirAccess.get_files_at("res://materials"):
		if f.ends_with(".tres"): M[f.get_basename()] = load("res://materials/" + f)
	for step in ["hand17"]:
		if step in OS.get_cmdline_user_args(): call(step)
	print("BUILD17 DONE"); quit()
func hand17() -> void:
	var root := Node3D.new(); root.name = "PettingHand"; root.set_script(script_of("props/petting_hand.gd"))
	var w := V(0,.030,.072)
	skin(root, func(s):
		loft(s, [V(0,.015,-.044),V(0,.021,-.012),V(0,.026,.026),w,V(0,.032,.105),V(0,.034,.135)], [RR(.043,.013),RR(.047,.018),RR(.041,.022),RR(.031,.024),RR(.029,.025),RR(.029,.025)], V(1,0,0), 18, 10)
		for i in 4:
			var x := -.0345+i*.0230; var k: float = [.84,.97,1.0,.92][i]
			loft(s, [V(x*.95,.018,-.026),V(x*1.04,.019,-.060*k),V(x*1.10,.007,-.094*k),V(x*1.12,-.013,-.118*k)], [RR(.0125*k),RR(.0122*k),RR(.0112*k),RR(.0090*k)], V(1,0,0), 12)
		loft(s, [V(.030,.018,.030),V(.051,.012,.008),V(.064,.002,-.020),V(.068,-.010,-.042)], [RR(.0165),RR(.0145),RR(.0120),RR(.0092)], V(0,1,0), 12))
	var arm := un(root, "Arm", w); var side := V(90,0,0)
	mi(arm, cyl(.050,.026,.047,12), "amber", V(0,0,.040), side, Vector3.ONE, "Cuff")
	var sl := un(arm, "Sleeve", V(0,0,.050)); mi(sl, cyl(.082,1.0,.046,12), "plum", V(0,0,.5), V(-90,0,0), Vector3.ONE, "Cloth")
	for c in [root.get_node("Skin"), arm.get_node("Cuff"), sl.get_node("Cloth")]: c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	save(root, "props/petting_hand.tscn")

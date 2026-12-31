extends "shot102.gd"
# The rug during trips. rug120 <prism_tabs|wisecaps|star_tincture> <time>: from above, across and close by.
func rug120(a) -> void:
	await ready86(str(a[1])); T = root.get_node("Trips")
	if str(a[0]) == "wisecaps": await wise102(.45, .7)
	else:
		T.begin(T.all.filter(func(t): return str(t.id) == str(a[0]))[0]); T.skip_stage(); await secs(.2); T._elapsed = T.current.peak_seconds*.45; await secs(2.0)
	var i := 0
	for q in [[V(-1.9,1.65,2.6), V(.5,0,-.2), 62], [V(.9,.8,1.9), V(.5,0,.8), 50], [V(.3,1.9,1.5), V(.3,0,.1), 62]]:
		await cam33(q[0], q[1], q[2], "rt_%s%d" % [str(a[0]).left(4), i]); i += 1

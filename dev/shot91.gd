extends "shot83.gd"
# The bar of the club: roll91 <shares of a joint ...> whoever rolls, tray91 the tray, the jar and the taking
func roll91(a: Array) -> void:
	var c = await still83(); var r = c._bar._roller
	for u in a:
		r._share = float(u); await secs(.12); await c74(V(1.215,.170,-.150), V(1.335,.135,-.180), 50, "ro_%s" % u)
func tray91(_a: Array) -> void:
	var c = await still83(); var r = c._bar._roller; pl.global_position = c.to_global(V(1.19,.004,-.23))
	await c74(V(1.22,.165,-.180), V(1.30,.104,-.180), 60, "ro_tray"); await c74(V(1.262,.125,-.200), V(1.30,.106,-.185), 60, "ro_near"); await c74(V(1.21,.14,.398), V(1.283,.118,.398), 45, "ro_weed"); await c74(V(1.05,.19,-.05), V(1.35,.13,-.10), 75, "ro_bar")
	c._bar._cap.interact(); await secs(1.6); await c74(V(1.16,.175,-.23), V(1.33,.12,-.18), 70, "ro_taken"); print("left ", r.count()); await secs(12.0); print("then ", r.count())

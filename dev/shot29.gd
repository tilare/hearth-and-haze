extends "shot28.gd"
# First-person hands. hands <class> photographs an item at rest and in use; hands wand, book, cat.
func hold(cls: String) -> Node:
	for h in main.find_children("*","Node3D",true,false): if h.get_script() and h.get_script().get_global_name() == &"ItemHome" and h.item and h.item.get_script().get_global_name() == cls: return h
	return null
func brew() -> void: var c = hold("Teacup").item; c.tea = N("Kitchen").teas[0]; c.fill = 1.0
func hands(a) -> void:
	main.get_node("Hud").hide(); await sky("day","clear"); at(V(-.4,.02,.4), 20, -6); await secs(.4); var H = pl.get_node("Head/Camera/Hands")
	if a[0] == "wand": E27().spell_requested.emit(pl.get_node("Head/Camera/Wand").SPARK, N("Fireplace"), func(): pass); await secs(.4); await snap("fp_wand"); return
	if a[0] == "book": pl.get_node("Head/Camera/Grimoire").open(); await secs(1.8); await snap("fp_book"); return
	if a[0] == "Joint": N("ApothecaryTable").get_node("Tray").interact(); await secs(2.5)
	if a[0] == "Teacup": brew()
	E27().item_requested.emit(hold(a[0])); await secs(1.8); await snap("fp_"+a[0]); if a.size() > 1: return
	var it = H.home.item; it.set_process(false); it.lift = 1.0; await secs(.6); await snap("fp_%s_use" % a[0])
func sipping(_a) -> void:
	# the same before the player's own eyes
	main.get_node("Hud").hide(); at(V(-.4,.02,.4), 20, -6); brew(); E27().item_requested.emit(hold("Teacup")); await secs(1.9); var it = pl.get_node("Head/Camera/Hands").home.item; it.set_process(false)
	for i in 6: it.lift = [.33,.66,1,1,1,1][i]; it.fill = [1,1,1,.6,.3,.05][i]; await secs(.4); await snap("own%d" % i)

func after(s_: float) -> void:
	# seconds into the afterglow of Toad Venom, when the room is back
	var T = root.get_node("Trips"); T.begin(T.all.filter(func(t): return str(t.id) == "toad_venom")[0]); T._fade_from = 1.0; T.stage = 3; T._elapsed = s_-2.0; await secs(2.0); print("faces ", T.amount(&"faces"), " cover ", T.amount(&"breakthrough"))
func mirafter(a) -> void:
	await sky("day","clear"); stand(V(0,1.6,1.6)); await after(float(a[0])); stand(V(0,1.6,1.6)); await secs(.2); await snap("mirafter"+a[0])
func ownarm(a) -> void:
	# the player's own arm during a trip
	main.get_node("Hud").hide(); at(V(-.4,.02,.4), 20, -6); brew(); E27().item_requested.emit(hold("Teacup")); await secs(1.8); await begin27(a[0], float(a[1])); await snap("arm_"+a[0])

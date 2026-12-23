extends SceneTree
# The real Steam, with the account that is logged in here: opens a tower, closes it, looks for one that is not there. bash dev/run.sh steam47
func _initialize() -> void: run()
func secs(s: float) -> void: await create_timer(s).timeout
func run() -> void:
	var P = root.get_node("Party"); P.told.connect(func(x): print("TOLD ", x)); P.changed.connect(func(): print("STAGE ", P.stage, " after ", Time.get_ticks_msec(), " ms"))
	root.add_child(load("res://main.tscn").instantiate()); await secs(1.0)
	P.open_tower(); await secs(6.0); print("HOSTING " , P.stage == P.Stage.HOSTING, " code ", P.code.length(), " members ", P.members.size(), " named ", P.members.has(1) and P.members[1]["name"] != "A wizard", " peer ", P.multiplayer.multiplayer_peer.get_class())
	P.leave(); await secs(2.0); print("CLOSED ", P.stage == P.Stage.ALONE)
	P.visit("ZZZZ"); await secs(22.0); print("NOT FOUND ", P.stage == P.Stage.ALONE); P.open_tower(); await secs(4.0); print("AGAIN ", P.stage == P.Stage.HOSTING); P.leave(); await secs(1.0); quit()

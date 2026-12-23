extends "meter3.gd"
func run() -> void:
	var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0; AudioServer.set_bus_mute(0, true); await create_timer(.5).timeout
	print("driver ", AudioServer.get_driver_name()); var T = root.get_node("Trips"); var tb = main.get_node("TowerRoom/Props/ApothecaryTable")
	for n in ["MoonCaps","StarTincture","PrismTabs","ToadVenom"]: tb.get_node(n+"Dose/Sound").play(); print("dose %s %.1f" % [n, await peak("Effects", 1.5)])
	for t in T.all:
		T.begin(t); T._elapsed = 49.5; await create_timer(1.0).timeout; T._elapsed = 45.0; await create_timer(2.5).timeout; var d = main.find_child("Drone", true, false); print("drone %s bus %s vol %.1f: %.1f  voices %.1f" % [t.id, d.bus, d.volume_db, await peak(d.bus, 4.0), await peak("Voices", 4.0)]); T._finish(); await create_timer(3.0).timeout
	var o = main.get_node("TowerRoom/Props/OrbAlcove"); var amb := AudioServer.get_bus_index(o.get_node("Hum").bus); print("orb bus ", o.get_node("Hum").bus, " away %.1f" % await peak(o.get_node("Hum").bus, 2.0)); o.get_node("Interactable").interact(); print("shift %.1f" % await peak(o.get_node("ShiftSound").bus, 2.5)); print("leaning in, hum bus %.1f" % await peak(o.get_node("Hum").bus, 3.0)); quit()

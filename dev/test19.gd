extends "test18.gd"
# The weather outside: waves, rainbow, sea of fog, snow that piles up, ice, turning woods, leaves.
func settled(id: String, weather := "clear") -> void: await at_time(id, weather); await secs(4); E.slow_changes_skipped.emit(); await secs(.5)
func t_rainbow() -> void:
	C = root.get_node("Climate"); C.speed = 0; var F = main.get_node("WeatherEffects/WeatherFar"); var W = main.get_node("WeatherEffects"); var low := 1.0; var high := 0.0; await settled("day", "rain")
	for i in 120: low = minf(low, C.gust_at(i)); high = maxf(high, C.gust_at(i))
	ok(low < .35 and high > .65 and low >= 0 and high <= 1, "rain comes in waves, %.2f to %.2f" % [low, high]); ok(F.get_node("%Veils").visible and W.get_node("WeatherNear/%Splashes").emitting and not F.get_node("%FogSea").visible, "curtains and splashes")
	var bows := 0
	for i in 40: C.rainbow_left = 0.0; C.wetness = 1.0; C.set_weather(C.find_weather(&"rain")); C.set_weather(C.find_weather(&"clear")); bows += int(C.rainbow_left > 0)
	ok(bows > 10 and bows < 38, "a rainbow after some of the rains, %d of 40" % bows)
	await settled("day"); C.rainbow_left = 60.0; await secs(16); ok(F.get_node("%Rainbow").visible and C.rainbow > .9 and K.holds("rainbow"), "it stands (%.2f)" % C.rainbow); var bow: Vector3 = F.get_node("%Rainbow").position; ok(bow.z < -100, "over the valley")
	C.set_weather(C.find_weather(&"rain")); await secs(22); ok(not F.get_node("%Rainbow").visible and not K.holds("rainbow"), "new rain takes it"); await settled("night"); C.rainbow_left = 60.0; await secs(5); ok(C.rainbow == 0.0, "never at night")
	await settled("morning", "mist"); ok(F.get_node("%FogSea").visible and not F.get_node("%Veils").visible, "a sea of fog"); var least := 0.0; var most := -99.0
	for i in 80: await secs(1); least = minf(least, F.get_node("%FogSea").position.y); most = maxf(most, F.get_node("%FogSea").position.y)
	ok(most < -45 and most - least > 3.5, "which breathes far below, %.1f to %.1f" % [least, most]); await settled("morning"); ok(not F.get_node("%FogSea").visible, "and is gone with the mist")
func t_ice() -> void:
	C = root.get_node("Climate"); C.speed = 0; var Q = main.get_node("WeatherEffects/WeatherNear"); var Pr = root.get_node("Progress"); await settled("day"); ok(not Q.get_node("%SnowRails").visible and not Q.get_node("%Icicles").visible, "nothing lies there")
	await settled("day", "snowfall"); ok(C.snow_cover == 1 and Q.get_node("%SnowRails").visible and Q.get_node("%SnowRoof").visible and Q.get_node("%Icicles").visible, "cushions and icicles")
	var box: AABB = Q.get_node("%SnowRails").get_aabb(); ok(box.position.y > .7, "none of it on the floor of the balcony, lowest %.2f" % box.position.y); ok(Q.get_node("%SnowRoof").get_aabb().position.y > 2.0, "nor hanging from the roof, lowest %.2f" % Q.get_node("%SnowRoof").get_aabb().position.y)
	Pr.saving.emit(); ok(Pr.recall("ice", 0.0) > .9, "remembered"); C.set_weather(C.find_weather(&"clear")); await secs(116); ok(C.snow_cover == 0 and C.ice > .1, "ice outlasts snow, %.2f" % C.ice); ok(main.get_node("WeatherEffects/Drips").emitting, "and drips"); await secs(60); ok(C.ice == 0 and not Q.get_node("%Icicles").visible, "until it is gone")
	C.clock = .1; C.snow_cover = 1.0; await secs(.2); ok(Q.diamond_dust(C.air) > .3 and Q.get_node("%DiamondDust").emitting, "diamond dust on a cold morning %.2f" % Q.diamond_dust(C.air)); C.clock = .4; await secs(.2); ok(Q.diamond_dust(C.air) == 0, "not at noon")
	await settled("day", "snowfall"); by74("star_tincture"); T.begin(by74("star_tincture")); T.skip_stage(); T.strength = 1.0; await secs(6); ok(not Q.get_node("%SnowRoof").visible and not Q.get_node("%Icicles").visible, "gone with the roof (%.2f)" % T.opened())
func t_autumn() -> void:
	C = root.get_node("Climate"); C.speed = 0; var Q = main.get_node("WeatherEffects/WeatherNear"); var Pr = root.get_node("Progress"); var win = main.get_node("TowerRoom/Window/Leaves"); var tub = N("HotTub").find_child("Leaves", true, false); await settled("day"); ok(C.autumn == 0, "green")
	C.set_weather(C.find_weather(&"autumn_wind")); await secs(20); ok(C.autumn > .1 and C.autumn < .9, "the woods turn slowly, %.2f" % C.autumn); await secs(40); ok(C.autumn == 1, "gold and red"); E.slow_changes_skipped.emit(); await secs(.5); ok(tub.get_children().all(func(l): return l.visible), "leaves on the tub")
	var out := 0.0; var up: float = tub.get_child(0).position.y
	for i in 100: await secs(.2); for l in tub.get_children(): out = maxf(out, Vector2(l.position.x, l.position.z).length())
	ok(out < 1.0, "they stay in it, %.2f" % out); win._age[1] = -1.0; win._wait[1] = .5; await secs(1.5); ok(win._age[1] >= 0, "one flies against the window by itself"); win.stick(0); await secs(1.5); ok(win._leaves[0].visible and absf(win._leaves[0].position.x) < .6, "and sticks"); await secs(48); ok(win._age[0] < 0 or win._age[0] < 46, "not forever")
	Q._whirl = -1.0; Q.send_whirl(); await secs(5); ok(Q._whirling.all(func(w): return w.visible), "a whirl"); var tops := 0.0; var near := 9.0; var far := 0.0; var tubm := Vector2(Q.TERRACE.x, Q.TERRACE.z)
	for k in Q.WHIRL_LEAVES: var o: Vector3 = Q._leaf_at(k).origin; tops = maxf(tops, o.y); var d := Vector2(o.x,o.z).distance_to(tubm); near = minf(near, d); far = maxf(far, d); if o.y < 0: ok(false, "below the floor")
	ok(tops > .6 and tops < 1.8, "as high as a table, %.2f" % tops); print("whirl between %.2f and %.2f" % [near, far]); root.get_node("Wind").calm = Vector4(-5,1,-7,2); await secs(.1); ok(not Q._whirling[0].visible, "none under the dome"); root.get_node("Wind").calm = Vector4.ZERO
	Pr.saving.emit(); ok(Pr.recall("autumn", 0.0) > .9, "remembered"); var d: Dictionary = C.drift(); ok(d.has("ice") and d.has("autumn") and d.has("rainbow"), "visitors see the same"); C.set_weather(C.find_weather(&"clear")); await secs(50); ok(C.autumn > .1 and C.autumn < .8, "slowly green again, %.2f" % C.autumn); await secs(60); ok(C.autumn == 0, "green")

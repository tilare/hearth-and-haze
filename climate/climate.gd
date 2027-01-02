extends Node
## Time of day and weather, independent of each other. Everything that shows them
## reads the blended values here; nothing else decides what time it is.

const TIMES_DIR: String = "res://climate/times"
const WEATHERS_DIR: String = "res://climate/weathers"
## A full day.
const DAY_SECONDS: float = 3000.0
const SWEEP_SECONDS: float = 5.0
const WEATHER_SECONDS: float = 6.0
## By itself it changes more slowly.
const DRIFT_SECONDS: float = 40.0
const SETTLE_SECONDS: float = 80.0
const MELT_SECONDS: float = 50.0
## Snow goes slowly enough to see it drip.
const THAW_SECONDS: float = 100.0
## Icicles come after the snow and outlast it.
const ICE_SECONDS: float = 60.0
const DRIP_SECONDS: float = 150.0
## The woods turn, and grow green again.
const TURN_SECONDS: float = 40.0
const GREEN_SECONDS: float = 90.0
## A rainbow stands in one of so many cases when the rain ends by day, and for how long.
const RAINBOW_CHANCE: float = 0.6
const RAINBOW_SECONDS: float = 110.0
const RAINBOW_FADES: float = 14.0
## An eclipse holds its breath while the hourglass turns the sky, or the day would blink.
const ECLIPSE_FADES: float = 0.8
const RAINBOW: StringName = &"rainbow"
const STARLIT: TimePhase = preload("res://climate/starlit.tres")
const STARLIT_AIR: WeatherData = preload("res://climate/starlit_air.tres")
## What the day turns into while the moon stands before the sun.
const ECLIPSE: TimePhase = preload("res://climate/eclipse.tres")
const NIGHT: StringName = &"night"
## For SharedRoom.
const ACTIONS: Dictionary = {&"skip": [TYPE_FLOAT]}
## The most that may slip by at once.
const MOST_SKIPPED: float = 0.1
## Further apart than this, a visitor's clock is set instead of nudged.
const CLOCK_GAP: float = 0.004
## The same for the thunderstorm, in seconds.
const STORM_GAP: float = 1.5

## Nights from one full moon to the next, and which of them the first one is: nearly full.
const MOON_NIGHTS: int = 12
const FIRST_NIGHT: int = 6
## The new moon is still a thin sickle, or two nights of twelve would have none.
const THINNEST: float = 0.10

## Position in the day, from 0 (dawn) to 1 (next dawn).
var clock: float = 0.0
## Dawns that have passed in this tower; the moon goes by it.
var nights: int = FIRST_NIGHT
var phase: TimePhase
var weather: WeatherData
## Blended values for this moment. Read these; do not change them.
var look: TimePhase = TimePhase.new()
var air: WeatherData = WeatherData.new()
## The same as they look to whoever drew the sky away with Star Tincture: dim, calm and violet.
## Whatever is only drawn or heard reads these; what happens in the tower goes by the two above.
var seen_look: TimePhase = look
var seen_air: WeatherData = air
## What the weather leaves behind, from 0 to 1.
var snow_cover: float = 0.0
var wetness: float = 0.0
var leaf_litter: float = 0.0
var ice: float = 0.0
## How far the woods of the valley have turned.
var autumn: float = 0.0
## The bow after the rain, from 0 to 1, and how long it will still stand.
var rainbow: float = 0.0
var rainbow_left: float = 0.0
## How much of an eclipse is let through: 0 while time sweeps past.
var eclipse_shown: float = 1.0
## Where the thunderstorm is in its life.
var storm: Storm = Storm.new()
## What the weather does by itself, and for how many seconds it will still stay as it is.
var ways: WeatherWays = WeatherWays.new()
var weather_left: float = 0.0
## The breath of the weather, from 0 to 1: rain comes in waves, a blizzard opens and closes. The same for everybody here.
var gust: float = 0.5
## The same for the leaves that found their way into the room.
var indoor_litter: float = 0.0
## Debug: multiplies the passing of time.
var speed: float = 1.0

var times: Array[TimePhase] = []
var weathers: Array[WeatherData] = []

## In somebody else's tower time passes as fast as it does for them.
var _host_pace: float = 1.0
var _starry_look: TimePhase = TimePhase.new()
var _starry_air: WeatherData = WeatherData.new()
var _sweep: Tween
var _sweeps_to: TimePhase
var _air_from: WeatherData = WeatherData.new()
var _air_mix: float = 1.0
var _air_seconds: float = WEATHER_SECONDS
var _storm_air: WeatherData = WeatherData.new()
var _phase_fields: Array[StringName] = _blendable(TimePhase.new())
var _air_fields: Array[StringName] = _blendable(WeatherData.new())


func _ready() -> void:
	for file: String in ResourceLoader.list_directory(TIMES_DIR):
		times.append(load(TIMES_DIR.path_join(file)) as TimePhase)
	times.sort_custom(func(a: TimePhase, b: TimePhase) -> bool: return a.center < b.center)
	for file: String in ResourceLoader.list_directory(WEATHERS_DIR):
		weathers.append(load(WEATHERS_DIR.path_join(file)) as WeatherData)
	weathers.sort_custom(func(a: WeatherData, b: WeatherData) -> bool: return a.order < b.order)
	_recall()
	Progress.saving.connect(_remember)
	_blend(weather, weather, air, _air_fields, 1.0)
	_update_phase()
	Events.slow_changes_skipped.connect(func() -> void:
		if weather.id == Storm.ID:
			storm.skip()
		_update_air(0.0)
		_settle(INF))


func _process(delta: float) -> void:
	if not is_sweeping():
		_turn(clock + days(delta))
	eclipse_shown = move_toward(eclipse_shown, 0.0 if is_sweeping() else 1.0, delta / ECLIPSE_FADES)
	_update_phase()
	if weather.night_only and phase.id != NIGHT and not is_sweeping() and not Party.is_visiting():
		set_weather(weathers[0])
	if not Party.is_visiting():
		ways.advance(days(delta))
		weather_left -= delta * _pace()
		# The hourglass has its say first.
		if weather_left <= 0.0 and not is_sweeping():
			move_on()
	_update_air(delta)
	_see_stars(Trips.opened())
	Wind.strength = seen_air.wind
	gust = gust_at(Party.shared_seconds())
	_bend_light(delta)
	_settle(delta)


## Blends toward the weather that was asked for. A thunderstorm is another one every moment.
func _update_air(delta: float) -> void:
	var is_storm: bool = weather.id == Storm.ID
	var before: float = storm.age
	storm.advance(delta, delta * _pace(), is_storm)
	storm.announce()
	if is_storm and before < Storm.BOW and storm.age >= Storm.BOW and not Party.is_visiting() and randf() < RAINBOW_CHANCE:
		rainbow_left = RAINBOW_SECONDS
	RenderingServer.global_shader_parameter_set(&"storm_sky", storm.shown() * Vector4(1.0, 1.0, 1.0, 1.0 - Trips.opened()))
	if is_storm and storm.is_over() and not Party.is_visiting():
		move_on(weathers[0])
		is_storm = false
	if _air_mix >= 1.0 and not is_storm:
		return
	_air_mix = minf(_air_mix + delta / _air_seconds, 1.0)
	var target: WeatherData = weather
	if is_storm:
		var between: Array = storm.air(weather, weathers[0])
		_blend(between[0] as WeatherData, between[1] as WeatherData, _storm_air, _air_fields, between[2] as float)
		_storm_air.wind += storm.outflow()
		target = _storm_air
	_blend(_air_from, target, air, _air_fields, smoothstep(0.0, 1.0, _air_mix))


## By how much the sky has given way to the one behind it.
func _see_stars(amount: float) -> void:
	seen_look = look
	seen_air = air
	if amount <= 0.0:
		return
	_blend(look, STARLIT, _starry_look, _phase_fields, amount)
	_blend(air, STARLIT_AIR, _starry_air, _air_fields, amount)
	seen_look = _starry_look
	seen_air = _starry_air


## Two slow waves that never quite meet.
static func gust_at(seconds: float) -> float:
	var wave: float = 0.5 + 0.30 * sin(seconds * 0.23 + 1.4 * sin(seconds * 0.061)) + 0.24 * sin(seconds * 0.117 + 2.0)
	return smoothstep(0.08, 0.92, wave)


## Stands for a while after the rain, as long as the sun is up and no new rain comes.
func _bend_light(delta: float) -> void:
	rainbow_left = maxf(rainbow_left - delta, 0.0)
	var wanted: bool = rainbow_left > 0.0 and air.rain < 0.12 and air.overcast < 0.6 and look.daylight > 0.7 and look.stars < 0.05
	rainbow = move_toward(rainbow, 1.0 if wanted else 0.0, delta / RAINBOW_FADES)
	if Codex.holds(RAINBOW) != (rainbow > 0.4):
		Codex.set_state(RAINBOW, rainbow > 0.4)


## Another room begins, with a sky of its own in Progress.
func start_over() -> void:
	if _sweep:
		_sweep.kill()
	_recall()
	_air_mix = 1.0
	_blend(weather, weather, air, _air_fields, 1.0)
	_update_phase()


## How much of a day passes in this many seconds. For anything that grows or dries.
func days(seconds: float) -> float:
	return seconds * _pace() / DAY_SECONDS


func _pace() -> float:
	return _host_pace if Party.is_visiting() else speed


func perform(_action: StringName, args: Array, _mine: bool) -> void:
	if not is_sweeping():
		_turn(clock + clampf(args[0], 0.0, MOST_SKIPPED))


## Moves the clock. At dawn another night is over, though visitors hear of that from their host.
func _turn(to: float) -> void:
	if to >= 1.0 and not Party.is_visiting():
		nights += 1
	clock = fposmod(to, 1.0)


## How far the moon has waxed tonight: 0 dark, 0.5 full, 1 dark again.
func moon_age() -> float:
	return lerpf(THINNEST, 1.0 - THINNEST, float(posmod(nights, MOON_NIGHTS)) / float(MOON_NIGHTS))


## What visitors follow.
func drift() -> Dictionary:
	return {"clock": clock, "nights": nights, "sweeps_to": String(_sweeps_to.id) if is_sweeping() else "", "weather": String(weather.id),
			"pace": _pace(), "snow": snow_cover, "wet": wetness, "leaves": leaf_litter, "indoors": indoor_litter,
			"ice": ice, "autumn": autumn, "rainbow": rainbow_left, "storm": storm.age, "blends": _air_seconds}


func follow(state: Dictionary) -> void:
	_host_pace = state["pace"]
	nights = state.get("nights", nights)
	snow_cover = state["snow"]
	wetness = state["wet"]
	leaf_litter = state["leaves"]
	indoor_litter = state["indoors"]
	ice = state.get("ice", ice)
	autumn = state.get("autumn", autumn)
	rainbow_left = state.get("rainbow", rainbow_left)
	for entry: WeatherData in weathers:
		if entry.id == state["weather"]:
			set_weather(entry, clampf(float(state.get("blends", WEATHER_SECONDS)), 1.0, DRIFT_SECONDS))
	# Small differences do not matter, and a jump could be seen.
	if absf(float(state.get("storm", storm.age)) - storm.age) > STORM_GAP:
		storm.age = float(state["storm"])
	for entry: TimePhase in times:
		if entry.id == state["sweeps_to"] and (not is_sweeping() or entry != _sweeps_to):
			sweep_to(entry)
	if is_sweeping() or state["sweeps_to"]:
		return
	var off: float = wrapf(float(state["clock"]) - clock, -0.5, 0.5)
	clock = fposmod(clock + (off if absf(off) > CLOCK_GAP else off * 0.3), 1.0)


## The first launch is a clear sunset. After that, the sky is as the player left it.
func _recall() -> void:
	clock = clampf(float(Progress.recall("clock", find_time(&"sunset").center)), 0.0, 0.9999)
	nights = int(Progress.recall("nights", FIRST_NIGHT))
	weather = weathers[0]
	var last: String = Progress.recall("weather", "")
	for entry: WeatherData in weathers:
		if entry.id == last:
			weather = entry
	snow_cover = float(Progress.recall("snow_cover", 0.0))
	wetness = float(Progress.recall("wetness", 0.0))
	leaf_litter = float(Progress.recall("leaf_litter", 0.0))
	indoor_litter = float(Progress.recall("indoor_litter", leaf_litter))
	ice = float(Progress.recall("ice", 0.0))
	autumn = float(Progress.recall("autumn", 0.0))
	rainbow_left = 0.0
	rainbow = 0.0
	# One from before storms came and went is in the middle of it.
	storm.age = float(Progress.recall("storm_age", Storm.FULL))
	# Until 2027 a weather stayed for good; one from then stays for its usual time.
	ways.spell = clampi(int(Progress.recall("weather_spell", 0)), 0, WeatherWays.Spell.size() - 1) as WeatherWays.Spell
	ways.spell_left = float(Progress.recall("weather_spell_left", 1.0))
	weather_left = float(Progress.recall("weather_left", 0.0))
	if weather_left <= 0.0 or weather.id == Storm.ID:
		weather_left = ways.length(weather.id)
	storm.presence = 1.0 if weather.id == Storm.ID else 0.0


func _remember() -> void:
	Progress.remember("clock", clock)
	Progress.remember("nights", nights)
	Progress.remember("weather", String(weather.id))
	Progress.remember("snow_cover", snow_cover)
	Progress.remember("wetness", wetness)
	Progress.remember("leaf_litter", leaf_litter)
	Progress.remember("indoor_litter", indoor_litter)
	Progress.remember("ice", ice)
	Progress.remember("autumn", autumn)
	Progress.remember("storm_age", storm.age)
	Progress.remember("weather_left", weather_left if is_finite(weather_left) else 0.0)
	Progress.remember("weather_spell", int(ways.spell))
	Progress.remember("weather_spell_left", ways.spell_left)


## Lets part of a day slip by at once.
func skip_ahead(part: float) -> void:
	Party.room.ask(self, &"skip", [part])


func find_time(id: StringName) -> TimePhase:
	return times[times.find_custom(func(entry: TimePhase) -> bool: return entry.id == id)]


func find_weather(id: StringName) -> WeatherData:
	return weathers[weathers.find_custom(func(entry: WeatherData) -> bool: return entry.id == id)]


func is_sweeping() -> bool:
	return _sweep != null and _sweep.is_running()


## Runs the sky forward to a time of day.
func sweep_to(target: TimePhase) -> void:
	if target == phase and not is_sweeping():
		return
	if _sweep:
		_sweep.kill()
	_sweeps_to = target
	var end: float = clock + fposmod(target.center - clock, 1.0)
	_sweep = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var days_before: Array[int] = [0]
	_sweep.tween_method(func(value: float) -> void:
		# A tween may come back to the same dawn, but passes it only once.
		var passed: int = floori(value)
		_turn(clock + 1.0 if passed > days_before[0] else 0.0)
		days_before[0] = passed
		clock = fposmod(value, 1.0), clock, end, SWEEP_SECONDS)


## Somebody wants this weather. It stays for a while, and then goes its own ways again.
func ask_for_weather(target: WeatherData) -> void:
	ways.asked_for(target.id)
	set_weather(target)
	weather_left = ways.length(target.id)


## One weather has lasted long enough. Another follows, or `wanted`.
func move_on(wanted: WeatherData = null) -> void:
	var what: Array = [wanted.id, ways.length(wanted.id)] if wanted else ways.next(weather.id, nights, clock)
	set_weather(find_weather(what[0]), DRIFT_SECONDS)
	weather_left = what[1]


## Blends into it in so many seconds.
func set_weather(target: WeatherData, seconds: float = WEATHER_SECONDS) -> void:
	if target == weather:
		return
	_air_seconds = seconds
	weather_left = ways.length(target.id)
	_blend(air, air, _air_from, _air_fields, 1.0)
	_air_mix = 0.0
	if target.id == Storm.ID:
		storm.begin()
	if weather.rain > 0.2 and target.rain < 0.1 and wetness > 0.4 and not Party.is_visiting() and randf() < RAINBOW_CHANCE:
		rainbow_left = RAINBOW_SECONDS + seconds
	weather = target
	Events.weather_changed.emit(weather)


## Progress through the current phase, from 0 to 1.
func phase_progress() -> float:
	var index: int = times.find(phase)
	var before: float = fposmod(phase.center - times[index - 1].center, 1.0) * 0.5
	var after: float = fposmod(times[(index + 1) % times.size()].center - phase.center, 1.0) * 0.5
	return clampf(fposmod(clock - phase.center + before, 1.0) / (before + after), 0.0, 1.0)


func is_clear_night() -> bool:
	return phase.id == NIGHT and air.overcast < 0.4 and air.fog_on_sky < 0.4


func _update_phase() -> void:
	var next: int = 0
	while next < times.size() and times[next].center <= clock:
		next += 1
	var from: TimePhase = times[next - 1]
	var to: TimePhase = times[next % times.size()]
	var span: float = fposmod(to.center - from.center, 1.0)
	var along: float = fposmod(clock - from.center, 1.0) / span
	# Each phase holds for a while before giving way to the next.
	_blend(from, to, look, _phase_fields, smoothstep(0.25, 0.75, along))
	var dark: float = Sun.darkness(Sun.hidden(Sun.moon_before(nights, clock))) * eclipse_shown
	if dark > 0.0:
		var stars: float = look.stars
		_blend(look, ECLIPSE, look, _phase_fields, dark)
		# The stars come out at the very last.
		look.stars = lerpf(stars, ECLIPSE.stars, dark * dark * dark)
	var nearest: TimePhase = from if along < 0.5 else to
	if nearest != phase:
		phase = nearest
		Events.time_changed.emit(phase)


## Snow, puddles and leaves build up and go away slowly.
func _settle(delta: float) -> void:
	snow_cover = _drift(snow_cover, air.snow > 0.2, delta, SETTLE_SECONDS / maxf(air.snow, 0.2), THAW_SECONDS)
	ice = _drift(ice, air.snow > 0.2 and snow_cover > 0.35, delta, ICE_SECONDS, DRIP_SECONDS)
	autumn = _drift(autumn, air.leaves > 0.2, delta, TURN_SECONDS, GREEN_SECONDS)
	wetness = _drift(wetness, air.rain > 0.2, delta, SETTLE_SECONDS * 0.2)
	leaf_litter = _drift(leaf_litter, air.leaves > 0.2, delta, SETTLE_SECONDS)
	indoor_litter = _drift(indoor_litter, air.leaves > 0.2 and Wind.sealed < 0.5, delta, SETTLE_SECONDS)
	RenderingServer.global_shader_parameter_set(&"snow_cover", snow_cover)
	RenderingServer.global_shader_parameter_set(&"wetness", wetness)
	RenderingServer.global_shader_parameter_set(&"autumn", autumn)
	RenderingServer.global_shader_parameter_set(&"rain_now", minf(seen_air.rain * lerpf(0.7, 1.15, gust), 1.0))


func _drift(value: float, building: bool, delta: float, build_seconds: float, fade_seconds: float = MELT_SECONDS) -> float:
	return move_toward(value, 1.0 if building else 0.0, delta / (build_seconds if building else fade_seconds))


## Names of a resource's numbers and colors, which are the parts that can blend.
func _blendable(resource: Resource) -> Array[StringName]:
	var fields: Array[StringName] = []
	for property: Dictionary in resource.get_property_list():
		var usage: int = property["usage"]
		var type: int = property["type"]
		if usage & PROPERTY_USAGE_SCRIPT_VARIABLE and (type == TYPE_FLOAT or type == TYPE_COLOR):
			fields.append(StringName(str(property["name"])))
	return fields


func _blend(from: Resource, to: Resource, into: Resource, fields: Array[StringName], weight: float) -> void:
	for field: StringName in fields:
		into.set(field, lerp(from.get(field), to.get(field), weight))

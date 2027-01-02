class_name WeatherWays
extends RefCounted
## What the weather does when nobody tells it anything: which one comes next and how long it stays. Each goes on for a
## while and gives way to another. The hourglass only starts one. Snow and autumn wind come in spells of a day or two,
## so that a blizzard does not stand between two summer showers. Used by Climate, on the host's side only.

enum Spell { MILD, AUTUMN, WINTER }

const CLEAR: StringName = &"clear"
const MINUTE: float = 60.0
## Minutes each one stays, at least and at most. A thunderstorm goes by its own clock (climate/storm.gd).
const STAYS: Dictionary[StringName, Vector2] = {
	&"clear": Vector2(9.0, 18.0), &"rain": Vector2(7.0, 13.0), &"snowfall": Vector2(9.0, 15.0), &"blizzard": Vector2(6.0, 9.0),
	&"mist": Vector2(6.0, 11.0), &"autumn_wind": Vector2(8.0, 15.0), &"aurora": Vector2(7.0, 12.0), &"meteor_shower": Vector2(7.0, 11.0),
}
## How often each one comes in which spell. What is missing does not.
const LIKELY: Dictionary[Spell, Dictionary] = {
	Spell.MILD: {&"clear": 5.0, &"rain": 2.6, &"thunderstorm": 5.0, &"mist": 2.0, &"aurora": 6.0, &"meteor_shower": 5.0},
	Spell.AUTUMN: {&"clear": 3.5, &"autumn_wind": 4.0, &"rain": 2.0, &"mist": 1.8, &"aurora": 6.0, &"meteor_shower": 4.0},
	Spell.WINTER: {&"clear": 4.0, &"snowfall": 4.0, &"blizzard": 1.3, &"mist": 0.8, &"aurora": 9.0, &"meteor_shower": 3.0},
}
## How often each spell comes, and how many days it lasts.
const SPELLS: Dictionary[Spell, float] = {Spell.MILD: 5.0, Spell.AUTUMN: 2.5, Spell.WINTER: 2.5}
const SPELL_DAYS: Vector2 = Vector2(0.9, 2.1)
## Whoever asks for one of these asks for its spell as well.
const BRINGS: Dictionary[StringName, Spell] = {
	&"snowfall": Spell.WINTER, &"blizzard": Spell.WINTER, &"autumn_wind": Spell.AUTUMN, &"rain": Spell.MILD, &"thunderstorm": Spell.MILD,
}
## After anything else the sky mostly clears.
const RELIEF: float = 2.4
## What likes to follow what.
const LEADS_TO: Dictionary[StringName, Dictionary] = {
	&"rain": {&"thunderstorm": 1.6, &"mist": 2.5}, &"snowfall": {&"blizzard": 2.5}, &"blizzard": {&"snowfall": 2.0},
}
## Hours, as parts of the day from dawn: mist before and after dawn, storms on warm afternoons. Otherwise they are rare.
const MIST_HOURS: Vector2 = Vector2(0.90, 0.08)
const STORM_HOURS: Vector2 = Vector2(0.34, 0.56)
const AT_ITS_HOUR: float = 3.0
const OTHERWISE: float = 0.16
## Aurora and meteors begin only in these hours, or dawn would cut them short, and are gone before it.
const DARK_HOURS: Vector2 = Vector2(0.69, 0.80)
const NIGHT_ENDS: float = 0.93
## So often a clear evening sky ends within them, or there would hardly be time for either.
const NIGHT_TURNS: float = 0.75
## Something rare in the sky wants it clear: a little before that, and rather a shorter weather than one in its way.
const AHEAD: float = 0.03
const LEAST: float = 4.0 * MINUTE
## When the sun flashes green, and when the special moons stand in the sky (climate/sun.gd, climate/moon.gd).
const GREEN_HOURS: Vector2 = Vector2(0.48, 0.60)

var spell: Spell = Spell.MILD
## Days until the next spell.
var spell_left: float = 1.0


func advance(days: float) -> void:
	spell_left -= days
	if spell_left <= 0.0:
		_begin_spell(_drawn(SPELLS, [spell]))


## Somebody turned the hourglass.
func asked_for(weather: StringName) -> void:
	if BRINGS.has(weather) and BRINGS[weather] != spell:
		_begin_spell(BRINGS[weather])


## Seconds this weather will stay, if nothing is in its way.
func length(weather: StringName) -> float:
	if weather == Storm.ID:
		# It ends by itself.
		return INF
	var stays: Vector2 = STAYS.get(weather, STAYS[CLEAR])
	return randf_range(stays.x, stays.y) * MINUTE


## The weather that follows `last`, and how long it stays: [StringName, float].
func next(last: StringName, day: int, clock: float) -> Array:
	var now: float = day + clock
	var show: Vector2 = next_show(now)
	var free: float = (show.x - AHEAD - now) * Climate.DAY_SECONDS
	if free < LEAST:
		# Clear until it is over.
		return [CLEAR, maxf((show.y - now) * Climate.DAY_SECONDS, LEAST)]
	var chances: Dictionary = {}
	for weather: StringName in LIKELY[spell]:
		if weather != last and _fits(weather, clock, free):
			chances[weather] = (LIKELY[spell][weather] as float) * _hour_likes(weather, clock) * ((LEADS_TO.get(last, {}) as Dictionary).get(weather, 1.0) as float)
	if last != CLEAR:
		chances[CLEAR] = (chances.get(CLEAR, 1.0) as float) * RELIEF
	var chosen: StringName = CLEAR if chances.is_empty() else _drawn(chances, [])
	var stays: float = length(chosen)
	if chosen == CLEAR:
		return [chosen, _until_dark(stays, clock)]
	if _is_of_night(chosen):
		stays = minf(stays, (NIGHT_ENDS - clock) * Climate.DAY_SECONDS)
	return [chosen, minf(stays, free)]


func _until_dark(stays: float, clock: float) -> float:
	var dark: float = (randf_range(DARK_HOURS.x, DARK_HOURS.y) - clock) * Climate.DAY_SECONDS
	return dark if dark > LEAST and dark < STAYS[CLEAR].y * MINUTE and randf() < NIGHT_TURNS else stays


func _is_of_night(weather: StringName) -> bool:
	return weather == &"aurora" or weather == &"meteor_shower"


## The next rare sight that needs a clear sky, from when to when, in days. It may have begun.
static func next_show(now: float) -> Vector2:
	var day: int = floori(now)
	for ahead: int in 3:
		for hours: Vector2 in _shows_of(day + ahead):
			if day + ahead + hours.y > now:
				return hours + Vector2.ONE * (day + ahead)
	return Vector2.ONE * INF


## On one day, in their order.
static func _shows_of(day: int) -> Array[Vector2]:
	var found: Array[Vector2] = []
	if Sun.has_eclipse(day):
		found.append(Sun.ECLIPSE_HOURS)
	if posmod(day, Sun.FLASH_EVERY) == Sun.FLASH_DAY:
		found.append(GREEN_HOURS)
	if Moon.kind_of(day) != Moon.Kind.PLAIN:
		found.append(Moon.ECLIPSE_HOURS)
	return found


func _fits(weather: StringName, clock: float, free: float) -> bool:
	if _is_of_night(weather):
		return clock > DARK_HOURS.x and clock < DARK_HOURS.y
	return weather != Storm.ID or free > Storm.OVER


func _hour_likes(weather: StringName, clock: float) -> float:
	match weather:
		&"mist":
			return AT_ITS_HOUR if clock > MIST_HOURS.x or clock < MIST_HOURS.y else OTHERWISE
		Storm.ID:
			return AT_ITS_HOUR if clock > STORM_HOURS.x and clock < STORM_HOURS.y else OTHERWISE
	return 1.0


func _begin_spell(which: Spell) -> void:
	spell = which
	spell_left = randf_range(SPELL_DAYS.x, SPELL_DAYS.y)


## One of them, by how likely each is.
static func _drawn(chances: Dictionary, without: Array) -> Variant:
	var sum: float = 0.0
	for key: Variant in chances:
		sum += 0.0 if key in without else chances[key] as float
	var lot: float = randf() * sum
	for key: Variant in chances:
		if key in without:
			continue
		lot -= chances[key] as float
		if lot <= 0.0:
			return key
	return chances.keys()[0]

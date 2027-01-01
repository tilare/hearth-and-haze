class_name Villagers
extends Node3D
## The people of the valley. Where everybody is follows from clock, weather and what lies on the ground, so it is
## the same for all who look, without a word being sent. village/plan.tres says who lives where and does what when.

## Where one looks to see the northern lights.
const NORTHERN_LIGHTS: Vector3 = Vector3(0.0, 1100.0, -1700.0)
const GROUP: StringName = &"villagers"
const PLAN: VillagePlan = preload("res://village/plan.tres")
const ACTIONS: Dictionary = {&"wave": [TYPE_INT]}
## Decisions are made this often, in seconds.
const THINK: float = 0.5
## Nobody is on the dot: up to so much of a day later.
const TARDY: float = 0.010
## Rain that sends people home, snowfall that does, and wind; and when digging begins.
const WET: float = 0.22
const SNOWED_IN: float = 0.75
const STORM: float = 2.9
const SNOW: float = 0.42
const DARK: float = 0.30
## Digging is for the first hours after sunrise and after lunch.
const DIGS: Array[Vector2] = [Vector2(0.03, 0.17), Vector2(0.34, 0.44)]
## Out of the way of every telescope.
const NOWHERE: Vector3 = Vector3(0.0, -5000.0, 0.0)
const TOWER: Vector3 = Vector3(0.0, 72.0, -8.0)
## Now and then somebody looks up to the tower and waves: once in so many seconds of their day.
const WAVE_EVERY: float = 170.0
const WAVE_SECONDS: float = 6.0
## One in so many of those who are looked at notices it.
const NOTICES: int = 3
const POINT_SECONDS: float = 9.0
const LINGER_SECONDS: float = 25.0
const SIGHTS: String = "res://stars/sights/folk_%s.tres"
## What the telescope has something to say about: the places where somebody has to be.
const SCENES: Dictionary[StringName, Array] = {
	&"baker": [&"oven", &"counter"], &"smith": [&"anvil"], &"hay": [&"hay"], &"fisher": [&"fishes"], &"painter": [&"paints"],
	&"gossip": [&"talk_b"], &"old_man": [&"linden_0"], &"nap": [&"nap"], &"children": [&"chase_0"], &"washing": [&"hangs", &"hangs_too"],
	&"hives": [&"hives"], &"chopper": [&"chops"], &"tables": [&"table_0", &"table_3"], &"shepherd": [&"dozes"], &"sweeper": [&"church_sweep"],
	&"miller": [&"mill_sacks"], &"knitter": [&"knits"], &"stall": [&"stall_0", &"stall_3"], &"shovel": [&"step_12", &"step_tavern", &"step_6", &"step_1"],
}
## Too far from the square to come over for fireworks, besides the farms.
const FAR_HOMES: Array[StringName] = [&"mill", &"balloon"]
const WATCHMAN: StringName = &"watchman"
const BALLOONIST: StringName = &"balloonist"
## In the basket, where the balloon shows its pilot (village/balloon.gd).
const ALOFT: StringName = &"aloft"

var people: Array[Villager] = []

var _places: Dictionary[StringName, VillagePlace] = {}
var _net: AStar3D = AStar3D.new()
var _sights: Dictionary[StringName, SightData] = {}
var _clock: float = 0.0
var _until_thought: float = 0.0
var _wave_slot: int = -1
var _waver: Villager
var _fireworks: Fireworks
var _balloon: Balloon
var _is_show: bool = false
## Nobody goes home with the last spark.
var _lingers: float = 0.0

@onready var _easel: MeshInstance3D = %Easel
@onready var _block: MeshInstance3D = %Block
@onready var _snowman: MeshInstance3D = %Snowman
@onready var _light: OmniLight3D = %WatchLight


func _ready() -> void:
	add_to_group(GROUP)
	_balloon = get_tree().get_first_node_in_group(Balloon.GROUP) as Balloon
	for index: int in PLAN.points.size():
		_net.add_point(index, PLAN.points[index])
	for index: int in range(0, PLAN.joins.size(), 2):
		_net.connect_points(PLAN.joins[index], PLAN.joins[index + 1])
	for place: VillagePlace in PLAN.places:
		_places[place.id] = place
	for scene: StringName in SCENES:
		_sights[scene] = load(SIGHTS % scene) as SightData
	for scene: StringName in [WATCHMAN, &"wave", &"snowman"]:
		_sights[scene] = load(SIGHTS % scene) as SightData
	_easel.transform = PLAN.easel
	_block.transform = PLAN.block
	_snowman.transform = PLAN.snowman
	for index: int in PLAN.people.size():
		var one: Villager = Villager.new()
		add_child(one)
		one.set_up(PLAN.people[index], _lot(index, 0))
		people.append(one)
	Party.room.share(self, ACTIONS)
	Events.slow_changes_skipped.connect(settle)
	Events.passer_near.connect(_on_passer_near)
	Events.happened.connect(_on_happened)
	settle()


func _process(delta: float) -> void:
	# Whatever the hourglass skips, they live through, only faster.
	var turned: float = fposmod(Climate.clock - _clock, 1.0)
	_clock = Climate.clock
	var passed: float = maxf(delta, turned * Climate.DAY_SECONDS) if turned < 0.9 else delta
	_until_thought -= delta
	if _until_thought <= 0.0 or passed > THINK * 4.0:
		_until_thought = THINK
		_think()
	for one: Villager in people:
		one.live(passed, delta)
	var watchman: Villager = person(WATCHMAN)
	_light.position = watchman.middle() + Vector3.UP * 0.2
	_light.visible = Climate.seen_look.village_lights > DARK and not watchman.is_inside() and Trips.islands() <= 0.0


## Everybody where they belong at this moment, at once.
func settle() -> void:
	# First of all, since its pilot is wherever it is.
	_balloon.settle()
	_lingers = 0.0
	_is_show = _fireworks != null and _fireworks.elapsed >= 0.0
	_clock = Climate.clock
	_until_thought = 0.0
	for index: int in people.size():
		people[index].see_dark(_is_dark())
		people[index].put(_wanted(index))
	_think()


## Whether the balloon may go up.
func is_pilot_aboard() -> bool:
	var pilot: Villager = person(BALLOONIST)
	return pilot != null and pilot.place.id == ALOFT and pilot.is_inside()


func person(id: StringName) -> Villager:
	for one: Villager in people:
		if one.data.id == id:
			return one
	return null


func perform(action: StringName, args: Array, _mine: bool) -> void:
	if action == &"wave":
		_wave(posmod(args[0] as int, people.size()))


## A number between 0 and 1 that stays the same for a person, or for a person on one day.
static func _lot(who: int, day: int) -> float:
	return fposmod(sin(float(who) * 12.9898 + float(day) * 78.233) * 43758.5453, 1.0)


func _is_dark() -> bool:
	return Climate.look.village_lights > DARK


func _is_foul() -> bool:
	return Climate.air.rain > WET or Climate.air.snow > SNOWED_IN or Climate.air.wind > STORM


func _wanted(index: int) -> VillagePlace:
	var who: VillagerData = PLAN.people[index]
	var home: StringName = StringName("home_%s" % who.home)
	# Nobody climbs out up there.
	if who.id == BALLOONIST and _balloon.is_out():
		return _places[ALOFT]
	if _is_foul() and (who.minds_rain or Climate.air.snow > SNOWED_IN or Climate.air.lightning > 0.2):
		return _places[home]
	var hour: float = fposmod(Climate.clock - _lot(index, Climate.nights) * TARDY, 1.0)
	var wanted: VillagePlace = _places[who.place_at(hour)]
	if wanted.is_inside:
		return _outside(index) if _is_show else wanted
	if Climate.snow_cover < SNOW:
		return wanted
	if who.in_snow:
		return _places[who.in_snow]
	var digs: bool = who.shovels and DIGS.any(func(when: Vector2) -> bool: return hour > when.x and hour < when.y)
	if digs:
		return _places[StringName("step_%s" % who.home)]
	return _places[home] if wanted.is_fair_weather else wanted


## For fireworks the village meets on the square; whoever lives further away looks up from the doorstep.
func _outside(index: int) -> VillagePlace:
	var together: StringName = StringName("crowd_%d" % index)
	var home: StringName = PLAN.people[index].home
	if _places.has(together) and not String(home).begins_with("farm") and not home in FAR_HOMES:
		return _places[together]
	return _places[StringName("sky_%s" % home)]


func _think() -> void:
	if not _fireworks:
		_fireworks = get_tree().get_first_node_in_group(Fireworks.GROUP) as Fireworks
	if _fireworks and _fireworks.elapsed >= 0.0:
		_lingers = LINGER_SECONDS
	else:
		_lingers -= THINK
	var shows: bool = _lingers > 0.0
	if _is_show and not shows:
		for one: Villager in people:
			one.calm_down()
	_is_show = shows
	var is_dark: bool = _is_dark()
	for index: int in people.size():
		var one: Villager = people[index]
		one.see_dark(is_dark)
		one.go(_wanted(index), _net)
		if shows and not one.is_walking():
			one.react(Villager.Pose.CHEER if one.data.is_child or fposmod(one.lot * 13.0 + _lingers * 0.02 + maxf(_fireworks.elapsed, 0.0) * 0.05, 1.0) < 0.12 else Villager.Pose.STAND, _above_the_meadow(), 2.0)
	# When the day goes dark at noon they stand where they are, lantern in hand, and look up.
	if Climate.look.stars > 0.1 and Codex.holds(Sun.ECLIPSED):
		for one: Villager in people:
			if not one.is_walking() and not one.is_inside():
				one.react(Villager.Pose.STAND, _high_noon(), THINK * 2.0)
	# Whoever is still out when the northern lights go wild stops for them, too.
	elif Codex.holds(Aurora.DANCING):
		for one: Villager in people:
			if not one.is_walking() and not one.is_inside():
				one.react(Villager.Pose.STAND, NORTHERN_LIGHTS, THINK * 2.0)
	_wave_now_and_then()
	_easel.visible = _is_at(person(&"painter"), &"paints")
	var heap: float = smoothstep(SNOW, 0.85, Climate.snow_cover)
	_snowman.visible = heap > 0.05
	_snowman.basis = PLAN.snowman.basis.scaled_local(Vector3.ONE * lerpf(0.35, 1.0, heap))
	_show_sights()


func _is_at(one: Villager, where: StringName) -> bool:
	return one.place.id == where and not one.is_walking()


func _high_noon() -> Vector3:
	return RoomEnvironment.toward_sun() * 2000.0


func _above_the_meadow() -> Vector3:
	return Fireworks.MEADOW + Vector3.UP * (70.0 + Fireworks.HEIGHT.x)


func _show_sights() -> void:
	for scene: StringName in SCENES:
		_sights[scene].place = NOWHERE
	for one: Villager in people:
		if one.is_walking() or one.is_inside():
			continue
		for scene: StringName in SCENES:
			if one.place.id in SCENES[scene]:
				_sights[scene].place = to_global(one.middle())
	var watchman: Villager = person(WATCHMAN)
	_sights[WATCHMAN].place = to_global(watchman.middle()) if _is_dark() and not watchman.is_inside() else NOWHERE
	_sights[&"wave"].place = to_global(_waver.middle()) if _waver and _waver.pose() == Villager.Pose.WAVE else NOWHERE
	_sights[&"snowman"].place = to_global(_snowman.position + Vector3.UP * 1.3) if _snowman.visible and Climate.snow_cover > 0.7 else NOWHERE


## Up there somebody lives, after all.
func _wave_now_and_then() -> void:
	var slot: int = floori((float(Climate.nights) + Climate.clock) * Climate.DAY_SECONDS / WAVE_EVERY)
	if slot == _wave_slot:
		return
	var is_first: bool = _wave_slot < 0
	_wave_slot = slot
	if is_first or _is_dark() or _is_show:
		return
	var from: int = int(_lot(slot, 5) * float(people.size()))
	for step: int in people.size():
		if _wave((from + step) % people.size()):
			return


func _wave(index: int) -> bool:
	var one: Villager = people[index]
	if one.place.is_seated or one.place.dwell <= 0.0 or not one.react(Villager.Pose.WAVE, TOWER, WAVE_SECONDS):
		return false
	_waver = one
	return true


func _on_passer_near(kind: StringName) -> void:
	if kind != PassersBy.DRAGON:
		return
	var passers: PassersBy = get_tree().get_first_node_in_group(PassersBy.GROUP) as PassersBy
	if not passers:
		return
	var there: Vector3 = to_local(passers.whereabouts())
	for one: Villager in people:
		if one.data.is_child or fposmod(one.lot * 5.0, 1.0) < 0.6:
			one.react(Villager.Pose.CHEER if one.data.is_child else Villager.Pose.POINT, there, POINT_SECONDS * (0.7 + 0.5 * one.lot))


## Whoever is looked at through the telescope sometimes feels it.
func _on_happened(moment: StringName) -> void:
	if Party.shown.is_echo or _is_dark() or not String(moment).begins_with("sight:folk_") or randi() % NOTICES > 0:
		return
	var scene: StringName = StringName(String(moment).trim_prefix("sight:folk_"))
	if not SCENES.has(scene):
		return
	for index: int in people.size():
		if people[index].place.id in SCENES[scene] and not people[index].place.is_seated and not people[index].is_walking():
			get_tree().create_timer(2.5).timeout.connect(func() -> void: Party.room.ask(self, &"wave", [index]))
			return

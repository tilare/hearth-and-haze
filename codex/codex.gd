extends Node
## Watches what the player does and decides which Grimoire entries are found.
##
## Moments happen once and are counted. States hold for a while. Both are names that
## entries refer to. New systems can send any moment with Events.happened.
##
## Moments: used:<interactable id>, sat:<seat>, fire_lit, fire_out, record,
##   packed:<weed>, puffed, smoke:<shape>, full:<shape> (longest draw), outside:<shape>,
##   thread:<shape>, dragon_puffed, beer_finished, joint_finished, time:<id>, weather:<id>,
##   hourglass_agreed, sobered, sobered_for_nothing, read,
##   trip:<id> (at its peak), trip_refused, came_back (from Toad Venom), vision:any, vision:<id>,
##   cat_petted, cat_moved (and seen in its new place), cat_on_lap, cat_hunted, skull_impressed,
##   plant_watered, plant_bloomed, raven_fed, raven_landed, letter, trinket, shelf_full,
##   joint_shared, melody:<id>, jam (played along with a record), recital (all melodies in one sitting),
##   constellation:<id>, constellation:own, sight:<id> (seen through the telescope), small_door,
##   smaller_door (the one under the stairs in there answered),
##   tea:<leaf> (cup finished), every_leaf, kettle_sang,
##   bumped:toad, bumped:hearth, bumped:perch, bumped:small_door (walked into),
##   picture (a video started on the magic lantern),
##   ward_raised, ward_popped, ward_crossed, ward_smoke (smoke spread on it),
##   tub_soaked, tub_splash, dressed, every_robe,
##   swimwear_on, swimwear_off (at the stool by the hot tub), dome_raised, dome_popped, dome_full, cloud_released (the dome over the hot tub),
##   caught_odd, caught_fish, caught:<id> (off the end of the line), fish_kept, globe_full,
##   keepsake (one found its place), keepsakes_all, glass_tapped, mirror_insult, bumped:mirror,
##   star_made (in the jar), sky_tapped, egg_wiggled, egg_glowed, egg_answered, egg_excited,
##   star_whale (it passes over the tower once in every Star Tincture),
##   odd_cap (it made somebody small), great_tree, eyes_closed (all three: Wisecaps),
##   saw:dragon, saw:witch, saw:fireworks (over the valley, in plain view),
##   crystal_rung, ship_blown, bottle_whale, land_waved, land_weather, land_statue, eye_rolled,
##   drain_startled, mandrake_woken, koi_undone, moonflower_breathed, moonflower_sulked, storm_let_go, storm_fed, lightning_called
##   (the curiosities on the shelves), train_called, train_boarded, train_ridden (a whole lap),
##   emote:<id> (a gesture), danced (for a while), every_dance, foretold (read in the self-turning book before it happened),
##   chess_begun, chess_queen_taken, chess_promoted, chess_check, chess_mate, chess_given_up,
##   chess_draw (a match on the chessboard, for whoever did it),
##   bouncer_passed, club_entered, club_danced, club_song (one's own, on the DJ's list), club_fog, club_podium,
##   club_confetti, size_kept (the Wisecaps ended
##   in there; all five: the club of the mice),
##   bliss_taken, bliss_again (a Bliss Bomb, down to the last gulp), hugged (somebody who took one as well).
## States: fire_lit, fire_out, seated, seated:<seat>, music, record:<file>, time:<id>,
##   weather:<id>, buzz:beer, buzz:joint, tripping, tripping:<id>, small (by the odd mushroom of Wisecaps), plant_in_bloom, raven_coming (on its way in), raven_here,
##   tea:<leaf>, kettle_on, lantern (magic lantern lit), picture (video playing), ward (across the arch), tub_dome, swimwear,
##   rainbow (one stands over the valley, see 56 in TECHNICAL.md),
##   moon:harvest, moon:eclipse, moon:blue, moon:thin (it is up and looks like that, see climate/moon.gd),
##   sun:eclipse, sun:green, sun:dogs (it is up and does that, see climate/sun.gd),
##   aurora:dancing (the northern lights are wild, see climate/aurora.gd),
##   storm:coming, storm:leaving (the thunderstorm, see climate/storm.gd),
##   line_out, bite (something is on it), fish (in the aquarium), passer:dragon, passer:witch (crossing now), fireworks (over the village), train (on its way), dancing, chess (a match is on), in_club, club_song (somebody's, heard in there), found:<progress id>. Props set their own states with set_state().

## A moment happened, whichever system it came from. Characters react to these.
signal moment_passed(moment: StringName)

const ENTRIES_DIR: String = "res://codex/entries"
const BALCONY_Z: float = -6.0
const FULL_DRAW: float = 0.97
const SEATED_KEY: String = "seated_seconds"
const FOUND_PREFIX: String = "found:"

## Every picture and note of the Grimoire, by chapter and then order.
var entries: Array[CodexEntry] = []
var seated_seconds: float = 0.0

var _states: Dictionary[StringName, bool] = {}
## Name of the seat in use, or empty.
var _seat: StringName
var _record: StringName


func _ready() -> void:
	for file: String in ResourceLoader.list_directory(ENTRIES_DIR):
		entries.append(load(ENTRIES_DIR.path_join(file)) as CodexEntry)
	entries.sort_custom(func(a: CodexEntry, b: CodexEntry) -> bool:
		return a.order < b.order if a.chapter == b.chapter else a.chapter < b.chapter)
	seated_seconds = float(Progress.recall(SEATED_KEY, 0.0))
	Progress.saving.connect(func() -> void: Progress.remember(SEATED_KEY, seated_seconds))
	_states[_name("time", Climate.phase.id)] = true
	_states[_name("weather", Climate.weather.id)] = true
	_listen()
	_catch_up()
	_check.call_deferred(&"")


func _process(delta: float) -> void:
	if _seat:
		seated_seconds += delta


## Another room begins: whatever was true in the last one is not any more.
func start_over() -> void:
	_states.clear()
	_seat = &""
	_record = &""
	_states[_name("time", Climate.phase.id)] = true
	_states[_name("weather", Climate.weather.id)] = true


func is_found(entry: CodexEntry) -> bool:
	return Progress.has(entry.progress_id())


## The pictures of a chapter, found or not.
func pictures_of(chapter: CodexEntry.Chapter) -> Array[CodexEntry]:
	return pictures().filter(func(entry: CodexEntry) -> bool: return entry.chapter == chapter)


func pictures() -> Array[CodexEntry]:
	return entries.filter(func(entry: CodexEntry) -> bool: return not entry.is_note())


## What is written in the margin of a picture so far.
func notes_of(picture: CodexEntry) -> Array[CodexEntry]:
	return entries.filter(func(entry: CodexEntry) -> bool:
		return entry.note_of == picture.id and is_found(entry))


func entry_by_id(id: StringName) -> CodexEntry:
	for entry: CodexEntry in entries:
		if entry.id == id:
			return entry
	return null


## Whether the player has looked at it in the book.
func is_seen(entry: CodexEntry) -> bool:
	return Progress.has(entry.seen_id())


## Found, and not looked at yet.
func is_new(entry: CodexEntry) -> bool:
	return is_found(entry) and not is_seen(entry)


func mark_seen(entry: CodexEntry) -> void:
	Progress.discover(entry.seen_id())


## The pictures something happened to last, newest first. A new note brings its picture along.
func latest(most: int) -> Array[CodexEntry]:
	var found: Array[CodexEntry] = []
	for id: String in Progress.latest("codex/"):
		var entry: CodexEntry = entry_by_id(StringName(id.trim_prefix("codex/")))
		if entry and entry.is_note():
			entry = entry_by_id(entry.note_of)
		if entry and is_found(entry) and entry not in found:
			found.append(entry)
			if found.size() == most:
				break
	return found


## Debug.
func reveal_all() -> void:
	for entry: CodexEntry in entries:
		Progress.discover(entry.progress_id())


## Debug: an empty book. What was counted goes as well, or it would all be back at the next start.
func forget_all() -> void:
	for entry: CodexEntry in entries:
		for moment: StringName in [entry.trigger, entry.tally_of]:
			if moment:
				Progress.clear_count(moment)
	Progress.forget_all("seen/")
	Progress.forget_all("codex/")


## Quietly finds what was done before its entry existed, or before notes had pictures.
func _catch_up() -> void:
	for entry: CodexEntry in entries:
		if entry.trigger and entry.needs.is_empty() and Progress.count(entry.trigger) >= entry.times:
			Progress.discover(entry.progress_id())
		if entry.is_note() and is_found(entry):
			Progress.discover(entry_by_id(entry.note_of).progress_id())


func _listen() -> void:
	Events.happened.connect(_happen)
	Events.interacted.connect(func(id: StringName) -> void: _happen(_name("used", id)))
	Events.fire_changed.connect(_on_fire_changed)
	Events.seated_changed.connect(_on_seated_changed)
	Events.record_started.connect(_on_record_started)
	Events.record_stopped.connect(_on_record_stopped)
	Events.pipe_packed.connect(func(weed: PipeweedData) -> void: _happen(_name("packed", _file_id(weed))))
	Events.puffed.connect(_happen.bind(&"puffed"))
	Events.smoke_exhaled.connect(_on_smoke_exhaled)
	Events.smoke_threaded.connect(
			func(shape: SmokeShape, _hoop: SmokeShape) -> void: _happen(_name("thread", shape.data.id)))
	Events.smoke_shape_unlocked.connect(func(_data: SmokeShapeData) -> void: _check(&""))
	Events.dragon_puffed.connect(func(_dragon: SmokeShape) -> void: _happen(&"dragon_puffed"))
	Events.beer_finished.connect(_happen.bind(&"beer_finished"))
	Events.joint_finished.connect(_happen.bind(&"joint_finished"))
	Events.buzz_added.connect(
			func(kind: StringName, _amount: float) -> void: set_state(_name("buzz", kind), true))
	Events.buzz_worn_off.connect(func(kind: StringName) -> void: set_state(_name("buzz", kind), false))
	Events.trip_started.connect(_on_trip_changed.bind(true))
	Events.trip_ended.connect(_on_trip_changed.bind(false))
	Events.trip_peaked.connect(func(trip: TripData) -> void: _happen(_name("trip", trip.id)))
	Events.sober_requested.connect(_on_sober_requested)
	Events.time_changed.connect(func(phase: TimePhase) -> void: _replace("time", phase.id))
	Events.weather_changed.connect(func(weather: WeatherData) -> void: _replace("weather", weather.id))


func _happen(moment: StringName) -> void:
	if Party.shown.is_echo:
		return
	Progress.add_to_count(moment)
	_check(moment)
	moment_passed.emit(moment)


func _check(moment: StringName) -> void:
	for entry: CodexEntry in entries:
		if not is_found(entry) and _is_met(entry, moment):
			# Nothing can be written beside a picture that is not there.
			if entry.is_note():
				_find(entry_by_id(entry.note_of))
			_find(entry)


func _find(entry: CodexEntry) -> void:
	if Progress.discover(entry.progress_id()):
		Events.codex_entry_found.emit(entry)


func _is_met(entry: CodexEntry, moment: StringName) -> bool:
	if entry.trigger:
		if entry.trigger != moment or Progress.count(moment) < entry.times:
			return false
	elif entry.needs.is_empty():
		return false
	return entry.needs.all(holds)


## Whether something is true right now. Names are listed at the top.
func holds(state: StringName) -> bool:
	var text: String = String(state)
	if text.begins_with(FOUND_PREFIX):
		return Progress.has(text.trim_prefix(FOUND_PREFIX))
	return _states.has(state)


## Whether any state begins like this, such as one of several cushions.
func holds_any(beginning: String) -> bool:
	return _states.keys().any(func(state: StringName) -> bool: return String(state).begins_with(beginning))


## Also used by props to report a state that others may care about.
func set_state(state: StringName, holds: bool) -> void:
	if holds == _states.has(state):
		return
	if holds:
		_states[state] = true
		_check(&"")
	else:
		_states.erase(state)


## Swaps a state for another of the same group, such as one weather for the next.
func _replace(group: String, id: StringName) -> void:
	for state: StringName in _states.keys():
		if String(state).begins_with(group + ":"):
			_states.erase(state)
	set_state(_name(group, id), true)
	_happen(_name(group, id))


func _on_fire_changed(lit: bool) -> void:
	var now: StringName = &"fire_lit" if lit else &"fire_out"
	var before: StringName = &"fire_out" if lit else &"fire_lit"
	set_state(before, false)
	set_state(now, true)


func _on_seated_changed(seat: Seat) -> void:
	if _seat:
		set_state(_name("seated", _seat), false)
	_seat = StringName(String(seat.get_parent().name).to_snake_case()) if seat else &""
	set_state(&"seated", seat != null)
	if _seat:
		set_state(_name("seated", _seat), true)
		_happen(_name("sat", _seat))


func _on_record_started(record: RecordData) -> void:
	_record = _name("record", _file_id(record))
	set_state(&"music", true)
	set_state(_record, true)


func _on_record_stopped() -> void:
	set_state(&"music", false)
	set_state(_record, false)


func _on_smoke_exhaled(shape: SmokeShape, charge: float) -> void:
	_happen(_name("smoke", shape.data.id))
	if charge >= FULL_DRAW:
		_happen(_name("full", shape.data.id))
	if shape.global_position.z < BALCONY_Z:
		_happen(_name("outside", shape.data.id))


func _on_trip_changed(trip: TripData, active: bool) -> void:
	set_state(&"tripping", active)
	set_state(_name("tripping", trip.id), active)


func _on_sober_requested() -> void:
	var buzzed: bool = [&"buzz:beer", &"buzz:joint"].any(holds)
	# Neither sobered nor sober.
	if Trips.outlasts_bell() and not buzzed:
		return
	buzzed = buzzed or holds(&"tripping")
	_happen(&"sobered" if buzzed else &"sobered_for_nothing")


func _name(group: String, id: StringName) -> StringName:
	return StringName("%s:%s" % [group, id])


func _file_id(resource: Resource) -> StringName:
	return StringName(resource.resource_path.get_file().get_basename())

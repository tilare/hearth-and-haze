extends Node
## Everything that outlives a session, in user://progress.cfg: discoveries, counts
## and the state of the room. Preferences live in Settings.
##
## A prop that wants to be remembered calls `recall` in _ready, and `remember` when
## `saving` is emitted: every 20 seconds, on pausing and on quitting.
##
## In somebody else's tower everything about the room comes from them and is forgotten on
## leaving. What belongs to the wizard is still read from and written to the own file.

signal saving

const PATH: String = "user://progress.cfg"
const BACKUP_PATH: String = "user://progress.bak"
const DRAFT_PATH: String = "user://progress.tmp"
## Everything as it was before it was last forgotten, in case somebody regrets it.
const REGRET_PATH: String = "user://progress_before_reset.cfg"
const AUTOSAVE_SECONDS: float = 20.0
const ROOM: String = "room"
const COUNTS: String = "counts"
## What belongs to the wizard and not to the room, wherever they are: keys, and beginnings of ids.
const OWN_KEYS: Array[String] = ["seated_seconds", "clothes", "swimwear", "venom_waiting", "venom_thoughts"]
const OWN_IDS: Array[String] = ["codex/", "seen/", "smoke/", "garment/", "vision_seen:", "tea/", "dance/", "opening"]
## Everybody has these to themselves for as long as the visit lasts, and begins with nothing in them.
const KEYS_OF_A_VISIT: Array[String] = ["tankard_fill", "joint_left", "teacup_leaf", "teacup_fill", "pipe_weed"]
## The only things counted that are in the room.
const ROOM_COUNTS: String = "fish/"

var _found: Dictionary[String, bool] = {}
var _file: ConfigFile = ConfigFile.new()
## The room of whoever is being visited.
var _visiting: bool = false
var _host_room: Dictionary = {}
var _host_found: Dictionary[String, bool] = {}
var _host_counts: Dictionary = {}


func _ready() -> void:
	if _read(PATH):
		# Kept until the next launch, in case this file is ever damaged.
		DirAccess.copy_absolute(PATH, BACKUP_PATH)
	elif FileAccess.file_exists(PATH):
		push_warning("Progress could not be read; using the backup.")
		if not _read(BACKUP_PATH):
			_file.clear()
	for id: String in _file.get_value("progress", "found", PackedStringArray()):
		_found[_renamed(id)] = true
	if _file.has_section(COUNTS):
		for key: String in _file.get_section_keys(COUNTS):
			if _renamed(key) != key:
				_file.set_value(COUNTS, _renamed(key), _file.get_value(COUNTS, key))
				_file.erase_section_key(COUNTS, key)
	var timer: Timer = Timer.new()
	timer.timeout.connect(save)
	add_child(timer)
	timer.start(AUTOSAVE_SECONDS)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_PAUSED:
		save()


## What had another name once: the toad's gift was nectar, Wisecaps were Moon Caps.
func _renamed(id: String) -> String:
	return id.replace("toad_nectar", "toad_venom").replace("moon_caps", "wisecaps")


func has(id: String) -> bool:
	return _finds(id).has(id)


## Returns true if this is the first time.
func discover(id: String) -> bool:
	if has(id):
		return false
	_finds(id)[id] = true
	_write()
	return true


## Ids that begin like this, the last one found first.
func latest(beginning: String) -> Array[String]:
	var ids: Array[String] = _finds(beginning).keys().filter(
			func(id: String) -> bool: return id.begins_with(beginning))
	ids.reverse()
	return ids


func forget(id: String) -> void:
	if _finds(id).erase(id):
		_write()


## Everything with an id that begins like this.
func forget_all(beginning: String) -> void:
	for id: String in latest(beginning):
		_finds(id).erase(id)
	_write()


## Something remembered about the room, or the fallback if there is nothing usable.
func recall(key: String, fallback: Variant) -> Variant:
	var value: Variant = _file.get_value(ROOM, key, fallback)
	if _visiting and key not in OWN_KEYS:
		value = _host_room.get(key, fallback)
	return value if typeof(value) == typeof(fallback) else fallback


func remember(key: String, value: Variant) -> void:
	if _visiting and key not in OWN_KEYS:
		_host_room[key] = value
		return
	_file.set_value(ROOM, key, value)


func count(key: String) -> int:
	if _visiting and key.begins_with(ROOM_COUNTS):
		return int(_host_counts.get(key, 0))
	return int(_file.get_value(COUNTS, key, 0))


func add_to_count(key: String) -> void:
	if _visiting and key.begins_with(ROOM_COUNTS):
		_host_counts[key] = count(key) + 1
		return
	_file.set_value(COUNTS, key, count(key) + 1)


func clear_count(key: String) -> void:
	if _visiting and key.begins_with(ROOM_COUNTS):
		_host_counts.erase(key)
	elif _file.has_section_key(COUNTS, key):
		_file.erase_section_key(COUNTS, key)


func save() -> void:
	saving.emit()
	_write()


## As if nobody had ever lived here. Only while no room is loaded, or its props would remember
## themselves: use Party.start_anew(). Settings stay.
func forget_everything() -> void:
	_write()
	DirAccess.copy_absolute(PATH, REGRET_PATH)
	_file.clear()
	_found.clear()
	_write()
	DirAccess.copy_absolute(PATH, BACKUP_PATH)


## Everything a visitor needs to build this room, and nothing that is only the wizard's.
func room_to_share() -> Dictionary:
	saving.emit()
	var room: Dictionary = {}
	if _file.has_section(ROOM):
		for key: String in _file.get_section_keys(ROOM):
			if key not in OWN_KEYS and key not in KEYS_OF_A_VISIT:
				room[key] = _file.get_value(ROOM, key)
	var counts: Dictionary = {}
	if _file.has_section(COUNTS):
		for key: String in _file.get_section_keys(COUNTS):
			if key.begins_with(ROOM_COUNTS):
				counts[key] = _file.get_value(COUNTS, key)
	var found: Array[String] = _found.keys().filter(func(id: String) -> bool: return not _is_own(id))
	return {"room": room, "found": PackedStringArray(found), "counts": counts}


## From now on the room is somebody else's. Only while no room is loaded, or its props would
## mix up the two.
func visit(shared: Dictionary) -> void:
	_visiting = true
	_host_room = shared.get("room", {})
	_host_counts = shared.get("counts", {})
	_host_found.clear()
	for id: String in shared.get("found", PackedStringArray()):
		_host_found[id] = true


## Back to the own room, under the same condition.
func go_home() -> void:
	_visiting = false
	_host_room = {}
	_host_counts = {}
	_host_found.clear()


func is_visiting() -> bool:
	return _visiting


func _finds(id: String) -> Dictionary[String, bool]:
	return _host_found if _visiting and not _is_own(id) else _found


func _is_own(id: String) -> bool:
	return OWN_IDS.any(func(beginning: String) -> bool: return id.begins_with(beginning))


func _read(path: String) -> bool:
	return _file.load(path) == OK and _file.has_section_key("progress", "found")


## Writes a draft first, so a crash halfway cannot ruin the last good save.
func _write() -> void:
	_file.set_value("progress", "found", PackedStringArray(_found.keys()))
	var error: Error = _file.save(DRAFT_PATH)
	if error == OK:
		error = DirAccess.rename_absolute(DRAFT_PATH, PATH)
	if error != OK:
		push_warning("Could not save progress: %s" % error_string(error))

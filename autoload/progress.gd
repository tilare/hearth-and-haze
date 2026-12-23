extends Node
## Everything that outlives a session, in user://progress.cfg: discoveries, counts
## and the state of the room. Preferences live in Settings.
##
## A prop that wants to be remembered calls `recall` in _ready, and `remember` when
## `saving` is emitted: every 20 seconds, on pausing and on quitting.

signal saving

const PATH: String = "user://progress.cfg"
const BACKUP_PATH: String = "user://progress.bak"
const DRAFT_PATH: String = "user://progress.tmp"
const AUTOSAVE_SECONDS: float = 20.0
const ROOM: String = "room"
const COUNTS: String = "counts"

var _found: Dictionary[String, bool] = {}
var _file: ConfigFile = ConfigFile.new()


func _ready() -> void:
	if _read(PATH):
		# Kept until the next launch, in case this file is ever damaged.
		DirAccess.copy_absolute(PATH, BACKUP_PATH)
	elif FileAccess.file_exists(PATH):
		push_warning("Progress could not be read; using the backup.")
		if not _read(BACKUP_PATH):
			_file.clear()
	for id: String in _file.get_value("progress", "found", PackedStringArray()):
		# The toad's gift was nectar once.
		_found[id.replace("toad_nectar", "toad_venom")] = true
	var timer: Timer = Timer.new()
	timer.timeout.connect(save)
	add_child(timer)
	timer.start(AUTOSAVE_SECONDS)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_PAUSED:
		save()


func has(id: String) -> bool:
	return _found.has(id)


## Returns true if this is the first time.
func discover(id: String) -> bool:
	if has(id):
		return false
	_found[id] = true
	_write()
	return true


func forget(id: String) -> void:
	if _found.erase(id):
		_write()


## Something remembered about the room, or the fallback if there is nothing usable.
func recall(key: String, fallback: Variant) -> Variant:
	var value: Variant = _file.get_value(ROOM, key, fallback)
	return value if typeof(value) == typeof(fallback) else fallback


func remember(key: String, value: Variant) -> void:
	_file.set_value(ROOM, key, value)


func count(key: String) -> int:
	return int(_file.get_value(COUNTS, key, 0))


func add_to_count(key: String) -> void:
	_file.set_value(COUNTS, key, count(key) + 1)


func save() -> void:
	saving.emit()
	_write()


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

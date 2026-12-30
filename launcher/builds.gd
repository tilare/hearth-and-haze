extends RefCounted
## What the public launcher does in place of Git (repo.gd): it fetches finished versions of the game.
## All of it blocks, so it is called on a thread. Answers in the same words as repo.gd.
##
## Every file is made of pieces, and a version's manifest says which (written by dev/blocks.py). Only
## pieces that are not here yet are downloaded. New files are put together beside the old ones and
## checked as a whole before any old one is touched. What is not in a manifest is never touched:
## NVIDIA's files in game/nvidia, for one.

const Repo: GDScript = preload("res://repo.gd")
const Web: GDScript = preload("res://web.gd")
const Notes: GDScript = preload("res://notes.gd")

const HOME: String = "https://github.com/tilare/hearth-and-haze/releases/"
## The kind of manifest this launcher can read.
const FORMAT: int = 1
const GAME: String = "game/Hearth & Haze.exe"
## Here the launcher keeps its own things, beside the game.
const DESK: String = "update"
const INSTALLED: String = "installed.json"
## Neighbors in a pack are fetched together, up to this much at once. What arrived stays, so a broken
## download goes on from there.
const LOAD: int = 16777216
## Fetching this much that is not needed is quicker than asking twice.
const GAP: int = 65536
const TRIES: int = 3
const SPARE_ROOM: int = 104857600

## The folder with the launcher in it.
var root: String
var progressed: Callable = func(_step: int, _done: int, _all: int) -> void: pass
var home: String = HOME
var web: Web = Web.new()

var _lock: FileAccess
## The newest manifest seen, and the one of what is installed.
var _newest: Dictionary = {}
var _here: Dictionary = {}
var _trouble: String = ""


func _init(folder: String, address: String = "") -> void:
	root = folder.replace("\\", "/").trim_suffix("/")
	if not address.is_empty():
		home = address
	_here = _read_manifest(FileAccess.get_file_as_bytes(_desk(INSTALLED)))


## Keys: state, version, newest_version, trouble, size (bytes to download).
func look() -> Dictionary:
	if _take_lock():
		_finish_swap()
		_let_go()
	_here = _read_manifest(FileAccess.get_file_as_bytes(_desk(INSTALLED)))
	var found: Dictionary = {state = Repo.State.CURRENT, version = version(), newest_version = version(), size = 0, trouble = ""}
	var trouble: int = _ask()
	if trouble != Repo.State.CURRENT:
		# What is here can be played all the same, if it is whole.
		found.state = trouble if is_whole() else Repo.State.MISSING
		found.trouble = _trouble
		return found
	found.newest_version = _newest.version
	found.size = _size_of(_needed_by_list())
	if version().is_empty() or not FileAccess.file_exists(root.path_join(GAME)):
		found.state = Repo.State.MISSING
	elif _is_newer(_newest.version, version()):
		found.state = Repo.State.BEHIND
	elif not is_whole():
		found.state = Repo.State.BROKEN
	return found


## Brings the newest version here, or what is missing of it. Keys: state, trouble, launcher_changed.
func update() -> Dictionary:
	var result: Dictionary = {state = Repo.State.FAILED, trouble = "", launcher_changed = false}
	var before: Dictionary = look()
	if before.state not in [Repo.State.BEHIND, Repo.State.MISSING, Repo.State.BROKEN] or _newest.is_empty():
		result.state = before.state if before.state != Repo.State.MISSING else Repo.State.OFFLINE
		return result
	DirAccess.make_dir_recursive_absolute(_desk(""))
	if is_open():
		result.state = Repo.State.BUSY
		return result
	if not _take_lock():
		result.state = Repo.State.LOCKED
		return result
	_trouble = ""
	var done: bool = _bring()
	_let_go()
	result.trouble = _trouble
	if done:
		var self_path: String = OS.get_executable_path().replace("\\", "/")
		result.launcher_changed = Array(_swapped).any(func(file: String) -> bool: return root.path_join(file) == self_path)
		result.state = Repo.State.CURRENT
	return result


## Nothing to prepare: it comes ready to run.
func prepare() -> bool:
	return is_whole()


func start(_editor: bool) -> bool:
	return OS.create_process(root.path_join(GAME), []) != -1


func version() -> String:
	return _here.get("version", "")


func head() -> String:
	return version()


## Patch notes, newest first, as launcher.gd shows them.
func notes() -> Array[Dictionary]:
	var entries: Array[Dictionary] = []
	for note: Variant in (_here if _newest.is_empty() else _newest).get("notes", []):
		if note is Dictionary:
			entries.append(Notes.of_version(note))
	return entries


## Versions newer than the one here.
func incoming() -> PackedStringArray:
	var later: PackedStringArray = []
	for entry: Dictionary in notes():
		if not version().is_empty() and _is_newer(entry.id, version()):
			later.append(entry.id)
	return later


## Versions that came here after this one.
func since(last: String) -> PackedStringArray:
	var later: PackedStringArray = []
	for entry: Dictionary in notes():
		if _is_newer(entry.id, last) and not _is_newer(entry.id, version()):
			later.append(entry.id)
	return later


## Whether everything of the installed version is there, by name and size.
func is_whole() -> bool:
	if version().is_empty():
		return false
	for file: String in _here.files:
		if _size_on_disk(root.path_join(file)) != int(_here.files[file].size):
			return false
	return true


## Windows lets nobody write into a program that runs.
func is_open() -> bool:
	var game: String = root.path_join(GAME)
	return FileAccess.file_exists(game) and _can_write() and FileAccess.open(game, FileAccess.READ_WRITE) == null


func stop() -> void:
	web.stopped = true


# ---- What there is

## Asks which version is the newest, and for its manifest if that is news.
func _ask() -> int:
	_trouble = ""
	var asked: Dictionary = web.fetch(home + "latest/download/latest.json")
	if not asked.ok:
		return Repo.State.OFFLINE
	var latest: Variant = JSON.parse_string((asked.body as PackedByteArray).get_string_from_utf8())
	if latest is not Dictionary or not _is_version(str(latest.get("version", ""))):
		return Repo.State.OFFLINE
	if int(latest.get("format", 0)) > FORMAT:
		_trouble = "This launcher is too old for the newest version. Please download the installer again."
		return Repo.State.FAILED
	if _newest.get("version", "") == latest.version:
		return Repo.State.CURRENT
	var fetched: Dictionary = web.fetch(home + "download/v%s/manifest.json" % latest.version)
	if not fetched.ok:
		return Repo.State.OFFLINE
	var bytes: PackedByteArray = fetched.body
	var manifest: Dictionary = _read_manifest(bytes)
	if _hash(bytes) != str(latest.get("sha256", "")) or manifest.is_empty():
		_trouble = "The list of files arrived damaged."
		return Repo.State.FAILED
	_newest = manifest
	_newest_bytes = bytes
	return Repo.State.CURRENT


var _newest_bytes: PackedByteArray = []


## A manifest, or nothing if anything in it is not as it should be.
static func _read_manifest(bytes: PackedByteArray) -> Dictionary:
	var parser: JSON = JSON.new()
	if bytes.is_empty() or parser.parse(bytes.get_string_from_utf8()) != OK or parser.data is not Dictionary:
		return {}
	var read: Dictionary = parser.data
	if int(read.get("format", 0)) != FORMAT or not _is_version(str(read.get("version", ""))):
		return {}
	if read.get("files") is not Dictionary or read.get("blocks") is not Dictionary or read.get("packs") is not Array:
		return {}
	for pack: Variant in read.packs:
		if not _is_version(str(pack)):
			return {}
	for file: String in read.files:
		if not _is_safe(file) or read.files[file] is not Dictionary:
			return {}
		for block: Variant in read.files[file].get("blocks", []):
			if not read.blocks.has(block):
				return {}
	return read


## A manifest may only name places inside the folder, and none of the launcher's own.
static func _is_safe(file: String) -> bool:
	if file.is_empty() or file.contains(":") or file.contains("\\") or file.begins_with("/") or file.begins_with(DESK + "/"):
		return false
	for part: String in file.split("/"):
		if part.is_empty() or part.strip_edges() in [".", ".."] or part.ends_with(".") or part.ends_with(" "):
			return false
	return true


static func _is_version(text: String) -> bool:
	var parts: PackedStringArray = text.split(".")
	for part: String in parts:
		if not part.is_valid_int() or part.begins_with("-") or part.begins_with("+"):
			return false
	return parts.size() == 3


static func _is_newer(one: String, other: String) -> bool:
	if not _is_version(one) or not _is_version(other):
		return _is_version(one)
	for place: int in 3:
		var difference: int = one.get_slice(".", place).to_int() - other.get_slice(".", place).to_int()
		if difference != 0:
			return difference > 0
	return false


# ---- Bringing it here

var _swapped: PackedStringArray = []


func _bring() -> bool:
	var changed: PackedStringArray = _changed_files()
	var needed: Dictionary[String, bool] = {}
	var had: Dictionary[String, Array] = {}
	var room: int = SPARE_ROOM
	progressed.call(Repo.Step.CHECKING_FILES, 0, 0)
	for file: String in changed:
		room += int(_newest.files[file].size)
		for block: String in _newest.files[file].blocks:
			needed[block] = true
	_find_here(changed, needed, had)
	var missing: Array[String] = []
	for block: String in needed:
		if not had.has(block):
			missing.append(block)
	room += _size_of(missing)
	var disk: DirAccess = DirAccess.open(_desk(""))
	if disk == null or not _can_write():
		return _fail("The launcher may not write into its own folder. Install the game somewhere else, or start this as administrator.")
	if disk.get_space_left() < room:
		return _fail("The disk is too full: %d MB have to be free." % (room / 1048576))
	if not _download(missing, had):
		return false
	progressed.call(Repo.Step.PLACING, 0, 0)
	for file: String in changed:
		if not _assemble(file, had):
			return false
	# From here on it is only names that change. Broken off, it goes on at the next start.
	if not _write(_desk("new.json"), _newest_bytes):
		return _fail("The disk did not take the new files.")
	if not _write(_desk("swap.json"), JSON.stringify({files = changed, gone = _gone_files()}).to_utf8_buffer()):
		return _fail("The disk did not take the new files.")
	return _finish_swap()


## Files of the newest version that are not here as they should be.
func _changed_files() -> PackedStringArray:
	var changed: PackedStringArray = []
	for file: String in _newest.files:
		var wanted: Dictionary = _newest.files[file]
		var path: String = root.path_join(file)
		if _size_on_disk(path) != int(wanted.size):
			changed.append(file)
		elif _here.is_empty() or not _here.files.has(file) or _here.files[file].sha256 != wanted.sha256:
			if _hash_file(path) != wanted.sha256:
				changed.append(file)
	return changed


func _gone_files() -> PackedStringArray:
	var gone: PackedStringArray = []
	for file: String in _here.get("files", {}):
		if not _newest.files.has(file):
			gone.append(file)
	return gone


## Which pieces need fetching, going by the lists alone. Quick, for telling the size beforehand.
func _needed_by_list() -> Array[String]:
	var here: Dictionary[String, bool] = {}
	for file: String in _here.get("files", {}):
		if _size_on_disk(root.path_join(file)) == int(_here.files[file].size):
			for block: String in _here.files[file].blocks:
				here[block] = true
	var needed: Dictionary[String, bool] = {}
	for file: String in _newest.files:
		if _size_on_disk(root.path_join(file)) == int(_newest.files[file].size) and _here.get("files", {}).has(file) \
				and _here.files[file].sha256 == _newest.files[file].sha256:
			continue
		for block: String in _newest.files[file].blocks:
			if not here.has(block):
				needed[block] = true
	return needed.keys()


func _size_of(blocks: Array[String]) -> int:
	var sum: int = 0
	for block: String in blocks:
		sum += int(_newest.blocks[block][2])
	return sum


## Looks for needed pieces in the files that are here, and checks each one it finds.
func _find_here(changed: PackedStringArray, needed: Dictionary[String, bool], had: Dictionary[String, Array]) -> void:
	for file: String in _here.get("files", {}):
		var blocks: Array = _here.files[file].blocks
		if not blocks.any(func(block: String) -> bool: return needed.has(block) and not had.has(block)):
			continue
		var source: FileAccess = FileAccess.open(root.path_join(file), FileAccess.READ)
		if source == null:
			continue
		var at: int = 0
		for block: String in blocks:
			var size: int = int(_here.blocks[block][3])
			if needed.has(block) and not had.has(block):
				source.seek(at)
				if _hash(source.get_buffer(size)).left(32) == block:
					had[block] = [root.path_join(file), at, size]
			at += size


func _download(missing: Array[String], had: Dictionary[String, Array]) -> bool:
	var loads: Array[Dictionary] = _plan(missing)
	var all: int = 0
	for one: Dictionary in loads:
		all += one.length
	var done: Array[int] = [0]
	progressed.call(Repo.Step.DOWNLOADING, 0, all)
	for one: Dictionary in loads:
		var path: String = _desk("%s_%d_%d.part" % [one.pack, one.from, one.length])
		var before: int = done[0]
		if not _is_load_whole(one, path):
			var fetched: Dictionary = {ok = false}
			for attempt: int in TRIES:
				done[0] = before
				fetched = web.fetch(home + "download/v%s/blocks.bin" % one.pack, one.from, one.length, func(bytes: int) -> void:
					done[0] += bytes
					progressed.call(Repo.Step.DOWNLOADING, done[0], all))
				if fetched.ok or web.stopped:
					break
				OS.delay_msec(1500)
			if not fetched.ok:
				return _fail("The download broke off. What arrived is kept, so the next try goes on from there.")
			if not _write(path, fetched.body):
				return _fail("The disk did not take the download.")
			if not _is_load_whole(one, path):
				DirAccess.remove_absolute(path)
				return _fail("Something arrived damaged. Please try again.")
		done[0] = before + int(one.length)
		progressed.call(Repo.Step.DOWNLOADING, done[0], all)
		for block: String in one.blocks:
			had[block] = [path, int(_newest.blocks[block][1]) - int(one.from), int(_newest.blocks[block][2]), int(_newest.blocks[block][3])]
	return true


## Pieces that lie close together in one pack make one load.
func _plan(missing: Array[String]) -> Array[Dictionary]:
	var sorted: Array[String] = missing.duplicate()
	var blocks: Dictionary = _newest.blocks
	sorted.sort_custom(func(a: String, b: String) -> bool:
		return blocks[a][0] < blocks[b][0] if blocks[a][0] != blocks[b][0] else blocks[a][1] < blocks[b][1])
	var loads: Array[Dictionary] = []
	for block: String in sorted:
		var pack: String = _newest.packs[int(blocks[block][0])]
		var from: int = int(blocks[block][1])
		var end: int = from + int(blocks[block][2])
		if not loads.is_empty():
			var last: Dictionary = loads[-1]
			if last.pack == pack and from - (last.from + last.length) <= GAP and end - last.from <= LOAD:
				last.length = end - last.from
				last.blocks.append(block)
				continue
		loads.append({pack = pack, from = from, length = end - from, blocks = [block]})
	return loads


## Whether a load is on the disk, with every piece in it as it should be.
func _is_load_whole(one: Dictionary, path: String) -> bool:
	if _size_on_disk(path) != int(one.length):
		return false
	var bytes: PackedByteArray = FileAccess.get_file_as_bytes(path)
	for block: String in one.blocks:
		var place: Array = _newest.blocks[block]
		var at: int = int(place[1]) - int(one.from)
		if _hash(_unpack(bytes.slice(at, at + int(place[2])), int(place[3]))).left(32) != block:
			return false
	return true


## Puts a file together beside the old one, and checks it as a whole.
func _assemble(file: String, had: Dictionary[String, Array]) -> bool:
	var wanted: Dictionary = _newest.files[file]
	var path: String = _desk("new").path_join(file)
	if _size_on_disk(path) == int(wanted.size) and _hash_file(path) == wanted.sha256:
		return true
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var target: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if target == null:
		return _fail("The disk did not take the new files.")
	var sources: Dictionary[String, FileAccess] = {}
	for block: String in wanted.blocks:
		var place: Array = had[block]
		if not sources.has(place[0]):
			sources[place[0]] = FileAccess.open(place[0], FileAccess.READ)
		var source: FileAccess = sources[place[0]]
		if source == null:
			return _fail("A file could not be read.")
		source.seek(place[1])
		var bytes: PackedByteArray = source.get_buffer(place[2])
		if place.size() == 4:
			bytes = _unpack(bytes, place[3])
		if not bytes.is_empty() and not target.store_buffer(bytes):
			return _fail("The disk did not take the new files.")
	target.close()
	if _hash_file(path) != wanted.sha256:
		DirAccess.remove_absolute(path)
		return _fail("\"%s\" did not come out right. Please try again." % file.get_file())
	return true


## Puts the finished files into their places. Also picks up what was broken off, so it may be called any
## time: a file that is no longer among the new ones has its place already.
func _finish_swap() -> bool:
	_sweep()
	var plan: Variant = JSON.parse_string(FileAccess.get_file_as_string(_desk("swap.json"))) if FileAccess.file_exists(_desk("swap.json")) else null
	if plan is not Dictionary:
		return true
	if is_open():
		return _fail("The game is still open.")
	_swapped.clear()
	var old: String = _desk("old_%d" % Time.get_ticks_usec())
	for file: String in (plan.files as Array) + (plan.gone as Array):
		if not _is_safe(file):
			continue
		var path: String = root.path_join(file)
		var fresh: String = _desk("new").path_join(file)
		var goes: bool = file in plan.gone
		if not goes and not FileAccess.file_exists(fresh):
			continue
		if FileAccess.file_exists(path):
			# Even a program that runs may be moved aside, though not removed: this launcher, for one.
			DirAccess.make_dir_recursive_absolute(old.path_join(file).get_base_dir())
			if DirAccess.rename_absolute(path, old.path_join(file)) != OK:
				return _fail("\"%s\" is in use. Close the game and try again." % file.get_file())
		if not goes:
			DirAccess.make_dir_recursive_absolute(path.get_base_dir())
			if DirAccess.rename_absolute(fresh, path) != OK:
				DirAccess.rename_absolute(old.path_join(file), path)
				return _fail("\"%s\" could not be put in its place." % file.get_file())
			_swapped.append(file)
	if FileAccess.file_exists(_desk("new.json")):
		DirAccess.remove_absolute(_desk(INSTALLED))
		if DirAccess.rename_absolute(_desk("new.json"), _desk(INSTALLED)) != OK:
			return _fail("The disk did not take the new files.")
	DirAccess.remove_absolute(_desk("swap.json"))
	_here = _read_manifest(FileAccess.get_file_as_bytes(_desk(INSTALLED)))
	for part: String in DirAccess.get_files_at(_desk("")):
		if part.ends_with(".part"):
			DirAccess.remove_absolute(_desk(part))
	_remove_folder(_desk("new"))
	_sweep()
	return true


## Old files that were still in use when they were replaced.
func _sweep() -> void:
	for folder: String in DirAccess.get_directories_at(_desk("")) if DirAccess.dir_exists_absolute(_desk("")) else PackedStringArray():
		if folder.begins_with("old_"):
			_remove_folder(_desk(folder))


static func _remove_folder(path: String) -> void:
	if not DirAccess.dir_exists_absolute(path):
		return
	for folder: String in DirAccess.get_directories_at(path):
		_remove_folder(path.path_join(folder))
	for file: String in DirAccess.get_files_at(path):
		DirAccess.remove_absolute(path.path_join(file))
	DirAccess.remove_absolute(path)


# ---- Small things

func _desk(file: String) -> String:
	return root.path_join(DESK).path_join(file).trim_suffix("/")


func _fail(why: String) -> bool:
	_trouble = why
	return false


## Only one launcher at a time may change files. A file that is held open cannot be removed; one left
## behind by a launcher that is gone can.
func _take_lock() -> bool:
	DirAccess.make_dir_recursive_absolute(_desk(""))
	if FileAccess.file_exists(_desk("lock")) and DirAccess.remove_absolute(_desk("lock")) != OK:
		return false
	_lock = FileAccess.open(_desk("lock"), FileAccess.WRITE)
	return _lock != null or not _can_write()


func _let_go() -> void:
	_lock = null
	DirAccess.remove_absolute(_desk("lock"))


func _can_write() -> bool:
	DirAccess.make_dir_recursive_absolute(_desk(""))
	var path: String = _desk("try_%d" % OS.get_process_id())
	var works: bool = _write(path, PackedByteArray([1]))
	DirAccess.remove_absolute(path)
	return works


static func _write(path: String, bytes: PackedByteArray) -> bool:
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	return file != null and file.store_buffer(bytes)


static func _size_on_disk(path: String) -> int:
	return FileAccess.get_size(path) if FileAccess.file_exists(path) else -1


static func _unpack(bytes: PackedByteArray, size: int) -> PackedByteArray:
	return bytes.decompress(size, FileAccess.COMPRESSION_DEFLATE) if size > 0 else PackedByteArray()


static func _hash(bytes: PackedByteArray) -> String:
	var context: HashingContext = HashingContext.new()
	context.start(HashingContext.HASH_SHA256)
	if not bytes.is_empty():
		context.update(bytes)
	return context.finish().hex_encode()


static func _hash_file(path: String) -> String:
	return FileAccess.get_sha256(path)

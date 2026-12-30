extends RefCounted
## Everything the launcher does with Git. All of it blocks, so it is called on a thread.
## It only ever moves forward: no reset, no stash, no force. Whoever has edited something keeps it.

enum State {
	CHECKING,   ## Nothing is known yet.
	CURRENT,    ## The same as on GitHub.
	BEHIND,     ## GitHub has newer work, and it can be fetched.
	COLLIDING,  ## Newer work changes files that were edited here.
	AHEAD,      ## Commits made here are not on GitHub yet.
	SPLIT,      ## Both sides have commits the other one lacks.
	BRANCH,     ## Another branch than main.
	OFFLINE,    ## GitHub cannot be reached.
	REFUSED,    ## GitHub does not accept the sign-in.
	NO_GIT,     ## Git, or its extension for large files, is missing.
	BUSY,       ## The game or the editor is open.
	FAILED,     ## An update did not work.
	# Only of the public launcher, see builds.gd
	MISSING,    ## The game is not here yet.
	BROKEN,     ## Files of it are missing.
	LOCKED,     ## Another launcher is updating.
}

enum Step { DOWNLOADING, PLACING, PREPARING, CHECKING_FILES }

const Notes: GDScript = preload("res://notes.gd")

const MAIN: String = "main"
const NEWEST: String = "origin/main"
## Git gives up on a connection that carries less than this for this long.
const PATIENCE: PackedStringArray = ["-c", "http.lowSpeedLimit=500", "-c", "http.lowSpeedTime=20"]
const REFUSALS: Array[String] = [
	"authentication failed", "invalid username", "could not read username", "repository not found",
	"error: 401", "error: 403", "terminal prompts disabled",
]

## The folder of the game.
var root: String
## The Godot that prepares and starts the game: the one this runs in.
var godot: String = OS.get_executable_path()
## Tells how an update goes: step, bytes so far, bytes in all. Called on the thread.
var progressed: Callable = func(_step: Step, _done: int, _all: int) -> void: pass


func _init(folder: String) -> void:
	root = folder.replace("\\", "/").trim_suffix("/")
	# There is no console to answer in. Git Credential Manager still opens its window.
	OS.set_environment("GIT_TERMINAL_PROMPT", "0")


## What is here and what is on GitHub. Keys: state, build, newest, version, newest_version, behind, ahead, files, branch.
func look(ask_github: bool = true) -> Dictionary:
	var found: Dictionary = {
		state = State.CURRENT, build = 0, newest = 0, version = "", newest_version = "", behind = 0, ahead = 0, files = PackedStringArray(), branch = "",
	}
	if _git(["--version"]).code != 0 or _git(["lfs", "version"]).code != 0:
		found.state = State.NO_GIT
		return found
	var trouble: State = State.CURRENT
	if ask_github:
		trouble = _fetch()
	found.branch = _line(["rev-parse", "--abbrev-ref", "HEAD"])
	found.build = _count("HEAD")
	found.newest = _count(NEWEST)
	found.version = version_of("HEAD")
	found.newest_version = version_of(NEWEST)
	found.behind = _count("HEAD.." + NEWEST)
	found.ahead = _count(NEWEST + "..HEAD")
	if trouble != State.CURRENT:
		found.state = trouble
	elif found.branch != MAIN:
		found.state = State.BRANCH
	elif found.behind > 0 and found.ahead > 0:
		found.state = State.SPLIT
	elif found.behind > 0:
		found.files = collisions()
		found.state = State.BEHIND if found.files.is_empty() else State.COLLIDING
	elif found.ahead > 0:
		found.state = State.AHEAD
	return found


## Files edited here that the newest version changes as well.
func collisions() -> PackedStringArray:
	var mine: PackedStringArray = _lines(["diff", "--name-only", "HEAD"])
	mine.append_array(_lines(["ls-files", "--others", "--exclude-standard"]))
	var both: PackedStringArray = []
	for file: String in _lines(["diff", "--name-only", "HEAD", NEWEST]):
		if mine.has(file):
			both.append(file)
	return both


## Brings the newest version here. Keys: state, trouble (what Git said), launcher_changed.
func update() -> Dictionary:
	var result: Dictionary = {state = State.FAILED, trouble = "", launcher_changed = false}
	var before: Dictionary = look()
	if before.state != State.BEHIND:
		result.state = before.state
		return result
	if is_open():
		result.state = State.BUSY
		return result
	var old: String = head()
	# Large files first. If this breaks off, nothing here has changed yet.
	var fetched: Dictionary = _fetch_large()
	if fetched.code != 0:
		result.trouble = fetched.out
		return result
	progressed.call(Step.PLACING, 0, 0)
	var merged: Dictionary = _git(["merge", "--ff-only", "--quiet", NEWEST], true)
	if merged.code != 0:
		result.trouble = merged.out
		return result
	result.launcher_changed = not _lines(["diff", "--name-only", old, "HEAD", "--", "launcher"]).is_empty()
	if not prepare():
		result.trouble = "Godot could not prepare the new files."
		return result
	result.state = State.CURRENT
	return result


func head() -> String:
	return _line(["rev-parse", "HEAD"])


## Whether Godot has imported this very version already. dev/play.ps1 uses the same note.
func is_prepared() -> bool:
	return FileAccess.file_exists(_stamp()) and FileAccess.get_file_as_string(_stamp()).strip_edges() == head()


## Lets Godot import what is new. Takes minutes on a fresh copy, seconds later on.
func prepare() -> bool:
	if is_prepared():
		return true
	progressed.call(Step.PREPARING, 0, 0)
	if not _import():
		return false
	DirAccess.make_dir_recursive_absolute(_stamp().get_base_dir())
	var note: FileAccess = FileAccess.open(_stamp(), FileAccess.WRITE)
	if note == null:
		return false
	note.store_string(head())
	return true


## Whether the game or its editor is running: files must not change under them.
func is_open() -> bool:
	var output: Array = []
	OS.execute("powershell", ["-NoProfile", "-Command",
			"Get-CimInstance Win32_Process | Where-Object { $_.Name -like 'Godot*' } | ForEach-Object { $_.CommandLine }"], output)
	return is_open_in("" if output.is_empty() else str(output[0]))


## The same, for a list of command lines. The launcher itself, one folder deeper, does not count.
func is_open_in(command_lines: String) -> bool:
	var place: String = root.to_lower()
	for line: String in command_lines.to_lower().replace("\\", "/").split("\n"):
		var at: int = line.find(place)
		while at >= 0:
			var rest: String = line.substr(at + place.length()).strip_edges().trim_prefix("/")
			var asked_by_launcher: bool = line.left(at).strip_edges().trim_suffix("\"").strip_edges().ends_with("--root")
			if (rest.is_empty() or rest[0] in ["\"", " ", "-", "'"]) and not asked_by_launcher:
				return true
			at = line.find(place, at + 1)
	return false


## Every change ever made, newest first, as notes.gd wants to read them.
func history() -> String:
	var ask: PackedStringArray = ["log", "--topo-order", "--format=%x1e%H%x1f%P%x1f%an%x1f%at%x1f%s%x1f%b%x1f%D", "HEAD"]
	if _git(["rev-parse", "--verify", "--quiet", NEWEST]).code == 0:
		ask.append(NEWEST)
	return _git(ask).out


func notes() -> Array[Dictionary]:
	return Notes.read(history())


func incoming() -> PackedStringArray:
	return between("HEAD", NEWEST)


func since(last: String) -> PackedStringArray:
	return between(last, "HEAD")


func start(editor: bool) -> bool:
	var arguments: PackedStringArray = ["--path", root]
	if editor:
		arguments.append("--editor")
	return OS.create_process(godot, arguments) != -1


## How a point is called: "1.1.0", or "1.1.0 + 4" with four changes since that release.
func version_of(point: String) -> String:
	var parts: PackedStringArray = _line(["describe", "--tags", "--long", "--match", "v[0-9]*", point]).rsplit("-", true, 2)
	return Notes.version_name(parts[0].trim_prefix("v"), parts[1].to_int()) if parts.size() == 3 else "build %d" % _count(point)


## The ids of the changes between two points.
func between(from: String, to: String) -> PackedStringArray:
	return _lines(["rev-list", from + ".." + to])


func _import() -> bool:
	return OS.execute(godot, ["--headless", "--path", root, "--import"]) == 0


func _stamp() -> String:
	return root.path_join(".godot/imported_version")


func _fetch() -> State:
	_git(["lfs", "install", "--local"])
	# GitHub refuses larger uploads that are sent in pieces.
	_git(["config", "--local", "http.postBuffer", "157286400"])
	var asked: Dictionary = _git(PATIENCE + PackedStringArray(["fetch", "--quiet", "origin", MAIN]), true)
	if asked.code == 0:
		return State.CURRENT
	var words: String = str(asked.out).to_lower()
	for refusal: String in REFUSALS:
		if words.contains(refusal):
			return State.REFUSED
	return State.OFFLINE


func _fetch_large() -> Dictionary:
	var missing: Dictionary[String, int] = _missing()
	var all: int = 0
	for size: int in missing.values():
		all += size
	progressed.call(Step.DOWNLOADING, 0, all)
	if missing.is_empty():
		return {code = 0, out = ""}
	# Git LFS writes into this file how far each download is; another thread reads along.
	var diary: String = OS.get_user_data_dir().path_join("download.txt")
	DirAccess.remove_absolute(diary)
	OS.set_environment("GIT_LFS_PROGRESS", diary)
	var running: Array[bool] = [true]
	var reader: Thread = Thread.new()
	reader.start(func() -> void:
		while running[0]:
			OS.delay_msec(250)
			if FileAccess.file_exists(diary):
				progressed.call(Step.DOWNLOADING, mini(downloaded(FileAccess.get_file_as_string(diary)), all), all))
	var fetched: Dictionary = _git(["lfs", "fetch", "origin", NEWEST], true)
	running[0] = false
	reader.wait_to_finish()
	OS.unset_environment("GIT_LFS_PROGRESS")
	return fetched


## Bytes so far, from lines such as "download 3/10 4096/81920 props/cat.res".
static func downloaded(diary: String) -> int:
	var far: Dictionary[String, int] = {}
	for line: String in diary.split("\n", false):
		var parts: PackedStringArray = line.split(" ", false, 3)
		if parts.size() == 4 and parts[0] == "download":
			far[parts[3]] = parts[2].get_slice("/", 0).to_int()
	var sum: int = 0
	for bytes: int in far.values():
		sum += bytes
	return sum


## Large files of the newest version that are not on this computer, with their sizes.
func _missing() -> Dictionary[String, int]:
	var missing: Dictionary[String, int] = {}
	var listed: Variant = JSON.parse_string(_git(["lfs", "ls-files", "--json", NEWEST]).out)
	if listed is Dictionary and (listed as Dictionary).get("files") is Array:
		for file: Dictionary in listed.files:
			if not file.get("downloaded", false):
				missing[str(file.oid)] = int(file.size)
	return missing


func _count(what: String) -> int:
	return _line(["rev-list", "--count", what]).to_int()


func _line(arguments: PackedStringArray) -> String:
	return str(_git(arguments).out).strip_edges()


func _lines(arguments: PackedStringArray) -> PackedStringArray:
	var lines: PackedStringArray = []
	for line: String in str(_git(arguments).out).split("\n", false):
		lines.append(line.strip_edges().trim_prefix("\"").trim_suffix("\""))
	return lines


func _git(arguments: PackedStringArray, with_errors: bool = false) -> Dictionary:
	var output: Array = []
	var before: PackedStringArray = ["-C", root, "-c", "core.quotepath=off"]
	var code: int = OS.execute("git", before + arguments, output, with_errors)
	return {code = code, out = "" if output.is_empty() else str(output[0])}

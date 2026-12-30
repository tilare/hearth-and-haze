extends RefCounted
## Patch notes, read from the history of the project. The history is the archive.
## A change is a title and "- " lines saying what is different in the game, sorted under the
## headings "Added:", "Changed:", "Fixed:" and "Removed:". Lines without one count as changed.
## The line "Kind: technical" folds it away under "Behind the scenes".

## Changes from before that rule.
const TECHNICAL: Array[String] = [
	"629968bc927b7b346df540715caef8c0be3b0257", "e2e807c", "88ee8c9",
]
## In the order they are shown.
const KINDS: Array[String] = ["added", "changed", "fixed", "removed"]
## The same for changes from before the headings: one letter per line.
const SORTED: Dictionary[String, String] = {
	"f651a16": "aacacfff", "f8f50d5": "aa", "d8a3228": "f", "b4a000a": "aaaaa",
}
const MONTHS: Array[String] = [
	"January", "February", "March", "April", "May", "June",
	"July", "August", "September", "October", "November", "December",
]


## Entries, newest first: id, title, sections (kind to lines), who, when, build, version, technical.
static func read(history: String) -> Array[Dictionary]:
	var entries: Array[Dictionary] = []
	var records: PackedStringArray = history.split("\u001e", false)
	for index: int in records.size():
		var parts: PackedStringArray = records[index].split("\u001f")
		if parts.size() < 6:
			continue
		# Two parents: Git joined two lines of work. Nobody wrote that.
		if parts[1].strip_edges().contains(" "):
			continue
		var body: Dictionary = _read_body(parts[5])
		entries.append({
			id = parts[0].strip_edges(), title = parts[4], sections = _sort(parts[0].strip_edges(), body), who = parts[2],
			when = parts[3].to_int(), build = records.size() - index,
			technical = body.technical or _is_old(parts[0].strip_edges()), tag = _tag(parts[6] if parts.size() > 6 else ""),
		})
	# Counted from the oldest on: a release has its number, what comes after it that number and more.
	var last: String = ""
	var after: int = 0
	for index: int in range(entries.size() - 1, -1, -1):
		after = 0 if entries[index].tag else after + 1
		last = entries[index].tag if entries[index].tag else last
		entries[index].version = version_name(last, after)
	return entries


## An entry of the public launcher, out of what dev/blocks.py wrote into a manifest.
static func of_version(note: Dictionary) -> Dictionary:
	var body: Dictionary = _read_body(str(note.get("body", "")))
	var version: String = str(note.get("version", ""))
	return {id = version, title = str(note.get("title", "")), sections = _sort(version, body), who = "",
			when = int(note.get("when", 0)), build = 0, version = version, technical = false}


static func version_name(version: String, after: int) -> String:
	if version.is_empty():
		return "early days"
	return version if after == 0 else "%s + %d" % [version, after]


## The release a change is, out of what Git writes: "HEAD -> main, tag: v1.1.0".
static func _tag(names: String) -> String:
	for name: String in names.split(",", false):
		if name.strip_edges().begins_with("tag: v"):
			return name.strip_edges().trim_prefix("tag: v")
	return ""


static func date(when: int) -> String:
	var bias: int = Time.get_time_zone_from_system().bias
	var day: Dictionary = Time.get_datetime_dict_from_unix_time(when + bias * 60)
	return "%d %s %d" % [day.day, MONTHS[day.month - 1], day.year]


static func _is_old(id: String) -> bool:
	for old: String in TECHNICAL:
		if id.begins_with(old):
			return true
	return false


static func _sort(id: String, body: Dictionary) -> Dictionary[String, PackedStringArray]:
	var sections: Dictionary[String, PackedStringArray] = {}
	var letters: String = ""
	for old: String in SORTED:
		if id.begins_with(old):
			letters = SORTED[old]
	for kind: String in KINDS:
		var lines: PackedStringArray = []
		for index: int in body.lines.size():
			var is_here: bool = body.kinds[index] == kind
			if index < letters.length():
				is_here = kind.begins_with(letters[index])
			if is_here:
				lines.append(body.lines[index])
		if not lines.is_empty():
			sections[kind] = lines
	return sections


static func _read_body(body: String) -> Dictionary:
	var lines: PackedStringArray = []
	var kinds: PackedStringArray = []
	var kind: String = "changed"
	var technical: bool = false
	var fresh: bool = true
	for raw: String in body.split("\n"):
		var line: String = raw.strip_edges()
		var small: String = line.to_lower()
		if small == "kind: technical":
			technical = true
		elif small.trim_suffix(":") in KINDS and small.ends_with(":"):
			kind = small.trim_suffix(":")
			fresh = true
		elif line.is_empty():
			fresh = true
		elif small.begins_with("co-authored-by:") or small.begins_with("signed-off-by:"):
			continue
		elif line.begins_with("- ") or line.begins_with("* "):
			lines.append(line.substr(2).strip_edges())
			kinds.append(kind)
			fresh = false
		elif fresh or lines.is_empty():
			lines.append(line)
			kinds.append(kind)
			fresh = false
		else:
			# A long line that was wrapped.
			lines[-1] += " " + line
	return {lines = lines, kinds = kinds, technical = technical}

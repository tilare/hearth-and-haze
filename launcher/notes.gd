extends RefCounted
## Patch notes, read from the history of the project. The history is the archive.
## A change is a title and "- " lines saying what is different in the game.
## The line "Kind: technical" folds it away under "Behind the scenes".

## Changes from before that rule.
const TECHNICAL: Array[String] = [
	"629968bc927b7b346df540715caef8c0be3b0257", "e2e807c", "88ee8c9",
]
const MONTHS: Array[String] = [
	"January", "February", "March", "April", "May", "June",
	"July", "August", "September", "October", "November", "December",
]


## Entries, newest first: id, title, lines, who, when, build, technical.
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
			id = parts[0].strip_edges(), title = parts[4], lines = body.lines, who = parts[2],
			when = parts[3].to_int(), build = records.size() - index,
			technical = body.technical or _is_old(parts[0].strip_edges()),
		})
	return entries


static func date(when: int) -> String:
	var bias: int = Time.get_time_zone_from_system().bias
	var day: Dictionary = Time.get_datetime_dict_from_unix_time(when + bias * 60)
	return "%d %s %d" % [day.day, MONTHS[day.month - 1], day.year]


static func _is_old(id: String) -> bool:
	for old: String in TECHNICAL:
		if id.begins_with(old):
			return true
	return false


static func _read_body(body: String) -> Dictionary:
	var lines: PackedStringArray = []
	var technical: bool = false
	var fresh: bool = true
	for raw: String in body.split("\n"):
		var line: String = raw.strip_edges()
		var small: String = line.to_lower()
		if small == "kind: technical":
			technical = true
		elif line.is_empty():
			fresh = true
		elif small.begins_with("co-authored-by:") or small.begins_with("signed-off-by:"):
			continue
		elif line.begins_with("- ") or line.begins_with("* "):
			lines.append(line.substr(2).strip_edges())
			fresh = false
		elif fresh or lines.is_empty():
			lines.append(line)
			fresh = false
		else:
			# A long line that was wrapped.
			lines[-1] += " " + line
	return {lines = lines, technical = technical}

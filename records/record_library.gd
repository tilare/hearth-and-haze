class_name RecordLibrary
extends RefCounted
## Finds every record. There are two ways to add one, neither needing code:
## - Put an audio file in assets/audio/music. It gets a title from its file name
##   and the style "Unsorted".
## - Also make a RecordData in records/ for a proper title, style, color and remark.

const RECORDS_DIR: String = "res://records"
const MUSIC_DIR: String = "res://assets/audio/music"
const UNSORTED: String = "Unsorted"


## Every record, sorted by style and then title.
static func load_all() -> Array[RecordData]:
	var records: Array[RecordData] = []
	var used: Dictionary[String, bool] = {}
	for file: String in ResourceLoader.list_directory(RECORDS_DIR):
		if not file.ends_with(".tres"):
			continue
		var record: RecordData = load(RECORDS_DIR.path_join(file)) as RecordData
		if record and record.stream:
			records.append(record)
			used[record.stream.resource_path] = true
	for file: String in ResourceLoader.list_directory(MUSIC_DIR):
		var path: String = MUSIC_DIR.path_join(file)
		if file.ends_with("/") or used.has(path):
			continue
		var stream: AudioStream = load(path) as AudioStream
		if stream:
			records.append(_from_file(file, stream))
	records.sort_custom(func(a: RecordData, b: RecordData) -> bool:
		return a.title.naturalnocasecmp_to(b.title) < 0 if a.style == b.style else a.style < b.style)
	return records


static func _from_file(file: String, stream: AudioStream) -> RecordData:
	var record: RecordData = RecordData.new()
	record.title = file.get_basename().capitalize()
	record.style = UNSORTED
	record.remark = "Nobody remembers buying this one."
	# A steady color per title.
	record.label_color = Color.from_hsv(fposmod(file.hash() * 0.0001, 1.0), 0.5, 0.75)
	record.stream = stream
	return record

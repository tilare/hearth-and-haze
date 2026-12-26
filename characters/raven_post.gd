class_name RavenPost
## Everything the raven can bring: files in letters/data/ and trinkets/data/, in order.
## It alternates between the two. Once all are delivered, it pays in buttons.

const LETTERS_DIR: String = "res://letters/data"
const TRINKETS_DIR: String = "res://trinkets/data"
const BUTTON: TrinketData = preload("res://trinkets/button.tres")


static func letters() -> Array[LetterData]:
	var all: Array[LetterData] = []
	for file: String in ResourceLoader.list_directory(LETTERS_DIR):
		all.append(load(LETTERS_DIR.path_join(file)) as LetterData)
	all.sort_custom(func(a: LetterData, b: LetterData) -> bool: return a.order < b.order)
	return all


static func trinkets() -> Array[TrinketData]:
	var all: Array[TrinketData] = []
	for file: String in ResourceLoader.list_directory(TRINKETS_DIR):
		all.append(load(TRINKETS_DIR.path_join(file)) as TrinketData)
	all.sort_custom(func(a: TrinketData, b: TrinketData) -> bool: return a.order < b.order)
	return all


## What the raven brings after `given` earlier gifts.
static func next(given: int) -> Resource:
	var new_letters: Array[LetterData] = letters().filter(
			func(letter: LetterData) -> bool: return not Progress.has(letter.progress_id()))
	var new_trinkets: Array[TrinketData] = trinkets().filter(
			func(trinket: TrinketData) -> bool: return not Progress.has(trinket.progress_id()))
	var letter_turn: bool = given % 2 == 0 or new_trinkets.is_empty()
	if letter_turn and not new_letters.is_empty():
		return new_letters[0]
	if not new_trinkets.is_empty():
		return new_trinkets[0]
	return BUTTON


## Names a gift for the save file.
static func key_of(gift: Resource) -> String:
	return gift.resource_path if gift else ""


static func find(key: String) -> Resource:
	return load(key) if key.begins_with("res://") and ResourceLoader.exists(key) else null

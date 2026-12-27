class_name GrimoireChapter
extends RefCounted
## One spread of the Grimoire: pictures on the left, whatever is chosen among them on the right.
## The first spread, "Lately", collects from all others.

const LATELY: int = 0
const MOST_PICTURES: int = 9
## Title, and what the book thinks of it. "Lately" first, then in the order of CodexEntry.Chapter.
const TITLES: Array[Array] = [
	["Lately", "An honest account of The Wizard,\nwho was home at the time."],
	["Smoke", "The Wizard breathes out,\nand expects applause."],
	["Creatures", "Those who live here,\nand those who merely visit."],
	["Brews & Trips", "The Wizard conducts research.\nIt is always going well."],
	["The Sky", "Dots, and some that were not asking\nto be connected."],
	["The Water", "Everything that is wet,\nor came out of it."],
	["Curiosities", "Things that have a place here,\nand no explanation."],
	["Music", "In which a lute suffers for art.\nWhose art is not specified."],
]
const NOTHING_YET: String = "Nothing so far. The Wizard is warming up."

var number: int


func _init(new_number: int) -> void:
	number = new_number


static func count() -> int:
	return TITLES.size()


## The spread on which a picture has its place.
static func number_of(picture: CodexEntry) -> int:
	return picture.chapter + 1


func title() -> String:
	return str(TITLES[number][0])


func remark() -> String:
	return str(TITLES[number][1])


func pictures() -> Array[CodexEntry]:
	if number == LATELY:
		return Codex.latest(MOST_PICTURES)
	return Codex.pictures_of((number - 1) as CodexEntry.Chapter)


## How much of it has been found, or of everything.
func tally() -> String:
	var all: Array[CodexEntry] = Codex.pictures() if number == LATELY else pictures()
	var found: int = all.filter(Codex.is_found).size()
	if number == LATELY and found == 0:
		return NOTHING_YET
	return ("%d of %d in the whole book" if number == LATELY else "%d of %d") % [found, all.size()]


## Whether something on it has not been looked at.
func has_news() -> bool:
	return number != LATELY and pictures().any(Codex.is_new)

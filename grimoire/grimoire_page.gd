class_name GrimoirePage
extends RefCounted
## What is on one page, and the order of every page in the book.

enum Kind { CONTENTS, OBSERVATIONS, SECTION, ENTRIES, RESTING }

const ENTRIES_PER_PAGE: int = 2
const SECTION_TITLES: Array[String] = [
	"Smoke", "Visions", "Elixirs and Herbs", "Constellations", "Melodies", "Secrets",
]
const SECTION_NOTES: Array[String] = [
	"In which The Wizard breathes out, and expects applause.",
	"In which The Wizard sees things, and reports them as findings.",
	"In which The Wizard conducts research. The research is always going well.",
	"In which The Wizard connects dots that were not asking to be connected.",
	"In which a lute suffers for art. Whose art is not specified.",
	"In which I record what The Wizard believes nobody noticed.",
]
const RESTING_LINES: Array[String] = [
	"This page is resting.",
	"Intentionally left blank.\nUnintentionally left sticky.",
	"I was going to write something here,\nbut then the fire did that thing.",
	"A page for the reader's own thoughts.\nTake your time.",
]
## Each has a count, a label, and what the book thinks from each amount upward.
const TALLIES: Array[Array] = [
	["beer_finished", "Tankards emptied", {0: "I give it an hour.", 1: "It begins.",
			5: "The keg has stopped making eye contact.", 20: "I have started a second column."}],
	["joint_finished", "Joints concluded", {0: "The tray looks hopeful.",
			1: "For medicinal reasons, I am told.", 8: "The ash has its own weather now."}],
	["smoke:ring", "Rings blown", {0: "A bold omission, for a wizard.", 1: "Round, broadly.",
			15: "They are getting rounder. I will deny writing this."}],
	["record", "Records played", {0: "Silence is also a genre.", 1: "Taste is a journey.",
			12: "The horn has asked for a day off."}],
	["fire_out", "Fires snuffed", {0: "Kind.", 1: "The logs remember.",
			6: "This is no longer about temperature."}],
]

var kind: Kind
var section: CodexEntry.Section
var entries: Array[CodexEntry] = []


func _init(new_kind: Kind, new_section: CodexEntry.Section = CodexEntry.Section.SMOKE) -> void:
	kind = new_kind
	section = new_section


## Every page in order. Even ones are on the left, where each section starts.
static func build_all() -> Array[GrimoirePage]:
	var pages: Array[GrimoirePage] = [GrimoirePage.new(Kind.CONTENTS), GrimoirePage.new(Kind.OBSERVATIONS)]
	for index: int in SECTION_TITLES.size():
		var of: CodexEntry.Section = index as CodexEntry.Section
		pages.append(GrimoirePage.new(Kind.SECTION, of))
		var waiting: Array[CodexEntry] = Codex.in_section(of)
		while not waiting.is_empty():
			var page: GrimoirePage = GrimoirePage.new(Kind.ENTRIES, of)
			page.entries.assign(waiting.slice(0, ENTRIES_PER_PAGE))
			waiting = waiting.slice(ENTRIES_PER_PAGE)
			pages.append(page)
		if pages.size() % 2 == 1:
			pages.append(GrimoirePage.new(Kind.RESTING, of))
	return pages


func heading() -> String:
	match kind:
		Kind.CONTENTS:
			return "The Grimoire of\nIdle Wisdom"
		Kind.OBSERVATIONS:
			return "Observations"
		Kind.SECTION:
			return SECTION_TITLES[section]
	return ""


## Text of the pages that do not hold entries. Uses BBCode.
func body() -> String:
	match kind:
		Kind.CONTENTS:
			return _contents()
		Kind.OBSERVATIONS:
			return _observations()
		Kind.SECTION:
			return "[center][i]%s[/i]\n\n%s[/center]" % [SECTION_NOTES[section], _tally(section)]
		Kind.RESTING:
			return "[center][i]%s[/i][/center]" % RESTING_LINES[section % RESTING_LINES.size()]
	return ""


func _contents() -> String:
	var lines: PackedStringArray = ["[center][i]being an honest account of The Wizard,\nwho was home at the time[/i]\n"]
	for index: int in SECTION_TITLES.size():
		lines.append("%s   [i]%s[/i]" % [SECTION_TITLES[index], _tally(index as CodexEntry.Section)])
	return "\n".join(lines) + "[/center]"


func _tally(of: CodexEntry.Section) -> String:
	var all: Array[CodexEntry] = Codex.in_section(of)
	return "%d of %d" % [all.filter(Codex.is_found).size(), all.size()]


func _observations() -> String:
	var lines: PackedStringArray = ["[i]I keep count, so that The Wizard does not have to.[/i]\n"]
	for tally: Array in TALLIES:
		var amount: int = Progress.count(str(tally[0]))
		var opinions: Dictionary = tally[2]
		var opinion: String = ""
		for threshold: int in opinions:
			if amount >= threshold:
				opinion = opinions[threshold]
		lines.append("%s: %d\n[i]%s[/i]" % [tally[1], amount, opinion])
	lines.append("Time spent sitting: %s" % _duration(Codex.seated_seconds))
	return "\n".join(lines)


func _duration(seconds: float) -> String:
	var minutes: int = floori(seconds / 60.0)
	if minutes < 1:
		return "barely any"
	if minutes < 60:
		return "%d min" % minutes
	return "%d h %d min" % [floori(minutes / 60.0), minutes % 60]

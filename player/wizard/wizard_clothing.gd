class_name WizardClothing
extends Resource
## One choice in the wardrobe. All of them are there from the start. The files in
## player/wizard/clothes/ are written by dev/clothes60.py; save one there and it hangs in
## the wardrobe. The first of each slot, by order, is what the wizard starts with.

## The robe comes with sleeves and with what is worn below it: stockings or trousers.
enum Slot { ROBE, COLOR, TRIM, HAT, TRINKET, PANTS, BOOTS }

## The bathing suit of the hot tub. It takes the place of the robe, and does not hang in the wardrobe.
const SWIMWEAR: String = "res://player/wizard/swimwear.tres"
const SWIM_ID: String = "swimwear"
const SWIM_PART: StringName = &"Swim"
const SAVE_KEY: String = "clothes"
const SWIMWEAR_KEY: String = "swimwear"
const DIR: String = "res://player/wizard/clothes"

@export var id: StringName
@export var slot: Slot
@export var order: int = 0
@export var title: String
@export_multiline var text: String
## Which mesh of WizardFigure is shown, for robe, trinket and boots.
@export var part: StringName
## Colors by the names in WizardFigure.DYES.
@export var dyes: Dictionary[StringName, Color] = {}

static var _all: Array[WizardClothing] = []


static func all() -> Array[WizardClothing]:
	if _all.is_empty():
		for file: String in ResourceLoader.list_directory(DIR):
			_all.append(load(DIR.path_join(file)) as WizardClothing)
		_all.sort_custom(func(a: WizardClothing, b: WizardClothing) -> bool: return a.order < b.order)
	return _all


static func of_slot(which: int) -> Array[WizardClothing]:
	return all().filter(func(each: WizardClothing) -> bool: return each.slot == which)


## One of each slot, out of slots and ids as they are saved. Whatever is unknown becomes
## what the wizard started with.
static func worn_from(kept: Dictionary) -> Array[WizardClothing]:
	var worn: Array[WizardClothing] = []
	for which: int in Slot.size():
		var there: Array[WizardClothing] = of_slot(which)
		var found: WizardClothing = there[0]
		for each: WizardClothing in there:
			if String(each.id) == str(kept.get(which, "")):
				found = each
		worn.append(found)
	if str(kept.get(int(Slot.ROBE), "")) == SWIM_ID:
		worn[Slot.ROBE] = load(SWIMWEAR) as WizardClothing
	return worn


static func kept_from(worn: Array[WizardClothing]) -> Dictionary:
	var kept: Dictionary = {}
	for each: WizardClothing in worn:
		kept[int(each.slot)] = String(each.id)
	return kept

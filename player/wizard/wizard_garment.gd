class_name WizardGarment
extends Resource
## One thing to choose in the wardrobe. Save it in player/wizard/garments/ and it hangs
## there, or shows as a riddle until `found_by` is in Progress. The first of each slot,
## by `order`, is what the wizard wears in the beginning.

enum Slot { ROBE, ROBE_BORDER, HAT, HAT_BAND, STOCKINGS, BOOTS }

const DIR: String = "res://player/wizard/garments"

@export var id: StringName
@export var slot: Slot = Slot.ROBE
@export var order: int = 0
@export var title: String
@export_multiline var text: String
## A discovery kept by Progress: a catch, a parcel or an entry of the Grimoire.
@export var found_by: String
@export_multiline var riddle: String
@export_group("Looks")
@export var color: Color
## What lies in the folds, or the soles of boots.
@export var shade: Color
## Behind the embroidery of a robe or hat, or the stripes of stockings.
@export var band: Color
@export var lining: Color
## Cord of a robe, stars of a hat.
@export var metal: Color
## Only for embroidery.
@export var thread: Color
@export var pattern: WizardOutfit.Pattern = WizardOutfit.Pattern.PLAIN
@export var striped: bool = false

static var _all: Array[WizardGarment] = []


static func all() -> Array[WizardGarment]:
	if _all.is_empty():
		for file: String in ResourceLoader.list_directory(DIR):
			_all.append(load(DIR.path_join(file)) as WizardGarment)
		_all.sort_custom(func(a: WizardGarment, b: WizardGarment) -> bool: return a.order < b.order)
	return _all


static func of_slot(wanted: Slot) -> Array[WizardGarment]:
	return all().filter(func(garment: WizardGarment) -> bool: return garment.slot == wanted)


## What is worn, one of each slot, from a dictionary of slot to id. Anything unknown becomes the first.
static func worn_from(kept: Dictionary) -> Array[WizardGarment]:
	var worn: Array[WizardGarment] = []
	for wanted: int in Slot.size():
		var choices: Array[WizardGarment] = of_slot(wanted as Slot)
		var found: int = choices.find_custom(func(choice: WizardGarment) -> bool:
			return choice.id == StringName(str(kept.get(wanted, ""))))
		worn.append(choices[maxi(found, 0)])
	return worn


static func outfit_of(worn: Array[WizardGarment]) -> WizardOutfit:
	var outfit: WizardOutfit = WizardClothes.FIRST_OUTFIT.duplicate() as WizardOutfit
	for each: WizardGarment in worn:
		each.put_on(outfit)
	return outfit


func is_found() -> bool:
	return found_by.is_empty() or Progress.has(found_by)


## Found, but never looked at.
func is_new() -> bool:
	return not found_by.is_empty() and is_found() and not Progress.has(seen_id())


func seen_id() -> String:
	return "garment/%s" % id


func put_on(outfit: WizardOutfit) -> void:
	match slot:
		Slot.ROBE:
			outfit.robe = color
			outfit.robe_folds = shade
			outfit.robe_band = band
			outfit.lining = lining
			outfit.cord = metal
		Slot.ROBE_BORDER:
			outfit.robe_thread = thread
			outfit.robe_pattern = pattern
		Slot.HAT:
			outfit.hat = color
			outfit.hat_folds = shade
			outfit.hat_band = band
			outfit.gold = metal
		Slot.HAT_BAND:
			outfit.hat_thread = thread
			outfit.hat_pattern = pattern
		Slot.STOCKINGS:
			outfit.stockings = color
			outfit.stripes = band
			outfit.striped = striped
		Slot.BOOTS:
			outfit.boots = color
			outfit.soles = shade

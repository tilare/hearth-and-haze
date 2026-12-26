class_name WizardOutfit
extends Resource
## What the wizard wears: every color and pattern of the model. The wardrobe puts one
## together out of WizardClothing and hands it to WizardClothes.

## The numbers are those of the shader, whose fourth pattern is the stripes.
enum Pattern { PLAIN, MOONS, VINE, WAVES, MUSHROOMS = 5, FISH, FEATHERS }

@export var title: String
@export_group("Robe")
@export var robe: Color = Color("5b2a78")
@export var robe_folds: Color = Color("2b1140")
@export var lining: Color = Color("2f1546")
@export var robe_band: Color = Color("3a1650")
@export var robe_thread: Color = Color("e0a13c")
@export var robe_pattern: Pattern = Pattern.VINE
@export var cord: Color = Color("e8b04a")
@export_group("Hat")
@export var hat: Color = Color("5b2a78")
@export var hat_folds: Color = Color("2b1140")
@export var hat_band: Color = Color("3a1650")
@export var hat_thread: Color = Color("e0a13c")
@export var hat_pattern: Pattern = Pattern.MOONS
## The stars on the hat, and the cords along its band.
@export var gold: Color = Color("d99a34")
@export_group("Legs")
@export var stockings: Color = Color("3a2b4d")
@export var stripes: Color = Color("c97b2f")
@export var striped: bool = true
@export var boots: Color = Color("6e3f24")
@export var soles: Color = Color("3c2012")
@export_group("Wizard")
@export var beard: Color = Color("e6e0d8")
@export var skin: Color = Color("cf8f63")
@export var eyes: Color = Color("dc7814")

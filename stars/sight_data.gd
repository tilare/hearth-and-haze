class_name SightData
extends Resource
## Something worth a remark when the telescope rests on it. Save it in stars/sights/.

@export var id: StringName
@export_multiline var text: String
## In world space. For something on the moon, x and y on its face: 0 the middle, 1 the edge.
@export var place: Vector3
@export var is_moon: bool = false
## The same for the sun. 1 is its rim. What lies on its face can only be seen through the dark glass.
@export var is_sun: bool = false
## How close to the middle of the view it must be, in degrees. Smaller sights win.
@export var reach: float = 3.0
## States from codex.gd that must hold. Of two equal sights, the one that needs more wins.
@export var needs: Array[StringName] = []

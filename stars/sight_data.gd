class_name SightData
extends Resource
## Something worth a remark when the telescope rests on it. Save it in stars/sights/.

@export var id: StringName
@export_multiline var text: String
## In world space. Ignored if it follows the moon.
@export var place: Vector3
@export var is_moon: bool = false
## How close to the middle of the view it must be, in degrees. Smaller sights win.
@export var reach: float = 3.0
## States from codex.gd that must hold. Of two equal sights, the one that needs more wins.
@export var needs: Array[StringName] = []

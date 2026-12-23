class_name TeaData
extends Resource
## One kind of tea. Save it in tea/leaves/ and give it a tin in the kitchen.
## What its mood does beyond the color of the view is up to TeaMood and to whoever
## asks for the state tea:<id>.

@export var id: StringName
@export var title: String
## Said when the leaf goes into the kettle.
@export_multiline var remark: String
## Said at the bottom of the cup.
@export_multiline var finished: String
@export var order: int = 0
## Color of the tea and of its steam.
@export var liquid: Color = Color(0.6, 0.35, 0.12)
@export var steam: Color = Color(0.9, 0.9, 0.95)
@export_group("Mood")
## Tints the edges of the view.
@export var tint: Color = Color(1.0, 0.8, 0.5)
## Small lights that drift around the drinker.
@export_range(0.0, 1.0) var motes: float = 0.0
## Quicker feet, and sparks under them.
@export_range(0.0, 1.0) var vigor: float = 0.0


## The codex state while it lasts, and the moment the cup is finished.
func state() -> StringName:
	return StringName("tea:%s" % id)

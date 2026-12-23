class_name SmokeShapeData
extends Resource
## One smoke trick. Add a new one here and in smoke_library.tres.

@export var id: StringName
@export var title: String
@export var scene: PackedScene
@export var unlocked_at_start: bool = false
## Cryptic clue, read from the self-turning book until discovered.
@export_multiline var riddle: String
@export_multiline var unlock_remark: String
@export var lifetime: float = 11.0
## Size at the shortest and longest draw.
@export var sizes: Vector2 = Vector2(0.5, 1.3)
## Launch speed at the shortest and longest draw, in m/s.
@export var speeds: Vector2 = Vector2(1.9, 1.1)


func progress_id() -> String:
	return "smoke/%s" % id

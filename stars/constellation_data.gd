class_name ConstellationData
extends Resource
## A figure hidden among the stars. Save it in stars/constellations/ and it appears
## in the sky. It is found once exactly its stars are joined, in whatever order.
##
## Places are in degrees around the point the sky turns about: x to the right and y up,
## as seen at the darkest hour of the night.

@export var id: StringName
@export var title: String
## Shown in the eyepiece when it is found.
@export_multiline var remark: String
@export var stars: PackedVector2Array
@export var sizes: PackedFloat32Array
## Pairs of stars, for the lines that remain.
@export var links: PackedInt32Array
## A red star that glows up now and then, or -1.
@export var warm_star: int = -1
## Faint strokes that show what it is supposed to be.
@export var strokes: Array[PackedVector2Array] = []


func progress_id() -> String:
	return "sky/%s" % id


func moment() -> StringName:
	return StringName("constellation:%s" % id)

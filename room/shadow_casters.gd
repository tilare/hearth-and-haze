class_name ShadowCasters
extends Node
## Decides once, at the start, what throws shadows, and for which lamp. Shadows cost more than anything
## else in the room, and most of it went into things whose shadow nobody can see: a bud on a tray, a
## book on a shelf, a chess piece in the light of a sun that never reaches it.
## New props need nothing: it goes by their size and by whether they can move.

## Layers that only lamps look at. Every camera that sees layer 1 also sees these.
const LARGE_LAYER: int = 1 << 10
const STILL_LAYER: int = 1 << 11
## What stands in the small house. Only its own lamp looks at it, and everything there is small.
const HOUSE_LAYER: int = 1 << 12
const ROOM_LAYER: int = 1
const ROOF_LAYER: int = 1 << 2
## Longest side in meters. Smaller things throw no shadow at all.
const SMALL: float = 0.20
## Sheets this thin lie or hang on something and hide their own shadow: floor, rugs, trays, pictures.
## Bars, such as those of the windows, are thin both ways and do not count as sheets.
const FLAT: float = 0.075
const SHEET: float = 0.25
## From here on a thing counts for the sun and the sky as well.
const LARGE: float = 0.55

## Sun, moon and lightning: they come in from outside and need only what is large.
@export var skylights: Array[Light3D] = []
## Lights that never move. Their shadows are kept from frame to frame as long as nothing that
## counts for them moves either.
@export var still_lights: Array[Light3D] = []


func _ready() -> void:
	for light: Light3D in skylights:
		light.shadow_caster_mask = LARGE_LAYER | ROOF_LAYER
	for light: Light3D in still_lights:
		light.shadow_caster_mask = STILL_LAYER
	for node: Node in get_parent().find_children("*", "GeometryInstance3D", true, false):
		_sort(node as GeometryInstance3D)


func _sort(thing: GeometryInstance3D) -> void:
	if thing.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF or thing.layers & HOUSE_LAYER:
		return
	var sides: Vector3 = thing.get_aabb().size * thing.global_basis.get_scale()
	var size: float = maxf(maxf(sides.x, sides.y), sides.z)
	var thickness: float = minf(minf(sides.x, sides.y), sides.z)
	var width: float = sides.x + sides.y + sides.z - size - thickness
	if size < SMALL or (thickness < FLAT and width > SHEET):
		thing.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	elif size >= LARGE and thing.layers == ROOM_LAYER:
		thing.layers |= LARGE_LAYER
		if not _can_move(thing):
			thing.layers |= STILL_LAYER


func _can_move(thing: Node) -> bool:
	var node: Node = thing
	while node != get_parent():
		if node is Sway or node is SlowTurn or node is FloatingCandle or node is HeldItem or node is Cat \
				or node is Raven or node is Player:
			return true
		node = node.get_parent()
	return false

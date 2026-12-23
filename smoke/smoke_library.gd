class_name SmokeLibrary
extends Resource
## Every smoke shape, in mouse wheel order.

@export var shapes: Array[SmokeShapeData] = []


func find(id: StringName) -> SmokeShapeData:
	for shape: SmokeShapeData in shapes:
		if shape.id == id:
			return shape
	return null

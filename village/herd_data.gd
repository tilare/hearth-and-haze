class_name HerdData
extends Resource
## Animals that belong together, and the piece of land they keep to. Written by dev/props36/folk.py.

@export var kind: StringName
@export var models: Array[String]
## How much larger than life.
@export var size: float = 1.1
@export var middle: Vector3
@export var yaw: float
## Half the width and depth of their land.
@export var half: Vector2
## Where each of them spends the night.
@export var beds: PackedVector3Array
## What they walk around: x, how far, z.
@export var shuns: PackedVector3Array
@export var pace: float = 0.5
## Seconds between one walk and the next, least and most.
@export var rest: Vector2
## Out of sight in their beds: in the henhouse, in the woods.
@export var hides: bool = false

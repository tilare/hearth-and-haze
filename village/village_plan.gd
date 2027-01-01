class_name VillagePlan
extends Resource
## The life of the valley as dev/props36/folk.py wrote it down: paths, places, people and animals.

## The net of paths, and which points of it hang together, in pairs.
@export var points: PackedVector3Array
@export var joins: PackedInt32Array
@export var places: Array[VillagePlace]
@export var people: Array[VillagerData]
@export var herds: Array[HerdData]
## Dogs, by whom they follow.
@export var dogs: Dictionary[StringName, String]
## Things that belong to what somebody does.
@export var easel: Transform3D
@export var block: Transform3D
@export var snowman: Transform3D
## The station of the balloon: the ground in the middle of its platform, which looks at the tower.
@export var balloon: Transform3D

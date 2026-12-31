class_name VillagePlace
extends Resource
## Somewhere in the valley where people do something. Written by dev/props36/folk.py. Heights are above its floor.

@export var id: StringName
## One spot, or several to go back and forth between.
@export var spots: PackedVector3Array
## Which way one faces there, in degrees; 0 is south.
@export var yaws: PackedFloat32Array
@export var pose: Villager.Pose
## What one holds there, by the name of its model, or nothing.
@export var tool: StringName
## Seconds at every spot. At 0 they never stop, as children do.
@export var dwell: float = 9.0
## The way from here to the net of paths, and where on it one arrives.
@export var way: PackedVector3Array
@export var node: int
## Nothing to be done here while snow lies.
@export var is_fair_weather: bool = false
## Behind a door, where nobody sees them.
@export var is_inside: bool = false
@export var is_seated: bool = false
## How far they lean back, for whoever lies down.
@export var tilt: float = 0.0

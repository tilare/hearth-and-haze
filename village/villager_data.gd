class_name VillagerData
extends Resource
## Somebody who lives in the valley: who they are, and how their day goes. Written by dev/props36/folk.py.

@export var id: StringName
@export_file("*.res") var mesh: String
## Where they live, as in the places home_<this>, step_<this> and sky_<this>.
@export var home: StringName
## In meters.
@export var size: float = 1.95
## Meters a second.
@export var pace: float = 1.3
## From which time of day on they are where.
@export var hours: PackedFloat32Array
@export var places: Array[StringName]
@export var is_child: bool = false
## Digs the way free where snow lies.
@export var shovels: bool = false
@export var minds_rain: bool = true
## Where a child goes when there is snow.
@export var in_snow: StringName


## Where they mean to be at this time of day.
func place_at(clock: float) -> StringName:
	var best: int = 0
	var least: float = 2.0
	for index: int in hours.size():
		var since: float = fposmod(clock - hours[index], 1.0)
		if since < least:
			least = since
			best = index
	return places[best]

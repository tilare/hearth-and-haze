class_name TimePhase
extends Resource
## How the world looks at one time of day. Climate blends between neighbors.

@export var id: StringName
@export var title: String
## When this phase is at its fullest, from 0 (dawn) to 1 (next dawn).
@export_range(0.0, 1.0) var center: float
@export_group("Sky")
@export var top_color: Color
@export var horizon_color: Color
@export var ground_color: Color
@export var ground_horizon_color: Color
@export var cloud_color: Color = Color.WHITE
@export_range(0.0, 1.0) var stars: float = 0.0
@export_group("Light")
@export var sun_color: Color = Color.WHITE
@export var sun_energy: float = 2.0
@export var ambient_color: Color
@export var ambient_energy: float = 0.9
@export var fog_color: Color
## Haze in the room, which makes sunbeams visible.
@export var haze: float = 0.014
@export_range(0.0, 1.0) var village_lights: float = 0.0
## Light from the sky that enters through the arch and the window.
@export var daylight: float = 0.6
## Share of the candlelight. Candles hold back while the sun is doing the work.
@export_range(0.0, 1.0) var candles: float = 1.0
@export_range(0.0, 1.0) var valley_mist: float = 0.0
@export_group("Life")
@export_range(0.0, 1.0) var birds: float = 0.0
@export_range(0.0, 1.0) var crickets: float = 0.0
@export_range(0.0, 1.0) var fireflies: float = 0.0

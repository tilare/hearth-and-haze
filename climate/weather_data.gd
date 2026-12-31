class_name WeatherData
extends Resource
## One kind of weather, on top of any time of day. Climate blends between them.

@export var id: StringName
@export var title: String
## Position on the hourglass dial. The first one is the default.
@export var order: int
@export_multiline var remark: String
@export var sand_color: Color = Color.WHITE
@export var night_only: bool = false
@export_group("Sky")
@export_range(0.0, 1.0) var overcast: float = 0.0
@export_range(0.0, 1.0) var clouds: float = 0.25
@export_range(0.0, 1.0) var aurora: float = 0.0
@export_range(0.0, 1.0) var meteors: float = 0.0
@export var sunlight: float = 1.0
@export var ambient: float = 1.0
@export var fog_density: float = 0.18
@export_range(0.0, 1.0) var fog_on_sky: float = 0.0
## Fog that fills the valley like a sea, below the tower.
@export_range(0.0, 1.0) var fog_sea: float = 0.0
@export_group("Air")
@export var wind: float = 1.0
@export_range(0.0, 1.0) var rain: float = 0.0
@export_range(0.0, 1.0) var snow: float = 0.0
@export_range(0.0, 1.0) var leaves: float = 0.0
## How completely its gusts hide the valley.
@export_range(0.0, 1.0) var whiteout: float = 0.0
@export_range(0.0, 1.0) var lightning: float = 0.0
## Frost on the window even with the fire lit.
@export_range(0.0, 1.0) var cold: float = 0.0
@export_group("Sound")
@export_range(0.0, 1.0) var rain_sound: float = 0.0
@export_range(0.0, 1.0) var storm_sound: float = 0.0
@export_range(0.0, 1.0) var wind_sound: float = 0.12
## How willing birds, crickets and fireflies are to come out.
@export_range(0.0, 1.0) var wildlife: float = 1.0

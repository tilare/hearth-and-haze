class_name Daylight
extends Node3D
## Light from the sky, falling in through the arch and the windows. Follows time and weather.

const SOOTHING: float = 0.25

## Brightness of the arch at noon under a clear sky.
@export var energy: float = 1.0
@export var arch: AreaLight3D
@export var windows: Array[AreaLight3D] = []
## How much of the northern lights comes in.
@export var aurora_share: float = 4.0
## The windows are smaller, but the panes are closer to eye level.
@export var window_share: float = 0.7


func _process(_delta: float) -> void:
	var look: TimePhase = Climate.seen_look
	var air: WeatherData = Climate.seen_air
	var sky: Color = look.horizon_color.lerp(look.top_color, 0.45)
	# Clouds take the color out before they take the light.
	sky = sky.lerp(Color.WHITE * sky.get_luminance(), air.overcast * 0.6)
	sky = sky.lerp(Color.WHITE, SOOTHING)
	var strength: float = energy * look.daylight * lerpf(1.0, 0.62, air.overcast)
	# Northern lights add a color of their own.
	var all: Color = sky * strength + Aurora.light * aurora_share
	strength = maxf(all.r, maxf(all.g, all.b))
	sky = Color(all.r, all.g, all.b) / maxf(strength, 0.0001)
	sky.a = 1.0
	for light: AreaLight3D in [arch] + windows:
		light.light_color = sky
		light.light_energy = strength * (1.0 if light == arch else window_share)
		light.visible = strength > 0.005

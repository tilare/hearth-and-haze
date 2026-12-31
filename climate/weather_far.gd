class_name WeatherFar
extends Node3D
## Weather out over the valley: curtains of rain, white gusts of a blizzard, the sea of fog on a misty
## day, leaves that the wind takes from the woods, and the rainbow after the rain.

## Meters that a gust goes in a second, for a wind of 1.
const VEIL_SPEED: float = 7.5
const RAIN_FALLS: float = 15.0
## The fog breathes: its height, how far that goes, and how long a breath takes.
const SEA_LEVEL: float = -48.5
const SEA_BREATH: float = 2.2
const SEA_SECONDS: float = 75.0
## The bow stands beside the sun, on whichever side has more room: compass angles, distance, height of its middle.
const BOW_ANGLES: Vector2 = Vector2(-54.0, 56.0)
const BOW_DISTANCE: float = 415.0
const BOW_HEIGHT: float = -112.0
const BOW_SIZE: float = 335.0
const PLAN: ForestPlan = preload("res://assets/land/forest.res")
## Kinds of trees that lose their leaves, by the beginning of their names.
const LEAFY: Array[String] = ["oak", "maple", "birch", "poplar", "willow", "apple"]
const MOST_TREES: int = 2048
## Leaves come from trees between these distances.
const LEAFY_REACH: Vector2 = Vector2(45.0, 330.0)

var _seconds: float = 0.0
var _blown: float = 0.0

@onready var _veils: Node3D = %Veils
@onready var _veil: ShaderMaterial = (%Veils.get_child(0) as MeshInstance3D).material_override
@onready var _sea: MeshInstance3D = %FogSea
@onready var _sea_look: ShaderMaterial = _sea.material_override
@onready var _bow: MeshInstance3D = %Rainbow
@onready var _bow_look: ShaderMaterial = _bow.material_override
@onready var _torn: GPUParticles3D = %ValleyLeaves


func _ready() -> void:
	for index: int in _veils.get_child_count():
		(_veils.get_child(index) as MeshInstance3D).set_instance_shader_parameter(&"moment", 0.13 + index * 0.31)
	_plant_leaves()


func _process(delta: float) -> void:
	_seconds += delta
	var air: WeatherData = Climate.seen_air
	var look: TimePhase = Climate.seen_look
	_blown += delta * VEIL_SPEED * air.wind
	_show_veils(air, look)
	_show_sea(air, look)
	_show_bow(look)
	_torn.emitting = air.leaves > 0.1
	_torn.amount_ratio = clampf(air.leaves, 0.05, 1.0)
	_torn.speed_scale = clampf(air.wind * 0.5, 0.3, 1.4)


func _show_veils(air: WeatherData, look: TimePhase) -> void:
	# Light rain has thin curtains, a storm heavy ones.
	var rain: float = smoothstep(0.1, 1.0, air.rain) * lerpf(0.9, 1.0, air.rain)
	_veils.visible = rain > 0.01 or air.whiteout > 0.01
	if not _veils.visible:
		return
	_veil.set_shader_parameter("rain", rain)
	_veil.set_shader_parameter("snow", air.whiteout)
	_veil.set_shader_parameter("gust", Climate.gust)
	_veil.set_shader_parameter("blown", _blown)
	_veil.set_shader_parameter("seconds", _seconds)
	_veil.set_shader_parameter("slant", clampf(air.wind * 1.1 / RAIN_FALLS * 1.6, 0.0, 0.6))
	_veil.set_shader_parameter("color", WeatherEffects.light_of_air(look, air).lerp(look.cloud_color, 0.5 * air.whiteout))


func _show_sea(air: WeatherData, look: TimePhase) -> void:
	_sea.visible = air.fog_sea > 0.01
	if not _sea.visible:
		return
	_sea.position.y = SEA_LEVEL + SEA_BREATH * sin(_seconds * TAU / SEA_SECONDS) - 14.0 * (1.0 - smoothstep(0.0, 1.0, air.fog_sea))
	var night: float = look.stars
	var lit: Color = look.cloud_color.lerp(look.sun_color, 0.45 * (1.0 - night)).lightened(0.10 * (1.0 - night))
	if night > 0.0:
		lit = lit.lerp(Color(0.40, 0.46, 0.66) * lerpf(0.65, 1.0, Moon.fullness()), night)
	_sea_look.set_shader_parameter("amount", smoothstep(0.0, 1.0, air.fog_sea))
	_sea_look.set_shader_parameter("lit", lit)
	_sea_look.set_shader_parameter("shade", look.fog_color.lerp(look.cloud_color, 0.25).lerp(look.horizon_color, 0.15))
	_sea_look.set_shader_parameter("far_color", look.horizon_color.lerp(look.cloud_color, 0.4))
	_sea_look.set_shader_parameter("toward_light", RoomEnvironment.light_direction())
	_sea_look.set_shader_parameter("seconds", _seconds)


func _show_bow(look: TimePhase) -> void:
	var amount: float = Climate.rainbow * (1.0 - Trips.opened())
	_bow.visible = amount > 0.005
	if not _bow.visible:
		_bow.set_meta(&"stands", false)
		return
	if not _bow.get_meta(&"stands", false):
		_bow.set_meta(&"stands", true)
		var compass: float = deg_to_rad(BOW_ANGLES.x if RoomEnvironment.sun_compass() > 15.0 else BOW_ANGLES.y)
		_bow.position = Vector3(sin(compass) * BOW_DISTANCE, BOW_HEIGHT, -cos(compass) * BOW_DISTANCE)
		_bow.rotation = Vector3(0.0, -compass, 0.0)
		_bow.scale = Vector3.ONE * BOW_SIZE
	_bow_look.set_shader_parameter("amount", smoothstep(0.0, 1.0, amount))
	_bow_look.set_shader_parameter("light", look.sun_color.lerp(Color.WHITE, 0.6))


## Leaves start in the crowns of real trees.
func _plant_leaves() -> void:
	var places: PackedVector3Array = PackedVector3Array()
	for group: int in PLAN.kinds.size():
		var kind: String = PLAN.trees[PLAN.kinds[group]].resource_name
		if not LEAFY.any(func(leafy: String) -> bool: return kind.begins_with(leafy)):
			continue
		var numbers: PackedFloat32Array = PLAN.places[group]
		for at: int in range(0, numbers.size(), Forest.NUMBERS):
			var place: Vector3 = Vector3(numbers[at + 3], numbers[at + 7] + numbers[at + 5] * 0.75 + WeatherEffects.VALLEY_Y, numbers[at + 11])
			var far: float = Vector2(place.x, place.z).length()
			if far > LEAFY_REACH.x and far < LEAFY_REACH.y:
				places.append(place)
	var step: float = maxf(1.0, places.size() / float(MOST_TREES))
	var chosen: PackedVector3Array = PackedVector3Array()
	for index: int in mini(MOST_TREES, places.size()):
		chosen.append(places[int(index * step)])
	var points: Image = Image.create_from_data(chosen.size(), 1, false, Image.FORMAT_RGBF, chosen.to_byte_array())
	var process: ParticleProcessMaterial = _torn.process_material as ParticleProcessMaterial
	process.emission_point_texture = ImageTexture.create_from_image(points)
	process.emission_point_count = chosen.size()

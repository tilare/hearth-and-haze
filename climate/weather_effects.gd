class_name WeatherEffects
extends Node3D
## What falls and blows around the tower: rain, snow, leaves, fireflies, birds, lightning and weather sound, following Climate.

const SILENT_DB: float = -60.0
const FADE_DB: float = 30.0
const STRIKE_GAP: Vector2 = Vector2(6.0, 17.0)
const BOLT_DISTANCE: Vector2 = Vector2(120.0, 950.0)
## To the ground, across the clouds, or into the roof of the tower. Sent to visitors.
const GROUND: int = 0
const CRAWLER: int = 1
const TOWER: int = 2
const CRAWLERS: float = 0.3
## A strike this close empties the air (climate/storm_near.gd).
const CLOSE: float = 270.0
## Up to there thunder cracks, and up to there it is more than a rumble.
const NEAR_THUNDER: float = 240.0
const FAR_THUNDER: float = 480.0
const TOWER_DB: float = -6.0
## Slower than real sound, because the valley is smaller than it looks.
const SPEED_OF_SOUND: float = 170.0
const VALLEY_Y: float = -70.0
## Where the room ends and the balcony begins.
const ARCH_Z: float = -5.75
## Seconds between the large meteors of a shower, and how long one takes to cross.
const METEOR_GAP: Vector2 = Vector2(11.0, 26.0)
const METEOR_SECONDS: float = 1.7
const METEOR_TAIL: float = 0.34
const METEOR_COLOR: Color = Color(0.72, 1.0, 0.88)
## Lightning that stays inside the clouds: seconds between two, and how loud its thunder is.
const GLOW_GAP: Vector2 = Vector2(3.5, 10.0)
const GLOW_DB: float = -12.0
## How bright they are beside a bolt.
const GLOW_LIGHT: float = 0.46
## How much lightning there has to be for them, and for bolts.
const GLOW_LEAST: float = 0.1
const STRIKE_LEAST: float = 0.25

var _strike_in: float = 5.0
var _glow_in: float = 3.0
var _meteor_in: float = 4.0
## How old the thunderstorm was a moment ago.
var _storm_age: float = 0.0
## How bright the present lightning is, which lights up the rain, too.
var _lightning: float = 0.0
var _flash: Tween
var _meteor: Tween

@onready var _rain: GPUParticles3D = %Rain
## Water running off the edge of the balcony roof.
@onready var _drips: GPUParticles3D = %Drips
@onready var _snow: GPUParticles3D = %Snow
@onready var _snow_far: GPUParticles3D = %SnowFar
@onready var _leaves: Array[GPUParticles3D] = [%Leaves, $LeavesOak, $LeavesBeech, $LeavesBirch]
@onready var _leaves_inside: GPUParticles3D = %LeavesInside
@onready var _fireflies: GPUParticles3D = %Fireflies
@onready var _flock: Node3D = %Flock
@onready var _litter: Node3D = %Litter
@onready var _flash_light: DirectionalLight3D = %FlashLight
@onready var _bolt: Bolt = %Bolt
@onready var _near_thunder: AudioStreamPlayer = %ThunderNear
@onready var _far_thunder: AudioStreamPlayer = %ThunderFar
@onready var _thunder: AudioStreamPlayer = %Thunder
@onready var _lightning_color: Color = _flash_light.light_color
@onready var _meteor_sound: AudioStreamPlayer = %MeteorSound
@onready var _rain_sound: AudioStreamPlayer3D = %RainSound
@onready var _storm_sound: AudioStreamPlayer3D = %StormSound
@onready var _wind_sound: AudioStreamPlayer3D = %WindSound
@onready var _bird_sound: AudioStreamPlayer3D = %BirdSound
@onready var _cricket_sound: AudioStreamPlayer3D = %CricketSound


func _ready() -> void:
	_flash_light.hide()
	var lights: Array[StringName] = [&"strike", &"glow", &"meteor"]
	Party.room.share(self, {&"strike": [TYPE_INT, TYPE_VECTOR3, TYPE_INT], &"glow": [TYPE_FLOAT, TYPE_VECTOR3], &"meteor": [TYPE_VECTOR3, TYPE_VECTOR3]}, lights)


func _process(delta: float) -> void:
	var air: WeatherData = Climate.seen_air
	var look: TimePhase = Climate.seen_look
	# Rain comes in waves.
	_fall(_rain, air.rain * lerpf(0.62, 1.0, Climate.gust), Vector3(air.wind * 1.1, -15.0, -air.wind * 0.25))
	var wet: Color = light_of_air(look, air).lerp(Color(1.7, 1.8, 2.2), _lightning * 0.6)
	_tint(_rain, Color(wet, 0.55))
	_tint(_drips, Color(wet, 0.75))
	var thawing: float = Climate.ice * (1.0 - smoothstep(0.0, 0.2, air.snow))
	_show_amount(_drips, maxf(air.rain, maxf(Climate.wetness * 0.12, thawing * 0.30)))
	var flurry: Vector3 = Vector3(air.wind * 1.5 - 0.6, -0.9 - air.wind * 0.35, -air.wind * 0.35)
	_fall(_snow, air.snow, flurry)
	_fall(_snow_far, air.snow, flurry * 1.4)
	var flake: Color = light_of_air(look, air).lerp(Color(1.12, 1.14, 1.2), 0.8 - 0.55 * look.stars)
	for flakes: GPUParticles3D in [_snow, _snow_far]:
		_tint(flakes, flake)
		((flakes.draw_pass_1 as PrimitiveMesh).material as ShaderMaterial).set_shader_parameter("rush", flurry * (1.0 if flakes == _snow else 1.4))
		# Turbulence slows particles down, so a strong wind has to do without it.
		var calm: float = clampf(1.0 - air.wind / 3.0, 0.0, 1.0)
		var process: ParticleProcessMaterial = flakes.process_material as ParticleProcessMaterial
		process.turbulence_influence_min = 0.05 * calm
		process.turbulence_influence_max = 0.12 * calm
	for leaves: GPUParticles3D in _leaves:
		_fall(leaves, air.leaves * lerpf(0.45, 1.0, Climate.gust), Vector3(air.wind * 1.1, -0.5, -air.wind * 0.2))
	_show_amount(_leaves_inside, air.leaves * (1.0 - Wind.sealed))
	_show_amount(_fireflies, look.fireflies * air.wildlife)
	_show_settled()
	_sort_fall()
	_flock.visible = look.birds * air.wildlife > 0.3
	_flock.rotation.y -= delta * 0.09
	_update_sound(delta, air, look)
	# The sky is the same for all, so only the host decides when something happens in it.
	if Party.is_visiting():
		return
	# For everybody, so by the sky as it is.
	air = Climate.air
	look = Climate.look
	var storm_age: float = Climate.storm.age
	if Climate.storm.rages() and _storm_age <= Storm.BREAKS and storm_age < Storm.FULL:
		# It breaks with a bolt close by.
		_strike_in = randf_range(STRIKE_GAP.x, STRIKE_GAP.y)
		strike(true)
	_storm_age = storm_age
	_strike_in -= delta * air.lightning
	if _strike_in <= 0.0 and air.lightning > STRIKE_LEAST:
		_strike_in = randf_range(STRIKE_GAP.x, STRIKE_GAP.y)
		strike()
	_glow_in -= delta * minf(air.lightning * 3.0, 1.0)
	if _glow_in <= 0.0 and air.lightning > GLOW_LEAST:
		_glow_in = randf_range(GLOW_GAP.x, GLOW_GAP.y)
		glow()
	_meteor_in -= delta * air.meteors * look.stars
	if _meteor_in <= 0.0 and air.meteors > 0.5:
		_meteor_in = randf_range(METEOR_GAP.x, METEOR_GAP.y)
		send_meteor()


## What rain, snow and haze are lit by: the sky of the hour, darker under clouds.
static func light_of_air(look: TimePhase, air: WeatherData) -> Color:
	var dim: float = 1.0 - RoomEnvironment.GLOOM * 0.6 * air.overcast
	var light: Color = look.cloud_color.lerp(look.horizon_color, 0.3)
	return Color(light.r * dim, light.g * dim, light.b * dim).lightened(0.10)


func _tint(particles: GPUParticles3D, color: Color) -> void:
	((particles.draw_pass_1 as PrimitiveMesh).material as ShaderMaterial).set_shader_parameter("tint", color)


## Under the dome over the tub, all that falls is on the other side of the haze, which is drawn
## at -1. Seen from anywhere else it may be in front of it.
func _sort_fall() -> void:
	var eyes: Vector3 = get_viewport().get_camera_3d().global_position
	var is_under: bool = Wind.calm.w > 0.0 and eyes.distance_to(Vector3(Wind.calm.x, Wind.calm.y, Wind.calm.z)) < Wind.calm.w
	for falling: GPUParticles3D in [_rain, _drips, _snow, _snow_far]:
		(falling.draw_pass_1 as PrimitiveMesh).material.render_priority = -2 if is_under else 0


## One large meteor, low over the valley, which lights the balcony as it goes.
func send_meteor() -> void:
	var side: float = [-1.0, 1.0].pick_random()
	var from: Vector3 = Vector3(randf_range(-0.7, 0.1) * side, randf_range(0.55, 0.8), -1.0)
	var to: Vector3 = from + Vector3(randf_range(0.6, 1.0) * side, randf_range(-0.42, -0.28), 0.0)
	Party.room.ask(self, &"meteor", [from, to])


func perform(action: StringName, args: Array, _mine: bool) -> void:
	if action == &"meteor":
		_send_meteor(args[0], args[1])
	elif action == &"glow":
		_glow_at(clampf(args[0], 0.0, 1.0), args[1])
	else:
		_strike_at(args[0], args[1], args[2])


func _send_meteor(from: Vector3, to: Vector3) -> void:
	if _meteor:
		_meteor.kill()
	_meteor_sound.pitch_scale = randf_range(0.85, 1.1)
	_meteor_sound.play()
	_meteor = create_tween()
	_meteor.tween_method(_move_meteor.bind(from, to), 0.0, 1.0, METEOR_SECONDS)


func _move_meteor(along: float, from: Vector3, to: Vector3) -> void:
	var head: Vector3 = from.lerp(to, along).normalized()
	var tail: Vector3 = from.lerp(to, maxf(along - METEOR_TAIL, 0.0)).normalized()
	var strength: float = smoothstep(0.0, 0.3, along) * (1.0 - smoothstep(0.72, 1.0, along))
	Events.meteor_passed.emit(head, tail, strength)
	var light: float = strength * 0.55 * Settings.flashing
	_flash_light.visible = light > 0.01
	_flash_light.light_color = METEOR_COLOR if along < 1.0 else _lightning_color
	_flash_light.light_energy = light
	_flash_light.look_at_from_position(head * 30.0, Vector3.ZERO)


## Lightning inside the clouds: no bolt, two or three soft swells, and a far rumble.
func glow() -> void:
	var direction: Vector3 = Vector3(randf_range(-0.9, 0.9), randf_range(0.18, 0.55), -1.0).normalized()
	if Climate.storm.presence > 0.5:
		direction = (Climate.storm.way_of_strike() + Vector3.UP * randf_range(0.22, 0.55)).normalized()
	Party.room.ask(self, &"glow", [randf_range(0.35, 0.8), direction])


func _glow_at(strength: float, direction: Vector3) -> void:
	var bright: float = strength * Settings.flashing
	if bright > 0.0 and not (_flash and _flash.is_running()):
		_flash_light.look_at_from_position(direction * 30.0 + Vector3.UP * 14.0, Vector3.ZERO)
		_flash = create_tween()
		var last: float = 0.0
		for swell: Vector2 in [Vector2(0.55, 0.16), Vector2(0.22, 0.20), Vector2(1.0, 0.18), Vector2(0.0, 0.9)]:
			_flash.tween_method(_set_flash.bind(direction), last * bright * GLOW_LIGHT, swell.x * bright * GLOW_LIGHT, swell.y)
			last = swell.x
	await get_tree().create_timer(randf_range(1.8, 3.2), false).timeout
	_rumble(_far_thunder, randf_range(0.85, 1.1), GLOW_DB)


## One bolt as far away as the storm is, to the ground or across the clouds. Thunder follows.
func strike(nearest: bool = false) -> void:
	var range_of: Vector2 = Climate.storm.distance()
	var distance: float = range_of.x if nearest else randf_range(range_of.x, range_of.y)
	var kind: int = CRAWLER if not nearest and randf() < CRAWLERS else GROUND
	Party.room.ask(self, &"strike", [kind, Climate.storm.way_of_strike() * distance, randi() & 0xFFFF])


## The roof itself, as somebody asked for.
func strike_tower() -> void:
	Party.room.ask(self, &"strike", [TOWER, StormNear.TIP, randi() & 0xFFFF])


func _strike_at(kind: int, place: Vector3, lot: int) -> void:
	var flat: Vector3 = Vector3(place.x, 0.0, place.z)
	var distance: float = clampf(flat.length(), BOLT_DISTANCE.x, BOLT_DISTANCE.y)
	var direction: Vector3 = (flat.normalized() + Vector3.UP * 0.16).normalized()
	match kind:
		TOWER:
			distance = 0.0
			direction = Vector3(0.1, 0.9, -0.5).normalized()
			_bolt.strike(StormNear.TIP + Vector3(float(lot % 60) - 30.0, 120.0, -90.0), StormNear.TIP, lot, 2)
		CRAWLER:
			var middle: Vector3 = flat.normalized() * distance + Vector3.UP * (distance * 0.34 + 40.0)
			_bolt.crawl(middle, flat.normalized().cross(Vector3.UP) * distance * 0.62, lot)
			direction = middle.normalized()
		_:
			var ground: Vector3 = flat.normalized() * distance + Vector3.UP * VALLEY_Y
			_bolt.strike(flat.normalized().rotated(Vector3.UP, float(lot % 100) * 0.003 - 0.15) * distance + Vector3.UP * (distance * 0.38 + 60.0), ground, lot)
	var brightness: float = Settings.flashing * (1.0 if kind == TOWER else remap(distance, BOLT_DISTANCE.x, BOLT_DISTANCE.y, 1.0, 0.45))
	if brightness > 0.0:
		_flash_light.look_at_from_position(direction * 30.0 + Vector3.UP * 14.0, Vector3.ZERO)
		if _flash:
			_flash.kill()
		_flash = create_tween()
		# A soft swell rather than a strobe: it reaches the ground, swells once more, and fades.
		var grows: float = 0.75 if kind == CRAWLER else 0.13
		var lights: float = 0.65 if kind == CRAWLER else 1.0
		_flash.tween_method(_show_bolt.bind(direction, brightness, 0.25), 0.0, 1.0, grows)
		for swell: Vector3 in [Vector3(0.25, lights, 0.08), Vector3(lights, lights * 0.5, 0.22), Vector3(lights * 0.5, lights * 0.72, 0.12), Vector3(lights * 0.72, 0.0, 0.75)]:
			_flash.tween_method(_light_bolt.bind(direction, brightness), swell.x, swell.y, swell.z)
	if kind == TOWER:
		Events.tower_struck.emit()
	if kind != CRAWLER and distance < CLOSE:
		%StormNear.discharge()
	await get_tree().create_timer(0.16 + distance / SPEED_OF_SOUND, false).timeout
	if kind == TOWER:
		_rumble(_near_thunder, 1.0, TOWER_DB)
	elif kind != CRAWLER and distance < NEAR_THUNDER:
		_rumble(_near_thunder, randf_range(0.8, 0.98), remap(distance, BOLT_DISTANCE.x, NEAR_THUNDER, -8.0, -13.0))
	elif distance < FAR_THUNDER:
		_rumble(_thunder, randf_range(0.62, 0.95), remap(distance, BOLT_DISTANCE.x, FAR_THUNDER, 0.0, -7.0))
	else:
		_rumble(_far_thunder, randf_range(0.8, 1.05), remap(distance, FAR_THUNDER, BOLT_DISTANCE.y, -3.0, -10.0))


func _rumble(thunder: AudioStreamPlayer, pitch: float, db: float) -> void:
	thunder.pitch_scale = pitch
	thunder.volume_db = db
	thunder.play()


func _show_bolt(reach: float, direction: Vector3, brightness: float, light: float) -> void:
	_bolt.set_shown(reach, brightness * 0.8)
	_set_flash(light * reach * brightness, direction)


func _light_bolt(amount: float, direction: Vector3, brightness: float) -> void:
	_bolt.set_shown(1.0, brightness * amount * smoothstep(0.0, 0.25, amount))
	_set_flash(amount * brightness, direction)


func _set_flash(amount: float, direction: Vector3) -> void:
	_lightning = amount
	_flash_light.visible = amount > 0.01
	_flash_light.light_energy = amount * 2.4
	Events.lightning_flashed.emit(direction, amount)


func _fall(particles: GPUParticles3D, amount: float, velocity: Vector3) -> void:
	_show_amount(particles, amount)
	var process: ParticleProcessMaterial = particles.process_material as ParticleProcessMaterial
	process.direction = velocity.normalized()
	# Start upwind, so the middle of the flight is over the balcony.
	var flight: Vector3 = velocity * particles.lifetime * 0.5
	process.emission_shape_offset = Vector3(-flight.x, -flight.y, 0.0)
	process.initial_velocity_min = velocity.length() * 0.85
	process.initial_velocity_max = velocity.length() * 1.15


func _show_amount(particles: GPUParticles3D, amount: float) -> void:
	particles.emitting = amount > 0.02
	particles.amount_ratio = clampf(amount, 0.02, 1.0)


## Leaves on the floor, of the balcony and of the room.
func _show_settled() -> void:
	var count: int = _litter.get_child_count()
	for index: int in count:
		var leaf: Node3D = _litter.get_child(index) as Node3D
		var litter: float = Climate.indoor_litter if leaf.position.z > ARCH_Z else Climate.leaf_litter
		leaf.visible = litter * count > index + 0.5


func _update_sound(delta: float, air: WeatherData, look: TimePhase) -> void:
	var wave: float = lerpf(0.78, 1.08, Climate.gust)
	_fade(_rain_sound, air.rain_sound * wave, delta)
	_fade(_storm_sound, air.storm_sound * wave, delta)
	_fade(_wind_sound, air.wind_sound * lerpf(1.0, wave, 0.6), delta)
	_wind_sound.pitch_scale = lerpf(0.85, 1.2, air.wind_sound)
	_fade(_bird_sound, look.birds * air.wildlife, delta)
	_fade(_cricket_sound, look.crickets * air.wildlife, delta)


func _fade(player: AudioStreamPlayer3D, amount: float, delta: float) -> void:
	var target: float = maxf(linear_to_db(maxf(amount, 0.0001)), SILENT_DB)
	player.volume_db = move_toward(player.volume_db, target, FADE_DB * delta)
	var audible: bool = player.volume_db > SILENT_DB + 1.0
	if audible and not player.playing:
		player.play(randf() * player.stream.get_length())
	elif not audible and player.playing:
		player.stop()

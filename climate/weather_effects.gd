class_name WeatherEffects
extends Node3D
## What falls and blows around the tower: rain, snow, leaves, fireflies, birds, lightning and weather sound, following Climate.

const SILENT_DB: float = -60.0
const FADE_DB: float = 30.0
const STRIKE_GAP: Vector2 = Vector2(6.0, 17.0)
const BOLT_DISTANCE: Vector2 = Vector2(150.0, 420.0)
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
const GLOW_DB: float = -11.0

var _strike_in: float = 5.0
var _glow_in: float = 3.0
var _meteor_in: float = 4.0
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
@onready var _bolt: MeshInstance3D = %Bolt
@onready var _thunder: AudioStreamPlayer = %Thunder
@onready var _lightning_color: Color = _flash_light.light_color
@onready var _meteor_sound: AudioStreamPlayer = %MeteorSound
@onready var _rain_sound: AudioStreamPlayer3D = %RainSound
@onready var _storm_sound: AudioStreamPlayer3D = %StormSound
@onready var _wind_sound: AudioStreamPlayer3D = %WindSound
@onready var _bird_sound: AudioStreamPlayer3D = %BirdSound
@onready var _cricket_sound: AudioStreamPlayer3D = %CricketSound


func _ready() -> void:
	_bolt.hide()
	_flash_light.hide()
	var lights: Array[StringName] = [&"strike", &"glow", &"meteor"]
	Party.room.share(self, {&"strike": [TYPE_FLOAT, TYPE_VECTOR3], &"glow": [TYPE_FLOAT, TYPE_VECTOR3], &"meteor": [TYPE_VECTOR3, TYPE_VECTOR3]}, lights)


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
	_strike_in -= delta * air.lightning
	if _strike_in <= 0.0 and air.lightning > 0.5:
		_strike_in = randf_range(STRIKE_GAP.x, STRIKE_GAP.y)
		strike()
	_glow_in -= delta * air.lightning
	if _glow_in <= 0.0 and air.lightning > 0.5:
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
		_strike_at(clampf(args[0], BOLT_DISTANCE.x, BOLT_DISTANCE.y), args[1])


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
	Party.room.ask(self, &"glow", [randf_range(0.35, 0.8), direction])


func _glow_at(strength: float, direction: Vector3) -> void:
	var bright: float = strength * Settings.flashing
	if bright > 0.0 and not (_flash and _flash.is_running()):
		_flash_light.look_at_from_position(direction * 30.0 + Vector3.UP * 14.0, Vector3.ZERO)
		_flash = create_tween()
		var last: float = 0.0
		for swell: Vector2 in [Vector2(0.55, 0.16), Vector2(0.22, 0.20), Vector2(1.0, 0.18), Vector2(0.0, 0.9)]:
			_flash.tween_method(_set_flash.bind(direction, false), last * bright, swell.x * bright, swell.y)
			last = swell.x
	await get_tree().create_timer(randf_range(1.8, 3.2), false).timeout
	_thunder.pitch_scale = randf_range(0.5, 0.68)
	_thunder.volume_db = GLOW_DB
	_thunder.play()


## One lightning bolt, then thunder.
func strike() -> void:
	var distance: float = randf_range(BOLT_DISTANCE.x, BOLT_DISTANCE.y)
	var direction: Vector3 = Vector3(randf_range(-0.55, 0.55), 0.16, -1.0).normalized()
	Party.room.ask(self, &"strike", [distance, direction])


func _strike_at(distance: float, direction: Vector3) -> void:
	var brightness: float = Settings.flashing
	if brightness > 0.0:
		_draw_bolt(direction * distance, distance)
		_flash_light.look_at_from_position(direction * 30.0 + Vector3.UP * 14.0, Vector3.ZERO)
		if _flash:
			_flash.kill()
		_flash = create_tween()
		# A soft swell rather than a strobe.
		_flash.tween_method(_set_flash.bind(direction), 0.0, brightness, 0.07)
		_flash.tween_method(_set_flash.bind(direction), brightness, 0.0, 0.75) \
				.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	await get_tree().create_timer(distance / SPEED_OF_SOUND, false).timeout
	_thunder.pitch_scale = randf_range(0.62, 0.95)
	_thunder.volume_db = remap(distance, BOLT_DISTANCE.x, BOLT_DISTANCE.y, 0.0, -7.0)
	_thunder.play()


func _set_flash(amount: float, direction: Vector3, has_bolt: bool = true) -> void:
	_lightning = amount
	_flash_light.visible = amount > 0.01
	_flash_light.light_energy = amount * (2.4 if has_bolt else 1.1)
	_bolt.visible = has_bolt and amount > 0.12
	_bolt.transparency = 1.0 - clampf(amount * 1.6, 0.0, 1.0)
	Events.lightning_flashed.emit(direction, amount)


## A jagged ribbon from the clouds to the valley, with two branches.
func _draw_bolt(at: Vector3, distance: float) -> void:
	var mesh: ImmediateMesh = _bolt.mesh as ImmediateMesh
	mesh.clear_surfaces()
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var side: Vector3 = at.cross(Vector3.UP).normalized()
	var top: Vector3 = Vector3(at.x, distance * 0.42, at.z)
	var width: float = distance * 0.0045
	var points: Array[Vector3] = _jagged(top, Vector3(at.x, VALLEY_Y, at.z), side, distance * 0.045, 11)
	_ribbon(mesh, points, side, width)
	for index: int in [3, 6]:
		var end: Vector3 = points[index] + (side * randf_range(-1.0, 1.0) + Vector3.DOWN) * distance * 0.14
		_ribbon(mesh, _jagged(points[index], end, side, distance * 0.02, 5), side, width * 0.5)
	mesh.surface_end()


func _jagged(from: Vector3, to: Vector3, side: Vector3, spread: float, count: int) -> Array[Vector3]:
	var points: Array[Vector3] = []
	for index: int in count + 1:
		var sway: float = randf_range(-spread, spread) if index > 0 and index < count else 0.0
		points.append(from.lerp(to, float(index) / count) + side * sway)
	return points


func _ribbon(mesh: ImmediateMesh, points: Array[Vector3], side: Vector3, width: float) -> void:
	for index: int in points.size() - 1:
		var near: Vector3 = side * width * (1.0 - float(index) / points.size() * 0.7)
		var far: Vector3 = side * width * (1.0 - float(index + 1) / points.size() * 0.7)
		var quad: Array[Vector3] = [
			points[index] - near, points[index] + near, points[index + 1] + far, points[index + 1] - far,
		]
		for corner: int in [0, 1, 2, 0, 2, 3]:
			mesh.surface_add_vertex(quad[corner])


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

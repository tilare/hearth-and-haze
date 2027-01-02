class_name Wand
extends Node3D
## The wizard's wand. It comes out of the sleeve for a spell and goes back in; whatever
## the hand was holding waits out of view. Props ask with Events.spell_requested and
## are told when the spell arrives.
## The poses are places in front of the camera: seconds, position, degrees.

const SPARK: StringName = &"spark"
const GUST: StringName = &"gust"
const WARD: StringName = &"ward"
const POKE: StringName = &"poke"
## The small ones: a spark that settles on a wick, and a flick that puts it out.
const EMBER: StringName = &"ember"
const PINCH: StringName = &"pinch"

## Held up into a thunderstorm.
const CALL: StringName = &"call"

const SPELLS: Array[StringName] = [SPARK, GUST, WARD, POKE, EMBER, PINCH, CALL]
## Other wizards' spells are this much quieter, and more so from afar.
const PUPPET_DB: float = -5.0

const HIDDEN: Array = [Vector3(0.36, -0.62, -0.26), Vector3(-30.0, 12.0, 0.0)]
## All movements are tilted by this, up and to the left: a wand goes on where the forearm points, or the wrist
## has to bend. Degrees, and meters that keep the tip in view. The same in dev/hands/fit.py.
const TILT: Vector3 = Vector3(24.0, 12.0, 0.0)
const LOWERED: Vector3 = Vector3(0.02, -0.055, 0.03)
## How far it is pushed forward along itself: the hand holds it near its end, and the moon there stays out of the sleeve.
const FORWARD: float = 0.054

## Out, back over the shoulder, a flick.
const SPARK_POSES: Array[Array] = [
	[0.36, Vector3(0.20, -0.20, -0.44), Vector3(10.0, 16.0, -4.0)],
	[0.62, Vector3(0.23, -0.10, -0.36), Vector3(58.0, 4.0, -14.0)],
	[0.74, Vector3(0.16, -0.17, -0.55), Vector3(-6.0, 12.0, 4.0)],
	[0.92, Vector3(0.17, -0.185, -0.52), Vector3(4.0, 14.0, 0.0)],
	[1.20, Vector3(0.17, -0.19, -0.51), Vector3(3.0, 14.0, 0.0)],
	[1.65, HIDDEN[0], HIDDEN[1]],
]
const SPARK_LEAVES: float = 0.71
## Out, a twirl in place, a push.
const GUST_POSES: Array[Array] = [
	[0.34, Vector3(0.17, -0.17, -0.46), Vector3(12.0, 14.0, -4.0)],
	[1.18, Vector3(0.17, -0.16, -0.45), Vector3(16.0, 14.0, -4.0)],
	[1.30, Vector3(0.18, -0.13, -0.38), Vector3(24.0, 12.0, -8.0)],
	[1.42, Vector3(0.13, -0.15, -0.60), Vector3(-2.0, 9.0, 2.0)],
	[1.75, Vector3(0.14, -0.16, -0.58), Vector3(0.0, 10.0, 0.0)],
	[2.20, HIDDEN[0], HIDDEN[1]],
]
const GUST_LEAVES: float = 1.39
const TWIRL_FROM: float = 0.26
const TWIRL_TO: float = 1.28
const TWIRL_TURNS: float = 2.5
## Radians the wand swings out, and meters the hand moves along.
const TWIRL_SWING: float = 0.34
const TWIRL_REACH: float = 0.022

## Up one side of the arch, over the top, down the other, and a push into the middle.
const WARD_POSES: Array[Array] = [
	[0.34, Vector3(0.10, -0.20, -0.48), Vector3(4.0, 10.0, 0.0)],
	[1.46, Vector3(0.10, -0.20, -0.48), Vector3(4.0, 10.0, 0.0)],
	[1.58, Vector3(0.15, -0.16, -0.40), Vector3(16.0, 12.0, -6.0)],
	[1.72, Vector3(0.12, -0.16, -0.60), Vector3(0.0, 9.0, 2.0)],
	[2.05, Vector3(0.12, -0.17, -0.58), Vector3(2.0, 10.0, 0.0)],
	[2.50, HIDDEN[0], HIDDEN[1]],
]
const WARD_LEAVES: float = 1.69
## Seconds in which the wand draws the arch. The seam of light on the stone keeps up.
const TRACE_FROM: float = 0.38
const TRACE_TO: float = 1.42
const TRACE_SWING: Vector2 = Vector2(0.42, 0.34)
const TRACE_REACH: Vector2 = Vector2(0.10, 0.09)
## Out, and one precise poke.
const POKE_POSES: Array[Array] = [
	[0.32, Vector3(0.17, -0.17, -0.46), Vector3(8.0, 13.0, -4.0)],
	[0.48, Vector3(0.18, -0.15, -0.38), Vector3(12.0, 12.0, -6.0)],
	[0.58, Vector3(0.12, -0.15, -0.62), Vector3(0.0, 8.0, 0.0)],
	[0.80, Vector3(0.13, -0.16, -0.58), Vector3(2.0, 10.0, 0.0)],
	[1.20, HIDDEN[0], HIDDEN[1]],
]
const POKE_LEAVES: float = 0.56

## Up a little, and a tap in the air.
const EMBER_POSES: Array[Array] = [
	[0.26, Vector3(0.18, -0.19, -0.46), Vector3(10.0, 14.0, -4.0)],
	[0.40, Vector3(0.18, -0.15, -0.44), Vector3(27.0, 11.0, -8.0)],
	[0.51, Vector3(0.16, -0.18, -0.51), Vector3(0.0, 12.0, 2.0)],
	[0.72, Vector3(0.165, -0.185, -0.50), Vector3(4.0, 13.0, 0.0)],
	[1.08, HIDDEN[0], HIDDEN[1]],
]
const EMBER_LEAVES: float = 0.49
## A short stroke down and to the side, as if wiping something away.
const PINCH_POSES: Array[Array] = [
	[0.26, Vector3(0.14, -0.15, -0.46), Vector3(18.0, 20.0, -4.0)],
	[0.36, Vector3(0.13, -0.14, -0.46), Vector3(21.0, 24.0, -6.0)],
	[0.50, Vector3(0.19, -0.21, -0.52), Vector3(-7.0, 1.0, 8.0)],
	[0.68, Vector3(0.185, -0.205, -0.50), Vector3(-4.0, 4.0, 6.0)],
	[1.02, HIDDEN[0], HIDDEN[1]],
]
const PINCH_LEAVES: float = 0.43
## Up into the sky, where it is held, trembling, until the air is full.
const CALL_POSES: Array[Array] = [
	[0.50, Vector3(0.19, -0.13, -0.42), Vector3(34.0, 10.0, -6.0)],
	[0.72, Vector3(0.16, -0.04, -0.46), Vector3(42.0, 8.0, -2.0)],
	[1.45, Vector3(0.16, -0.01, -0.47), Vector3(45.0, 8.0, 0.0)],
	[1.62, Vector3(0.18, -0.10, -0.40), Vector3(34.0, 10.0, -6.0)],
	[2.00, Vector3(0.18, -0.13, -0.42), Vector3(30.0, 11.0, -4.0)],
	[2.45, HIDDEN[0], HIDDEN[1]],
]
const CALL_LEAVES: float = 1.45
## Radians.
const TREMBLE: float = 0.012
const FLAME_SIZE: float = 0.16

const FIRE_LIGHT: Color = Color(1.0, 0.62, 0.28)
const STORM_LIGHT: Color = Color(0.62, 0.55, 1.0)
const WARD_LIGHT: Color = Color(0.35, 1.0, 0.9)
const AIR_RIBBON: Color = Color(0.30, 0.42, 0.50)
const WARD_RIBBON: Color = Color(0.22, 0.95, 0.85)

## Meters per second, and how long a spell flies at least and at most.
const SPARK_SPEED: float = 5.5
const GUST_SPEED: float = 5.0
const WARD_SPEED: float = 6.5
## A small spark takes its time.
const EMBER_SPEED: float = 2.6
const EMBER_LEAST: float = 0.3
const EMBER_MOST: float = 0.75
const EMBER_ARC: float = 0.15
const EMBER_SIZE: float = 0.55
## Dim enough that whatever it lights is brighter.
const EMBER_BRIGHTNESS: float = 0.16
const PINCH_STREAKS: int = 2
const PINCH_WIDTH: float = 0.18
const LEAST_FLIGHT: float = 0.22
const MOST_FLIGHT: float = 0.5
const SPARK_ARC: float = 0.10
## The gust opens from the tip of the wand to about the width of a hearth.
const GUST_WIDTH: Vector2 = Vector2(0.05, 0.34)
const GUST_WINDS: float = 1.6

## In another wizard's hand: it casts when told, and nothing else notices.
var is_puppet: bool = false

var _spell: StringName = &""
var _poses: Array[Array] = []
var _time: float = 0.0
var _target: Node3D
var _landed: Callable
var _released: bool = false
var _leaves_at: float = 0.0
## Progress of the flight, or below 0 without one.
var _flight: float = -1.0
## What is flying.
var _flying: StringName = &""
var _flight_seconds: float = 1.0
var _origin: Vector3
## Saint Elmo's fire at its tip, in any spell cast in a thunderstorm.
var _flame: Elmo
var _volumes: Dictionary[AudioStreamPlayer, float] = {}

@onready var _grip: Node3D = %Grip
@onready var _tip: Node3D = %Tip
@onready var _tip_glow: Node3D = %TipGlow
@onready var _tip_light: OmniLight3D = %TipLight
@onready var _tip_sparks: GPUParticles3D = %TipSparks
@onready var _ribbon: Trail3D = %Ribbon
@onready var _ward_glow: Node3D = %WardGlow
@onready var _drop: Node3D = %Drop
@onready var _drop_tail: Trail3D = %DropTail
@onready var _spark: Node3D = %Spark
@onready var _spark_tail: Trail3D = _spark.get_node("Tail") as Trail3D
@onready var _spark_light: OmniLight3D = _spark.get_node("SparkLight") as OmniLight3D
@onready var _tail_width: float = _spark_tail.width
@onready var _spark_energy: float = _spark_light.light_energy
@onready var _spark_trail: GPUParticles3D = %SparkTrail
@onready var _gust: Node3D = %Gust
@onready var _spark_sound: AudioStreamPlayer = %SparkSound
@onready var _gust_sound: AudioStreamPlayer = %GustSound
@onready var _ward_sound: AudioStreamPlayer = %WardSound
@onready var _poke_sound: AudioStreamPlayer = %PokeSound
@onready var _ember_sound: AudioStreamPlayer = %EmberSound
@onready var _call_sound: AudioStreamPlayer = %CallSound
@onready var _pinch_sound: AudioStreamPlayer = %PinchSound
@onready var _light_energy: float = _tip_light.light_energy


func _ready() -> void:
	_grip.hide()
	_spark.top_level = true
	_spark.hide()
	_drop.top_level = true
	_drop.hide()
	_gust.top_level = true
	_set_streaks(false)
	_ribbon.emitting = false
	_flame = Elmo.make(FLAME_SIZE)
	_tip.add_child(_flame)
	if not is_puppet:
		Events.spell_requested.connect(cast)


func _process(delta: float) -> void:
	if _spell:
		_time += delta
		_pose()
		_update_tip()
		if not _released and _time >= _leaves_at:
			_release()
		if _time >= (_poses.back()[0] as float):
			_put_away()
	if _flight >= 0.0:
		_fly(delta)


func cast(spell: StringName, target: Node3D, landed: Callable) -> void:
	# A spell cut short by another still arrives, or its prop would wait forever.
	if _spell and not _released or _flight >= 0.0:
		_arrive()
	_spell = spell
	_target = target
	_landed = landed
	_released = false
	_time = 0.0
	if is_puppet:
		_hush()
	match spell:
		SPARK:
			_poses = SPARK_POSES
			_leaves_at = SPARK_LEAVES
			_spark_sound.play()
		GUST:
			_poses = GUST_POSES
			_leaves_at = GUST_LEAVES
			_gust_sound.play()
		WARD:
			_poses = WARD_POSES
			_leaves_at = WARD_LEAVES
			_ward_sound.play()
		POKE:
			_poses = POKE_POSES
			_leaves_at = POKE_LEAVES
			_poke_sound.play()
		EMBER:
			_poses = EMBER_POSES
			_leaves_at = EMBER_LEAVES
			_ember_sound.play()
		PINCH:
			_poses = PINCH_POSES
			_leaves_at = PINCH_LEAVES
			_pinch_sound.play()
		CALL:
			_poses = CALL_POSES
			_leaves_at = CALL_LEAVES
			_call_sound.play()
	_ribbon.color = WARD_RIBBON if spell == WARD else AIR_RIBBON
	_tip_light.light_color = FIRE_LIGHT if spell == SPARK or spell == EMBER else STORM_LIGHT if spell == CALL else WARD_LIGHT
	_ribbon.clear()
	_pose()
	_grip.show()
	if not is_puppet:
		Events.casting_changed.emit(true)


func _put_away() -> void:
	_spell = &""
	_grip.hide()
	_ribbon.emitting = false
	_tip_sparks.emitting = false
	if not is_puppet:
		Events.casting_changed.emit(false)


## Its sounds have no place, so the distance is worked out here.
func _hush() -> void:
	var away: float = global_position.distance_to(get_viewport().get_camera_3d().global_position)
	for sound: AudioStreamPlayer in [_spark_sound, _gust_sound, _ward_sound, _poke_sound, _ember_sound, _pinch_sound, _call_sound]:
		if not _volumes.has(sound):
			_volumes[sound] = sound.volume_db
		sound.volume_db = _volumes[sound] + PUPPET_DB - linear_to_db(maxf(away * 0.5, 1.0))


func _pose() -> void:
	var before: Array = [0.0, HIDDEN[0], HIDDEN[1]]
	var after: Array = _poses.back()
	for key: Array in _poses:
		if _time < (key[0] as float):
			after = key
			break
		before = key
	var span: float = maxf((after[0] as float) - (before[0] as float), 0.001)
	var weight: float = smoothstep(0.0, 1.0, (_time - (before[0] as float)) / span)
	var place: Vector3 = (before[1] as Vector3).lerp(after[1] as Vector3, weight)
	var turn: Vector3 = (before[2] as Vector3).lerp(after[2] as Vector3, weight) * (PI / 180.0)
	if _spell == GUST:
		var along: float = clampf(inverse_lerp(TWIRL_FROM, TWIRL_TO, _time), 0.0, 1.0)
		var swing: float = smoothstep(0.0, 0.25, along) * (1.0 - smoothstep(0.88, 1.0, along))
		# Every round is quicker than the one before.
		var angle: float = pow(along, 1.45) * TAU * TWIRL_TURNS
		var circle: Vector2 = Vector2(cos(angle), sin(angle)) * swing
		turn += Vector3(circle.x, circle.y, 0.0) * TWIRL_SWING
		place += Vector3(-circle.y, circle.x, 0.0) * TWIRL_REACH
	elif _spell == WARD:
		var drawn: float = smoothstep(0.08, TRACE_FROM, _time) * (1.0 - smoothstep(TRACE_TO, TRACE_TO + 0.16, _time))
		var angle: float = PI * (1.0 - _eased(inverse_lerp(TRACE_FROM, TRACE_TO, _time)))
		var over: Vector2 = Vector2(cos(angle), sin(angle)) * drawn
		turn += Vector3(over.y * TRACE_SWING.y, -over.x * TRACE_SWING.x, 0.0)
		place += Vector3(over.x * TRACE_REACH.x, over.y * TRACE_REACH.y, 0.0)
	elif _spell == CALL:
		var trembles: float = smoothstep(0.6, CALL_LEAVES, _time) * (1.0 - smoothstep(CALL_LEAVES, CALL_LEAVES + 0.1, _time)) * TREMBLE
		turn += Vector3(sin(_time * 61.0), sin(_time * 47.0), 0.0) * trembles
	var turned := Basis.from_euler(turn + TILT * (PI / 180.0))
	_grip.transform = Transform3D(turned, place + LOWERED - turned.z * FORWARD)


## Slow, quick, slow, like the tween of the seam.
func _eased(along: float) -> float:
	return 0.5 - 0.5 * cos(clampf(along, 0.0, 1.0) * PI)


## Fire gathers at the tip before the flick; the twirl leaves a ribbon of air.
func _update_tip() -> void:
	var glow: float = 0.0
	if _spell == SPARK:
		glow = smoothstep(0.22, 0.66, _time) * (1.0 - smoothstep(SPARK_LEAVES, SPARK_LEAVES + 0.35, _time) * 0.9)
		glow *= 1.0 - smoothstep(1.1, 1.4, _time)
	elif _spell == EMBER:
		glow = 0.6 * smoothstep(0.14, 0.42, _time) * (1.0 - smoothstep(EMBER_LEAVES, EMBER_LEAVES + 0.15, _time))
	_tip_glow.visible = glow > 0.02
	var ward: float = 0.0
	if _spell == WARD or _spell == POKE:
		ward = smoothstep(0.1, 0.34, _time) * (1.0 - smoothstep(_leaves_at, _leaves_at + 0.12, _time))
	var storm: float = 0.0
	if _spell == CALL:
		storm = smoothstep(0.45, CALL_LEAVES, _time) * (1.0 - smoothstep(CALL_LEAVES + 0.05, CALL_LEAVES + 0.5, _time))
	_flame.extra = storm
	_ward_glow.visible = ward > 0.02
	_ward_glow.scale = Vector3.ONE * maxf(ward * (0.92 + 0.1 * sin(_time * 21.0)), 0.01)
	_tip_glow.scale = Vector3.ONE * maxf(glow * (0.85 + 0.25 * sin(_time * 60.0)), 0.01)
	_tip_light.light_energy = _light_energy * maxf(maxf(glow, ward * 0.7), storm * 0.8) * (EMBER_BRIGHTNESS if _spell == EMBER else 1.0)
	_tip_sparks.emitting = _spell == SPARK and _time > 0.25 and _time < SPARK_LEAVES + 0.05
	var draws: bool = _spell == GUST and _time > TWIRL_FROM + 0.05 or _spell == WARD and _time > TRACE_FROM - 0.04
	_ribbon.emitting = draws and _time < _leaves_at + 0.03


func _release() -> void:
	_released = true
	if _spell == CALL:
		# The answer comes from above.
		_landed.call()
		return
	_flight = 0.0
	_flying = _spell
	_origin = _tip.global_position
	var way: float = _origin.distance_to(_target.global_position)
	var speed: float = SPARK_SPEED if _spell == SPARK else GUST_SPEED if _spell == GUST else WARD_SPEED
	_flight_seconds = clampf(way / speed, LEAST_FLIGHT, MOST_FLIGHT)
	if _spell == EMBER:
		_flight_seconds = clampf(way / EMBER_SPEED, EMBER_LEAST, EMBER_MOST)
	if _spell == SPARK or _spell == EMBER:
		var size: float = EMBER_SIZE if _spell == EMBER else 1.0
		_spark.scale = Vector3.ONE * size
		_spark_tail.width = _tail_width * size
		_spark_light.light_energy = _spark_energy * (EMBER_BRIGHTNESS if _spell == EMBER else 1.0)
		_spark.global_position = _origin
		_spark_tail.clear()
		_spark.show()
		_spark_trail.restart()
	elif _spell == WARD or _spell == POKE:
		_drop.global_position = _origin
		_drop_tail.clear()
		_drop.show()
	else:
		_place_streaks(0.0)
		for streak: Trail3D in _streaks():
			streak.clear()
		_set_streaks(true)
	_fly(0.0)


func _fly(delta: float) -> void:
	_flight = minf(_flight + delta / _flight_seconds, 1.0)
	if _flying == WARD or _flying == POKE:
		_drop.global_position = _origin.lerp(_target.global_position, _flight)
	elif _flying == EMBER:
		# Slows down and settles from above.
		var eased: float = 1.0 - pow(1.0 - _flight, 1.7)
		_spark.global_position = _origin.lerp(_target.global_position, eased) + Vector3.UP * sin(eased * PI) * EMBER_ARC
	elif _flying == SPARK:
		_spark.global_position = _origin.lerp(_target.global_position, _flight) \
				+ Vector3.UP * sin(_flight * PI) * SPARK_ARC
	else:
		_place_streaks(_flight)
	if _flight >= 1.0:
		_arrive()


func _arrive() -> void:
	_flight = -1.0
	_drop.hide()
	_spark.hide()
	_spark_trail.emitting = false
	_set_streaks(false)
	_landed.call()


## The streaks wind around the way to the target, each on its own side.
func _place_streaks(along: float) -> void:
	var way: Vector3 = _target.global_position - _origin
	var frame: Basis = Basis.looking_at(way.normalized(), Vector3.UP)
	var width: float = lerpf(GUST_WIDTH.x, GUST_WIDTH.y, along) * (PINCH_WIDTH if _flying == PINCH else 1.0)
	var number: int = 0
	for streak: Trail3D in _streaks():
		var share: float = float(number) / _gust.get_child_count()
		var angle: float = share * TAU + along * TAU * GUST_WINDS
		# Some run ahead, some lag.
		var place: Vector3 = _origin + way * clampf(along * (0.82 + 0.3 * fmod(share * 2.6, 1.0)), 0.0, 1.0)
		streak.global_position = place + frame * Vector3(cos(angle), sin(angle) * 0.7, 0.0) * width * (0.5 + 0.5 * fmod(share * 3.7, 1.0))
		number += 1


func _streaks() -> Array[Trail3D]:
	var found: Array[Trail3D] = []
	for child: Node in _gust.get_children():
		found.append(child as Trail3D)
	return found


func _set_streaks(shown: bool) -> void:
	var count: int = PINCH_STREAKS if _flying == PINCH else _gust.get_child_count()
	for streak: Trail3D in _streaks():
		streak.emitting = shown and streak.get_index() < count

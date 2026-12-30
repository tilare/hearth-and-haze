class_name JarUniverse
extends Node3D
## A jar with a universe in it, on a stand of its own. Lean in and the wheel goes from its
## galaxy down to one small world. A tap on the glass is not without consequences.

enum Depth { GALAXY, SUN, WORLD }

const STARS_KEY: String = "jar_stars"
const MOST_STARS: int = 24
const SINKING: float = 2.6
const TURN_SPEED: float = 0.05
const MOUSE_TURN: float = 0.004
const SWIRL_FADE: float = 0.9
const LIGHT: float = 0.22
const SHAKEN_WITHIN: float = 2.4
## From a tap on the small world until somebody taps on this one.
const REPLY_SECONDS: float = 2.4
## How far each planet is from its sun, in the jar. The same as ORBITS in dev/props36/make_jar.py.
const ORBITS: Array[float] = [0.036, 0.052, 0.073, 0.106, 0.133, 0.148]
## The small world hangs a little low, so that there is room for the tower.
const WORLD_AT: Vector3 = Vector3(0.0, -0.045, 0.0)
const WORLD_SIZE: float = 1.15
## The planets are larger than their models; the one with the rings has no room for that.
const SIZES: Array[float] = [1.35, 1.35, 1.2, 1.0, 1.2, 1.25]
const MOON_ORBIT: float = 0.122
## How much larger everything is one level further in, as in the shader of the glass.
const GROWS: float = 2.4
const TILT: float = 0.34
const TEXTS: Array[String] = [
	"A galaxy, one previous owner. The label says not to open it.\nIt does not say who wrote the label.",
	"One of its suns. Six worlds go around it, unsupervised.",
	"A small world with a tower on it. Somebody is home.\nOn their table, too small to be sure, stands a jar.",
]
const STAR_LINES: Array[String] = [
	"A tap, and there is one star more. It seems that this is how it works.",
	"Another star. Somewhere in there, a calendar is now wrong.",
	"One more. Nobody in there ordered it.",
]
const FULL_LINE: String = "It is full. The rest of the night will have to go somewhere else."
const SUN_LINE: String = "The planets wobble, all six, and then pretend that they did not."
const REPLY_LINE: String = "Something very large just tapped on the sky."

var stars: int = 0
var level: Depth = Depth.GALAXY

var _turn: float = 0.0
var _swirl: float = 0.0
var _depth: float = 0.0
var _newest: float = 100.0
var _pulse: float = 0.0
## Counts down to the answer; below zero nobody is going to.
var _reply_in: float = -1.0
var _window: float = 1.0
var _seconds: float = 0.0

@onready var _lean: LeanIn = $LeanIn
@onready var _glass: ShaderMaterial = (%Glass as MeshInstance3D).material_override
@onready var _things: Node3D = %Things
@onready var _system: Node3D = %System
@onready var _world: Node3D = %World
@onready var _globe: Node3D = %World/Globe
@onready var _clouds: Node3D = %World/Clouds
@onready var _moon: Node3D = %World/Moon
@onready var _paint: ShaderMaterial = preload("res://props/curiosities/jar_things.tres")
@onready var _light: OmniLight3D = %JarLight
@onready var _tap: AudioStreamPlayer3D = %TapSound
@onready var _star_sound: AudioStreamPlayer3D = %StarSound
@onready var _sky_sound: AudioStreamPlayer = %SkySound


func _ready() -> void:
	stars = clampi(int(Progress.recall(STARS_KEY, 0)), 0, MOST_STARS)
	Progress.saving.connect(func() -> void: Progress.remember(STARS_KEY, stars))
	_lean.entered.connect(_describe)
	_lean.left.connect(func() -> void: level = Depth.GALAXY)
	_lean.wheel_turned.connect(_go)
	_lean.side_pressed.connect(func(step: int) -> void: _swirl += step * 0.8)
	_lean.looked.connect(func(motion: Vector2) -> void: _turn += motion.x * MOUSE_TURN * Settings.mouse_sensitivity)
	_lean.confirmed.connect(tap)
	Party.room.share(self, {&"tap": [TYPE_INT]})
	Events.note_played.connect(func(_string: int, _from: Vector3) -> void: _pulse = 1.0)
	Events.bumped.connect(_on_bumped)


func _process(delta: float) -> void:
	_swirl *= exp(-SWIRL_FADE * delta)
	_turn += (TURN_SPEED + _swirl) * delta
	_depth = lerpf(_depth, float(level), 1.0 - exp(-SINKING * delta))
	_newest += delta
	_pulse = move_toward(_pulse, 0.0, delta * 1.2)
	_window = lerpf(_window, 1.0, 1.0 - exp(-1.5 * delta))
	if _reply_in > 0.0:
		_reply_in -= delta
		if _reply_in <= 0.0:
			_answer()
	var bright: float = 1.0 + 0.35 * _pulse + 0.5 * Trips.amount(&"cosmos")
	_glass.set_shader_parameter("spun", _turn)
	_glass.set_shader_parameter("depth", _depth)
	_glass.set_shader_parameter("born", stars)
	_glass.set_shader_parameter("newest", _newest)
	_glass.set_shader_parameter("brightness", bright)
	_move_things(bright)
	_light.light_energy = LIGHT * (bright + 1.6 * exp(-_newest * 1.8))


## Sun, planets and the small world are models inside the glass. They grow and fade with the depth.
func _move_things(bright: float) -> void:
	_seconds = fmod(_seconds + get_process_delta_time(), 36000.0)
	var sun_share: float = smoothstep(0.0, 1.0, 1.0 - absf(_depth - 1.0))
	var world_share: float = smoothstep(0.0, 1.0, 1.0 - absf(_depth - 2.0))
	_system.visible = sun_share > 0.01
	_world.visible = world_share > 0.01
	if not _system.visible and not _world.visible:
		return
	_paint.set_shader_parameter("jar", _things.global_position)
	_paint.set_shader_parameter("jar_size", _things.global_basis.get_scale().x)
	_paint.set_shader_parameter("brightness", bright)
	if _system.visible:
		_system.basis = (Basis(Vector3.RIGHT, TILT) * Basis(Vector3.UP, _turn * 0.4)).scaled(Vector3.ONE * pow(2.0, (_depth - 1.0) * GROWS))
		for part: Node in _system.get_children():
			(part as MeshInstance3D).set_instance_shader_parameter(&"share", sun_share)
			(part as MeshInstance3D).set_instance_shader_parameter(&"lamp", _system.global_position)
		for index: int in ORBITS.size():
			var planet: Node3D = _system.get_node("Planet%d" % (index + 1)) as Node3D
			var angle: float = index * 2.1 + _seconds * 0.32 / (0.4 + index * 0.55)
			planet.position = Vector3(cos(angle), 0.0, sin(angle)) * ORBITS[index]
			planet.scale = Vector3.ONE * SIZES[index]
			planet.rotation = Vector3(0.0, _seconds * (0.5 - 0.05 * index), 0.0) if index == 2 else Vector3(0.3 + 0.1 * index, _seconds * (0.5 - 0.05 * index), 0.0)
	if _world.visible:
		var size: float = pow(2.0, (_depth - 2.0) * GROWS)
		_world.transform = Transform3D(Basis(Vector3.RIGHT, 0.12).scaled(Vector3.ONE * size * WORLD_SIZE), WORLD_AT * size)
		_globe.rotation.y = _turn * 0.5
		_clouds.rotation.y = _turn * 0.5 + _seconds * 0.03
		var round_it: float = _seconds * 0.11 + 0.6
		_moon.position = Vector3(cos(round_it), 0.42 * sin(round_it + 0.5), sin(round_it)) * MOON_ORBIT
		_moon.rotation.y = -round_it
		var lamp: Vector3 = _things.to_global(Vector3(3.5, 3.0, 4.0))
		for part: MeshInstance3D in [_globe, _globe.get_node(^"Lights"), _clouds, _moon]:
			part.set_instance_shader_parameter(&"share", world_share)
			part.set_instance_shader_parameter(&"lamp", lamp)
		(_globe as MeshInstance3D).set_instance_shader_parameter(&"air", Vector3(0.22, 0.46, 0.95))
		(_globe.get_node(^"Lights") as MeshInstance3D).set_instance_shader_parameter(&"glow", _window)


## A click on the glass: what happens depends on how closely one was looking.
func tap() -> void:
	Party.room.ask(self, &"tap", [level])


func perform(_action: StringName, args: Array, mine: bool) -> void:
	_tap.play()
	match args[0]:
		Depth.GALAXY:
			_add_star(mine)
		Depth.SUN:
			_swirl += 1.6
			if mine:
				Events.lean_described.emit(SUN_LINE)
		Depth.WORLD:
			if _reply_in <= 0.0:
				_reply_in = REPLY_SECONDS
			# Whoever lives there comes between the lamp and the door.
			_window = 0.05


func _add_star(mine: bool) -> void:
	if stars >= MOST_STARS:
		if mine:
			Events.lean_described.emit(FULL_LINE)
		return
	stars += 1
	_newest = 0.0
	_star_sound.pitch_scale = randf_range(0.9, 1.12)
	_star_sound.play()
	if not mine:
		return
	Events.lean_described.emit(STAR_LINES[(stars - 1) % STAR_LINES.size()])
	Events.happened.emit(&"star_made")


## Exactly what was done to them.
func _answer() -> void:
	_sky_sound.play()
	Events.remarked.emit(REPLY_LINE)
	Events.happened.emit(&"sky_tapped")


## Somebody walked into the table below: that is felt up here, too.
func _on_bumped(_what: Node3D, place: Vector3, velocity: Vector3) -> void:
	if place.distance_to(global_position) < SHAKEN_WITHIN:
		_swirl += minf(velocity.length(), 3.0)


func _go(step: int) -> void:
	var next: int = clampi(level + step, Depth.GALAXY, Depth.WORLD)
	if next != level:
		level = next as Depth
		_describe()


func _describe() -> void:
	if _lean.active:
		Events.lean_described.emit(TEXTS[level])

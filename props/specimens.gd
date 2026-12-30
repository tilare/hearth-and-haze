class_name Specimens
extends Node3D
## Five jars with labels. Hardly anything in them agrees with being a specimen. The moonflower goes by the sky.

enum Jar { EYE, DRAIN, MANDRAKE, KOI, MOONFLOWER }

const TEXTS: Dictionary[Jar, String] = {
	Jar.EYE: "\"Eye, unclaimed.\"\nIt has seen things. Right now it is seeing you.",
	Jar.DRAIN: "\"From the drain, third floor.\"\nThis tower has no third floor.",
	Jar.MANDRAKE: "\"Do not wake.\"\nUnderlined twice, by somebody whose hand was shaking.",
	Jar.KOI: "\"Koi, unframed.\"\nOne evening it swam off its paper. The paper has kept its place free.",
	Jar.MOONFLOWER: "\"Opens late.\"\nIt is up. Speak softly, or at least slowly.",
}
const TAP_LINES: Dictionary[Jar, String] = {
	Jar.EYE: "It rolls. Eyes are not good at much else.",
	Jar.DRAIN: "It is gone behind its own ink, and hopes that you are ashamed.",
	Jar.MANDRAKE: "It is awake. The glass is thick, which is the nicest thing one can say about it.",
	Jar.KOI: "It falls to ink, thinks it over, and paints itself again. Never quite the same.",
	Jar.MOONFLOWER: "It breathes out. For a moment the whole shelf looks better.",
}
## What is said about the moonflower while it is shut.
const SHUT_TEXT: String = "\"Opens late.\"\nBy day there is nobody in. It sleeps wound up, like an umbrella."
const SHUT_LINE: String = "It pulls its leaves in tighter. Come back when it is dark."
const SHUT_MOMENT: StringName = &"moonflower_sulked"
const MOMENTS: Dictionary[Jar, StringName] = {
	Jar.EYE: &"eye_rolled", Jar.DRAIN: &"drain_startled", Jar.MANDRAKE: &"mandrake_woken",
	Jar.KOI: &"koi_undone", Jar.MOONFLOWER: &"moonflower_breathed",
}
## How long each is busy after a tap.
const BUSY: Dictionary[Jar, float] = {
	Jar.EYE: 1.6, Jar.DRAIN: 9.0, Jar.MANDRAKE: 3.6, Jar.KOI: 7.0, Jar.MOONFLOWER: 4.0,
}
const PIXELS_PER_STEP: float = 160.0
const GLIDE: float = 5.0
## Seconds the koi needs to get around its jar.
const LAP: float = 19.0
## How often it was painted anew. Every painting looks different, and stays.
const PAINTED_KEY: String = "koi_painted"
## Between how many stars in the sky the moonflower unwinds.
const DUSK: Vector2 = Vector2(0.15, 0.6)
const UNWINDING: float = 0.9
## How far shut flowers hang, and how far open ones look up.
const HANGING: float = 2.5
const LOOKING: float = 1.12
const MOONSHINE: float = 0.10

var chosen: Jar = Jar.EYE

## Seconds left, by jar.
var _busy: Dictionary[Jar, float] = {}
var _pointed: float = 0.0
var _seconds: float = 0.0
var _look: Quaternion = Quaternion.IDENTITY
var _swum: float = 0.0
var _painted: int = 0
## 0 a bud, 1 in full bloom.
var _open: float = 0.0

@onready var _lean: LeanIn = $LeanIn
@onready var _home: Vector3 = _lean.position
@onready var _jars: Array[Node] = %Jars.get_children()
@onready var _eye: Node3D = %Eye
@onready var _squid: MeshInstance3D = %Squid
@onready var _ink: MeshInstance3D = %Ink
@onready var _asleep: Node3D = %Asleep
@onready var _awake: Node3D = %Awake
@onready var _koi: MeshInstance3D = %Koi
@onready var _trail: MeshInstance3D = %Trail
@onready var _flowers: Array[Node] = %Flowers.get_children()
@onready var _leaves: MeshInstance3D = %Leaves
@onready var _pollen: GPUParticles3D = %Pollen
@onready var _puff: GPUParticles3D = %Puff
@onready var _moonlight: OmniLight3D = %MoonLight
@onready var _tap: AudioStreamPlayer3D = %Tap
@onready var _sounds: Dictionary[Jar, AudioStreamPlayer3D] = {
	Jar.EYE: %EyeSound, Jar.DRAIN: %DrainSound, Jar.MANDRAKE: %MandrakeSound, Jar.KOI: %KoiSound, Jar.MOONFLOWER: %MoonSound,
}


func _ready() -> void:
	for jar: Jar in TEXTS:
		_busy[jar] = 0.0
	_lean.entered.connect(_describe)
	_lean.wheel_turned.connect(choose)
	_lean.side_pressed.connect(choose)
	_lean.looked.connect(_point)
	_lean.confirmed.connect(func() -> void: Party.room.ask(self, &"tap", [chosen]))
	Party.room.share(self, {&"tap": [TYPE_INT]})
	_painted = maxi(int(Progress.recall(PAINTED_KEY, 0)), 0)
	Progress.saving.connect(func() -> void: Progress.remember(PAINTED_KEY, _painted))
	_show_painting()
	_open = _dark()
	Events.slow_changes_skipped.connect(func() -> void: _open = _dark())


func _process(delta: float) -> void:
	_seconds += delta
	for jar: Jar in _busy:
		_busy[jar] = maxf(_busy[jar] - delta, 0.0)
	var wanted: Vector3 = _home + Vector3(to_local((_jars[chosen] as Node3D).global_position).x, 0.0, 0.0)
	_lean.position = _lean.position.lerp(wanted, 1.0 - exp(-GLIDE * delta)) if _lean.active else wanted
	_move_eye(delta)
	_move_drain()
	_move_mandrake()
	_move_koi(delta)
	_move_moonflower(delta)


func perform(_action: StringName, args: Array, mine: bool) -> void:
	var jar: Jar = clampi(args[0] as int, 0, _jars.size() - 1) as Jar
	_tap.global_position = (_jars[jar] as Node3D).to_global(Vector3.UP * 0.08)
	_tap.play()
	if _busy[jar] <= 0.0:
		_begin(jar)
	if mine:
		var shut: bool = jar == Jar.MOONFLOWER and not is_open()
		Events.lean_described.emit(SHUT_LINE if shut else TAP_LINES[jar])
		Events.happened.emit(SHUT_MOMENT if shut else MOMENTS[jar])


## Whether the moonflower is in bloom.
func is_open() -> bool:
	return _open > 0.5


## Goes along the shelf, and stops at its ends.
func choose(step: int) -> void:
	var next: int = clampi(chosen + step, 0, _jars.size() - 1)
	if next != chosen:
		chosen = next as Jar
		_describe()


func _begin(jar: Jar) -> void:
	_busy[jar] = BUSY[jar]
	if jar == Jar.KOI:
		_painted += 1
	elif jar == Jar.MOONFLOWER:
		if not is_open():
			return
		_puff.restart()
	_sounds[jar].play()


func _point(motion: Vector2) -> void:
	_pointed += motion.x * Settings.mouse_sensitivity
	while absf(_pointed) >= PIXELS_PER_STEP:
		choose(int(signf(_pointed)))
		_pointed -= PIXELS_PER_STEP * signf(_pointed)


func _describe() -> void:
	if _lean.active:
		var shut: bool = chosen == Jar.MOONFLOWER and not is_open()
		Events.lean_described.emit(SHUT_TEXT if shut else TEXTS[chosen])


## It looks at whoever is nearest, a little late, and lets itself drift between looks.
func _move_eye(delta: float) -> void:
	var away: Vector3 = (_eye.get_parent() as Node3D).to_local(Party.nearest_eyes(_eye.global_position)) - _eye.position
	if away.length_squared() > 0.0001:
		var goal: Quaternion = Basis.looking_at(away, Vector3.UP, true).get_rotation_quaternion()
		_look = _look.slerp(goal, 1.0 - exp(-4.0 * delta))
	var rolled: float = smoothstep(0.0, 1.0, _busy[Jar.EYE] / BUSY[Jar.EYE]) * TAU
	var restless: Vector3 = Vector3(sin(_seconds * 0.9), sin(_seconds * 0.7 + 2.0), 0.0) * 0.05
	_eye.quaternion = _look * Quaternion.from_euler(restless) * Quaternion(Vector3.RIGHT, rolled)
	_eye.position.y = 0.080 + 0.004 * sin(_seconds * 0.8)


func _move_drain() -> void:
	var left: float = _busy[Jar.DRAIN] / BUSY[Jar.DRAIN]
	var fright: float = smoothstep(0.75, 1.0, left)
	_squid.set_instance_shader_parameter(&"lively", fright)
	_squid.position.y = 0.006 + 0.003 * sin(_seconds * 0.6) + 0.010 * fright
	_squid.rotation.y = 0.25 * sin(_seconds * 0.23) + 1.4 * smoothstep(0.0, 1.0, left)
	_ink.set_instance_shader_parameter(&"cloudy", smoothstep(1.0, 0.93, left) * smoothstep(0.0, 0.75, left) if left > 0.0 else 0.0)


func _move_mandrake() -> void:
	var left: float = _busy[Jar.MANDRAKE] / BUSY[Jar.MANDRAKE]
	_asleep.visible = left <= 0.0
	_awake.visible = left > 0.0
	# In its sleep it only breathes.
	_asleep.scale = Vector3(1.0, 1.0 + 0.012 * sin(_seconds * 1.4), 1.0)
	var shaking: float = smoothstep(0.0, 0.25, left)
	_awake.rotation = Vector3(0.0, 0.0, 0.06 * shaking * sin(_seconds * 37.0))
	(_jars[Jar.MANDRAKE] as Node3D).rotation.z = 0.012 * shaking * sin(_seconds * 41.0)


func _show_painting() -> void:
	_koi.set_instance_shader_parameter(&"painting", float(_painted % 97))


## It swims its rounds. After a tap it is a cloud for a while, and gets its new patches in there.
func _move_koi(delta: float) -> void:
	var gone: float = 1.0 - _busy[Jar.KOI] / BUSY[Jar.KOI]
	var intact: float = maxf(1.0 - smoothstep(0.0, 0.20, gone), smoothstep(0.50, 0.92, gone))
	if intact <= 0.0:
		_show_painting()
	_swum = fposmod(_swum + delta * TAU / LAP * lerpf(0.35, 1.0, intact), TAU)
	_koi.visible = intact > 0.0
	_koi.set_instance_shader_parameter(&"swum", _swum)
	_koi.set_instance_shader_parameter(&"intact", intact)
	_trail.set_instance_shader_parameter(&"swum", _swum)
	_trail.set_instance_shader_parameter(&"cloudy", 1.0 - smoothstep(0.0, 1.0, intact))


## By how much it is night, for a flower.
func _dark() -> float:
	return smoothstep(DUSK.x, DUSK.y, Climate.seen_look.stars)


func _move_moonflower(delta: float) -> void:
	_open = lerpf(_open, _dark(), 1.0 - exp(-UNWINDING * delta))
	var left: float = _busy[Jar.MOONFLOWER] / BUSY[Jar.MOONFLOWER]
	var tapped: float = smoothstep(1.0, 0.94, left) * smoothstep(0.0, 0.8, left) if left > 0.0 else 0.0
	for index: int in _flowers.size():
		# The small ones take their time.
		var open: float = clampf(_open * 1.25 - 0.25 * index * (1.0 - _open), 0.0, 1.0) * (1.0 - 0.28 * tapped)
		var flower: Node3D = _flowers[index]
		var nod: float = 0.03 * sin(_seconds * 0.7 + index * 2.0)
		flower.rotation = Vector3(lerpf(HANGING, LOOKING, smoothstep(0.0, 0.7, open)) + nod, 0.0, [0.0, 0.30, -0.35][index])
		var bloom: MeshInstance3D = flower.get_node(^"Bloom")
		bloom.set_instance_shader_parameter(&"open", open)
		bloom.set_instance_shader_parameter(&"glow", 1.0 + 1.3 * tapped)
	_leaves.set_instance_shader_parameter(&"shy", tapped * (1.0 - _open))
	_pollen.emitting = _open > 0.6
	_moonlight.light_energy = MOONSHINE * _open * (1.0 + 1.2 * tapped)
	_moonlight.visible = _open > 0.01

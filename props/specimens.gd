class_name Specimens
extends Node3D
## Five jars with labels. Hardly anything in them agrees with being a specimen.

enum Jar { EYE, DRAIN, MANDRAKE, TEETH, TUESDAY }

const TEXTS: Dictionary[Jar, String] = {
	Jar.EYE: "\"Eye, unclaimed.\"\nIt has seen things. Right now it is seeing you.",
	Jar.DRAIN: "\"From the drain, third floor.\"\nThis tower has no third floor.",
	Jar.MANDRAKE: "\"Do not wake.\"\nUnderlined twice, by somebody whose hand was shaking.",
	Jar.TEETH: "\"Teeth. Previous tenant.\"\nThey were left behind in a hurry, and still have a lot to say.",
	Jar.TUESDAY: "\"Last Tuesday.\"\nMost of it, anyway. The afternoon leaked.",
}
const TAP_LINES: Dictionary[Jar, String] = {
	Jar.EYE: "It rolls. Eyes are not good at much else.",
	Jar.DRAIN: "It is gone behind its own ink, and hopes that you are ashamed.",
	Jar.MANDRAKE: "It is awake. The glass is thick, which is the nicest thing one can say about it.",
	Jar.TEETH: "They answer at length. It is probably about the rent.",
	Jar.TUESDAY: "For a moment it is last Tuesday again. It rained, and there was soup.",
}
const MOMENTS: Dictionary[Jar, StringName] = {
	Jar.EYE: &"eye_rolled", Jar.DRAIN: &"drain_startled", Jar.MANDRAKE: &"mandrake_woken",
	Jar.TEETH: &"teeth_answered", Jar.TUESDAY: &"tuesday_again",
}
## How long each is busy after a tap.
const BUSY: Dictionary[Jar, float] = {
	Jar.EYE: 1.6, Jar.DRAIN: 9.0, Jar.MANDRAKE: 3.6, Jar.TEETH: 2.8, Jar.TUESDAY: 6.0,
}
const PIXELS_PER_STEP: float = 160.0
const GLIDE: float = 5.0
## The teeth talk by themselves when everybody looks elsewhere.
const CHATTER_GAP: Vector2 = Vector2(70.0, 200.0)

var chosen: Jar = Jar.EYE

## Seconds left, by jar.
var _busy: Dictionary[Jar, float] = {}
var _pointed: float = 0.0
var _seconds: float = 0.0
var _chatter_in: float = 60.0
var _look: Quaternion = Quaternion.IDENTITY
var _hand: float = 0.0

@onready var _lean: LeanIn = $LeanIn
@onready var _home: Vector3 = _lean.position
@onready var _jars: Array[Node] = %Jars.get_children()
@onready var _eye: Node3D = %Eye
@onready var _squid: MeshInstance3D = %Squid
@onready var _ink: MeshInstance3D = %Ink
@onready var _asleep: Node3D = %Asleep
@onready var _awake: Node3D = %Awake
@onready var _upper: Node3D = %Upper
@onready var _lower: Node3D = %Lower
@onready var _mist: MeshInstance3D = %Mist
@onready var _hands: Node3D = %Hands
@onready var _tap: AudioStreamPlayer3D = %Tap
@onready var _sounds: Dictionary[Jar, AudioStreamPlayer3D] = {
	Jar.EYE: %EyeSound, Jar.DRAIN: %DrainSound, Jar.MANDRAKE: %MandrakeSound, Jar.TEETH: %TeethSound, Jar.TUESDAY: %TuesdaySound,
}


func _ready() -> void:
	for jar: Jar in TEXTS:
		_busy[jar] = 0.0
	_lean.entered.connect(_describe)
	_lean.wheel_turned.connect(choose)
	_lean.side_pressed.connect(choose)
	_lean.looked.connect(_point)
	_lean.confirmed.connect(func() -> void: Party.room.ask(self, &"tap", [chosen]))
	Party.room.share(self, {&"tap": [TYPE_INT], &"chatter": []}, [&"chatter"])


func _process(delta: float) -> void:
	_seconds += delta
	for jar: Jar in _busy:
		_busy[jar] = maxf(_busy[jar] - delta, 0.0)
	var wanted: Vector3 = _home + Vector3(to_local((_jars[chosen] as Node3D).global_position).x, 0.0, 0.0)
	_lean.position = _lean.position.lerp(wanted, 1.0 - exp(-GLIDE * delta)) if _lean.active else wanted
	if not Party.is_visiting():
		_chatter_in -= delta
		if _chatter_in <= 0.0:
			_chatter_in = randf_range(CHATTER_GAP.x, CHATTER_GAP.y)
			if not _lean.active:
				Party.room.ask(self, &"chatter")
	_move_eye(delta)
	_move_drain()
	_move_mandrake()
	_move_teeth()
	_move_tuesday(delta)


func perform(action: StringName, args: Array, mine: bool) -> void:
	if action == &"chatter":
		_begin(Jar.TEETH)
		return
	var jar: Jar = clampi(args[0] as int, 0, _jars.size() - 1) as Jar
	_tap.global_position = (_jars[jar] as Node3D).to_global(Vector3.UP * 0.08)
	_tap.play()
	if _busy[jar] <= 0.0:
		_begin(jar)
	if mine:
		Events.lean_described.emit(TAP_LINES[jar])
		Events.happened.emit(MOMENTS[jar])


## Goes along the shelf, and stops at its ends.
func choose(step: int) -> void:
	var next: int = clampi(chosen + step, 0, _jars.size() - 1)
	if next != chosen:
		chosen = next as Jar
		_describe()


func _begin(jar: Jar) -> void:
	_busy[jar] = BUSY[jar]
	_sounds[jar].play()


func _point(motion: Vector2) -> void:
	_pointed += motion.x * Settings.mouse_sensitivity
	while absf(_pointed) >= PIXELS_PER_STEP:
		choose(int(signf(_pointed)))
		_pointed -= PIXELS_PER_STEP * signf(_pointed)


func _describe() -> void:
	if _lean.active:
		Events.lean_described.emit(TEXTS[chosen])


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


func _move_teeth() -> void:
	var open: float = 0.10
	var left: float = _busy[Jar.TEETH]
	if left > 0.0:
		# In words, not in a rattle.
		var words: float = smoothstep(-0.2, 0.5, sin(left * 7.0) + 0.6 * sin(left * 11.3))
		open = 0.06 + 0.42 * words * absf(sin(left * 24.0))
	_upper.rotation.x = -open * 0.55
	_lower.rotation.x = open * 0.55


func _move_tuesday(delta: float) -> void:
	var again: float = sin(clampf(_busy[Jar.TUESDAY] / BUSY[Jar.TUESDAY], 0.0, 1.0) * PI)
	_hand -= delta * (0.12 + 9.0 * again)
	_hands.rotation.z = _hand / 12.0
	(_hands.get_node(^"Minute") as Node3D).rotation.z = _hand - _hand / 12.0
	_mist.set_instance_shader_parameter(&"again", again)

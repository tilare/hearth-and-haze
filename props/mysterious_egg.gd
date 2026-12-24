class_name MysteriousEgg
extends Node3D
## An egg on the hearthstone. Nobody has said whose. It keeps still most of the time, and
## warm if somebody sees to the fire. It answers when knocked on.

const GROUP: StringName = &"mysterious_egg"
const WARMTH_KEY: String = "egg_warmth"
const WARMING_SECONDS: float = 240.0
const COOLING_SECONDS: float = 600.0
## Between two signs of life when warm, and how much longer that takes when cold.
const RESTLESS_GAP: Vector2 = Vector2(45.0, 130.0)
const COLD_PATIENCE: float = 2.5
const WIGGLE_SECONDS: float = 1.9
const WIGGLE_ANGLE: float = 0.15
const GLOW_SECONDS: float = 5.5
const KNOCK_GAP: float = 0.26
const REPLY_WAIT: float = 1.1
const LIGHT: float = 0.7
const REPLIES: Array[String] = [
	"It knocked back.",
	"It knocked back. One more than you did.",
	"It thinks about that, and glows.",
	"Something in there turned over to listen.",
]
## In place of a reply.
const COLD: int = -1
const COLD_LINE: String = "Nothing. The shell is cold. It was happier with the fire on."
const FIRST_LINE: String = "Warm, heavy, and faintly offended. It knocked back."

var warmth: float = 0.5

var _fire: bool = true
var _next_sign: float = 30.0
var _wiggle: float = 0.0
var _strength: float = 1.0
var _glow: float = 0.0
var _stir: float = 0.0
var _busy: bool = false
var _time: float = 0.0

@onready var _egg: Node3D = %Egg
@onready var _rest: Vector3 = _egg.rotation
@onready var _shell: ShaderMaterial = (%Shell as MeshInstance3D).material_override
@onready var _light: OmniLight3D = %EggLight
@onready var _rock: AudioStreamPlayer3D = %RockSound
@onready var _knock: AudioStreamPlayer3D = %KnockSound
@onready var _reply: AudioStreamPlayer3D = %ReplySound
@onready var _hum: AudioStreamPlayer3D = %HumSound


func _ready() -> void:
	add_to_group(GROUP)
	warmth = clampf(float(Progress.recall(WARMTH_KEY, warmth)), 0.0, 1.0)
	Progress.saving.connect(func() -> void: Progress.remember(WARMTH_KEY, warmth))
	Party.room.share(self, {&"sign": [TYPE_BOOL], &"answer": [TYPE_INT, TYPE_INT]}, [&"sign"])
	_fire = Codex.holds(&"fire_lit") or not Codex.holds(&"fire_out")
	Events.fire_changed.connect(func(lit: bool) -> void: _fire = lit)
	Events.slow_changes_skipped.connect(func() -> void: warmth = 1.0 if _fire else 0.0)
	Events.passer_near.connect(_on_passer_near)
	Events.melody_played.connect(func(_melody: MelodyData) -> void: glow())
	Events.note_played.connect(func(_string: int, _from: Vector3) -> void: _glow = maxf(_glow, 0.35 * warmth))
	($Bump as Bump).bumped.connect(func(_push: Vector3, strength: float) -> void: wiggle(strength))
	($Interactable as Interactable).interacted.connect(knock)
	_next_sign = randf_range(20.0, 60.0)


func _process(delta: float) -> void:
	_time += delta
	warmth = move_toward(warmth, 1.0 if _fire else 0.0, delta / (WARMING_SECONDS if _fire else COOLING_SECONDS))
	_next_sign -= delta / lerpf(COLD_PATIENCE, 1.0, warmth)
	if _next_sign <= 0.0:
		_next_sign = randf_range(RESTLESS_GAP.x, RESTLESS_GAP.y)
		if not Party.is_visiting():
			Party.room.ask(self, &"sign", [randf() < 0.5])
	_wiggle = move_toward(_wiggle, 0.0, delta / WIGGLE_SECONDS)
	_glow = move_toward(_glow, 0.0, delta / GLOW_SECONDS)
	# Two or three pushes from inside rather than one long shiver.
	var push: float = pow(absf(sin(_wiggle * PI * 2.5)), 0.6) * _wiggle * _strength
	_egg.rotation = _rest + Vector3(sin(_time * 17.0) * 0.4, sin(_time * 5.0) * 0.5, sin(_time * 21.0)) * WIGGLE_ANGLE * push
	_stir += delta * (0.05 + 1.4 * push)
	var shown: float = sin(clampf(_glow, 0.0, 1.0) * PI * 0.5)
	_shell.set_shader_parameter("glow", maxf(shown, 0.05 * warmth))
	_shell.set_shader_parameter("stir", sin(_stir) * 1.2)
	_light.light_energy = LIGHT * shown
	_light.visible = shown > 0.01


func perform(action: StringName, args: Array, _mine: bool) -> void:
	if action == &"answer":
		_converse(clampi(args[0], 1, 3), clampi(args[1], COLD, REPLIES.size() - 1))
	elif args[0]:
		wiggle()
	else:
		glow()


func drift() -> Dictionary:
	return {"warmth": warmth}


func follow(state: Dictionary) -> void:
	warmth = clampf(state["warmth"], 0.0, 1.0)


## A push or two from inside.
func wiggle(strength: float = 1.0) -> void:
	_wiggle = 1.0
	_strength = clampf(strength, 0.5, 1.6)
	_rock.pitch_scale = randf_range(0.92, 1.1)
	_rock.play()
	Events.happened.emit(&"egg_wiggled")


func glow() -> void:
	create_tween().tween_property(self, "_glow", 1.0, 0.9).set_trans(Tween.TRANS_SINE)
	_hum.pitch_scale = randf_range(0.95, 1.06)
	_hum.play()
	Events.happened.emit(&"egg_glowed")


## Both at once, for testing.
func stir() -> void:
	wiggle()
	glow()


## Knocks once to three times, and waits for an answer.
func knock() -> void:
	if _busy:
		return
	var knocks: int = randi_range(1, 3)
	var first: bool = Progress.count("egg_answers") == 0
	var line: int = 0 if first else randi_range(0, REPLIES.size() - 1)
	if warmth < 0.15:
		line = COLD
	Party.room.tell(self, &"answer", [knocks, line])
	await _converse(knocks, line)
	if line == COLD:
		Events.remarked.emit(COLD_LINE)
		return
	Progress.add_to_count("egg_answers")
	Events.remarked.emit(FIRST_LINE if first else REPLIES[line])
	Events.happened.emit(&"egg_answered")


## The knocks and what comes back, for everybody to hear.
func _converse(knocks: int, line: int) -> void:
	if _busy:
		return
	_busy = true
	await _rap(_knock, knocks)
	await get_tree().create_timer(REPLY_WAIT, false).timeout
	match line:
		0, 1:
			_wiggle = 0.6
			_strength = 0.6
			await _rap(_reply, knocks + line)
		2:
			glow()
		3:
			wiggle(0.8)
	_busy = false


func _rap(player: AudioStreamPlayer3D, times: int) -> void:
	for index: int in times:
		player.pitch_scale = randf_range(0.96, 1.04)
		player.play()
		await get_tree().create_timer(KNOCK_GAP, false).timeout


## It minds nobody out there but one.
func _on_passer_near(kind: StringName) -> void:
	if kind == PassersBy.DRAGON:
		wiggle(1.6)
		glow()
		Events.happened.emit(&"egg_excited")

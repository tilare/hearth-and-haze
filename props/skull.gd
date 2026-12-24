class_name Skull
extends Node3D
## A critic. Rates every smoke shape it can see and keeps the best score on a slate.

const BEST_KEY: String = "skull_best"
const JUDGE_SECONDS: float = 1.7
## Shapes blown sooner than this after a verdict only get a number.
const SHORT_SECONDS: float = 6.0
## Smoke beyond the arch is out of its sight.
const BALCONY_Z: float = -5.4
const IMPRESSED: int = 8
## Ten is not given.
const HIGHEST: int = 9
const THREAD_POINTS: int = 2
## What a ring through a ring is worth when nothing was being judged.
const THREAD_BASE: int = 5
const NUMBERS: Array[String] = [
	"Zero", "One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight", "Nine",
]
## Points for difficulty. Anything not listed gets 1.
const DIFFICULTY: Dictionary[StringName, float] = {
	&"ring": 0.0, &"leapfrog": 1.0, &"ship": 2.0, &"jellyfish": 2.0, &"dragon": 3.0,
}
const JAW_OPEN: float = 0.38
const EYE_GLOW: float = 1.4

var _best: int = 0
var _score: int = 0
var _judge_in: float = 0.0
var _last_shape: StringName
var _since_verdict: float = 100.0
var _flare: float = 0.0
var _eye_material: ShaderMaterial

@onready var _talker: Talker = $Talker
@onready var _head: Node3D = %Head
@onready var _jaw: Node3D = %Jaw
@onready var _slate: Label3D = %SlateText
@onready var _chalk: AudioStreamPlayer3D = %Chalk


func _ready() -> void:
	_best = int(Progress.recall(BEST_KEY, 0))
	Progress.saving.connect(func() -> void: Progress.remember(BEST_KEY, _best))
	_show_best()
	Party.room.share(self, {&"best": [TYPE_INT]})
	var eyes: Array[Node] = %Eyes.get_children()
	_eye_material = (eyes[0] as MeshInstance3D).material_override.duplicate() as ShaderMaterial
	for eye: Node in eyes:
		(eye as MeshInstance3D).material_override = _eye_material
	($Interactable as Interactable).interacted.connect(func() -> void: _talker.say_about(&"chat"))
	Events.smoke_exhaled.connect(_on_smoke_exhaled)
	Events.smoke_threaded.connect(_on_smoke_threaded)


func _process(delta: float) -> void:
	_since_verdict += delta
	if _judge_in > 0.0:
		_judge_in -= delta
		if _judge_in <= 0.0:
			_give_verdict()
	var smoke: SmokeShape = Gaze.nearest_smoke(get_tree(), global_position, 7.0)
	var target: Vector3 = smoke.global_position if smoke else Party.nearest_eyes(global_position)
	Gaze.follow(_head, target, Vector2(0.95, 0.4), 1.6, delta)
	_jaw.rotation.x = _talker.mouth * JAW_OPEN
	_flare = move_toward(_flare, 0.0, delta * 0.4)
	_eye_material.set_shader_parameter("emission_energy", EYE_GLOW * (1.0 + _talker.mouth * 0.8 + _flare * 3.0))


## Long draws, hard shapes and variety score well.
func score(shape: StringName, charge: float) -> int:
	var difficulty: float = DIFFICULTY.get(shape, 1.0)
	var variety: float = -1.0 if shape == _last_shape else 1.0
	return clampi(roundi(1.0 + charge * 4.0 + difficulty + variety), 1, HIGHEST)


func _on_smoke_exhaled(shape: SmokeShape, charge: float) -> void:
	if shape.global_position.z < BALCONY_Z:
		if _since_verdict > SHORT_SECONDS and _talker.can_be_heard():
			_since_verdict = 0.0
			_talker.say_about(&"unseen")
		return
	_score = score(shape.data.id, charge)
	_last_shape = shape.data.id
	_judge_in = JUDGE_SECONDS


## Flying through a ring improves whatever was being judged.
func _on_smoke_threaded(shape: SmokeShape, _hoop: SmokeShape) -> void:
	if shape.global_position.z < BALCONY_Z:
		return
	if _judge_in <= 0.0:
		_score = THREAD_BASE
	_score = mini(_score + THREAD_POINTS, HIGHEST)
	_judge_in = JUDGE_SECONDS


func _give_verdict() -> void:
	var number: String = NUMBERS[_score]
	if _score >= IMPRESSED:
		_flare = 1.0
		Events.happened.emit(&"skull_impressed")
	if _score > _best:
		perform(&"best", [_score], true)
		Party.room.tell(self, &"best", [_score])
	if _since_verdict < SHORT_SECONDS and _score < IMPRESSED:
		_talker.say("%s." % number)
	else:
		_talker.say_about(_verdict_topic(), {"score": number})
	_since_verdict = 0.0


func perform(_action: StringName, args: Array, _mine: bool) -> void:
	var better: int = clampi(args[0], 0, HIGHEST)
	if better > _best:
		_best = better
		_show_best()
		_chalk.play()


func _verdict_topic() -> StringName:
	if _score == HIGHEST:
		return &"nine"
	if _score >= 7:
		return &"good"
	return &"fair" if _score >= 4 else &"poor"


func _show_best() -> void:
	_slate.text = "best\n%d/10" % _best if _best > 0 else "best\n-"

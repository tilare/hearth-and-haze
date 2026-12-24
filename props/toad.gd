class_name Toad
extends Node3D
## A fat philosopher, formerly of somewhere. Gives away its venom once, to those who keep asking.

const VISITS_KEY: String = "toad_visits"
const GIFT_VISIT: int = 3
const GIFT_REMARK: String = "The toad reaches somewhere, and produces a vial."
const CROAK_GAP: Vector2 = Vector2(14.0, 40.0)
const CROAK_SECONDS: float = 0.8
const FLY_GAP: Vector2 = Vector2(35.0, 90.0)
const FLY_SECONDS: float = 6.0
const TONGUE_SECONDS: float = 0.24
const WATER_SECONDS: float = 0.7
const BLINK_SECONDS: float = 0.5
const WALTZ_TOPIC: StringName = &"melody:toads_waltz"
const WALTZ_LEAN: float = 0.13
## Cosine of how far from the middle of the view counts as not being looked at.
const UNWATCHED: float = 0.88

var _visits: int = 0
var _time: float = 0.0
var _croak_in: float
var _croak: float = 0.0
var _blink_in: float = 3.0
var _fly_in: float
var _fly_left: float = 0.0
## Counts down from 1 while the tongue is out.
var _tongue_out: float = 0.0
var _caught_at: Vector3
var _soaked: float = 0.0
## Progress of the waltz, or 1 when there is none.
var _waltz: float = 1.0
var _dancing: float = 0.0

@onready var _talker: Talker = $Talker
@onready var _mouth: Node3D = %Mouth
@onready var _head: Node3D = %Head
@onready var _torso: Node3D = %Torso
@onready var _sac: Node3D = %Sac
@onready var _lids: Array[Node3D] = [%LeftLid, %RightLid]
@onready var _lip: Node3D = %Lip
@onready var _fly: Node3D = %Fly
@onready var _tongue: Node3D = %Tongue
@onready var _croak_sound: AudioStreamPlayer3D = %Croak
@onready var _waltz_music: AudioStreamPlayer3D = %WaltzMusic


func _ready() -> void:
	_visits = int(Progress.recall(VISITS_KEY, 0))
	Progress.saving.connect(func() -> void: Progress.remember(VISITS_KEY, _visits))
	Party.room.share(self, {&"consult": []})
	($Interactable as Interactable).interacted.connect(func() -> void: Party.room.ask(self, &"consult"))
	($Waterable as Waterable).watered.connect(_on_watered)
	Events.melody_played.connect(_on_melody_played)
	_croak_in = randf_range(CROAK_GAP.x, CROAK_GAP.y)
	_fly_in = randf_range(FLY_GAP.x, FLY_GAP.y)
	_fly.hide()
	_tongue.hide()


func _process(delta: float) -> void:
	_time += delta
	Gaze.follow(_head, Party.nearest_eyes(_head.global_position), Vector2(0.5, 0.22), 1.0, delta)
	_sing(delta)
	_blink(delta)
	_not_dance(delta)
	if _tongue_out > 0.0:
		_flick_tongue(delta)
	else:
		_tempt_with_fly(delta)
	var breath: float = sin(_time * 1.3) * 0.018
	_torso.scale = Vector3(1.0 + breath, 1.0 + breath * 0.6, 1.0 + breath)
	_lip.scale.y = 1.0 + _talker.mouth * 5.0
	_sac.scale = Vector3.ONE * (0.55 + 0.85 * sin(_croak * PI) + 0.16 * _talker.mouth)


## The first three visits are one conversation, which ends in a gift. Anybody may carry it on.
func perform(_action: StringName, _args: Array, mine: bool) -> void:
	_visits += 1
	if mine and (_visits > GIFT_VISIT or not _talker.say_about(StringName("visit_%d" % _visits))):
		_talker.say_about(&"chat")
	if mine and _visits == GIFT_VISIT:
		Events.remarked.emit(GIFT_REMARK)
	if _visits >= GIFT_VISIT:
		# Ignored if the vial is already on the table.
		Events.venom_given.emit(_mouth.global_position)


func _on_watered(seconds: float) -> void:
	var before: float = _soaked
	_soaked += seconds
	if before < WATER_SECONDS and _soaked >= WATER_SECONDS:
		_soaked = 4.0
		_talker.say_about(&"watered")


func _on_melody_played(melody: MelodyData) -> void:
	if melody.moment() != WALTZ_TOPIC:
		return
	if _waltz >= 1.0:
		_waltz = 0.0
		_waltz_music.play()
	if _talker.can_be_heard() and not Party.shown.is_echo:
		_talker.say_about(WALTZ_TOPIC)


## The toad does not dance. It certainly does not do so whenever nobody is looking.
func _not_dance(delta: float) -> void:
	_waltz = minf(_waltz + delta / Waltz.SECONDS, 1.0)
	var camera: Transform3D = get_viewport().get_camera_3d().global_transform
	var watched: bool = (_head.global_position - camera.origin).normalized().dot(-camera.basis.z) > UNWATCHED
	var wanted: float = 0.0 if watched or _waltz >= 1.0 else 1.0
	_dancing = move_toward(_dancing, wanted, delta * (9.0 if watched else 1.5))
	var lean: float = sin(Waltz.beats(_waltz) * PI / 3.0) * WALTZ_LEAN * _dancing
	_torso.rotation.z = lean
	_head.rotation.z = lean * 1.6
	_head.position.x = -sin(lean) * 0.23


## Croaks between conversations.
func _sing(delta: float) -> void:
	_croak = maxf(_croak - delta / CROAK_SECONDS, 0.0)
	if _talker.talking:
		return
	_croak_in -= delta
	if _croak_in <= 0.0:
		_croak_in = randf_range(CROAK_GAP.x, CROAK_GAP.y)
		_croak = 1.0
		_croak_sound.pitch_scale = randf_range(0.88, 1.05)
		_croak_sound.play()


## Slow blinks, as if each were being considered. Water makes it blissful.
func _blink(delta: float) -> void:
	_soaked = maxf(_soaked - delta * 0.15, 0.0)
	_blink_in -= delta
	if _blink_in < -BLINK_SECONDS:
		_blink_in = randf_range(3.0, 9.0)
	var shut: float = sin(clampf(-_blink_in / BLINK_SECONDS, 0.0, 1.0) * PI)
	var drowsy: float = 0.3 + 0.45 * minf(_soaked, 1.0)
	for lid: Node3D in _lids:
		lid.rotation.x = lerpf(-1.35, 1.0, maxf(shut, drowsy))


## Now and then a fly comes by, and makes its last mistake.
func _tempt_with_fly(delta: float) -> void:
	if not _fly.visible:
		_fly_in -= delta
		if _fly_in <= 0.0:
			_fly_in = randf_range(FLY_GAP.x, FLY_GAP.y)
			_fly_left = FLY_SECONDS
			_fly.show()
		return
	_fly_left -= delta
	var angle: float = _time * 2.6
	var closing: float = clampf(1.0 - _fly_left / FLY_SECONDS, 0.0, 1.0)
	_fly.position = Vector3(
			sin(angle) * lerpf(0.9, 0.3, closing),
			0.95 + 0.12 * sin(_time * 5.3) + 0.05 * sin(_time * 17.0),
			0.5 + 0.18 * cos(angle * 1.3))
	if _fly_left <= 0.0 and not _talker.talking:
		_caught_at = _fly.global_position
		_tongue_out = 1.0


func _flick_tongue(delta: float) -> void:
	_tongue_out = maxf(_tongue_out - delta / TONGUE_SECONDS, 0.0)
	var tip: Vector3 = _mouth.global_position.lerp(_caught_at, sin(_tongue_out * PI))
	if _tongue_out < 0.5:
		_fly.global_position = tip
	var length: float = _mouth.global_position.distance_to(tip)
	_tongue.visible = length > 0.02
	if _tongue.visible:
		_tongue.look_at_from_position(_mouth.global_position, tip, Vector3.UP)
		_tongue.scale = Vector3(1.0, 1.0, length)
	if is_zero_approx(_tongue_out):
		_fly.hide()
		_tongue.hide()

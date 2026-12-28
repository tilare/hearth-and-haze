class_name Guest
extends Node3D
## Another player's wizard. What arrives over the network comes in jerks, so it is shown a
## moment late and drawn as what lies between two messages.

## How late, in milliseconds: two messages may get lost before anything stutters.
const DELAY: float = 120.0
const KEPT: int = 32
## Further than this in one step is not walking.
const JUMP: float = 2.0
## Two wizards closer than this give way.
const ELBOW_ROOM: float = 0.55
const PUSH: float = 2.2
const NAME_REACH: float = 4.5
const NAME_ANGLE: float = 0.22
const NAME_ABOVE: float = 0.62
const STEP_DB: float = -8.0
const STRIDE: float = 1.45
## Lower than the eyes, if nobody has looked at the mouth yet.
const MOUTH_BELOW: float = 0.14
## Somebody tiny can be aimed at from above as if they were at least this share of whoever looks.
const EASY_TO_FIND: float = 0.4
const HAND_OVER: String = "Pass the joint to %s"

var id: int = 0
var wizard_name: String = ""
## Whether they have only just come, and appear before everybody's eyes.
var arrives: bool = false

var _times: PackedFloat64Array = PackedFloat64Array()
var _states: Array[WizardState] = []
## How far this clock is ahead of theirs, counting the quickest message so far.
var _ahead: float = INF
## How far they are settled on something that drives.
var _riding: float = 0.0
var _walked: float = 0.0
var _was_at: Vector3
var _named: float = 0.0
var _arrival: Arrival
var _emote: Vector2i
var _emote_since: float = 0.0

@onready var body: Reflection = $Reflection
@onready var hands: GuestHands = $Hands
@onready var _reach: Interactable = $Reach
@onready var _exhale: AudioStreamPlayer3D = $Exhale
@onready var _name_label: Label3D = $Name
@onready var _step_sound: AudioStreamPlayer3D = $StepSound
@onready var _emote_sound: EmoteSound = $EmoteSound
@onready var _seen: VisibleOnScreenNotifier3D = $Seen


func _ready() -> void:
	# Nothing is known yet about where they are.
	hide()
	_reach.interacted.connect(_reach_out)


func introduce(called: String, worn: Dictionary) -> void:
	wizard_name = called
	_name_label.text = called
	body.dress(WizardClothing.worn_from(worn))


func receive(at: int, state: WizardState) -> void:
	if not _times.is_empty() and at <= _times[-1]:
		return
	_ahead = minf(_ahead, Time.get_ticks_msec() - at)
	_times.append(at)
	_states.append(state)
	if _states.size() > KEPT:
		_times.remove_at(0)
		_states.remove_at(0)


func _process(delta: float) -> void:
	if _states.is_empty():
		return
	show()
	_show_at(Time.get_ticks_msec() - _ahead - DELAY)
	if arrives:
		arrives = false
		_arrival = Arrival.begin(get_parent(), body.state.feet, body.figure())
	# The clocks drift apart a little, and a road may become longer.
	_ahead += delta * 0.5
	var state: WizardState = body.state
	_ride_along(state, delta)
	global_position = state.feet
	hands.update(state, delta)
	if state.seat and state.seat.get_parent().has_method(&"follow_swing"):
		state.seat.get_parent().call(&"follow_swing", state.swing)
	_seen.global_position = state.eyes
	body.watched = _seen.is_on_screen()
	_offer_reach(state)
	_walk(state)
	_hear_emote(state, delta)
	_show_name(delta)


## Whatever drives is somewhere else by the time a message about its passenger is here, so
## they go by where it is on this computer.
func _ride_along(state: WizardState, delta: float) -> void:
	_riding = move_toward(_riding, 1.0, delta * 1.2) if state.seat and state.seat.turns_along else 0.0
	if _riding == 0.0:
		return
	var there: Vector3 = state.eyes.lerp(state.seat.eye.global_position, smoothstep(0.0, 1.0, _riding))
	state.feet += there - state.eyes
	state.eyes = there


func _show_at(moment: float) -> void:
	var next: int = 0
	while next < _times.size() and _times[next] < moment:
		next += 1
	if next == 0 or next == _times.size():
		var only: WizardState = _states[mini(next, _states.size() - 1)]
		body.state.blend(only, only, 1.0)
		return
	var from: WizardState = _states[next - 1]
	var to: WizardState = _states[next]
	var weight: float = inverse_lerp(_times[next - 1], _times[next], moment)
	if from.feet.distance_to(to.feet) > JUMP:
		weight = 1.0
	body.state.blend(from, to, weight)


## Smoke leaves the mouth one sees, in the direction they look.
func breathe(shape: StringName, charge: float, tint: Color) -> void:
	var lips: Vector3 = mouth()
	_exhale.global_position = lips
	_exhale.pitch_scale = lerpf(1.25, 0.9, charge)
	_exhale.play()
	Party.own_player().tricks().blow_for(shape, charge, tint, Transform3D(hands.global_basis.orthonormalized() * body.state.size, lips))


## Where the mouth is, also while nobody looks at it.
func mouth() -> Vector3:
	if body.lips_at.distance_to(body.state.eyes) < 1.0:
		return body.lips_at
	return body.state.eyes + Vector3.DOWN * MOUTH_BELOW * body.state.size


## There is a reason to reach out with a joint in the hand, or with both hands in the clouds.
func _offer_reach(state: WizardState) -> void:
	_reach.global_position = state.eyes + Vector3.DOWN * 0.45 * state.size
	var passes: bool = Party.shown.has_joint()
	_reach.prompt = (HAND_OVER if passes else Closeness.ASK) % wizard_name
	_reach.enabled = visible and not state.reading and not state.adrift and (not state.held if passes else Party.closeness.can_hug(id))
	# As large as they are, or somebody tiny would stand inside it and never find it.
	var player: Player = Party.own_player()
	_reach.scale = Vector3.ONE * (maxf(state.size, player.size * EASY_TO_FIND) if player and _reach.enabled else state.size)


func _reach_out() -> void:
	if Party.shown.has_joint():
		Party.shown.pass_joint(id)
	else:
		Party.closeness.ask(id)


func _walk(state: WizardState) -> void:
	var step: float = Vector2(state.feet.x - _was_at.x, state.feet.z - _was_at.z).length()
	_was_at = state.feet
	if not state.walking or not state.on_floor or step > JUMP:
		return
	_walked += step
	if _walked > STRIDE * state.size:
		_walked = 0.0
		_step_sound.pitch_scale = lerpf(1.5, 1.0, inverse_lerp(Player.TINY_SIZE, 1.0, state.size))
		_step_sound.max_db = lerpf(Player.TINY_STEP_DB, STEP_DB, inverse_lerp(Player.TINY_SIZE, 1.0, state.size))
		_step_sound.play()


func _hear_emote(state: WizardState, delta: float) -> void:
	var now: Vector2i = Vector2i(state.emote, state.emote_turn)
	_emote_since = _emote_since + delta if now == _emote else 0.0
	_emote = now
	_emote_sound.global_position = state.eyes + Vector3.DOWN * 0.5 * state.size
	_emote_sound.follow(Emotes.name_of(state.emote), _emote_since, state.held.item if state.held else null)


## How many milliseconds the clock here is ahead of theirs.
func clock_ahead() -> float:
	return _ahead if is_finite(_ahead) else 0.0


## Only for whoever looks at them from nearby.
func _show_name(delta: float) -> void:
	var camera: Camera3D = get_viewport().get_camera_3d()
	var above: Vector3 = body.state.eyes + Vector3.UP * NAME_ABOVE * body.state.size
	var toward: Vector3 = body.state.eyes - camera.global_position
	var looked_at: bool = toward.length() < NAME_REACH and toward.angle_to(-camera.global_basis.z) < NAME_ANGLE
	# Not before there is somebody to be called that.
	looked_at = looked_at and not is_instance_valid(_arrival)
	_named = move_toward(_named, 1.0 if looked_at else 0.0, delta * 4.0)
	_name_label.visible = _named > 0.0
	_name_label.global_position = above
	# Smaller over somebody small, or it would hide all who sit beside them.
	_name_label.scale = Vector3.ONE * lerpf(0.35, 1.0, body.state.size)
	_name_label.modulate.a = _named
	_name_label.outline_modulate.a = _named


func push_at(place: Vector3) -> Vector3:
	var state: WizardState = body.state
	if not visible or not state.walking or absf(place.y - state.feet.y) > 1.2:
		return Vector3.ZERO
	var away: Vector3 = Vector3(place.x - state.feet.x, 0.0, place.z - state.feet.z)
	var near: float = 1.0 - away.length() / (ELBOW_ROOM * state.size)
	if near <= 0.0:
		return Vector3.ZERO
	return (away.normalized() if away.length() > 0.01 else Vector3.RIGHT) * near * PUSH

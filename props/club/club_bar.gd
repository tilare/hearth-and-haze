class_name ClubBar
extends Node3D
## The bar of the Squeakeasy: beer from an acorn, joints that somebody keeps rolling, a soda fountain, and a pipe. All of
## it is here for whoever comes with empty hands, and stays here when they leave. Everybody has
## their own, as upstairs.

const POUR_SECONDS: float = 1.7
const MOVE_SECONDS: float = 0.4

var _busy: bool = false

@onready var _barrel: Interactable = $Barrel
@onready var _cap: Interactable = $Cap
@onready var _keeper_use: Interactable = $Keeper/Interactable
@onready var _keeper: ClubMouse = $Keeper/Mouse
@onready var _talker: Talker = $Keeper/Talker
@onready var _mug_home: ItemHome = %MugHome
@onready var _joint_home: ItemHome = %JointHome
@onready var _pipe_home: ItemHome = %PipeHome
@onready var _bliss_home: ItemHome = %BlissHome
@onready var _bliss: BlissDose = $Bliss
@onready var _mug: Tankard = _mug_home.item as Tankard
@onready var _joint: Joint = _joint_home.item as Joint
@onready var _pour_spot: Node3D = %PourSpot
@onready var _tap: BeerTap = %Tap
@onready var _roller: ClubRoller = $Roller
@onready var _fizzer: ClubFizzer = $Fizzer


func _ready() -> void:
	_barrel.interacted.connect(_pour)
	_cap.interacted.connect(_take_joint)
	_keeper_use.interacted.connect(_ask)
	_joint_home.taken.connect(_hand_over_joint)
	_joint_home.returned.connect(_put_out_joint)
	_pipe_home.taken.connect(func() -> void: _talker.say_about(&"pipe"))
	_fizzer.asked.connect(_ask_for_bliss)
	_put_out_joint()


func live(delta: float) -> void:
	_roller.live(delta)
	_fizzer.live(delta)
	_keeper.live(Party.nearest_eyes(_keeper.global_position), delta, _talker.mouth)


## Whether this belongs here, and stays when its holder leaves.
func owns(home: ItemHome) -> bool:
	return home == _mug_home or home == _joint_home or home == _pipe_home or home == _bliss_home


func _ask() -> void:
	if _busy:
		return
	if _mug.fill > 0.5:
		_talker.say_about(&"chat")
	else:
		_pour()


func _pour() -> void:
	if _busy:
		return
	if _mug.fill > 0.99:
		_talker.say_about(&"full")
		return
	_set_busy(true)
	_talker.say_about(&"beer")
	var away: bool = _mug_home.is_away()
	Events.put_away_requested.emit()
	if away:
		await _mug_home.returned
	_mug_home.interactable.enabled = false
	var under_tap: Tween = create_tween().set_trans(Tween.TRANS_SINE)
	under_tap.tween_property(_mug, "global_transform", _pour_spot.global_transform, MOVE_SECONDS)
	await under_tap.finished
	await _tap.pour(_mug, POUR_SECONDS)
	_mug_home.request()
	_set_busy(false)


## She mixes one for whoever may have one, and talks to everybody else.
func _ask_for_bliss() -> void:
	var has_enough: bool = Trips.current == _bliss.trip and not Trips.is_again(_bliss.trip)
	if has_enough or not _bliss.interactable.enabled:
		_fizzer.say(&"chat")
	else:
		_bliss.take()


func _take_joint() -> void:
	if _busy or _joint_home.is_away():
		return
	if _roller.count() == 0:
		_roller.say(&"none")
		return
	# Straight out of its place on the tray.
	_joint_home.position = _roller.transform * ClubRoller.place(_roller.count() - 1)
	_joint_home.request()


func _hand_over_joint() -> void:
	_joint.left = 1.0
	_joint.visible = true
	_roller.take()
	_roller.say(&"joint")
	# What is left of it goes into the ashes.
	_rest_in_ashes.call_deferred()


func _rest_in_ashes() -> void:
	if _joint_home.is_away():
		_joint_home.position = _roller.transform * ClubRoller.ASHES


func _put_out_joint() -> void:
	if _joint.visible and _joint.left > 0.99:
		_roller.give_back()
	_joint.left = 1.0
	_joint.visible = false


func _set_busy(value: bool) -> void:
	_busy = value
	_barrel.enabled = not value
	_cap.enabled = not value
	_keeper_use.enabled = not value

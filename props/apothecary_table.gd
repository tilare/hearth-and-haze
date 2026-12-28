class_name ApothecaryTable
extends Node3D
## Beer from the keg, joints from the tray, and the toad's venom once it is given.
## Finished drinks and joints leave traces. The other substances are Dose nodes.

const POUR_SECONDS: float = 1.9
const MOVE_SECONDS: float = 0.45
const ASH_PER_JOINT: float = 0.18

const VENOM_KEY: String = "toad_venom_given"
const VENOM_SECONDS: float = 2.2

var _busy: bool = false
var _beers: int = 0
var _ash: float = 0.0

@onready var _keg: Interactable = $Keg
@onready var _tray: Interactable = $Tray
@onready var _tankard_home: ItemHome = %TankardHome
@onready var _joint_home: ItemHome = %JointHome
@onready var _tankard: Tankard = _tankard_home.item as Tankard
@onready var _joint: Joint = _joint_home.item as Joint
@onready var _pour_spot: Node3D = %PourSpot
@onready var _tap: BeerTap = %Tap
@onready var _rings: Node3D = %BeerRings
@onready var _ash_pile: Node3D = %Ash
@onready var _sparkle: GPUParticles3D = %Sparkle
@onready var _vial: Node3D = %VenomVial
@onready var _venom: Interactable = $ToadVenom
@onready var _roll_sound: AudioStreamPlayer3D = %RollSound


func _ready() -> void:
	_recall()
	Progress.saving.connect(_remember)
	_keg.interacted.connect(_pour)
	_tray.interacted.connect(_use_tray)
	Events.venom_given.connect(_receive_venom)
	_show_venom(Progress.has(VENOM_KEY))
	_joint_home.returned.connect(_on_joint_returned)
	Party.room.share(self, {&"beer": [], &"joint": []})
	Events.beer_finished.connect(_leave_trace.bind(&"beer"))
	Events.joint_finished.connect(_leave_trace.bind(&"joint"))


## Rings, ash, and whatever was left in the mug and on the tray.
func _recall() -> void:
	_beers = int(Progress.recall("beer_rings", 0))
	for index: int in _rings.get_child_count():
		(_rings.get_child(index) as Node3D).visible = index < _beers
	_ash = float(Progress.recall("ash", 0.0))
	_show_ash()
	_tankard.fill = float(Progress.recall("tankard_fill", 0.0))
	_joint.left = float(Progress.recall("joint_left", 0.0))
	_on_joint_returned()


func _remember() -> void:
	Progress.remember("beer_rings", _beers)
	Progress.remember("ash", _ash)
	Progress.remember("tankard_fill", _tankard.fill)
	Progress.remember("joint_left", _joint.left)


func _pour() -> void:
	if _busy:
		return
	if _tankard.fill > 0.99:
		Events.remarked.emit("It is full. Admirable instinct, though.")
		return
	_set_busy(true)
	await _bring_home(_tankard_home)
	_tankard_home.interactable.enabled = false
	var under_tap: Tween = create_tween().set_trans(Tween.TRANS_SINE)
	under_tap.tween_property(_tankard, "global_transform", _pour_spot.global_transform, MOVE_SECONDS)
	await under_tap.finished
	await _tap.pour(_tankard, POUR_SECONDS)
	_tankard_home.request()
	_set_busy(false)


func _use_tray() -> void:
	if _busy:
		return
	if not _joint_home.is_away() and not _joint.is_finished():
		_joint_home.request()
		return
	_set_busy(true)
	await _bring_home(_joint_home)
	_joint.left = 1.0
	_joint.visible = true
	_joint.scale = Vector3.ONE * 0.05
	_roll_sound.play()
	_sparkle.restart()
	var rolling: Tween = create_tween().set_trans(Tween.TRANS_SINE)
	rolling.tween_property(_joint, "position:y", 0.14, 0.7)
	rolling.parallel().tween_property(_joint, "scale", Vector3.ONE, 0.9)
	rolling.parallel().tween_property(_joint, "rotation:z", TAU * 3.0, 1.3).set_ease(Tween.EASE_OUT)
	await rolling.finished
	_joint_home.request()
	_set_busy(false)


## Somebody hands the player theirs, from where their hands are. It takes the place of the own one.
func receive_joint(left: float, from: Transform3D) -> bool:
	if _busy or _joint_home.is_away():
		return false
	_joint.left = left
	_joint.visible = true
	_joint.global_transform = from
	_joint_home.request()
	return true


func _bring_home(home: ItemHome) -> void:
	var away: bool = home.is_away()
	# Also cancels an item that is waiting for the hand to be free.
	Events.put_away_requested.emit()
	if away:
		await home.returned


func _on_joint_returned() -> void:
	# A finished one goes into the ash.
	_joint.visible = not _joint.is_finished()
	_tray.prompt = "Roll a joint" if _joint.is_finished() else "Take the joint"


## What was had in the club leaves none up here.
func _leave_trace(kind: StringName) -> void:
	if not Codex.holds(MouseClub.STATE):
		Party.room.ask(self, kind)


## The traces of everybody's evening end up on the same table.
func perform(action: StringName, _args: Array, _mine: bool) -> void:
	if action == &"beer":
		_leave_ring()
	else:
		_leave_ash()


func _leave_ring() -> void:
	if _beers < _rings.get_child_count():
		(_rings.get_child(_beers) as Node3D).show()
	_beers += 1


func _leave_ash() -> void:
	_ash = minf(_ash + ASH_PER_JOINT, 1.0)
	_show_ash()


## The vial floats over from the toad, once, and stays.
func _receive_venom(from: Vector3) -> void:
	if Progress.has(VENOM_KEY):
		return
	Progress.discover(VENOM_KEY)
	var home: Vector3 = _vial.global_position
	_vial.show()
	var drift: Tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	drift.tween_method(func(along: float) -> void:
		_vial.global_position = from.lerp(home, along) + Vector3.UP * sin(along * PI) * 0.45
		_vial.rotation.y = along * TAU, 0.0, 1.0, VENOM_SECONDS)
	drift.tween_callback(_show_venom.bind(true))


func _show_venom(given: bool) -> void:
	_vial.visible = given
	_venom.enabled = given


func _show_ash() -> void:
	_ash_pile.visible = _ash > 0.0
	_ash_pile.scale = Vector3.ONE * lerpf(0.4, 1.0, _ash)


func _set_busy(value: bool) -> void:
	_busy = value
	_keg.enabled = not value
	_tray.enabled = not value

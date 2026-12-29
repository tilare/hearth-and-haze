class_name ClubRoller
extends Node3D
## Whoever rolls the joints of the bar, and the tray they lie on. What is taken is rolled anew. Its
## origin is the foot of the tray, with the mouse at +X. Everybody has a tray of their own, like the joint.

## How long one takes, with a full tray and with a nearly empty one.
const SECONDS_CALM: float = 17.0
const SECONDS_BUSY: float = 9.0
const PLACES: int = 8
const FULL_AT_FIRST: int = 6
const PLACE_X: float = -0.0247
const PLACE_Y: float = 0.0088
const PLACE_STEP: float = 0.0066
## The cap for what is left over. See tray() in dev/props36/make_club.py.
const ASHES: Vector3 = Vector3(-0.0245, 0.0105, -0.0425)
## Where the right hand lets go, and how the joint flies from there to its place.
const LETS_GO: Vector3 = Vector3(0.0170, 0.0220, -0.0070)
const TOSS_SECONDS: float = 0.42
const TOSS_HEIGHT: float = 0.012
## Shares of the way through one joint. ClubMouse's shader moves the hands at the same times.
const HAS_PAPER: float = 0.255
const IS_ROLLED: float = 0.46
const IS_DONE: float = 0.90
## Close enough to be looked at while there is time for it.
const NOTICES: float = 0.45

@export var paper: Mesh
@export var rolled: Mesh

var _share: float = 0.3
## How many lie there.
var _ready_ones: int = FULL_AT_FIRST
var _toss: float = -1.0

@onready var _mouse: ClubMouse = $Mouse
@onready var _talker: Talker = $Talker
@onready var _use: Interactable = $Interactable
@onready var _flying: MeshInstance3D = %Flying
@onready var _joints: Array[Node] = %Joints.get_children()


func _ready() -> void:
	_use.interacted.connect(_talker.say_about.bind(&"chat"))
	for index: int in _joints.size():
		(_joints[index] as Node3D).position = place(index)
	_show_joints()


static func place(index: int) -> Vector3:
	return Vector3(PLACE_X, PLACE_Y, (index - (PLACES - 1) * 0.5) * PLACE_STEP)


func count() -> int:
	return _ready_ones


## Takes the last one away and says where it lay, in the frame of this node.
func take() -> Vector3:
	_ready_ones -= 1
	_show_joints()
	return place(_ready_ones)


## Somebody did not want it after all.
func give_back() -> void:
	_ready_ones = mini(_ready_ones + 1, PLACES)
	_show_joints()


func say(topic: StringName) -> void:
	_talker.say_about(topic)


func live(delta: float) -> void:
	var empty: float = 1.0 - float(_ready_ones) / PLACES
	var before: float = _share
	_share += delta / lerpf(SECONDS_CALM, SECONDS_BUSY, smoothstep(0.1, 0.6, empty))
	if before < IS_DONE and _share >= IS_DONE:
		_toss = 0.0
	_share = fposmod(_share, 1.0)
	_mouse.roll(_share)
	if _share < HAS_PAPER or _share >= IS_DONE:
		_mouse.hold(null, false)
	else:
		_mouse.hold(paper if _share < IS_ROLLED else rolled, false)
	_mouse.notices = NOTICES if _share > IS_DONE or _talker.mouth > 0.0 else 0.0
	_mouse.live(Party.nearest_eyes(_mouse.global_position), delta, _talker.mouth)
	_fly(delta)


## Into the next free place, or, if there is none, under the counter for later.
func _fly(delta: float) -> void:
	_flying.visible = _toss >= 0.0
	if _toss < 0.0:
		return
	_toss += delta / TOSS_SECONDS
	var is_full: bool = _ready_ones >= PLACES
	var there: Vector3 = Vector3(LETS_GO.x + 0.028, -0.03, LETS_GO.z - 0.02) if is_full else place(_ready_ones)
	var share: float = clampf(_toss, 0.0, 1.0)
	_flying.position = LETS_GO.lerp(there, share) + Vector3.UP * (sin(share * PI) * TOSS_HEIGHT)
	_flying.rotation.y = lerpf(-PI * 0.5, 0.0, smoothstep(0.0, 1.0, share))
	if _toss >= 1.0:
		_toss = -1.0
		_flying.hide()
		if not is_full:
			_ready_ones += 1
			_show_joints()


func _show_joints() -> void:
	for index: int in _joints.size():
		(_joints[index] as Node3D).visible = index < _ready_ones

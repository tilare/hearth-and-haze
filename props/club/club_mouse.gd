class_name ClubMouse
extends MeshInstance3D
## One mouse of the Squeakeasy. The shader does the dancing, this decides which dance, where the
## head turns, and that nobody gets walked through.

enum Dance { BOUNCE, STEP, HANDS_UP, TWIST, NOD, REST, DECKS, CHEER, FOLDED }

const CHANGE_SECONDS: float = 0.7
## Who comes closer than this is made room for.
const ELBOW_ROOM: float = 0.085
const STEP_RATE: float = 6.0
const NECK: Vector2 = Vector2(1.1, 0.5)
const LOOK_RATE: float = 5.0
## Where the head is, in heights of a mouse.
const HEAD: float = 0.75

@export var dance: Dance = Dance.REST
@export_range(0.0, 1.5) var zeal: float = 1.0
@export var late: float = 0.0
## Looks at people from this far away.
@export var notices: float = 0.4
## Stays where it is, whoever comes.
@export var stands_firm: bool = false

var _next: Dance
var _changing: float = 0.0
var _look: Vector2
var _aside: Vector3
var _home: Vector3


func _ready() -> void:
	_home = position
	_next = dance
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	set_instance_shader_parameter(&"late", late)
	set_instance_shader_parameter(&"zeal", zeal)
	_show_dance()


func turn_to(new_dance: Dance) -> void:
	if new_dance == _next:
		return
	if _changing > 0.0:
		dance = _next
	_next = new_dance
	_changing = 0.001


## Once a frame, by whoever has it. `eyes` are those of the nearest wizard.
func live(eyes: Vector3, delta: float, talk: float = 0.0) -> void:
	if _changing > 0.0:
		_changing += delta / CHANGE_SECONDS
		if _changing >= 1.0:
			_changing = 0.0
			dance = _next
		_show_dance()
	var there: Vector3 = to_local(eyes) - Vector3.UP * HEAD
	var far: float = there.length() * scale.y
	var goal: Vector2 = Vector2.ZERO
	if far < notices:
		var turn: float = atan2(there.x, there.z)
		if absf(turn) < NECK.x * 1.5:
			goal = Vector2(turn, atan2(there.y, Vector2(there.x, there.z).length())).clamp(-NECK, NECK)
	_look = _look.lerp(goal, 1.0 - exp(-LOOK_RATE * delta))
	set_instance_shader_parameter(&"look", _look)
	set_instance_shader_parameter(&"talk", talk)
	if stands_firm:
		return
	var parent: Node3D = get_parent() as Node3D
	var from: Vector3 = parent.to_local(eyes)
	var away: Vector3 = Vector3(_home.x - from.x, 0.0, _home.z - from.z)
	var room: float = ELBOW_ROOM - away.length()
	var wanted: Vector3 = Vector3.ZERO
	if room > 0.0 and absf(from.y - _home.y) < 0.3:
		wanted = (away.normalized() if away.length() > 0.002 else Vector3.RIGHT) * room
	_aside = _aside.lerp(wanted, 1.0 - exp(-STEP_RATE * delta))
	position = _home + _aside


func _show_dance() -> void:
	set_instance_shader_parameter(&"dance", float(dance))
	set_instance_shader_parameter(&"next_dance", float(_next))
	set_instance_shader_parameter(&"changing", _changing)

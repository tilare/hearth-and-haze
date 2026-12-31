class_name ClubMouse
extends MeshInstance3D
## One mouse of the Squeakeasy. The shader does the dancing, this decides which dance, where the
## head turns, that nobody gets walked through, and how it gets from one place to another.

## The shader has the same list.
enum Dance {
	BOUNCE, STEP, HANDS_UP, TWIST, NOD, REST, DECKS, CHEER, FOLDED,
	WALK, CONGA, CARRY, SURF, CHAT, SIT, SLEEP, CLAP, SCRATCH, HEADPHONE, BUILD,
	ROLL, FIZZ, POLISH,
}

const CHANGE_SECONDS: float = 0.7
const CHANGE_FAST: float = 0.22
## Who comes closer than this is made room for.
const ELBOW_ROOM: float = 0.085
const STEP_RATE: float = 6.0
const NECK: Vector2 = Vector2(1.1, 0.5)
const LOOK_RATE: float = 5.0
## Where the head is, in heights of a mouse.
const HEAD: float = 0.75
## About which it is tipped over.
const MIDDLE: float = 0.45
## Nobody makes room further than this to the east, and behind the pencils not at all, for want of any.
const BAR: float = 1.165
const LOUNGE: float = 1.0
## Meters a second, and how much of a step a meter is, in radians, for a mouse 1 high.
const PACE: float = 0.150
const STEPS: float = 9.0
const TURN_RATE: float = 7.0
const ARRIVED: float = 0.004
## Climbing, as onto a seat: this much higher at the middle of the hop.
const HOP: float = 0.03
## The podium: middle and radius. Everybody walks around it, except whoever has it. See dev/props36/club_plan.py.
const PODIUM: Vector2 = Vector2(0.46, 0.02)
const PODIUM_ROOM: float = 0.205
const PODIUM_EDGE: float = 0.192
const STAGE: float = -0.785

@export var dance: Dance = Dance.REST
@export_range(0.0, 1.5) var zeal: float = 1.0
@export var late: float = 0.0
## Looks at people from this far away.
@export var notices: float = 0.4
## Stays where it is, whoever comes.
@export var stands_firm: bool = false

## Which way it faces when it stands, and how large it is.
var yaw: float
var size: float
## Changes from one dance to the next in no time.
var is_quick: bool = false
## Climbs face first, as onto the podium.
var climbs_ahead: bool = false

var _next: Dance
var _changing: float = 0.0
var _look: Vector2
var _aside: Vector3
var _home: Vector3
var _facing: float
var _way: PackedVector3Array = []
var _hop_from: Vector3
var _walked: float = 0.0
var _cup: MeshInstance3D
var _holding: float = 0.0
var _sips: bool = true
var _grasp: Vector3


func _ready() -> void:
	_home = position
	_next = dance
	size = scale.y
	yaw = basis.get_euler().y
	_facing = yaw
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	_tell(&"late", late)
	_tell(&"zeal", zeal)
	_show_dance()


func turn_to(new_dance: Dance) -> void:
	if new_dance == _next:
		return
	if _changing > 0.0:
		dance = _next
	_next = new_dance
	_changing = 0.001


## Walks there by way of these places, which are in the frame of its parent, and then faces `then`.
func go(way: PackedVector3Array, then: float) -> void:
	_way = way
	yaw = then
	_hop_from = _home


## There at once.
func put(place: Vector3, then: float) -> void:
	_way = []
	_home = place
	_aside = Vector3.ZERO
	yaw = then
	_facing = then
	position = place
	_turn()


## Somebody else moves it: a line, or many hands.
func carry(place: Vector3, turned: float, delta: float) -> void:
	_way = []
	_home = _home.lerp(place, 1.0 - exp(-14.0 * delta))
	yaw = turned


func is_walking() -> bool:
	return not _way.is_empty()


func home() -> Vector3:
	return _home


## Turned by what it stands on, without any delay.
func face(turned: float) -> void:
	yaw = turned
	_facing = lerp_angle(_facing, turned, 0.2)
	_turn()


## How far whoever works at the bar is with this joint or this drink, from 0 to 1.
func work(share: float) -> void:
	_walked = share * TAU
	_tell(&"walked", _walked)


## A drink for the right hand, or null. Whatever is not a drink never goes to the mouth.
func hold(drink: Mesh, sips: bool = true) -> void:
	_sips = sips
	if not drink:
		if _cup:
			_cup.hide()
		return
	if not _cup:
		_cup = MeshInstance3D.new()
		_cup.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_cup.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		add_child(_cup)
		_tell(&"late", late)
		_tell(&"zeal", zeal)
		_tell(&"look", _look)
		_tell(&"walked", _walked)
		_tell(&"holding", _holding)
		_show_dance()
	_cup.mesh = drink
	_cup.show()


## Once a frame, by whoever has it. `eyes` are those of the nearest wizard, `others` whoever else wants to get by.
func live(eyes: Vector3, delta: float, talk: float = 0.0, others: PackedVector3Array = []) -> void:
	_walk(delta)
	if _changing > 0.0:
		_changing += delta / (CHANGE_FAST if is_quick else CHANGE_SECONDS)
		if _changing >= 1.0:
			_changing = 0.0
			dance = _next
		_show_dance()
	_look_at(eyes, delta)
	_tell(&"talk", talk)
	var held: float = move_toward(_holding, 1.0 if _sips and _cup and _cup.visible else 0.0, delta * 2.5)
	if held != _holding:
		_holding = held
		_tell(&"holding", _holding)
	if stands_firm:
		return
	var from: Vector3 = (get_parent() as Node3D).to_local(eyes)
	var wanted: Vector3 = _away_from(from) if absf(from.y - _home.y) < 0.3 else Vector3.ZERO
	for other: Vector3 in others:
		if absf(other.y - _home.y) < 0.05 and not other.is_equal_approx(_home):
			wanted += _away_from(other)
	wanted = wanted.limit_length(ELBOW_ROOM)
	# Not into the bar, nor the stage, nor the sardine tins.
	wanted.x = minf(wanted.x, maxf(BAR - _home.x, 0.0))
	if _home.y < 0.01 and _home.z > STAGE and _home.z < 0.0:
		wanted.z = maxf(wanted.z, STAGE - _home.z)
	if _home.z > LOUNGE:
		wanted *= 0.0
	_aside = _aside.lerp(wanted, 1.0 - exp(-STEP_RATE * delta))
	position = _home + _aside
	if absf(_home.y) < 0.004:
		position = around_podium(position, PODIUM_EDGE)


## The nearest place that is not on the podium.
static func around_podium(place: Vector3, room: float) -> Vector3:
	var off: Vector2 = Vector2(place.x, place.z) - PODIUM
	if off.length() >= room:
		return place
	off = (off.normalized() if off.length() > 0.001 else Vector2.RIGHT) * room
	return Vector3(PODIUM.x + off.x, place.y, PODIUM.y + off.y)


## A step toward somewhere that goes round the podium instead of over it.
func _step_around(way: Vector3, step: float, there: Vector3) -> Vector3:
	var next: Vector3 = _home + way * step
	if absf(_home.y) > 0.004 or absf(there.y) > 0.004:
		return next
	var off: Vector2 = Vector2(next.x, next.z) - PODIUM
	if off.length() >= PODIUM_ROOM:
		return next
	var out: Vector2 = off.normalized()
	var along: Vector2 = Vector2(-out.y, out.x)
	if along.dot(Vector2(way.x, way.z)) < 0.0:
		along = -along
	var place: Vector2 = Vector2(_home.x, _home.z) + along * step
	return around_podium(Vector3(place.x, _home.y, place.y), PODIUM_ROOM)


## Tips the whole mouse over by `share`, on its back, with the head to -Z of `turned`, about its middle,
## which comes to lie at `middle`. `rolled` is how far it is tipped to one side.
func lie(middle: Vector3, turned: float, share: float, rolled: float = 0.0) -> void:
	basis = (Basis(Vector3.UP, turned) * Basis(Vector3.RIGHT, -PI * 0.5 * share) * Basis(Vector3.UP, rolled)).scaled(Vector3.ONE * size)
	position = middle - basis.y * MIDDLE
	_home = position


## Holds up what is at `there`, in the frame of its parent, with both hands: as much as `share` says.
func lift(there: Vector3, share: float) -> void:
	var grasp: Vector3 = Vector3.ZERO
	if share > 0.001:
		var off: Vector3 = basis.inverse() * (there - position)
		grasp = Vector3(clampf(off.z, 0.0, 0.42), off.y, share)
	if grasp != _grasp:
		_grasp = grasp
		_tell(&"grasp", grasp)


func stand_up(turned: float) -> void:
	yaw = turned
	_facing = turned
	_turn()


func _away_from(from: Vector3) -> Vector3:
	var away: Vector3 = Vector3(_home.x - from.x, 0.0, _home.z - from.z)
	var room: float = ELBOW_ROOM - away.length()
	if room <= 0.0:
		return Vector3.ZERO
	return (away.normalized() if away.length() > 0.002 else Vector3.RIGHT) * room


func _walk(delta: float) -> void:
	var goal: float = yaw
	if not _way.is_empty():
		var there: Vector3 = _way[0]
		var left: Vector3 = Vector3(there.x - _home.x, 0.0, there.z - _home.z)
		var step: float = PACE * delta
		if left.length() <= maxf(step, ARRIVED):
			_home = there
			_hop_from = there
			_way.remove_at(0)
		else:
			var next: Vector3 = _step_around(left.normalized(), step, there)
			goal = atan2(next.x - _home.x, next.z - _home.z)
			_home = next
			_walked = fposmod(_walked + step * STEPS / size, TAU)
			_tell(&"walked", _walked)
			var whole: float = Vector2(there.x - _hop_from.x, there.z - _hop_from.z).length()
			var share: float = 1.0 - left.length() / maxf(whole, 0.001)
			var climbs: float = there.y - _hop_from.y
			_home.y = lerpf(_hop_from.y, there.y, share)
			# Backs onto a seat instead of diving into it.
			if absf(climbs) > 0.012 and whole < 0.12:
				_home.y += sin(share * PI) * HOP
				goal = goal if climbs_ahead else yaw
	if absf(angle_difference(_facing, goal)) > 0.001:
		_facing = lerp_angle(_facing, goal, 1.0 - exp(-TURN_RATE * delta))
		_turn()


func _turn() -> void:
	basis = Basis(Vector3.UP, _facing).scaled(Vector3.ONE * size)


func _look_at(eyes: Vector3, delta: float) -> void:
	var there: Vector3 = to_local(eyes) - Vector3.UP * HEAD
	var far: float = there.length() * size
	var goal: Vector2 = Vector2.ZERO
	if far < notices:
		var turn: float = atan2(there.x, there.z)
		if absf(turn) < NECK.x * 1.5:
			goal = Vector2(turn, atan2(there.y, Vector2(there.x, there.z).length())).clamp(-NECK, NECK)
	_look = _look.lerp(goal, 1.0 - exp(-LOOK_RATE * delta))
	_tell(&"look", _look)


func _show_dance() -> void:
	_tell(&"dance", float(dance))
	_tell(&"next_dance", float(_next))
	_tell(&"changing", _changing)


func _tell(what: StringName, value: Variant) -> void:
	set_instance_shader_parameter(what, value)
	if _cup:
		_cup.set_instance_shader_parameter(what, value)

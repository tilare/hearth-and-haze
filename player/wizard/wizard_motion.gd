class_name WizardMotion
extends Node
## How the slim wizard moves. Nothing is played back: every frame the pose is worked out from what
## the wizard is doing. The feet stand on the floor where they came down and step after the body,
## so they never slide, whatever the direction. After the body come face, hands and cloth.
## Whoever uses it moves the figure and sets the variables below.

enum Posture { STANDING, CHAIR, CROSSED, LYING, ALONG }
enum { LEFT, RIGHT }

## Gestures, by how long they last.
const GESTURES: Dictionary[StringName, float] = {
	&"beard": 4.6, &"hat": 2.6, &"look": 5.0, &"yawn": 3.8, &"heels": 4.4,
	&"wave": 2.8, &"bow": 3.0, &"laugh": 3.4, &"nod": 1.3, &"shrug": 1.8,
	&"no": 1.7, &"point": 2.6, &"applaud": 3.4, &"hug": 4.0, &"finger": 2.8,
}
## Those that go on while walking.
const ON_THE_WAY: Array[StringName] = [&"wave", &"nod", &"no", &"shrug", &"point", &"finger", &"applaud", &"laugh", &"hat"]
## How often the hands meet in a second.
const CLAPS: float = 3.8
## Where the palms are and where the fingers point when they meet, left and right, fitted on the mesh
## (meet68 in dev/shot68.gd measures it); how far each goes away from there; the curl that makes fingers flat.
const CLAP_AT: Array[Vector3] = [Vector3(-0.046, 1.150, 0.330), Vector3(0.046, 1.170, 0.350)]
const CLAP_FINGERS: Array[Vector3] = [Vector3(0.045, 0.72, 0.69), Vector3(-0.045, 0.88, 0.47)]
const CLAP_AWAY: Array[Vector3] = [Vector3(0.085, -0.012, 0.0), Vector3(-0.125, 0.012, 0.0)]
const FLAT_HAND: Vector2 = Vector2(-0.39, -0.25)
## From an open hand (amount 0) to a fist (1), left and right. Curls are turned into that amount: what they begin
## at and how many make a fist, for fingers and thumb.
const FREE: Array[HandGrip] = [preload("res://player/wizard/grips/free_l.tres"), preload("res://player/wizard/grips/free_r.tres")]
const OPEN_AT: float = -0.15
const FIST: Vector2 = Vector2(1.5, 0.95)
## From the wrist to the middle of the palm, along the fingers and out of it.
const PALM: Vector2 = Vector2(0.058, 0.020)
## Where the free hand pats the thigh.
const PAT_AT: Vector3 = Vector3(0.205, 0.845, 0.06)
## Share of a clap for which the palms stay together.
const CLAP_HOLDS: float = 0.12
## What it does by itself while nobody asks anything of it.
const IDLE_GESTURES: Array[StringName] = [&"beard", &"look", &"heels", &"look", &"yawn", &"beard"]
const IDLE_GAP: Vector2 = Vector2(9.0, 22.0)

const STEP_ABOVE: float = 0.12
## Seconds for two steps, strolling and hurrying, and the share of them a foot stays down.
const CYCLE: Vector2 = Vector2(0.92, 0.56)
const DOWN: Vector2 = Vector2(0.62, 0.40)
## Faster than this in its own measures (when tiny) the feet cannot keep up, and slide.
const FASTEST: float = 4.2
const FEET_APART: float = 0.074
const TOES_OUT: float = 0.16
const SMALL_STEP_SECONDS: float = 0.26
## How far a long step may pull the hips down.
const DEEPEST: float = 0.045
const CROUCHED: float = 0.34
## The hips above what he sits on. He sinks in, and the cloth below flattens.
const HIPS_ABOVE: float = 0.06
## The beard with a sleeve beside it: to each side, and ahead of the chest.
const BEARD_ROOM: Vector2 = Vector2(0.18, 0.27)
const BLINK_SECONDS: float = 0.17
## From between the bones of the lips to what one drinks or smokes.
const LIPS: Vector3 = Vector3(0.0, 0.0, 0.030)
const SHUT: Vector2 = Vector2(0.73, -0.56)


## Where a hand goes: a place and two directions that move along with a bone.
class Reach:
	var bone: int = 0
	var place: Vector3
	## Where the fingers point and where the palm looks.
	var fingers: Vector3 = Vector3.UP
	var palm: Vector3 = Vector3.BACK
	var elbow: Vector3
	var weight: float = 0.0


class Foot:
	## In the world: where it stands, or where it left the floor.
	var stands: Vector3
	var yaw: float = 0.0
	## 0 to 1 on its way, below 0 on the floor.
	var way: float = -1.0
	var pace: float = 4.0
	var steps: bool = false
	## Now, in the space of the skeleton: the ankle, how the heel is lifted, the direction.
	var ankle: Vector3
	var heel: float = 0.0
	var aim: float = 0.0


@export var figure: WizardFigure

# ---- what the wizard does
var velocity: Vector3
var on_floor: bool = true
var crouch: float = 0.0
## Where the head points compared to the body: to its left, and down.
var look: Vector2
## Where the eyes go beyond that.
var glance: Vector2
var posture: Posture = Posture.STANDING
## The surface that is sat or lain on, above the origin of the figure.
var seat_height: float = 0.45
## What is below along the middle, from behind to ahead: heights above the origin every 5 cm, -INF where
## there is nothing. Empty for a plain seat. Written by WizardSeats.
var outline: PackedFloat32Array = []
var outline_begins: float = -0.70
## Moves by itself now and then.
var restless: bool = true
# ---- how the wizard feels, all from 0 to 1
var tired: float = 0.0
var cheer: float = 0.0
var anger: float = 0.0
var surprise: float = 0.0
var tipsy: float = 0.0
## How far the mouth is open from speaking.
var talk: float = 0.0
## A dance out of WizardDance, or empty.
var dance: StringName = &""
## Tells how many beats have passed and how many there are in a second, for a quick dance or a slow
## one. Without it he counts by himself.
var music: Callable
## Whoever is hugged wears a mantle, and the hands go under it.
var hugs_mantle: bool = false
## How far the dance has turned him around. Whoever moves the figure adds it.
var spin: float = 0.0
## What he has in his hands, if anything.
var held: WizardHeld = WizardHeld.new()
## How each hand takes hold of it, and where that arm would be in the space of the skeleton. See WizardHeld.
var grip: Array[WizardOwnArm] = [null, null]
var grip_at: Array[Transform3D] = [Transform3D.IDENTITY, Transform3D.IDENTITY]
## Lips around something.
var purse: float = 0.0
## Starts over, without swinging along from wherever it was.
var fresh: bool = true

var bones: WizardBones
var drape: WizardDrape
var gesture: StringName = &""
## Radians each wrist is bent, and by how much an arm is too short. For tests.
var strain: PackedFloat32Array = [0.0, 0.0]
var short: PackedFloat32Array = [0.0, 0.0]
var hands: Array[Reach] = [Reach.new(), Reach.new()]
var feet: Array[Foot] = [Foot.new(), Foot.new()]

var _time: float = 0.0
var _phase: float = 0.0
var _speed: float = 0.0
var _going: Vector3
var _pushed: Vector3
var _chair: float = 0.0
var _crossed: float = 0.0
var _lying: float = 0.0
var _along: float = 0.0
var _air: float = 0.0
var _fall: float = 0.0
var _squash: float = 0.0
var _squash_speed: float = 0.0
var _crouch: float = 0.0
var _shift: float = 0.0
var _shift_to: float = 0.6
var _shift_in: float = 4.0
var _was_on_floor: bool = true
var _look: Vector2
var _hips_y: float = 0.8
var _gesture_time: float = 0.0
var _idle_in: float = 8.0
var _blink_in: float = randf_range(0.6, 4.0)
var _blink: float = 0.0
var _dart: Vector2
var _dart_in: float = 1.0
var _mouth: Vector3
var _face: PackedFloat32Array = [0, 0, 0, 0, 0]
## What a gesture adds, made anew every frame.
var _bow: float = 0.0
var _head: Vector3
var _lift: float = 0.0
var _shoulders: float = 0.0
var _hat: Vector3
var _open: float = 0.0
var _round: float = 0.0
var _squint: float = 0.0
var _brows: float = 0.0
var _smile: float = 0.0
## Whether the gesture needs this hand.
var _asked: Array[bool] = [false, false]
## Where the hands lie in a seat, below whatever else they do.
var _laps: Array[Reach] = [Reach.new(), Reach.new()]
## How much of the body dances, and what.
var _danced: float = 0.0
var _dance: WizardDance = WizardDance.new()
var _beats: float = 0.0
var _curls: PackedVector2Array = [Vector2.ZERO, Vector2.ZERO]
## An outstretched finger, from 0 to 1, and which one: the index finger is 0.
var _points: PackedFloat32Array = [0.0, 0.0]
var _pointer: int = 0
## The right hand is full, so the left one does what it was asked to.
var _swaps: bool = false

# Bones by number.
var _trunk: PackedInt32Array
var _legs: Array[PackedInt32Array] = []
var _arms: Array[PackedInt32Array] = []
## The bones of each hand, and which of WizardOwnArm.DIGITS each of them is.
var _fingers: Array[PackedInt32Array] = []
var _digits: PackedInt32Array = []
var _palms: Array[Vector3] = []
## From the directions of WizardOwnArm to those of the skeleton, for a hand at rest.
var _hand_frames: Array[Quaternion] = []
var _held_weight: PackedFloat32Array = [0.0, 0.0]
## How each hand has turned around what it holds, and its elbow around the line from shoulder to wrist.
var _swivel: PackedVector2Array = [Vector2.ZERO, Vector2.ZERO]
var _last_grip: Array[WizardOwnArm] = [null, null]
var _part: Dictionary[String, int] = {}

enum { HIPS, SPINE, CHEST, NECK, HEAD }


func _ready() -> void:
	if not figure.is_node_ready():
		await figure.ready
	bones = WizardBones.new(figure.skeleton)
	_trunk = [bones.id("hips"), bones.id("spine"), bones.id("chest"), bones.id("neck"), bones.id("head")]
	for bone: String in ["jaw", "lip_up", "lip_low", "hat"]:
		_part[bone] = bones.id(bone)
	for bone: int in WizardOwnArm.DIGITS.size():
		# The last bone of a digit moves nothing, and he has none.
		if not WizardOwnArm.DIGITS[bone].ends_with("_Tip"):
			_digits.append(bone)
	for side: int in 2:
		var end: String = ".l" if side == LEFT else ".r"
		_legs.append(PackedInt32Array([bones.id("upperleg" + end), bones.id("lowerleg" + end), bones.id("foot" + end), bones.id("toes" + end)]))
		_arms.append(PackedInt32Array([bones.id("shoulder" + end), bones.id("upperarm" + end), bones.id("lowerarm" + end), bones.id("wrist" + end), bones.id("hand" + end)]))
		var digits: PackedInt32Array = []
		for bone: int in _digits:
			digits.append(bones.id(WizardOwnArm.DIGITS[bone] + end))
		_fingers.append(digits)
		for bone: String in ["eye", "lid_up", "lid_low", "brow", "brow_out", "corner", "stache", "ear"]:
			_part[bone + end] = bones.id(bone + end)
		var along: Vector3 = _finger_rest(side)
		var palm: Vector3 = Vector3(-1.0 if side == LEFT else 1.0, 0.0, 0.0)
		palm = (palm - along * palm.dot(along)).normalized()
		_palms.append(palm)
		var ahead: Vector3 = (Vector3.BACK - along * along.z).normalized()
		_hand_frames.append(Basis(ahead.cross(-along), ahead, -along).get_rotation_quaternion())
	drape = WizardDrape.new(bones)


func _finger_rest(side: int) -> Vector3:
	return (bones.rest[_arms[side][4]] - bones.rest[_arms[side][2]]).normalized()


## Begins a gesture, in place of any other.
func act(what: StringName) -> void:
	gesture = what
	_gesture_time = 0.0


## Nothing moves unless somebody calls this, once a frame, after moving the figure.
func advance(delta: float) -> void:
	delta = clampf(delta, 0.0001, 0.05)
	_time += delta
	var into: Transform3D = figure.skeleton.global_transform.affine_inverse()
	_feel(delta, into)
	_do_gesture(delta)
	_do_dance(delta)
	bones.begin()
	_step(delta, into)
	_stand(delta)
	_walk_legs()
	_hold_head(delta)
	purse = 0.0
	held.arrange(self, delta)
	_make_face(delta)
	_use_arms(delta)
	drape.seat = seat_height if _sits() > 0.55 else -INF
	drape.surface = surface
	drape.leans = _behind() > -0.45
	drape.sitting = maxf(_chair, _along)
	drape.crossed = _crossed
	drape.lying = _lying
	drape.along = _along
	drape.fresh = fresh
	drape.thick = 0.065 if figure.robe == &"Walk" else 0.0
	drape.hang(delta, figure.skeleton.global_transform, into)
	bones.commit()
	_rest_cloth()
	fresh = false


## How high whatever one sits or lies on is, that far ahead of the hips.
func surface(ahead: float) -> float:
	if outline.is_empty():
		if posture == Posture.CHAIR and (ahead > 0.24 or ahead < -0.20):
			return -INF
		return seat_height
	var at: float = (ahead - outline_begins) / 0.05
	var i: int = floori(at)
	if i < 0 or i >= outline.size() - 1:
		return -INF
	if outline[i] == -INF or outline[i + 1] == -INF:
		return outline[roundi(at)]
	return lerpf(outline[i], outline[i + 1], at - i)


## How far behind the hips a backrest begins; far below 0 without one.
func _behind() -> float:
	for k: int in range(1, 11):
		if surface(-0.05 * k) > seat_height + 0.12:
			return -0.05 * k
	return -9.0


func _rest_cloth() -> void:
	figure.lay_over(drape.folded_legs(), smoothstep(0.35, 0.9, maxf(_crossed, _along)), smoothstep(0.35, 0.9, _crossed))
	var sits: float = maxf(_chair, maxf(_crossed, _along)) * (1.0 - _lying)
	if sits < 0.5:
		figure.rest_on(0.0, 0.0, 0.0, 0.0)
		return
	var from: float = 0.0
	while from > -0.5 and surface(from - 0.05) > seat_height - 0.07 and surface(from - 0.05) < seat_height + 0.12:
		from -= 0.05
	figure.rest_on(seat_height - 0.006, from, _edge(), smoothstep(0.5, 1.0, sits))


## 1 for whoever sits or lies in any way.
func _sits() -> float:
	return maxf(maxf(_chair, _crossed), maxf(_lying, _along))


## How far ahead of the hips the seat ends.
func _edge() -> float:
	var edge: float = 0.0
	while edge < 0.6 and surface(edge + 0.05) > seat_height - 0.07:
		edge += 0.05
	return edge


static func _ease(rate: float, delta: float) -> float:
	return 1.0 - exp(-rate * delta)


static func _bent(x: float, y: float = 0.0, z: float = 0.0) -> Quaternion:
	return Quaternion.from_euler(Vector3(x, y, z))


func _feel(delta: float, into: Transform3D) -> void:
	var goes: Vector3 = into.basis * velocity
	_fall = goes.y
	goes.y = 0.0
	if posture != Posture.STANDING:
		goes = Vector3.ZERO
	var push: Vector3 = ((goes - _going) / delta).limit_length(14.0)
	_pushed = Vector3.ZERO if fresh else _pushed.lerp(push, _ease(7.0, delta))
	_going = goes
	_speed = goes.length()
	_chair = move_toward(_chair, 1.0 if posture == Posture.CHAIR else 0.0, delta * 1.25)
	_crossed = move_toward(_crossed, 1.0 if posture == Posture.CROSSED else 0.0, delta * 1.1)
	_along = move_toward(_along, 1.0 if posture == Posture.ALONG else 0.0, delta * 1.0)
	_lying = move_toward(_lying, 1.0 if posture == Posture.LYING else 0.0, delta * 0.9)
	_air = move_toward(_air, 0.0 if on_floor or posture != Posture.STANDING else 1.0, delta * (9.0 if on_floor else 6.0))
	if on_floor and not _was_on_floor:
		_squash_speed += clampf(-_landed_with, 0.6, 6.0) * 0.62
		surprise_left = 0.25
	_was_on_floor = on_floor
	if not on_floor:
		_landed_with = _fall
	_squash_speed += (-190.0 * _squash - 17.0 * _squash_speed) * delta
	_squash = clampf(_squash + _squash_speed * delta, -0.06, 0.24)
	_crouch = lerpf(_crouch, crouch, _ease(10.0, delta))
	_look = _look.lerp(look, _ease(16.0, delta))
	_shift_in -= delta
	if _shift_in <= 0.0:
		_shift_in = randf_range(5.0, 11.0)
		_shift_to = -signf(_shift_to) * randf_range(0.5, 1.0)
	_shift = lerpf(_shift, _shift_to if _speed < STEP_ABOVE else 0.0, _ease(1.8, delta))
	if fresh:
		_chair = float(posture == Posture.CHAIR)
		_crossed = float(posture == Posture.CROSSED)
		_along = float(posture == Posture.ALONG)
		_lying = float(posture == Posture.LYING)
		_look = look
		_hips_y = bones.rest[_trunk[HIPS]].y


var _landed_with: float = 0.0
var surprise_left: float = 0.0


# ---- feet

func _home(side: int, narrow: float) -> Vector3:
	var out: float = 1.0 if side == LEFT else -1.0
	return Vector3(out * lerpf(FEET_APART + 0.012 + 0.05 * _crouch, 0.052, narrow), bones.rest[_legs[side][2]].y, 0.012)


## Moves the feet in the world: one stands, the other goes to where the body will need it.
func _step(delta: float, into: Transform3D) -> void:
	var out: Transform3D = figure.skeleton.global_transform
	var pace: float = clampf(_speed / 3.5, 0.0, 1.0)
	var cycle: float = lerpf(CYCLE.x, CYCLE.y, pace)
	# Sideways and backwards the steps are short and quick.
	cycle *= lerpf(1.0, 0.62, absf(_going.x) / maxf(_speed, 0.1)) * (0.74 if _going.z < -0.5 * _speed else 1.0)
	var down: float = lerpf(DOWN.x, DOWN.y, pace)
	var walks: bool = _speed > STEP_ABOVE and _air < 0.5 and posture == Posture.STANDING
	var before: float = _phase
	if walks:
		_phase = fposmod(_phase + delta / cycle, 1.0)
	var facing: float = atan2(out.basis.z.x, out.basis.z.z)
	var going: Vector3 = _going.limit_length(FASTEST)
	var excess: Vector3 = out.basis * (_going - going) * delta
	var other_down: bool = feet[LEFT].way < 0.0 and feet[RIGHT].way < 0.0
	for side: int in 2:
		var foot: Foot = feet[side]
		var home: Vector3 = _home(side, clampf(_speed / 1.0, 0.0, 1.0))
		var outward: float = TOES_OUT * (1.0 if side == LEFT else -1.0)
		if fresh or _air > 0.6 or posture != Posture.STANDING or (foot.way < 0.0 and (into * foot.stands).distance_to(home) > 0.9):
			# In the air and in a seat they belong to the body.
			foot.way = -1.0
			foot.stands = out * home
			foot.yaw = facing + outward
		foot.stands += excess
		if foot.way < 0.0:
			var off: Vector3 = into * foot.stands - home
			var starts: float = 0.0 if side == LEFT else 0.5
			if walks and (fposmod(_phase - starts, 1.0) < fposmod(before - starts, 1.0) or other_down and Vector2(off.x, off.z).length() > 0.48):
				foot.way = 0.0
				foot.pace = 1.0 / (cycle * (1.0 - down))
				foot.steps = true
				other_down = false
			elif not walks and other_down and _air < 0.1 and (Vector2(off.x, off.z).length() > 0.045 or absf(angle_difference(foot.yaw, facing + outward)) > 0.38):
				foot.way = 0.0
				foot.pace = 1.0 / SMALL_STEP_SECONDS
				foot.steps = false
				other_down = false
		var here: Vector3 = into * foot.stands
		var aim: float = angle_difference(facing, foot.yaw)
		var lifted: float = 0.0
		foot.heel = 0.0
		if foot.way >= 0.0:
			foot.way += delta * foot.pace
			var left: float = maxf(1.0 - foot.way, 0.0) / foot.pace
			var goal: Vector3 = home
			if walks:
				goal += going * (left + down * cycle * 0.5)
			var t: float = clampf(foot.way, 0.0, 1.0)
			var eased: float = t * t * (3.0 - 2.0 * t)
			aim = lerp_angle(aim, outward, eased)
			var from: Vector3 = here
			here = from.lerp(goal, eased)
			lifted = sin(PI * pow(t, 0.85)) * (0.035 + 0.035 * _speed if foot.steps else 0.035)
			var along: float = clampf(_going.z / maxf(_speed, 0.1), -1.0, 1.0) * clampf(_speed, 0.0, 1.0)
			foot.heel = lerpf(0.62 * maxf(along, 0.0), -0.34 * along, smoothstep(0.0, 0.8, t))
			if foot.way >= 1.0:
				foot.way = -1.0
				foot.stands = out * goal
				foot.yaw = facing + outward
				here = goal
		elif walks:
			# The heel leaves the floor before the foot does, and comes down before the toes.
			var behind: float = -(here - home).dot(_going / maxf(_speed, 0.1))
			var ahead: float = signf(_going.z) if absf(_going.z) > 0.5 * _speed else 0.0
			foot.heel = clampf((behind - 0.04) * 2.6, 0.0, 0.62) * maxf(ahead, 0.0)
			foot.heel -= clampf((-behind - 0.10) * 1.6, 0.0, 0.3) * maxf(ahead, 0.0)
		foot.ankle = here + Vector3.UP * lifted
		foot.ankle.y += home.y - here.y
		foot.aim = aim
		if _danced > 0.0 and posture == Posture.STANDING:
			var part: float = smoothstep(0.0, 1.0, _danced)
			var leads: float = part * _dance.leads_feet
			foot.ankle = foot.ankle.lerp(home + _dance.feet[side], leads)
			foot.aim = lerpf(foot.aim, outward + _dance.toes[side], leads)
			foot.heel = lerpf(foot.heel, _dance.heels[side], part if foot.way < 0.0 else leads)
			if leads > 0.9:
				# They belong to the dance, and stand here when it ends.
				foot.way = -1.0
				foot.stands = out * home
				foot.yaw = facing + outward


# ---- body

func _stand(delta: float) -> void:
	var hips: int = _trunk[HIPS]
	var rest: Vector3 = bones.rest[hips]
	var walk: float = clampf(_speed / 0.8, 0.0, 1.0) * (1.0 - _air)
	var pace: float = clampf(_speed / 3.5, 0.0, 1.0)
	var down: float = lerpf(DOWN.x, DOWN.y, pace)
	# 1 when the left leg is furthest ahead, -1 when the right one is.
	var stride: float = cos(TAU * (_phase - (1.0 - down))) * walk
	var over: float = -sin(TAU * (_phase - (1.0 - down) + 0.02)) * walk
	var still: float = (1.0 - walk) * (1.0 - _air)
	var breath: float = sin(_time * lerpf(1.55, 1.1, tired))
	var sits: float = _sits()
	var dances: float = smoothstep(0.0, 1.0, _danced)
	var at: Vector3 = rest
	at.y = rest.y - 0.012 - 0.022 * walk - 0.02 * pace - CROUCHED * _crouch - _squash - 0.018 * tired
	at.y += cos(TAU * 2.0 * (_phase - (1.0 - down) - 0.22)) * (0.010 + 0.022 * pace) * walk
	at += _dance.hips * dances
	at.y += _lift
	still *= 1.0 - dances
	at.x += -over * lerpf(0.026, 0.010, pace) + 0.026 * _shift * still
	at.z += -0.05 * _crouch - 0.10 * _bow + 0.01 * pace
	at.x += sin(_time * 0.9) * 0.02 * tipsy
	var pitch: float = 0.30 * _crouch + 0.10 * _squash * 4.0 + clampf(_going.z * 0.022 + _pushed.z * 0.012, -0.16, 0.24) + 0.55 * _bow
	var roll: float = -over * 0.055 * (1.0 - pace) * -1.0 - 0.05 * _shift * still + clampf(-_going.x * 0.02 - _pushed.x * 0.012, -0.16, 0.16) + sin(_time * 0.7) * 0.045 * tipsy
	var turn: float = stride * lerpf(-0.10, -0.20, pace)
	var spine: Vector3 = Vector3(0.10 * _crouch + 0.03 * tired + 0.35 * _bow, -turn * 0.7, -roll * 0.75)
	var chest: Vector3 = Vector3(0.10 * _crouch + 0.012 * breath + 0.05 * tired + 0.25 * _bow - 0.05 * _air, -turn * 0.9 + _look.x * 0.16, -roll * 0.4)
	var danced: Vector3 = _dance.lean * dances
	var goes: Quaternion = _bent(pitch + danced.x, turn + danced.y, roll + danced.z)
	chest += _dance.chest * dances
	if sits > 0.0:
		var chair: float = smoothstep(0.0, 1.0, maxf(_chair, _along))
		var crossed: float = smoothstep(0.0, 1.0, _crossed)
		var lying: float = smoothstep(0.0, 1.0, _lying)
		var sit: float = maxf(chair, maxf(crossed, lying))
		at.y = lerpf(at.y, seat_height + HIPS_ABOVE + 0.003 * breath, sit)
		at.x = lerpf(at.x, 0.0, sit)
		at.z = lerpf(at.z, 0.0, sit)
		# One leans ahead on the way down and up.
		var back: float = _behind()
		var leans: float = clampf((-back - 0.10) * 1.3, 0.0, 0.26) if back > -1.0 else 0.0
		# A hammock sags: the back follows its curve.
		var rises: float = atan2(maxf(surface(-0.38), seat_height - 0.1) - seat_height, 0.38)
		var tips: float = sin(PI * _chair) * 0.62 + sin(PI * _crossed) * 0.5 + sin(PI * _along) * 0.3
		goes = goes.slerp(_bent((-0.16 - leans) * chair - 0.22 * smoothstep(0.0, 1.0, _along) - 0.10 * crossed - (1.46 - rises) * lying + tips, 0.0, 0.0), sit)
		spine = spine.lerp(Vector3(0.10 * chair + 0.14 * crossed + 0.10 * lying, 0.0, 0.0), sit)
		chest = chest.lerp(Vector3(0.10 * chair + 0.10 * crossed + 0.12 * lying + 0.014 * breath, _look.x * 0.16, 0.0) + _dance.chest * dances * (1.0 - lying), sit)
	# No leg is longer than a leg, but rather a heel comes up than the whole wizard goes down.
	var highest: float = at.y
	if sits < 0.5 and _air < 0.5:
		for side: int in 2:
			var foot: Foot = feet[side]
			var joint: Vector3 = at + goes * (bones.rest[_legs[side][0]] - rest)
			var ankle: Vector3 = _raised(side, foot)
			var reach: float = _leg_length(side) * 0.997
			var flat: float = Vector2(joint.x - ankle.x, joint.z - ankle.z).length()
			at.y = minf(at.y, at.y - joint.y + ankle.y + sqrt(maxf(reach * reach - flat * flat, 0.01)))
		at.y = maxf(at.y, highest - DEEPEST)
	_hips_y = at.y if fresh else lerpf(_hips_y, at.y, _ease(34.0, delta))
	at.y = _hips_y
	bones.turn_to(hips, goes, at - rest)
	bones.bend(_trunk[SPINE], _bent(spine.x, spine.y, spine.z))
	bones.bend(_trunk[CHEST], _bent(chest.x, chest.y, chest.z))


func _leg_length(side: int) -> float:
	var leg: PackedInt32Array = _legs[side]
	return bones.rest[leg[0]].distance_to(bones.rest[leg[1]]) + bones.rest[leg[1]].distance_to(bones.rest[leg[2]])


## The ankle, with the heel lifted around the ball of the foot, or the toes around the heel.
func _raised(side: int, foot: Foot) -> Vector3:
	var leg: PackedInt32Array = _legs[side]
	var ball: Vector3 = bones.rest[leg[3]] - bones.rest[leg[2]]
	if foot.heel < 0.0:
		ball = Vector3(0.0, ball.y, -0.02)
	ball.x = 0.0
	var yaw: Quaternion = _bent(0.0, foot.aim)
	return foot.ankle + yaw * ball - yaw * (_bent(foot.heel) * ball)


func _walk_legs() -> void:
	var hips: Vector3 = bones.at[_trunk[HIPS]]
	var chair: float = smoothstep(0.0, 1.0, _chair)
	var crossed: float = smoothstep(0.0, 1.0, _crossed)
	var lying: float = smoothstep(0.0, 1.0, _lying)
	var along: float = smoothstep(0.0, 1.0, _along)
	for side: int in 2:
		var leg: PackedInt32Array = _legs[side]
		var foot: Foot = feet[side]
		var out: float = 1.0 if side == LEFT else -1.0
		var ankle: Vector3 = _raised(side, foot)
		var knee: Vector3 = Vector3(sin(foot.aim) + out * 0.25 * _crouch, 0.0, cos(foot.aim))
		var turn: Quaternion = _bent(0.0, foot.aim) * _bent(foot.heel)
		var toes: float = -maxf(foot.heel, 0.0)
		if _air > 0.0:
			# Tucked on the way up, reaching for the floor on the way down.
			var tuck: float = clampf(0.5 + _fall * 0.18, 0.0, 1.0)
			var swing: float = clampf(_speed * 0.05, 0.0, 0.16)
			var hangs: Vector3 = Vector3(out * 0.075, hips.y - lerpf(0.66, 0.50, tuck) - (0.05 if side == RIGHT else 0.0), out * (0.04 + swing) - 0.02)
			ankle = ankle.lerp(hangs, _air)
			turn = turn.slerp(_bent(0.35 + 0.25 * tuck, out * 0.12), _air)
		if chair > 0.0:
			var floor_ankle: float = bones.rest[leg[2]].y
			var there: Vector3 = Vector3(out * 0.095, floor_ankle, clampf(_edge() + 0.11, 0.36, 0.44))
			# Short legs: on a high seat only the toes touch the floor, or nothing does, and they swing a little.
			var lifted: float = maxf(seat_height - 0.280 - floor_ankle, 0.0)
			var dangle: float = sin(_time * 1.7 + out * 1.2) * 0.05 * smoothstep(0.10, 0.18, lifted)
			there += Vector3(0.0, lifted, dangle)
			var turn_there: Quaternion = _bent(minf(lifted * 6.5, 0.62) + dangle, out * 0.14)
			ankle = ankle.lerp(there, chair)
			turn = turn.slerp(turn_there, chair)
			knee = knee.lerp(Vector3(out * 0.12, 0.7, 1.0), chair)
		if crossed > 0.0:
			ankle = ankle.lerp(Vector3(-out * 0.075, seat_height + (0.060 if side == LEFT else 0.110), 0.13 if side == LEFT else 0.21), crossed)
			turn = turn.slerp(_bent(0.12, -out * 0.72, -out * 0.9), crossed)
			knee = knee.lerp(Vector3(out * 1.0, 0.10, 0.45), crossed)
		if along > 0.0:
			# Stretched out, one knee a little higher. Drawn up further, no robe would lie well over it.
			var up: bool = side == LEFT
			ankle = ankle.lerp(Vector3(out * (0.085 if up else 0.075), seat_height + 0.060, 0.605 if up else 0.625), along)
			turn = turn.slerp(_bent(-0.80 if up else -1.05, out * 0.30), along)
			knee = knee.lerp(Vector3(out * 0.10, 1.0, 0.3), along)
		if lying > 0.0:
			var over: float = 1.0 if side == RIGHT else 0.0
			ankle = ankle.lerp(Vector3(out * 0.075 + over * 0.13, maxf(surface(0.70), seat_height - 0.2) + 0.095 + over * 0.085, 0.655 - over * 0.02), lying)
			turn = turn.slerp(_bent(-1.15, out * 0.25), lying)
			knee = knee.lerp(Vector3(out * 0.25, 1.0, 0.0), lying)
		toes *= 1.0 - _sits()
		bones.bend(leg[0], Quaternion.IDENTITY)
		_two_bones(leg[0], leg[1], leg[2], ankle, knee, Vector3.BACK)
		bones.turn_to(leg[2], turn)
		bones.bend(leg[3], _bent(toes))


## Puts the end of two bones at a place, with the joint between them toward a direction.
func _two_bones(first: int, second: int, end: int, goal: Vector3, joint: Vector3, rest_joint: Vector3, weight: float = 1.0) -> void:
	var upper: Vector3 = bones.rest[second] - bones.rest[first]
	var lower: Vector3 = bones.rest[end] - bones.rest[second]
	var from: Vector3 = bones.at[first]
	var way: Vector3 = goal - from
	var a: float = upper.length()
	var b: float = lower.length()
	var far: float = clampf(way.length(), absf(a - b) + 0.01, (a + b) * 0.9995)
	way = way.normalized()
	var side: Vector3 = (joint - way * joint.dot(way)).normalized()
	var along: float = (a * a - b * b + far * far) / (2.0 * far)
	var elbow: Vector3 = from + way * along + side * sqrt(maxf(a * a - along * along, 0.0))
	var end_at: Vector3 = from + way * far
	var turn: Quaternion = WizardBones.between(upper, rest_joint, elbow - from, side)
	var turn_low: Quaternion = WizardBones.between(lower, rest_joint, end_at - elbow, side)
	if weight < 1.0:
		var was: Quaternion = bones.turned[first]
		var was_low: Quaternion = bones.turned[second]
		turn = was.slerp(turn, weight)
		turn_low = was_low.slerp(turn_low, weight)
	bones.turn_to(first, turn)
	bones.turn_to(second, turn_low)


# ---- head and face

func _hold_head(delta: float) -> void:
	var lying: float = smoothstep(0.0, 1.0, _lying)
	var drift: Vector3 = Vector3(sin(_time * 0.53) * 0.02 + sin(_time * 1.27) * 0.008, sin(_time * 0.41 + 1.0) * 0.03, sin(_time * 0.37) * 0.02)
	var walk: float = clampf(_speed / 0.8, 0.0, 1.0) * (1.0 - _air)
	var pace: float = clampf(_speed / 3.5, 0.0, 1.0)
	var nod: float = cos(TAU * 2.0 * _phase) * (0.014 + 0.02 * pace) * walk
	var way: Vector3 = _head + drift
	way.x += clampf(_look.y, -0.7, 0.75) + nod + 0.10 * tired + 0.5 * _squash + 0.45 * _bow + 0.05 * _crouch
	way.y += clampf(_look.x, -1.25, 1.25)
	way.z += sin(_time * 0.8 + 0.6) * 0.09 * tipsy - 0.02 * _shift
	var turn: Quaternion = _bent(-0.95 * lying) * _bent(way.x, way.y, way.z)
	var chest: Quaternion = bones.turned[_trunk[CHEST]]
	bones.turn_to(_trunk[NECK], chest.slerp(turn, 0.45))
	bones.turn_to(_trunk[HEAD], turn)
	var hop: float = maxf(_air * clampf(-_fall * 0.02, 0.0, 0.045), 0.0)
	bones.bend(_part["hat"], _bent(_hat.x, 0.0, _hat.z), Vector3(0.0, _hat.y + hop, 0.0))
	surprise_left = maxf(surprise_left - delta, 0.0)


func _make_face(delta: float) -> void:
	_blink_in -= delta
	if _blink_in <= 0.0:
		_blink_in = 0.16 if randf() < 0.18 else randf_range(1.8, 6.0)
		_blink = 1.0
	_blink = maxf(_blink - delta / BLINK_SECONDS, 0.0)
	_dart_in -= delta
	if _dart_in <= 0.0:
		_dart_in = randf_range(0.5, 2.8)
		_dart = Vector2(randf_range(-0.10, 0.10), randf_range(-0.05, 0.05)) * (1.0 if randf() < 0.6 else 0.2)
	var wide: float = maxf(surprise, maxf(0.7 * _air, minf(surprise_left * 4.0, 1.0) * 0.5))
	var rate: float = _ease(11.0, delta)
	var wants: PackedFloat32Array = [tired, clampf(cheer + _smile, 0.0, 1.0), anger, wide, _squint]
	for i: int in 5:
		_face[i] = wants[i] if fresh else lerpf(_face[i], wants[i], rate)
	var sleepy: float = _face[0]
	var happy: float = _face[1]
	var cross: float = _face[2]
	var stares: float = _face[3]
	var squint: float = _face[4]
	var gaze: Vector2 = _dart + glance
	var upper: float = 0.46 * sleepy - 0.05 * happy + 0.26 * cross - 0.40 * stares + 0.25 * maxf(gaze.y, 0.0) + 0.12 * _look.y
	var lower: float = -0.14 * sleepy - 0.42 * happy - 0.22 * cross + 0.18 * stares
	var closing: float = maxf(sin(_blink * PI), squint)
	upper = lerpf(clampf(upper, -0.46, SHUT.x), SHUT.x, closing)
	lower = lerpf(clampf(lower, SHUT.y, 0.22), SHUT.y, closing)
	var mouth: Vector3 = Vector3(maxf(talk, maxf(_open, 0.42 * stares)), happy - 0.9 * cross + 0.25 * sin(_time * 0.3), maxf(_round, 0.7 * stares))
	if talk > 0.02:
		mouth.z = maxf(mouth.z, 0.45 + 0.45 * sin(_time * 9.0))
	mouth = mouth.lerp(Vector3(0.10, 0.0, 1.0), purse)
	_mouth = mouth if fresh else _mouth.lerp(mouth, _ease(22.0, delta))
	var shut: float = 1.0 - smoothstep(0.0, 0.40, _mouth.x)
	bones.bend(_part["jaw"], _bent(-0.066 * shut + 0.17 * _mouth.x))
	bones.bend(_part["lip_up"], Quaternion.IDENTITY, Vector3(0.0, -0.0145 * shut, 0.0))
	bones.bend(_part["lip_low"], Quaternion.IDENTITY, Vector3(0.0, 0.0205 * shut, 0.0))
	for side: int in 2:
		var end: String = ".l" if side == LEFT else ".r"
		var out: float = 1.0 if side == LEFT else -1.0
		bones.bend(_part["eye" + end], _bent(clampf(gaze.y, -0.35, 0.35), clampf(gaze.x, -0.45, 0.45)))
		bones.bend(_part["lid_up" + end], _bent(upper, 0.0, out * 0.24 * cross))
		bones.bend(_part["lid_low" + end], _bent(lower))
		var brow: float = 0.012 * happy - 0.024 * cross + 0.030 * stares - 0.006 * sleepy + 0.02 * _brows - 0.008 * sin(_blink * PI)
		bones.bend(_part["brow" + end], _bent(0.0, 0.0, out * (0.07 * happy + 0.38 * cross - 0.20 * sleepy)), Vector3(-out * 0.010 * cross, brow, -1.05 * brow))
		bones.bend(_part["brow_out" + end], _bent(0.0, 0.0, -out * (0.16 * sleepy + 0.10 * stares)))
		bones.bend(_part["corner" + end], Quaternion.IDENTITY, Vector3(out * (0.013 * _mouth.y - 0.020 * _mouth.z), 0.015 * _mouth.y, -0.008 * maxf(_mouth.y, 0.0)))
		bones.bend(_part["stache" + end], _bent(0.0, 0.0, out * (0.20 * happy * (0.4 + 0.6 * _mouth.x) - 0.12 * cross + 0.06 * _mouth.x)))
		bones.bend(_part["ear" + end], _bent(0.0, 0.0, out * (0.10 * happy + 0.16 * stares - 0.12 * cross - 0.18 * sleepy)))


# ---- arms

func _use_arms(delta: float) -> void:
	var walk: float = clampf(_speed / 0.8, 0.0, 1.0) * (1.0 - _air)
	var pace: float = clampf(_speed / 3.5, 0.0, 1.0)
	var down: float = lerpf(DOWN.x, DOWN.y, pace)
	var stride: float = cos(TAU * (_phase - (1.0 - down) - 0.04)) * walk
	var breath: float = sin(_time * lerpf(1.55, 1.1, tired))
	var rests: float = _sits()
	for side: int in 2:
		var arm: PackedInt32Array = _arms[side]
		var out: float = 1.0 if side == LEFT else -1.0
		var swing: float = stride * out * lerpf(0.30, 0.72, pace)
		if figure.robe == &"Night" and swing > 0.0:
			swing *= 0.45
		bones.bend(arm[0], _bent(0.0, 0.0, out * (0.02 + 0.022 * breath + 0.22 * _shoulders + 0.18 * _air + 0.9 * _squash)))
		# They hang from the shoulders, whichever way the chest leans.
		var hangs: Quaternion = bones.turned[arm[0]].slerp(bones.turned[_trunk[HIPS]].slerp(Quaternion.IDENTITY, 0.8), 0.7 * (1.0 - _lying))
		var flail: float = _air * (0.75 + 0.12 * sin(_time * 13.0 + out))
		var upper: Quaternion = hangs * _bent(swing - 0.10 * _crouch - 0.25 * _air - 1.2 * _squash, 0.0, out * (0.03 + 1.6 * drape.thick * walk + 0.05 * pace + flail + 0.9 * _squash + 0.05 * tipsy))
		var elbow: float = -0.03 - 0.04 * walk - 0.55 * pace * pace * walk - 0.30 * _crouch + 0.22 * minf(swing, 0.0) - 0.45 * _air - 1.5 * _squash
		bones.turn_to(arm[1], upper)
		bones.bend(arm[2], _bent(elbow, 0.0, out * 0.25 * _air))
		var hand: Quaternion = bones.turned[arm[2]] * _bent(0.10 * stride * out, 0.0, -out * 0.05)
		var reach: Reach = hands[side]
		var curl: Vector2 = Vector2(0.20 + 0.45 * pace * walk + 0.05 * sin(_time * 0.7 + out), 0.10) + _curls[side]
		if _last_grip[side] and _held_weight[side] > 0.99:
			reach.weight = 0.0
		elif rests > 0.0:
			_rest_hand(side, out, rests)
			hand = _reach_for(_laps[side], side, out, hand)
		hand = _reach_for(reach, side, out, hand)
		var holds: float = smoothstep(0.0, 1.0, _held_weight[side]) if _last_grip[side] else 0.0
		if holds > 0.0:
			hand = hand.slerp(_grasp(side, holds, delta), holds)
		bones.turn_to(arm[3], bones.turned[arm[2]].slerp(hand, 0.5))
		bones.turn_to(arm[4], hand)
		_curl_hand(side, curl, holds)


## Moves an arm to where its hand is wanted, from wherever it is, and returns how the hand is turned.
func _reach_for(reach: Reach, side: int, out: float, hand: Quaternion) -> Quaternion:
	if reach.weight <= 0.001:
		return hand
	var arm: PackedInt32Array = _arms[side]
	var weight: float = smoothstep(0.0, 1.0, reach.weight)
	var fingers: Vector3 = (bones.turned[reach.bone] * reach.fingers).normalized()
	var palm: Vector3 = bones.turned[reach.bone] * reach.palm
	palm = (palm - fingers * palm.dot(fingers)).normalized()
	var place: Vector3 = bones.carried(reach.bone, reach.place)
	# The palm goes there, not the wrist.
	var wrist: Vector3 = place - fingers * PALM.x - palm * PALM.y
	var pole: Vector3 = reach.elbow if reach.elbow != Vector3.ZERO else Vector3(out * 0.7, -0.75, -0.35)
	_two_bones(arm[1], arm[2], arm[4], wrist, bones.turned[_trunk[CHEST]] * pole, Vector3(out * 0.35, 0.0, -1.0), weight)
	return hand.slerp(WizardBones.between(_finger_rest(side), _palms[side], fingers, palm), weight)


## Around what things are held: it goes along with the chest, but stays nearly upright.
func chest_frame(middle: Vector3) -> Transform3D:
	var chest: int = _trunk[CHEST]
	var turn: Quaternion = bones.turned[chest].slerp(bones.turned[_trunk[HIPS]].slerp(Quaternion.IDENTITY, 0.6), 0.7 * (1.0 - _lying))
	return Transform3D(Basis(turn), bones.at[chest] + turn * (middle - bones.rest[chest]))


## 1 for whoever sits on something, with crossed legs too.
func seated() -> float:
	return smoothstep(0.0, 1.0, maxf(_chair, maxf(_crossed, _along)))


func chest() -> int:
	return _trunk[CHEST]


## The middle of the lips.
func lips() -> Transform3D:
	var head: int = _trunk[HEAD]
	var middle: Vector3 = (bones.rest[_part["lip_up"]] + bones.rest[_part["lip_low"]]) * 0.5 + LIPS
	return Transform3D(Basis(bones.turned[head]), bones.carried(head, middle))


## Hands go to a thing and leave it in their own time.
func settle_grips(delta: float) -> void:
	for side: int in 2:
		if grip[side]:
			if _last_grip[side] != grip[side]:
				_swivel[side] = Vector2.ZERO
			_last_grip[side] = grip[side]
			_held_weight[side] = 1.0 if fresh else minf(_held_weight[side] + delta * 3.0, 1.0)


## Puts a hand to what it holds, exactly as the player's own hand does. Of all ways the grip allows
## it takes the one that leaves the wrist straightest.
func _grasp(side: int, weight: float, delta: float) -> Quaternion:
	var how: WizardOwnArm = _last_grip[side]
	var arm: PackedInt32Array = _arms[side]
	var out: float = 1.0 if side == LEFT else -1.0
	var held_by: Basis = grip_at[side].basis.orthonormalized()
	var shoulder: Vector3 = bones.at[arm[1]]
	var upper: float = (bones.rest[arm[2]] - bones.rest[arm[1]]).length()
	var lower: float = (bones.rest[arm[4]] - bones.rest[arm[2]]).length()
	var pole: Vector3 = bones.turned[_trunk[CHEST]] * Vector3(out * 0.75, -0.80, -0.25)
	var back: Quaternion = bones.turned[_trunk[CHEST]].inverse()
	var at_lips: float = smoothstep(0.0, 0.15, grip_at[side].origin.y - bones.at[_trunk[CHEST]].y)
	var best: Vector2 = Vector2.ZERO
	var least: float = INF
	for i: int in 9:
		var swivel: float = how.grip.play * (i - 4) / 4.0
		var at: Transform3D = how.grown(swivel)
		var turn: Basis = held_by * at.basis
		var wrist: Vector3 = grip_at[side].origin + held_by * (at * WizardOwnArm.WRIST)
		var way: Vector3 = wrist - shoulder
		var far: float = clampf(way.length(), 0.05, (upper + lower) * 0.999)
		var line: Vector3 = way.normalized()
		var along: float = (upper * upper - lower * lower + far * far) / (2.0 * far)
		var off: float = sqrt(maxf(upper * upper - along * along, 0.0))
		for k: int in 7:
			var raised: float = -0.6 + 0.3 * k
			var sideways: Vector3 = Quaternion(line, out * raised) * pole.slide(line).normalized()
			var elbow: Vector3 = shoulder + line * along + sideways * off
			var bent: float = (turn * Vector3.BACK).angle_to(elbow - wrist)
			var cost: float = bent * bent + 0.10 * raised * raised + 0.02 * swivel * swivel + 0.04 * (Vector2(swivel, raised) - _swivel[side]).length_squared() + 40.0 * maxf(way.length() - upper - lower, 0.0)
			# The forearm goes around the beard, not through it.
			if at_lips > 0.0:
				for m: int in 3:
					var part: Vector3 = back * (elbow.lerp(wrist, 0.4 + 0.3 * m) - bones.at[_trunk[CHEST]])
					var within: float = maxf(1.0 - Vector2(part.x / BEARD_ROOM.x, part.z / BEARD_ROOM.y).length(), 0.0)
					cost += 5.0 * within * within * at_lips
			if cost < least:
				least = cost
				best = Vector2(swivel, raised)
	_swivel[side] = best if fresh else _swivel[side].lerp(best, _ease(9.0, delta))
	var hand: Transform3D = how.grown(_swivel[side].x)
	var final: Basis = held_by * hand.basis
	var goal: Vector3 = grip_at[side].origin + held_by * (hand * WizardOwnArm.WRIST)
	var to: Vector3 = (goal - shoulder).normalized()
	_two_bones(arm[1], arm[2], arm[4], goal, Quaternion(to, out * _swivel[side].y) * pole.slide(to).normalized(), Vector3(out * 0.35, 0.0, -1.0), weight)
	strain[side] = (final * Vector3.BACK).angle_to(bones.at[arm[2]] - goal)
	short[side] = maxf(shoulder.distance_to(goal) - upper - lower, 0.0)
	return final.get_rotation_quaternion() * _hand_frames[side].inverse()


## In a seat the hands lie on the thighs, lying down on the belly.
func _rest_hand(side: int, out: float, rests: float) -> void:
	var reach: Reach = _laps[side]
	reach.weight = maxf(rests - 0.25, 0.0) / 0.75
	reach.elbow = Vector3.ZERO
	if _lying > 0.3:
		reach.bone = _trunk[SPINE]
		reach.place = Vector3(out * 0.045, 1.02 + (0.035 if side == RIGHT else 0.0), 0.185 + (0.02 if side == RIGHT else 0.0))
		reach.fingers = Vector3(-out * 1.0, 0.25, 0.0)
		reach.palm = Vector3(0.0, 0.0, -1.0)
		reach.elbow = Vector3(out * 1.0, -0.3, 0.1)
	elif _crossed > 0.3:
		# On the knees, which point to the sides.
		var hips: int = _trunk[HIPS]
		var back: Quaternion = bones.turned[hips].inverse()
		var knee: Vector3 = bones.at[_legs[side][0]].lerp(bones.at[_legs[side][1]], 0.80) + Vector3(0.0, 0.150 + drape.thick * 0.35, 0.0)
		reach.bone = hips
		reach.place = bones.rest[hips] + back * (knee - bones.at[hips])
		reach.fingers = back * Vector3(out * 0.45, -0.30, 1.0)
		reach.palm = back * Vector3.DOWN
	else:
		var leg: int = _legs[side][0]
		reach.bone = leg
		reach.place = bones.rest[leg].lerp(bones.rest[_legs[side][1]], 0.72) + Vector3(out * 0.012, 0.0, 0.098)
		reach.fingers = Vector3(-out * 0.35, -1.0, 0.12)
		reach.palm = Vector3(0.0, 0.0, -1.0)


func _curl_hand(side: int, curl: Vector2, holds: float) -> void:
	var frame: Quaternion = _hand_frames[side]
	var back: Quaternion = frame.inverse()
	for i: int in _digits.size():
		var bone: int = _digits[i]
		var digit: int = bone / WizardOwnArm.PER_DIGIT
		var turn: Quaternion = Quaternion.IDENTITY
		if holds < 1.0:
			var is_thumb: bool = digit == 4
			var by: float = (curl.y - OPEN_AT) / FIST.y if is_thumb else (curl.x * (1.0 + 0.08 * digit) - OPEN_AT) / FIST.x
			if digit == _pointer:
				by *= 1.0 - _points[side]
			turn = FREE[side].turn(bone, clampf(by, 0.0, 1.0))
		if holds > 0.0:
			turn = turn.slerp(_last_grip[side].grip.turn(bone, 1.0), holds)
		bones.bend(_fingers[side][i], frame * turn * back)


# ---- gestures

func _do_gesture(delta: float) -> void:
	_bow = 0.0
	_head = Vector3.ZERO
	_lift = 0.0
	_shoulders = 0.0
	_hat = Vector3.ZERO
	_open = 0.0
	_round = 0.0
	_squint = 0.0
	_brows = 0.0
	_smile = 0.0
	_curls.fill(Vector2.ZERO)
	_points.fill(0.0)
	_pointer = 0
	_asked.fill(false)
	_swaps = false
	var busy: bool = _speed > STEP_ABOVE or not on_floor or crouch > 0.3
	if gesture == &"":
		_let_go(delta)
		_idle_in -= delta
		if busy or not restless:
			_idle_in = maxf(_idle_in, 4.0)
		elif _idle_in <= 0.0:
			_idle_in = randf_range(IDLE_GAP.x, IDLE_GAP.y)
			var next: StringName = IDLE_GESTURES.pick_random()
			if posture == Posture.STANDING or next != &"heels" and posture != Posture.LYING:
				act(next)
		return
	_gesture_time += delta
	var length: float = GESTURES[gesture]
	var t: float = _gesture_time
	# Comes and goes softly.
	var k: float = smoothstep(0.0, 0.55, t) * (1.0 - smoothstep(length - 0.6, length, t))
	var head: int = _trunk[HEAD]
	var right: Reach = hands[RIGHT]
	var left: Reach = hands[LEFT]
	# The left hand does the same mirrored (_send), so what it is aimed at has to be mirrored first.
	var aside: float = -_look.x if grip[RIGHT] and not grip[LEFT] else _look.x
	match gesture:
		&"beard":
			# Twice from the chin down to the tip.
			var stroke: float = fposmod((t - 0.5) / 1.75, 1.0) if t > 0.5 and t < 4.0 else 0.0
			var low: float = smoothstep(0.05, 0.72, stroke) * (1.0 - smoothstep(0.78, 1.0, stroke))
			var off: float = smoothstep(0.72, 0.84, stroke) * (1.0 - smoothstep(0.88, 1.0, stroke))
			_send(right, _trunk[CHEST], Vector3(-0.015, lerpf(1.315, 1.04, low), 0.262 + 0.03 * off), Vector3(0.80, -0.15, 0.10), Vector3(0.12, -0.1, -1.0), k)
			_curls[RIGHT] = Vector2(0.38 * k, 0.15 * k)
			_head = Vector3(-0.05, 0.10, -0.07) * k
			_brows = 0.35 * k
			_squint = 0.22 * k
			glance = Vector2(0.18, -0.16) * k
			drape.pull = Vector2(k * (1.0 - off), low)
		&"hat":
			var tip: float = smoothstep(0.55, 0.95, t) * (1.0 - smoothstep(1.35, 1.9, t))
			_send(right, head, Vector3(-0.155, 1.775 - 0.035 * tip, 0.285), Vector3(0.35, 0.75, -0.25), Vector3(0.25, -0.30, -0.9), k)
			_curls[RIGHT] = Vector2(0.55 * k, 0.55 * k)
			_hat = Vector3(0.20, 0.0, 0.0) * tip
			_head = Vector3(0.20, 0.0, 0.05) * tip
			_smile = 0.75 * k
		&"look":
			var to: float = smoothstep(0.2, 0.9, t) * (1.0 - smoothstep(1.8, 2.7, t)) - smoothstep(1.8, 2.7, t) * (1.0 - smoothstep(4.0, 4.8, t))
			_head = Vector3(-0.10 * absf(to), to * 0.75, 0.05 * to)
			glance = Vector2(to * 0.22, 0.0)
			_brows = 0.4 * absf(to)
		&"yawn":
			var gape: float = smoothstep(0.5, 1.3, t) * (1.0 - smoothstep(2.3, 3.0, t))
			_send(right, head, Vector3(-0.02, 1.345, 0.355), Vector3(0.75, 0.50, 0.10), Vector3(0.1, 0.0, -1.0), k)
			_open = gape * 1.05
			_round = gape * 0.55
			_squint = gape
			_head = Vector3(-0.28 * gape, 0.0, 0.05 * gape)
			_shoulders = gape
			_brows = gape * 1.1
		&"heels":
			if figure.robe == &"Night":
				# The mantle is in the way behind, so they fold before the belt.
				_send(right, _trunk[SPINE], Vector3(0.02, 0.985, 0.225), Vector3(0.85, -0.45, 0.0), Vector3(0.0, 0.0, -1.0), k)
				_send(left, _trunk[SPINE], Vector3(-0.02, 1.010, 0.255), Vector3(-0.85, -0.45, 0.0), Vector3(0.0, 0.0, -1.0), k)
			else:
				# One hand lies in the other, both palms away from the back.
				_send(right, _trunk[SPINE], Vector3(0.02, 0.905, -0.215), Vector3(0.75, -0.65, 0.0), Vector3(0.0, 0.0, -1.0), k, Vector3(-1.0, -0.2, -0.45))
				_send(left, _trunk[SPINE], Vector3(-0.02, 0.930, -0.255), Vector3(-0.75, -0.65, 0.0), Vector3(0.0, 0.0, -1.0), k, Vector3(1.0, -0.2, -0.45))
			_lift = 0.045 * maxf(sin((t - 0.8) * TAU / 1.35), 0.0) * k
			_head = Vector3(-0.08, 0.0, 0.0) * k
			_smile = 0.3 * k
		&"wave":
			var sway: float = sin(t * 11.5)
			_send(right, _trunk[CHEST], Vector3(-0.37 - 0.045 * sway, 1.62, 0.17), Vector3(-0.32 * sway - 0.05, 1.0, 0.05), Vector3(0.0, 0.05, 1.0), k, Vector3(-0.8, -0.8, 0.1))
			_curls[RIGHT] = Vector2(-0.24, 0.0) * k
			_smile = k
			_open = 0.45 * k
			_brows = 0.6 * k
			_head = Vector3(-0.03, 0.0, 0.08) * k
		&"bow":
			_bow = smoothstep(0.25, 1.0, t) * (1.0 - smoothstep(1.7, 2.6, t))
			_send(right, _trunk[SPINE], Vector3(0.02, 1.09, 0.215), Vector3(1.0, 0.1, 0.0), Vector3(0.0, 0.0, -1.0), k)
			_send(left, _trunk[CHEST], Vector3(0.42, 1.12, -0.20), Vector3(0.8, -0.3, -0.5), Vector3(0.0, 1.0, -0.2), k * 0.95, Vector3(0.6, 0.0, -1.0))
			_smile = 0.6 * k
			_squint = 0.8 * _bow
		&"laugh":
			var shake: float = absf(sin(t * 12.0)) * k
			_send(right, _trunk[SPINE], Vector3(-0.055, 1.02, 0.215), Vector3(0.9, -0.3, 0.0), Vector3(0.0, 0.0, -1.0), k)
			_send(left, _trunk[SPINE], Vector3(0.055, 1.05, 0.215), Vector3(-0.9, -0.3, 0.0), Vector3(0.0, 0.0, -1.0), k)
			_open = (0.55 + 0.45 * shake) * k
			_smile = k
			_squint = 0.72 * k
			_shoulders = shake * 0.8
			_lift = 0.010 * shake
			_head = Vector3(-0.24 + 0.05 * shake, 0.0, 0.05 * sin(t * 3.0)) * k
		&"nod":
			_head = Vector3(0.20 * sin(t * TAU / 0.62), 0.0, 0.0) * k
			_smile = 0.4 * k
		&"no":
			_head = Vector3(0.05, 0.42 * sin(t * TAU / 0.72), 0.0) * k
			_brows = 0.3 * k
		&"point":
			# At whatever the wizard is looking at.
			var out: Vector3 = _bent(_look.y * 0.8, aside * 0.8) * Vector3.BACK
			var jab: float = maxf(sin((t - 0.55) * TAU / 0.8), 0.0) * smoothstep(0.55, 0.6, t) * (1.0 - smoothstep(1.3, 1.4, t))
			_send(right, _trunk[CHEST], Vector3(-0.15, 1.30, 0.04) + out * (0.49 + 0.035 * jab), out, Vector3(0.75, -0.65, 0.0), k, Vector3(-0.8, -0.8, 0.0))
			_curls[RIGHT] = Vector2(1.15, 0.7) * k
			_points[RIGHT] = k
			_brows = 0.5 * k
		&"finger":
			# First a fist, back of the hand ahead, then the middle finger, to whomever the wizard is looking at.
			var ahead: Vector3 = _bent(0.0, aside * 0.45) * Vector3.BACK
			var rises: float = smoothstep(0.55, 0.80, t) * (1.0 - smoothstep(length - 0.55, length - 0.30, t))
			var push: float = sin(clampf((t - 0.55) / 0.5, 0.0, 1.0) * PI)
			_send(right, _trunk[CHEST], Vector3(-0.34, 1.31 + 0.035 * push, 0.02) + ahead * (0.40 + 0.03 * push), Vector3(0.06, 1.0, 0.0) + ahead * 0.06, -ahead, k, Vector3(-0.7, -0.9, 0.0))
			_curls[RIGHT] = Vector2(1.25, 0.8) * k
			_pointer = 1
			_points[RIGHT] = rises
			_head = Vector3(-0.05, 0.0, 0.09) * rises
			_brows = 0.9 * rises
			_smile = 0.55 * rises
			_squint = 0.25 * rises
		&"applaud":
			var open: float = apart(t)
			if grip[RIGHT] and not grip[LEFT]:
				# One hand is taken, so the other pats the thigh, or whatever it lies on in a seat.
				var lap: Reach = _laps[LEFT]
				if _sits() > 0.5:
					_send(left, lap.bone, lap.place - lap.palm * 0.13 * open, lap.fingers, lap.palm, k, lap.elbow)
				else:
					_send(left, _trunk[HIPS], PAT_AT + Vector3(0.13, 0.02, 0.03) * open, Vector3(0.12 + 0.35 * open, -0.93, 0.35), Vector3(-1.0, 0.0, -0.1), k, Vector3(0.8, 0.1, -0.7))
				_curls[LEFT] = FLAT_HAND * 0.7 * k
			else:
				for side: int in 2:
					var out: float = 1.0 if side == LEFT else -1.0
					# The fingers open like a book, and the right hand goes further.
					_send(hands[side], _trunk[CHEST], CLAP_AT[side] + CLAP_AWAY[side] * open, CLAP_FINGERS[side] + Vector3(out * 0.30 * open, 0.0, 0.0), Vector3(-out, 0.0, 0.0), k, Vector3(out * 0.9, -0.7, -0.1))
					_curls[side] = FLAT_HAND * k
			_smile = 0.9 * k
			_brows = 0.4 * k
			_lift = 0.006 * (1.0 - open) * k
			_head = Vector3(0.03 * (1.0 - open), 0.0, 0.05) * k
		&"hug":
			# Whoever is held stands ahead and a little to the left (Closeness.stand), so the hands lie on their back.
			var rocks: float = sin(t * 2.1) * smoothstep(0.8, 1.6, t)
			var pats: float = maxf(sin((t - 1.3) * 9.0), 0.0) * smoothstep(1.3, 1.4, t) * (1.0 - smoothstep(2.0, 2.1, t))
			var beneath: float = 0.13 if hugs_mantle else 0.0
			var opens: float = 1.0 - smoothstep(0.35, 1.05, t)
			_send(right, _trunk[CHEST], Vector3(0.05 - 0.34 * opens, 1.12, 0.600 - beneath - 0.16 * opens + 0.02 * pats), Vector3(0.75, 0.30, 0.10 + 0.8 * opens), Vector3(0.35 * opens, 0.0, -1.0), k, Vector3(-1.0, -0.45, 0.2))
			_send(left, _trunk[CHEST], Vector3(0.25 + 0.20 * opens, 1.27, 0.580 - beneath - 0.16 * opens), Vector3(-0.75, 0.25, 0.10 + 0.8 * opens), Vector3(-0.35 * opens, 0.0, -1.0), k, Vector3(1.0, -0.35, 0.2))
			_curls[RIGHT] = Vector2(0.12, 0.10) * k
			_curls[LEFT] = _curls[RIGHT]
			_bow = 0.10 * k
			# Cheek to cheek, with the hats leaning apart.
			_head = Vector3(0.05, 0.10, 0.17) * k + Vector3(0.0, 0.0, 0.035 * rocks) * k
			_hat = Vector3(-0.08, 0.0, 0.14) * k
			_smile = k
			_squint = 0.95 * k
			_lift = 0.008 * rocks * k
		&"shrug":
			var up: float = smoothstep(0.1, 0.5, t) * (1.0 - smoothstep(1.1, 1.7, t))
			_shoulders = up * 1.3
			_send(right, _trunk[CHEST], Vector3(-0.34, 1.08, 0.23), Vector3(-0.75, 0.15, 0.6), Vector3(0.1, 1.0, 0.0), up, Vector3(-0.3, -1.0, -0.4))
			_send(left, _trunk[CHEST], Vector3(0.34, 1.08, 0.23), Vector3(0.75, 0.15, 0.6), Vector3(-0.1, 1.0, 0.0), up, Vector3(0.3, -1.0, -0.4))
			_brows = up * 1.2
			_head = Vector3(0.0, 0.0, 0.14) * up
	if _swaps:
		_curls[LEFT] = _curls[RIGHT]
		_points[LEFT] = _points[RIGHT]
	_let_go(delta)
	if t >= length or busy and gesture not in ON_THE_WAY:
		gesture = &""
		glance = Vector2.ZERO
		drape.pull = Vector2.ZERO
	elif gesture != &"beard" and gesture != &"look":
		glance = Vector2.ZERO


## How far the hands of somebody who applauds are from each other, 0 when they meet.
static func apart(seconds: float) -> float:
	return maxf(absf(sin(seconds * CLAPS * PI)) - CLAP_HOLDS, 0.0) / (1.0 - CLAP_HOLDS)


func _do_dance(delta: float) -> void:
	var goes: bool = dance != &"" and gesture == &"" and _speed < 0.5 and on_floor and posture != Posture.LYING
	_danced = move_toward(_danced, 1.0 if goes else 0.0, delta * 2.2)
	if fresh:
		_danced = 1.0 if goes else 0.0
	if _danced <= 0.0:
		spin = lerp_angle(spin, 0.0, _ease(3.0, delta)) if absf(wrapf(spin, -PI, PI)) > 0.002 else 0.0
		return
	var what: StringName = dance if dance else _dance.kind
	var now: Vector2 = music.call() if music.is_valid() else Vector2(_time, 1.0) * DanceBeat.PACE / 60.0
	# If the shared clock is corrected: into its time, but not with a jerk. No dance is longer than 48 beats.
	_beats += delta * now.y
	var off: float = wrapf(now.x - _beats, -24.0, 24.0)
	_beats += off if fresh or _danced < 0.2 else clampf(off, -delta * now.y * 0.5, delta * now.y * 0.7)
	_dance.step(what, _beats, 1.0 if fresh else delta)
	if _dance.turning > 0.0 and goes and _sits() == 0.0:
		spin = wrapf(spin + _dance.turning * now.y * delta, -PI, PI)
	else:
		spin = lerp_angle(spin, 0.0, _ease(3.0, delta))
	var part: float = smoothstep(0.0, 1.0, _danced)
	_head += _dance.head * part
	_smile = maxf(_smile, _dance.smile * part)
	_squint = maxf(_squint, _dance.squint * part)
	for side: int in 2:
		if not _asked[side]:
			_send(hands[side], _trunk[CHEST], _dance.places[side], _dance.fingers[side], _dance.palms[side], _danced, _dance.elbows[side])
			_curls[side] = Vector2(_dance.curls[side], _dance.curls[side] * 0.6) * part
			_points[side] = _dance.points[side] * part


func _let_go(delta: float) -> void:
	for side: int in 2:
		if not grip[side] or not is_instance_valid(_last_grip[side]):
			_held_weight[side] = maxf(_held_weight[side] - delta * 3.0, 0.0)
			if _held_weight[side] == 0.0 or not is_instance_valid(_last_grip[side]):
				_last_grip[side] = null
		if not _asked[side]:
			hands[side].weight = maxf(hands[side].weight - delta * 3.0, 0.0)


func _send(reach: Reach, bone: int, place: Vector3, fingers: Vector3, palm: Vector3, weight: float, elbow: Vector3 = Vector3.ZERO) -> void:
	var side: int = hands.find(reach)
	if side == RIGHT and gesture and grip[RIGHT] and not grip[LEFT]:
		# With a mug in the right hand one waves with the left.
		_swaps = true
		var over: Vector3 = Vector3(-1.0, 1.0, 1.0)
		_send(hands[LEFT], bone, place * over, fingers * over, palm * over, weight, elbow * over)
		return
	_asked[side] = true
	reach.bone = bone
	reach.place = place
	reach.fingers = fingers
	reach.palm = palm
	reach.elbow = elbow
	reach.weight = weight

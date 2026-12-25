class_name Reflection
extends Node3D
## The wizard as the mirror shows them. It copies the player: head, step, seat and
## whatever the hands do. It is not always punctual, and trips bring out its own nature.
## Only the mirror's camera sees it, and only then does it move. All of it faces -Z.
## The wizards of other players (net/guest.gd) are the same thing, seen by everybody.

const GROUP: StringName = &"reflection"
const SCALE: float = 1.03
## Visitors are seen by everybody, the mirror included.
const GUEST_LAYERS: int = 1
const EYE_HEIGHT: float = 1.6
## How quickly it copies the player, sober and with everything the cellar offers.
const PROMPT: float = 45.0
const TARDY: float = 3.2
const SWAY: float = 0.075
const BLINK_GAP: Vector2 = Vector2(2.2, 6.5)
const BLINK_SECONDS: float = 0.18
## Now and then its eyes go somewhere of their own.
const GLANCE_GAP: Vector2 = Vector2(14.0, 40.0)
const GLANCE_SECONDS: Vector2 = Vector2(0.7, 1.6)
const GLANCE: Vector2 = Vector2(0.42, 0.22)

## How far the head turns before the body follows, and how far it nods over that beard.
const NECK_TURN: float = 0.7
const TURN_RATE: float = 6.0
const NOD: Vector2 = Vector2(-0.34, 0.6)
## Walking sideways, the body turns this far toward where it goes.
const STRAFE_TURN: float = 0.8
## Meters per second of the clips at their own speed. Faster than that looks hasty, so
## the feet may slide a little.
const WALK_PACE: float = 1.45
const RUN_PACE: float = 3.9
const RUNS_ABOVE: float = 2.8
const WALKS_ABOVE: float = 0.15

const CROUCH_DROP: float = 0.36
const CROUCH_LEAN: float = 0.5
## From the eyes of a seat to where the wizard's feet would be, ahead and down.
const SEATED: Vector2 = Vector2(0.58, 1.30)
const SEAT_BELOW_EYES: float = 0.68
const LYING_TILT: float = 1.13
## In a hammock: the eyes, the feet and the cloth compared to the eyes of the seat.
const LYING_AT: Vector3 = Vector3(0.0, -0.03, 0.04)
const LYING_FEET: Vector3 = Vector3(0.10, -0.10, -1.38)
const LYING_FEET_TILT: float = 1.80
const LYING_CLOTH: float = 0.47
## With folded legs: how far the eyes are above whatever is sat on.
const CROSSED_EYES: float = 0.84

## Things are held as the player holds them, around this place before the chest instead of the eyes.
const CHEST: Vector3 = Vector3(0.05, 1.23, -0.12)
const BOOK_AT: Vector3 = Vector3(0.0, 1.00, -0.50)
const BOOK_SCALE: float = 1.2
## Leaning away, or the hands would have to be bent flat against the covers.
const BOOK_TILT: float = -0.80
## The player's own hands are drawn at 0.85 of these, so whatever they hold grows with them.
const ITEM_SCALE: float = 1.18
## Degrees the cup tips when full, and how much more when empty.
const CUP_TIP: Vector2 = Vector2(38.0, 34.0)
const CUP_AT: Vector3 = Vector3(0.12, -0.25, -0.34)
const CUP_TURN: Vector3 = Vector3(4.0, 8.0, 0.0)
const TANKARD_TIP: float = 42.0
## The edge nearest to the drinker, and where it goes before the lips.
const CUP_RIM: Vector3 = Vector3(0.0, 0.09, 0.05)
const TANKARD_RIM: Vector3 = Vector3(0.0, 0.155, 0.06)
const RIM_AT: Vector3 = Vector3(0.0, -0.01, -0.01)
const PIPE_LENGTH: float = 0.42
const PIPE_BOWL: float = 0.535
const PIPE_AT: Vector3 = Vector3(0.10, -0.08, -0.26)
const PIPE_TURN: Vector3 = Vector3(-22.0, -30.0, 0.0)
const PIPE_SMOKED: Vector3 = Vector3(-16.0, -24.0, 0.0)
const ROD_TURN: Vector3 = Vector3(30.0, 0.0, 0.0)
const ROD_SHIFT: Vector3 = Vector3(0.09, 0.08, -0.08)
const JOINT_AT: Vector3 = Vector3(0.06, -0.16, -0.36)
const JOINT_TURN: Vector3 = Vector3(6.0, 62.0, 0.0)
const JOINT_SMOKED: Vector3 = Vector3(-15.0, -27.0, 0.0)
const LETTER_AT: Vector3 = Vector3(0.05, -0.17, -0.34)
const LETTER_TURN: Vector3 = Vector3(-52.0, 0.0, 0.0)
const LETTER_READ: Vector3 = Vector3(0.0, -0.13, -0.27)
const LETTER_READ_TURN: Vector3 = Vector3(-38.0, 0.0, 0.0)
## The lute lies before the belly, its neck up to the left.
const LUTE_AT: Vector3 = Vector3(0.11, 0.81, -0.42)
const LUTE_TURN: Vector3 = Vector3(0.0, 180.0, -62.0)
const LUTE_SCALE: float = 0.82

## Somebody else's wizard: nothing of the player's is copied, `state` is set from outside.
@export var is_guest: bool = false
@export var player: Player
@export var buzz: Buzz
@export var hands: Hands
@export var wand: Node3D
## Of somebody else's wizard, in place of the three around this.
@export var others: GuestHands
@export var book: Grimoire

## Set by the mirror: whether anybody can see this.
var watched: bool = false
## What the wizard is doing.
var state: WizardState = WizardState.new()
## The mouth in the world, as of the last time anybody looked.
var lips_at: Vector3

var _eyes_at: Vector3
var _yaw: float = 0.0
var _pitch: float = 0.0
var _body_yaw: float = 0.0
var _lying: float = 0.0
var _sitting: float = 0.0
var _crossed: float = 0.0
var _time: float = 0.0
var _blink_in: float = 3.0
var _blink: float = 0.0
var _glance_in: float = 12.0
var _glance_left: float = 0.0
var _glance: Vector2
var _pupils: Vector2
var _mouth: float = 0.0
var _anger: float = 0.0
var _puff: float = 0.0
var _was_drawing: bool = false
var _fresh: bool = true
## How far whatever is held has made room for a spell or the book.
var _stowed: float = 0.0
var _holding: float = 0.0
var _seat_at: Vector3
var _seat_yaw: float = 0.0

@onready var _body: WizardBody = %Body
@onready var _pose: WizardPose = _body.pose
@onready var _held: HeldTwin = %Held
@onready var _casting: HeldTwin = %Casting


## Before the body dresses.
func _enter_tree() -> void:
	if is_guest:
		var body: WizardBody = $Body as WizardBody
		body.layers = GUEST_LAYERS
		body.own_clothes = true


func _ready() -> void:
	if not is_guest:
		add_to_group(GROUP)
	top_level = true
	_body.scale = Vector3.ONE * SCALE
	_pose.before_arms = _fill_hands
	if is_guest:
		_held.is_real = true
		_casting.is_real = true


func _process(delta: float) -> void:
	_time += delta
	if not is_guest:
		state.read(player, buzz, hands, book)
	else:
		wand = others.wand
		book = others.book
	_choose_things()
	# The arms the player sees wear the same clothes, so this goes on without the mirror.
	WizardClothes.show_trip(Trips.amount(&"faces"), Trips.amount(&"cosmos"), state.redness, _body.own_materials())
	_copy_player(delta)
	_body.awake = watched
	_body.visible = watched
	_held.display(watched)
	_casting.display(watched)
	if not watched:
		return
	_place_body(delta)
	_move(delta)
	_move_face(delta)
	_show_trip()


## The body itself, for whatever happens to all of it.
func figure() -> WizardBody:
	return _body


## A visitor's clothes.
func dress(outfit: WizardOutfit) -> void:
	_body.show_outfit(outfit)


## Called by the mirror: how far the mouth is open, and whether that was uncalled for.
func speak(mouth: float, rude: bool) -> void:
	_mouth = mouth
	_anger = move_toward(_anger, 1.0 if rude else 0.0, get_process_delta_time() * 3.0)


## How far it is from being the player's equal in size: 1 when the player is tiny.
func _towering() -> float:
	if _own_size() < 1.0:
		return 0.0
	return clampf(remap(state.size, 1.0, Player.TINY_SIZE, 0.0, 1.0), 0.0, 1.0)


## A visitor who is tiny really is. The player's own reflection did not take any caps, except
## where nobody else would fit.
func _own_size() -> float:
	return state.size if is_guest or state.seat and state.seat.for_the_tiny else 1.0


func _item() -> HeldItem:
	if is_guest:
		return others.item if is_instance_valid(others.item) else null
	return hands.home.item if hands.home and hands.home.item.held else null


## The real things leave the mirror even while nobody looks, or they would flash up.
func _choose_things() -> void:
	_held.follow(book if book and (book.is_visible_in_tree() or is_guest and state.reading) else _item())
	_casting.follow(wand)


func _copy_player(delta: float) -> void:
	var drunk: float = clampf(state.buzz + state.sway * 0.4, 0.0, 1.0)
	var rate: float = 1.0 - exp(-lerpf(PROMPT, TARDY, sqrt(drunk)) * delta)
	if is_guest:
		# Late enough already.
		rate = 1.0
	var eyes: Vector3 = state.eyes
	if state.leaning:
		# The eyes went closer to something, the wizard did not.
		eyes = state.feet + Vector3.UP * EYE_HEIGHT
	elif state.walking:
		# A tiny wizard has a reflection that did not take any caps.
		eyes.y = state.feet.y + (eyes.y - state.feet.y) / state.size
	if _fresh or eyes.distance_to(_eyes_at) > 1.5:
		_fresh = false
		_eyes_at = eyes
		_yaw = state.yaw
		_pitch = state.pitch
		_body_yaw = state.yaw
	_eyes_at = _eyes_at.lerp(eyes, rate)
	_yaw = lerp_angle(_yaw, state.yaw, rate)
	_pitch = lerpf(_pitch, state.pitch, rate)
	var seat: Seat = state.seat
	var seated: bool = seat != null
	_sitting = move_toward(_sitting, 1.0 if seated and not seat.lying and not seat.cross_legged else 0.0, delta * 1.1)
	_crossed = move_toward(_crossed, 1.0 if seated and seat.cross_legged else 0.0, delta * 1.1)
	_lying = move_toward(_lying, 1.0 if seated and seat.lying else 0.0, delta * 1.0)
	if seated:
		_seat_at = seat.eye.global_position
		_seat_yaw = seat.facing_yaw()
		_body_yaw = lerp_angle(_body_yaw, _seat_yaw, 1.0 - exp(-TURN_RATE * delta))
		return
	var going: Vector2 = _going()
	var goal: float = _yaw
	if going.length() > WALKS_ABOVE:
		# Backwards it walks with its back first, not with a turned head.
		var way: float = atan2(-going.x, -going.y)
		var off: float = angle_difference(_yaw, way)
		if absf(off) > PI * 0.6:
			off = wrapf(off + PI, -PI, PI)
		goal = _yaw + clampf(off, -STRAFE_TURN, STRAFE_TURN)
	else:
		var turned: float = angle_difference(_body_yaw, _yaw)
		goal = _body_yaw + turned - clampf(turned, -NECK_TURN, NECK_TURN) * 0.6
	_body_yaw = lerp_angle(_body_yaw, goal, 1.0 - exp(-TURN_RATE * delta))


## Speed over the floor. A tiny player hurries where the reflection strolls.
func _going() -> Vector2:
	if not state.walking or state.adrift:
		return Vector2.ZERO
	return Vector2(state.velocity.x, state.velocity.z)


func _place_body(delta: float) -> void:
	var floor_y: float = state.feet.y
	var grown: float = SCALE * _own_size()
	var roll: float = sin(_time * 0.61) * SWAY * state.buzz * 2.0
	var stand: Vector3 = Vector3(_eyes_at.x, floor_y, _eyes_at.z)
	var facing: Basis = Basis(Vector3.UP, _body_yaw)
	var sat: float = smoothstep(0.0, 1.0, _sitting)
	var lay: float = smoothstep(0.0, 1.0, _lying)
	var ahead: Vector3 = Basis(Vector3.UP, _seat_yaw) * Vector3.FORWARD
	var place_at: Vector3 = stand.lerp(_seat_at + (ahead * SEATED.x + Vector3.DOWN * SEATED.y) * _own_size(), sat)
	if _crossed > 0.0:
		var bottom: Vector3 = _seat_at + Vector3.DOWN * CROSSED_EYES
		place_at = place_at.lerp(bottom, smoothstep(0.0, 1.0, _crossed))
		floor_y = place_at.y
	var turn: Basis = facing * Basis.from_euler(Vector3(LYING_TILT * lay, 0.0, roll * 0.4))
	if lay > 0.0:
		var flat: Vector3 = _seat_at + facing * LYING_AT - turn * Vector3(0.0, WizardBody.EYE_HEIGHT * SCALE, 0.0)
		place_at = place_at.lerp(flat, lay)
	_body.global_transform = Transform3D(turn.scaled(Vector3.ONE * grown), place_at)
	_pose.floor_y = floor_y if lay < 0.5 else -INF
	_body.swing.floor_y = floor_y
	_body.swing.size = _own_size()
	_body.swing.gravity = 1.0 - lay
	_body.swing.seat_y = _seat_at.y - SEAT_BELOW_EYES * _own_size() if sat > 0.6 else _seat_at.y - LYING_CLOTH if lay > 0.8 else -INF
	_body.swing.lying = lay > 0.8
	_pose.stretched = lay
	if lay > 0.0:
		for side: int in 2:
			var foot: Vector3 = LYING_FEET * Vector3(-1.0 if side == WizardPose.LEFT else 1.0, 1.0, 1.0)
			_pose.feet_at[side] = Transform3D(facing * Basis(Vector3.RIGHT, LYING_FEET_TILT), _seat_at + facing * foot)
	var crouch: float = 0.0
	if _sitting + _lying + _crossed <= 0.0 and not state.adrift:
		crouch = clampf((EYE_HEIGHT - (_eyes_at.y - floor_y)) / 0.7, 0.0, 1.0)
	_pose.drop = lerpf(_pose.drop, crouch * CROUCH_DROP, 1.0 - exp(-12.0 * delta))
	_pose.lean = lerpf(_pose.lean, crouch * CROUCH_LEAN, 1.0 - exp(-12.0 * delta))
	# It looks down at somebody that small.
	var pitch: float = lerpf(_pitch, -0.95, _towering() * 0.85)
	var nod: float = clampf(pitch, NOD.x, NOD.y)
	var turned: float = clampf(angle_difference(_body_yaw, _yaw), -1.2, 1.2)
	_pose.head = Vector3(nod + _pose.lean * 0.9 - 0.75 * lay, turned, roll)
	_pose.gaze = Vector2(_pupils.x * GLANCE.x, clampf(pitch - nod, -0.45, 0.45) + _pupils.y * GLANCE.y)


## The clip that goes with what the player does.
func _move(_delta: float) -> void:
	var going: Vector2 = _going()
	var speed: float = going.length()
	if state.adrift or _crossed > 0.35:
		_body.play(&"Sit_Floor_Idle")
	elif _sitting > 0.35:
		_body.play(&"Sit_Chair_Idle")
	elif state.walking and not state.on_floor and absf(state.velocity.y) > 0.8:
		_body.play(&"Jump_Idle")
	elif speed > WALKS_ABOVE:
		var ahead: Vector2 = Vector2(-sin(_body_yaw), -cos(_body_yaw))
		var way: float = 1.0 if going.dot(ahead) >= -0.05 * speed else -1.0
		if speed > RUNS_ABOVE and way > 0.0:
			_body.play(&"Running_A", clampf(speed / RUN_PACE, 0.75, 1.2))
		else:
			_body.play(&"Walking_A", way * clampf(speed / WALK_PACE, 0.35, 2.2))
	else:
		_body.play(&"Idle", 1.0 - 0.6 * _lying)


## Called once the head is where it belongs: whatever is held goes to its place, and
## the hands go after it.
func _fill_hands(lips: Transform3D) -> void:
	var delta: float = get_process_delta_time()
	lips = lips.orthonormalized()
	lips_at = lips.origin
	# A tiny visitor holds tiny things.
	var tiny: Vector3 = Vector3.ONE * _own_size()
	lips.basis = lips.basis.scaled(tiny)
	var casting: bool = wand != null and wand.is_visible_in_tree() and (wand.get_node("Grip") as Node3D).visible
	var reading: bool = book != null and book.is_visible_in_tree()
	var item: HeldItem = _item()
	_stowed = move_toward(_stowed, 1.0 if casting else 0.0, delta * 5.0)
	_pose.reach[WizardPose.LEFT] = move_toward(_pose.reach[WizardPose.LEFT], 1.0 if reading or item is Lute and not casting else _rests_hand(), delta * 3.5)
	_pose.reach[WizardPose.RIGHT] = move_toward(_pose.reach[WizardPose.RIGHT], 1.0 if reading or item or casting else _rests_hand(), delta * 3.5)
	_holding = move_toward(_holding, 1.0 if item and not casting else 0.0, delta * 3.0)
	var lifted: float = smoothstep(0.0, 1.0, item.lift) if item else 0.0
	_pose.twist = lerpf(_pose.twist, 0.40 * lifted * _holding + (0.15 if casting else 0.0), 1.0 - exp(-9.0 * delta))
	_pose.purse = lifted if item is Smokable else 0.0
	var across: bool = casting or item != null and not item is Lute and not reading
	_body.swing.aside = move_toward(_body.swing.aside, 1.0 if across else 0.0, delta * 3.0)
	if _towering() > 0.05:
		_hands_on_hips()
	elif _lying > 0.0:
		_hands_on_belly()
	var chest: Transform3D = Transform3D(_body.global_basis.orthonormalized().scaled(tiny), _body.global_transform * CHEST)
	var eyes: Transform3D = (others.global_transform if is_guest else player.view()).affine_inverse()
	if reading:
		_read_book(eyes)
	elif item:
		_hold(item, chest, eyes, lips, lifted)
	if casting:
		_cast_with(chest, eyes)


func _rests_hand() -> float:
	return 1.0 if _towering() > 0.5 or _lying > 0.4 else 0.0


## How one stands before somebody so small.
func _hands_on_hips() -> void:
	for side: int in 2:
		var out: float = -1.0 if side == WizardPose.LEFT else 1.0
		_grab(side, _body.global_transform * Vector3(out * 0.27, 0.79, -0.03), _body.global_basis * Vector3(-out * 0.4, 0.5, 0.6))


## In the hammock there is nothing for them to do.
func _hands_on_belly() -> void:
	for side: int in 2:
		var out: float = -1.0 if side == WizardPose.LEFT else 1.0
		_grab(side, _body.global_transform * Vector3(out * 0.10, 0.88, -0.36), _body.global_basis * Vector3(0.0, 1.0, 0.0))


func _hold(item: HeldItem, chest: Transform3D, eyes: Transform3D, lips: Transform3D, lifted: float) -> void:
	var rest: Transform3D = Transform3D(Basis.from_euler(item.rest_degrees * (PI / 180.0)), item.rest_position)
	var settled: bool = is_guest or hands.state == Hands.State.HOLDING
	var at: Transform3D = chest * (rest if settled else eyes * item.global_transform)
	var squeeze: float = 1.0
	var size: float = ITEM_SCALE
	var grown: float = _own_size()
	var to_lips: Transform3D = at
	if item is LongPipe:
		# The stem is shorter than the player's, or the arm could not reach the bowl.
		squeeze = PIPE_LENGTH
		if settled:
			at = chest * _turned(PIPE_TURN, PIPE_AT)
		to_lips = lips * _turned(PIPE_SMOKED, Vector3.ZERO)
	elif item is Joint:
		if settled:
			at = chest * _turned(JOINT_TURN, JOINT_AT)
		to_lips = lips * _turned(JOINT_SMOKED, Vector3(0.0, -0.007, 0.013))
	elif item is Tankard:
		to_lips = _at_lips(lips, TANKARD_TIP, TANKARD_RIM)
	elif item is Teacup:
		if settled:
			at = chest * _turned(CUP_TURN, CUP_AT)
		# The rim stays at the lips while the cup tips further back as it empties.
		to_lips = _at_lips(lips, CUP_TIP.x + CUP_TIP.y * (1.0 - (item as Teacup).fill), CUP_RIM)
	elif item is Letter:
		if settled:
			at = chest * _turned(LETTER_TURN, LETTER_AT)
		to_lips = lips * _turned(LETTER_READ_TURN, LETTER_READ)
	elif item is Lute:
		size = LUTE_SCALE
		if settled:
			at = _body.global_transform * _turned(LUTE_TURN, LUTE_AT)
			to_lips = at
	else:
		# Watering can and rod do what they do before the player's eyes.
		at = chest * eyes * item.global_transform
		if item is FishingRod:
			# Steeper, or the wrist would have to break.
			var hand_at: Transform3D = Transform3D(Basis.IDENTITY, (item.get_node("Hand") as Node3D).position)
			at = at * hand_at * _turned(ROD_TURN, Vector3.ZERO) * hand_at.affine_inverse()
			at.origin += chest.basis * ROD_SHIFT
		to_lips = at
	at = at.orthonormalized().interpolate_with(to_lips.orthonormalized(), lifted)
	at.basis = at.basis.scaled(Vector3.ONE * size * grown)
	if is_guest:
		at = others.on_the_way(at)
	at.origin += _body.global_basis * Vector3(0.1, -0.4, 0.25) * _stowed
	_held.place(at, squeeze)
	_held.display(watched and _stowed < 0.9)
	if _stowed < 0.5 and _towering() < 0.5:
		var hand: Transform3D = at
		# The bowl comes closer when the stem is shortened, and the hand with it.
		hand.origin += at.basis.z * PIPE_BOWL * (1.0 - squeeze)
		_grab_like(_arms_of(item), hand, item)


static func _at_lips(lips: Transform3D, tip: float, rim: Vector3) -> Transform3D:
	return lips * Transform3D(Basis.IDENTITY, RIM_AT) * _turned(Vector3(tip, 0.0, 0.0), Vector3.ZERO) * Transform3D(Basis.IDENTITY, -rim * ITEM_SCALE)


func _read_book(eyes: Transform3D) -> void:
	# The covers face whoever stands before the wizard.
	var pages: Node3D = book.get_node("%Book") as Node3D
	var from_book: Transform3D = eyes * pages.global_transform
	var turn: Basis = _body.global_basis.orthonormalized() * Basis(Vector3.RIGHT, BOOK_TILT) * from_book.basis
	var middle: Vector3 = _body.global_transform * (BOOK_AT + Vector3(from_book.origin.x, minf(from_book.origin.y + 0.01, 0.0), 0.0))
	var at: Transform3D = Transform3D(turn.scaled(Vector3.ONE * BOOK_SCALE), middle) * pages.transform.affine_inverse()
	_held.place(at)
	_held.display(watched)
	_grab_like(_arms_of(book), at, book)


func _cast_with(chest: Transform3D, eyes: Transform3D) -> void:
	var at: Transform3D = chest * eyes * wand.global_transform
	_casting.place(at)
	_grab_like(_arms_of(wand), at, wand)


func _grab(side: int, at: Vector3, axis: Vector3) -> void:
	_pose.grip[side] = null
	_pose.reach_at[side] = at
	_pose.reach_axis[side] = axis.normalized()


## Every hand that holds a part of this thing before the player's eyes does the same here.
## `at` is where the thing is in the mirror, `inside` what the hands move along with.
func _grab_like(arms: Array[WizardArm], at: Transform3D, thing: Node3D) -> void:
	var back: Transform3D = thing.global_transform.affine_inverse()
	for arm: WizardArm in arms:
		var side: int = WizardPose.LEFT if arm.side == WizardArm.Which.LEFT else WizardPose.RIGHT
		_pose.grip[side] = arm
		_pose.grip_at[side] = at * back * arm.global_transform
		_pose.grip_scale = SCALE
		_pose.reach_at[side] = at * back * arm.global_position


static func _arms_of(thing: Node) -> Array[WizardArm]:
	var arms: Array[WizardArm] = []
	for node: Node in thing.find_children("*", "Node3D", true, false):
		if node is WizardArm:
			arms.append(node as WizardArm)
	return arms


static func _turned(degrees: Vector3, at: Vector3) -> Transform3D:
	return Transform3D(Basis.from_euler(degrees * (PI / 180.0)), at)


func _move_face(delta: float) -> void:
	_blink_in -= delta
	if _blink_in <= 0.0:
		_blink_in = randf_range(BLINK_GAP.x, BLINK_GAP.y)
		_blink = 1.0
	_blink = maxf(_blink - delta / BLINK_SECONDS, 0.0)
	_glance_in -= delta
	_glance_left -= delta
	if _glance_in <= 0.0:
		_glance_in = randf_range(GLANCE_GAP.x, GLANCE_GAP.y)
		_glance_left = randf_range(GLANCE_SECONDS.x, GLANCE_SECONDS.y)
		_glance = Vector2([-1.0, 1.0].pick_random(), randf_range(-0.3, 0.5))
	var goal: Vector2 = _glance if _glance_left > 0.0 else Vector2.ZERO
	_pupils = _pupils.lerp(goal, 1.0 - exp(-14.0 * delta))
	var smokable: Smokable = _item() as Smokable
	var drawing: bool = smokable != null and smokable.raised and smokable.lift > 0.75
	if _was_drawing and not drawing:
		_puff = 1.0
	_was_drawing = drawing
	_puff = move_toward(_puff, 0.0, delta / 1.4)
	var tired: float = 0.30 * state.redness + 0.22 * state.beer + (0.30 if drawing else 0.0)
	var faces: float = Trips.amount(&"faces")
	_pose.lids = lerpf(_pose.lids, clampf(0.20 + tired + 0.30 * _anger - 0.45 * faces, -0.3, 0.72), 1.0 - exp(-8.0 * delta))
	_pose.blink = _blink
	_pose.anger = _anger
	_pose.talk = maxf(_mouth, 0.55 * sin(_puff * PI))


func _show_trip() -> void:
	var faces: float = Trips.amount(&"faces")
	_pose.grin = faces * (1.0 + 0.1 * sin(_time * 1.3))
	_pose.third_eye = smoothstep(0.15, 0.8, faces) * (1.0 - 0.9 * sin(minf(fposmod(_time, 5.3) * 5.0, 1.0) * PI))

class_name Reflection
extends Node3D
## The wizard as the mirror shows them. It copies the player: head, step, seat and whatever the
## hands do. It is not always punctual, and trips bring out its own nature. Only the mirror's
## camera sees it, and only then does it move. All of it faces -Z.
## The wizards of other players (net/guest.gd) are the same thing, seen by everybody.
## It only decides what the body does; WizardMotion works out how.

const GROUP: StringName = &"reflection"
## Robes with cloth hanging down the back.
const MANTLES: Array[StringName] = [&"Walk", &"Night"]
const EYE_HEIGHT: float = 1.6
## How quickly it copies the player, sober and with everything the cellar offers.
const PROMPT: float = 45.0
const TARDY: float = 3.2
## Now and then its eyes go somewhere of their own.
const GLANCE_GAP: Vector2 = Vector2(14.0, 40.0)
const GLANCE_SECONDS: Vector2 = Vector2(0.7, 1.6)
const GLANCE: Vector2 = Vector2(0.42, 0.22)

## How far the head turns before the body follows.
const NECK_TURN: float = 0.7
const TURN_RATE: float = 6.0
const FARTHEST_LOOK: Vector2 = Vector2(1.2, 0.7)
const WALKS_ABOVE: float = 0.15
## Falling or rising faster than this is a jump; less is a step.
const LEAPS_ABOVE: float = 0.8
## How far the eyes go down when crouching.
const CROUCH_DEPTH: float = 0.7
## Seconds it takes to sit down or get up.
const SETTLE_SECONDS: float = 0.95
## Smaller than this, one does not fill a chair.
const LOST_IN_SEAT: float = 0.5
## Sitting on the floor.
const FLOOR_SEAT: float = 0.02
## The player's own legs are nowhere to be seen on the way to a seat, so nobody runs there.
const FASTEST_SHUFFLE: float = 2.0
const PUFF_SECONDS: float = 1.4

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
## From standing to the seat, and the last place in it.
## In somebody's arms, the body faces them.
var _embraces: bool = false
var _embrace_yaw: float = 0.0
var _settled: float = 0.0
var _seat_at: Transform3D
var _seat: Seat
var _seat_floor: float = 0.0
var _was_at: Vector3
var _leaps: bool = false
var _glance_in: float = 12.0
var _glance_left: float = 0.0
var _glance: Vector2
var _pupils: Vector2
var _mouth: float = 0.0
var _anger: float = 0.0
var _puff: float = 0.0
var _was_drawing: bool = false
var _emote: Vector2i
var _time: float = 0.0
var _fresh: bool = true

@onready var _figure: WizardFigure = %Figure
@onready var _motion: WizardMotion = %Motion
@onready var _held: HeldTwin = %Held
@onready var _casting: HeldTwin = %Casting


## Before the body dresses.
func _enter_tree() -> void:
	($Figure as WizardFigure).is_own = not is_guest


func _ready() -> void:
	if not is_guest:
		add_to_group(GROUP)
	top_level = true
	_motion.held.way = _on_the_way
	_motion.music = DanceBeat.now
	if not is_guest:
		_motion.held.twin = _held
		_motion.held.wand_twin = _casting


func _process(delta: float) -> void:
	_time += delta
	if not is_guest:
		state.read(player, buzz, hands, book)
	else:
		wand = others.wand
		book = others.book
	_choose_things()
	# The arms the player sees wear the same clothes, so this goes on without the mirror.
	_figure.show_state(_toad(), Trips.amount(&"cosmos"), state.redness, state.stars, state.bliss)
	_copy_player(delta)
	_follow_emote()
	_figure.visible = watched
	_held.display(watched)
	_casting.display(watched)
	if is_guest:
		for thing: Node3D in [others.item, others.wand, others.book]:
			if is_instance_valid(thing) and thing != others.book:
				thing.visible = watched
	if not watched:
		_motion.fresh = true
		return
	_place_body(delta)
	_make_faces(delta)
	_fill_hands()
	_motion.advance(delta)
	_figure.open_third_eye(_third_eye())
	lips_at = _figure.skeleton.global_transform * _motion.lips().origin


## The body itself, for whatever happens to all of it.
func figure() -> WizardFigure:
	return _figure


## How it moves.
func motion() -> WizardMotion:
	return _motion


## Puts the arms around whoever stands in that direction, which is `other`.
func embrace(yaw: float, other: Reflection) -> void:
	_motion.hugs_mantle = other.figure().robe in MANTLES
	_embraces = true
	_embrace_yaw = yaw
	if watched:
		_motion.act(&"hug")


func let_go() -> void:
	_embraces = false


## A visitor's clothes.
func dress(clothes: Array[WizardClothing]) -> void:
	_figure.wear(clothes)


## Called by the mirror: how far the mouth is open, and whether that was uncalled for.
func speak(mouth: float, rude: bool) -> void:
	_mouth = mouth
	_anger = move_toward(_anger, 1.0 if rude else 0.0, get_process_delta_time() * 3.0)


func _item() -> HeldItem:
	if is_guest:
		return others.item if is_instance_valid(others.item) else null
	return hands.home.item if hands.home and (hands.home.item.held or hands.state == Hands.State.RETURNING) else null


func _is_reading() -> bool:
	return book != null and (book.is_visible_in_tree() if not is_guest else state.reading)


## Gestures are begun once, a dance goes on for as long as it is said to.
func _follow_emote() -> void:
	var what: StringName = Emotes.name_of(state.emote)
	_motion.dance = what if Emotes.is_dance(what) else &""
	var now: Vector2i = Vector2i(state.emote, state.emote_turn)
	if now == _emote:
		return
	_emote = now
	if what:
		if watched and not Emotes.is_dance(what):
			_motion.act(what)
		elif _motion.gesture:
			_motion.act(&"")


## The real things leave the mirror even while nobody looks, or they would flash up.
func _choose_things() -> void:
	if is_guest:
		return
	_held.follow(book if _is_reading() else _item())
	_casting.follow(wand)


func _copy_player(delta: float) -> void:
	var drunk: float = clampf(state.buzz + state.sway * 0.4, 0.0, 1.0)
	var rate: float = 1.0 - exp(-lerpf(PROMPT, TARDY, sqrt(drunk)) * delta)
	if is_guest:
		# Late enough already.
		rate = 1.0
	var eyes: Vector3 = state.eyes
	if state.leaning and not state.seat:
		# The eyes went closer to something, the wizard did not.
		eyes = state.feet + Vector3.UP * EYE_HEIGHT * state.size
	if _fresh or eyes.distance_to(_eyes_at) > 1.5:
		_fresh = false
		_eyes_at = eyes
		_yaw = state.yaw
		_pitch = state.pitch
		_body_yaw = state.yaw
	_eyes_at = _eyes_at.lerp(eyes, rate)
	_yaw = lerp_angle(_yaw, state.yaw, rate)
	_pitch = lerpf(_pitch, state.pitch, rate)
	var goal: float = _yaw
	if state.seat:
		goal = state.seat.facing_yaw()
	elif not state.walking or Vector2(state.velocity.x, state.velocity.z).length() < WALKS_ABOVE * state.size:
		var turned: float = angle_difference(_body_yaw, _yaw)
		goal = _body_yaw + turned - clampf(turned, -NECK_TURN, NECK_TURN) * 0.6
	if _embraces:
		goal = _embrace_yaw
	_body_yaw = lerp_angle(_body_yaw, goal, 1.0 - exp(-TURN_RATE * delta))


func _place_body(delta: float) -> void:
	var stand: Transform3D = Transform3D(Basis(Vector3.UP, _body_yaw), Vector3(_eyes_at.x, state.feet.y, _eyes_at.z))
	_settled = move_toward(_settled, 1.0 if state.seat else 0.0, delta / SETTLE_SECONDS)
	if _motion.fresh:
		_settled = 1.0 if state.seat else 0.0
	if state.seat:
		if state.seat != _seat:
			_seat_floor = WizardSeats.floor_before(state.seat, state.size)
		# Somebody tiny on a large chair sits on the cushion like on a meadow.
		var lost: bool = state.size < LOST_IN_SEAT and not state.seat.for_the_tiny
		_seat_at = WizardSeats.where(state.seat, _motion, _seat_floor, state.size, lost)
	elif state.adrift:
		_motion.posture = WizardMotion.Posture.CROSSED
		_motion.seat_height = FLOOR_SEAT
		_motion.outline.clear()
	else:
		_motion.posture = WizardMotion.Posture.STANDING
	_seat = state.seat
	var at: Transform3D = stand.interpolate_with(_seat_at, smoothstep(0.0, 1.0, _settled)) if _settled > 0.0 else stand
	if _motion.fresh:
		_was_at = at.origin
	var velocity: Vector3 = state.velocity
	if not state.walking or state.adrift:
		velocity = ((at.origin - _was_at) / maxf(delta, 0.001)).limit_length(FASTEST_SHUFFLE) * Vector3(1.0, 0.0, 1.0)
	_was_at = at.origin
	_leaps = state.walking and not state.on_floor and (_leaps or absf(state.velocity.y) > LEAPS_ABOVE * state.size)
	_motion.velocity = velocity
	_motion.on_floor = not _leaps
	at.basis = at.basis * Basis(Vector3.UP, _motion.spin)
	_figure.global_transform = Transform3D(at.basis.orthonormalized().scaled(Vector3.ONE * state.size), at.origin)
	var low: float = 0.0
	if state.walking and not state.adrift:
		low = clampf((EYE_HEIGHT - (_eyes_at.y - state.feet.y) / state.size) / CROUCH_DEPTH, 0.0, 1.0)
	_motion.crouch = low if low > 0.04 else 0.0
	var turned: float = angle_difference(_body_yaw, _yaw)
	# Going around in a dance, one looks where one is going.
	turned *= 1.0 - minf(absf(_motion.spin), 1.0)
	_motion.look = Vector2(clampf(turned, -FARTHEST_LOOK.x, FARTHEST_LOOK.x), clampf(-_pitch, -FARTHEST_LOOK.y, FARTHEST_LOOK.y))


## Whatever is held on its way from home and back.
func _on_the_way(at: Transform3D) -> Transform3D:
	if is_guest:
		return others.on_the_way(at)
	var item: HeldItem = _item()
	if _is_reading() or not item or hands.state == Hands.State.HOLDING:
		return at
	var near_eyes: Vector3 = (player.view() * item.pose()).origin
	var whole: float = maxf(hands.home.global_position.distance_to(near_eyes), 0.01)
	var there: float = clampf(1.0 - item.global_position.distance_to(near_eyes) / whole, 0.0, 1.0)
	return item.global_transform.interpolate_with(at, there)


func _fill_hands() -> void:
	var item: HeldItem = _item()
	var held: WizardHeld = _motion.held
	var thing: Node3D = book if _is_reading() else item
	if held.thing != thing:
		held.take(thing)
	held.wand = wand as Wand
	held.squeeze = WizardHeld.PIPE_LENGTH if item is LongPipe else 1.0
	held.lift = item.lift if item and thing == item else 0.0
	held.left = item.amount() if item else 1.0
	held.is_leaving = not is_guest and hands.state == Hands.State.RETURNING and thing == item


func _make_faces(delta: float) -> void:
	_glance_in -= delta
	_glance_left -= delta
	if _glance_in <= 0.0:
		_glance_in = randf_range(GLANCE_GAP.x, GLANCE_GAP.y)
		_glance_left = randf_range(GLANCE_SECONDS.x, GLANCE_SECONDS.y)
		_glance = Vector2([-1.0, 1.0].pick_random(), randf_range(-0.5, 0.3)) * GLANCE
	_pupils = _pupils.lerp(_glance if _glance_left > 0.0 else Vector2.ZERO, 1.0 - exp(-14.0 * delta))
	if _motion.gesture == &"":
		_motion.glance = _pupils
	var smokable: Smokable = _item() as Smokable
	var drawing: bool = smokable != null and smokable.raised and smokable.lift > 0.75
	if _was_drawing and not drawing:
		_puff = 1.0
	_was_drawing = drawing
	_puff = move_toward(_puff, 0.0, delta / PUFF_SECONDS)
	var faces: float = _toad()
	_motion.tired = clampf(0.55 * state.redness + 0.3 * state.beer + (0.35 if drawing else 0.0) - 0.8 * faces, 0.0, 1.0)
	_motion.cheer = clampf(faces * 1.4 + 0.45 * state.buzz, 0.0, 1.0) * (1.0 - _anger)
	_motion.anger = _anger
	_motion.tipsy = clampf(state.buzz + state.sway * 0.4, 0.0, 1.0)
	_motion.talk = maxf(_mouth, 0.55 * sin(_puff * PI))
	# Nobody fidgets while speaking or while on the way somewhere.
	_motion.restless = state.emote == 0 and (_mouth <= 0.0 and state.walking and not state.leaning or state.seat != null)


## Seen by whoever is on Toad Venom, on everybody, and by everybody on whoever is.
func _toad() -> float:
	return maxf(state.toad, Trips.amount(&"faces"))


## It blinks as well.
func _third_eye() -> float:
	return smoothstep(0.15, 0.8, _toad()) * (1.0 - 0.9 * sin(minf(fposmod(_time, 5.3) * 5.0, 1.0) * PI))

class_name Cat
extends Node3D
## Sleeps, tolerates being stroked, and hunts smoke. It changes places only while
## nobody is looking, so no one has ever seen it walk.

const GROUP: StringName = &"cat"
const SPOT_KEY: String = "cat_spot"
const MOVE_GAP: Vector2 = Vector2(80.0, 200.0)
const RETRY_SECONDS: float = 4.0
## It never appears this close to the player.
const PRIVACY: float = 1.3
const LAP_AFTER: float = 25.0
## Whoever sits there sees no body of their own, but the others see a robe: up onto it, and toward the knees.
const ON_ROBE: Vector2 = Vector2(0.24, 0.14)
## Nothing attracts a cat like somebody who has stopped moving on purpose.
const CALMING: StringName = &"tea:dusk_chamomile"
const CALM_HASTE: float = 3.0
## If the player keeps looking, it gives up on secrecy and leaps.
const LAP_PATIENCE: float = 25.0
const HOP_SECONDS: float = 0.75
const HOP_HEIGHT: float = 0.55

const SMOKE_SIGHT: float = 4.5
const PAW_REACH: float = 0.95
const AWAKE_SECONDS: float = 6.0

## From the forehead to the tail, once the hand is there.
const STROKE_SECONDS: float = 1.35
const REACH_SECONDS: float = 0.5
const WITHDRAW_SECONDS: float = 0.5
## Every few strokes begin with a scratch between the ears.
const SCRATCH_EVERY: int = 3
const SCRATCH_SECONDS: float = 0.9
const SCRATCH_SIZE: float = 0.011
## Lets the eyes arrive before the hand does.
const FIRST_STROKE_AFTER: float = 0.4
## Where the palm goes, along the cat's length.
const STROKE_FROM: float = 0.225
const STROKE_TO: float = -0.22
## How far the palm lies down the side that faces the player.
const STROKE_SIDE: float = 0.035
const ENOUGH_STROKES: int = 12
## After somebody else's stroke it waits this long for the next.
const THEIR_NEXT: float = 5.0
const CONTENT_PER_STROKE: float = 0.3
const CONTENT_SECONDS: float = 40.0
const SILENT_DB: float = -50.0
const PURR_DB: float = -16.0

const GREETING_LINES: Array[String] = [
	"A cat, at rest. It has been at rest since spring.",
	"A cat, at rest. It was here before the tower, in spirit.",
	"One cat. Orange, warm, and heavier than it looks. It looks heavy.",
]
const STROKE_LINES: Array[String] = [
	"The cat permits this. It will be mentioned in the invoice.",
	"Warm, loud, and slightly dusty. Like a good book.",
	"The purring has a second, lower purr inside it.",
	"You have found the spot. There are nine others, all secret.",
	"The cat closes one eye. The other one is still on duty.",
	"It leans into your hand with its entire weight, which is considerable.",
	"Somewhere in there is a small cat, very well insulated.",
]
const ENOUGH_LINE: String = "The cat places one paw on your hand. That will do."
const MOVED_LINES: Array[String] = [
	"The cat was over there a moment ago. Nobody saw anything.",
	"The cat has always been here. Its expression is very clear about this.",
	"A cat, in a new place, in an old position.",
	"You did not hear it move. It would like you to think about that.",
]
const LAP_HINT: String = "[{interact}]  Pet the cat, hold to keep going"
const LAP_LINE: String = "There is a cat on you. You live here now."
const HUNT_LINES: Array[String] = [
	"The cat has caught it. The cat has caught nothing. The cat is satisfied.",
	"One swipe. The smoke has been dealt with.",
	"A great hunter, provided that the prey is slow, and smoke.",
]
const BUMP_LINES: Array[String] = [
	"You have walked into the cat. The cat has made a note of the time.",
	"The cat does not move. It was here first, and it was here on purpose.",
	"One eye opens. It has seen your feet, and expected better of them.",
]
const WATER_LINE: String = "Not a drop comes out. The can has met the cat."

@export var meow: AudioStream
@export var chirp: AudioStream

## Seconds of being awake left.
var awake: float = 0.0
## From 0 to 1; drives the purring.
var content: float = 0.0
var on_lap: bool = false

var _spot: CatSpot
## The lap on offer, while the player sits somewhere that has one.
var _lap: CatSpot
var _move_in: float
var _lap_in: float = 0.0
## Whose lap that is, by the number of their computer. The host's cat decides, all others follow.
var _lap_of: int = 0
var _own_seat: Seat
var _seats_before: Dictionary[int, Seat] = {}
var _hop: Tween
## Somebody else strokes it: seconds since they began, and until it may walk off again.
var _their_stroke: float = -1.0
var _petted: float = 0.0
## Moved, but not seen in the new place yet.
var _unseen_move: bool = false
var _hopping: bool = false
var _time: float = 0.0
## Seconds since the current stroke began, or below 0 without one.
var _stroke: float = -1.0
var _stroke_in: float = -1.0
var _strokes: int = 0
var _queued: bool = false
var _scratching: bool = false
## From 0, just let go, to 1, out of view.
var _withdrawn: float = 1.0
## How much the hand is felt, and how far along the back it is, both from 0 to 1.
var _touch: float = 0.0
var _along: float = 0.0
## How much the head pushes into the palm, and the back rises to meet it.
var _nuzzle: float = 0.0
var _arch: float = 0.0
var _ear_rests: Array[Transform3D] = []
var _hunt_in: float = 0.0
var _blink_in: float = 3.0
var _lids: float = 0.0
var _flick: float = 0.0

@onready var _visual: Node3D = $Visual
@onready var _head: Node3D = %Head
@onready var _torso: Node3D = %Torso
@onready var _tail: Node3D = %Tail
@onready var _paw: Node3D = %Paw
@onready var _eyelids: Array[MeshInstance3D] = [%OpenEyes/LeftEye/Lid, %OpenEyes/RightEye/Lid]
@onready var _pupils: Array[Node3D] = [%LeftPupil, %RightPupil]
@onready var _hand: PettingHand = $PettingHand
@onready var _ears: Array[Node3D] = [%Ear, %Ear2]
@onready var _floor_use: Interactable = $Interactable
@onready var _lap_use: Interactable = $LapInteractable
@onready var _lean: LeanIn = $LeanIn
@onready var _solid: CollisionShape3D = $Body/Shape
@onready var _purr: AudioStreamPlayer3D = %Purr
@onready var _voice: AudioStreamPlayer3D = %Voice
@onready var _paw_sound: AudioStreamPlayer3D = %PawSound
@onready var _land_sound: AudioStreamPlayer3D = %LandSound
@onready var _head_rest: Vector3 = _head.position
@onready var _paw_rest: Vector3 = _paw.position
@onready var _tail_rest: Vector3 = _tail.position


func _ready() -> void:
	add_to_group(GROUP)
	for ear: Node3D in _ears:
		_ear_rests.append(ear.transform)
	_offer(_lap_use, false)
	_purr.volume_db = SILENT_DB
	_move_in = randf_range(MOVE_GAP.x, MOVE_GAP.y)
	_lap_use.interacted.connect(stroke)
	_lean.entered.connect(_on_leaned_in)
	_lean.confirmed.connect(stroke)
	_lean.left.connect(_let_go)
	($Waterable as Waterable).refused.connect(func() -> void: Events.remarked.emit(WATER_LINE))
	Events.seated_changed.connect(func(seat: Seat) -> void: _own_seat = seat)
	Party.room.share(self, {&"move": [TYPE_STRING, TYPE_INT, TYPE_BOOL], &"stroke": []}, [&"move"])
	($Bump as Bump).bumped.connect(_on_bumped)
	Events.melody_played.connect(_on_melody_played)
	Events.slow_changes_skipped.connect(_on_slow_changes_skipped)
	Progress.saving.connect(_remember)
	# The spots join their group in _ready as well.
	_recall.call_deferred()


func _process(delta: float) -> void:
	_time += delta
	awake = maxf(awake - delta, 0.0)
	content = move_toward(content, 0.0, delta / CONTENT_SECONDS)
	_watch(delta)
	_breathe(delta)
	_update_stroke(delta)
	_update_purr(delta)
	if on_lap and _lap:
		# Some laps rock.
		global_transform = _place_on(_lap)
	if not _hopping:
		_wander(delta)


## Strokes from head to tail. Asking during a stroke queues one more, and so does
## holding the button.
func stroke() -> void:
	if _stroke >= 0.0:
		_queued = true
		return
	_stroke = 0.0
	_stroke_in = -1.0
	_strokes += 1
	_scratching = _strokes % SCRATCH_EVERY == 0
	_hand.depart(_camera().global_transform)
	awake = maxf(awake, AWAKE_SECONDS)
	Party.room.tell(self, &"stroke")


func lies_on(spot: CatSpot) -> bool:
	return _spot == spot and not on_lap


func perform(action: StringName, args: Array, _mine: bool) -> void:
	if action == &"stroke":
		_their_stroke = 0.0
		_petted = THEIR_NEXT
		awake = maxf(awake, AWAKE_SECONDS)
		return
	var spot: CatSpot = Party.find(args[0]) as CatSpot
	if not spot:
		return
	if _lean.active:
		_lean.leave()
	_lap_of = args[1]
	_lap = spot if _lap_of else null
	if _lap and args[2]:
		_leap()
	elif _lap:
		_appear_on_lap()
	elif args[2]:
		_jump_down(spot)
	else:
		_settle_at(spot)
		_unseen_move = true


func shared_state() -> Dictionary:
	return {"spot": Party.path_of(_lap if on_lap else _spot), "lap_of": _lap_of if on_lap else 0}


func take_state(now: Dictionary) -> void:
	perform(&"move", [now["spot"], now["lap_of"], false], false)
	_unseen_move = false


## Walked into. It does not move. It looks at you.
func _on_bumped(_push: Vector3, _strength: float) -> void:
	awake = maxf(awake, AWAKE_SECONDS)
	content = minf(content, 0.2)
	_flick = 1.0
	_play_voice(chirp)
	Events.remarked.emit(BUMP_LINES.pick_random())


func _recall() -> void:
	var saved: String = Progress.recall(SPOT_KEY, "")
	for spot: CatSpot in _spots():
		if spot.name == saved:
			_settle_at(spot)


func _remember() -> void:
	if _spot:
		Progress.remember(SPOT_KEY, String(_spot.name))


func _on_slow_changes_skipped() -> void:
	_move_in = 0.0
	_lap_in = 0.0


## The lullaby was meant for the fire, but works on anything orange.
func _on_melody_played(melody: MelodyData) -> void:
	if melody.id == &"lullaby":
		awake = 0.0
		content = 1.0


# ---- Being elsewhere

func _wander(delta: float) -> void:
	if not on_lap and _unseen_move and _is_noticed():
		_unseen_move = false
		Events.happened.emit(&"cat_moved")
		if randf() < 0.5:
			Events.remarked.emit(MOVED_LINES.pick_random())
	if Party.is_visiting():
		return
	_look_for_lap()
	if on_lap and not _lap:
		_hop_off()
	_petted -= delta
	if on_lap or _hopping or _lean.active or _stroke >= 0.0 or _petted > 0.0:
		return
	if _lap:
		_lap_in -= delta * (CALM_HASTE if Codex.holds(CALMING) else 1.0)
		var unseen: bool = _is_hidden(global_position) and _is_hidden(_lap.global_position)
		if _lap_in <= 0.0 and unseen:
			_tell_move(_lap, false)
			_appear_on_lap()
		elif _lap_in <= -LAP_PATIENCE:
			_tell_move(_lap, true)
			_leap()
		return
	_move_in -= delta
	if _move_in <= 0.0 and _is_hidden(global_position):
		_move()


func _tell_move(spot: CatSpot, hops: bool) -> void:
	Party.room.tell(self, &"move", [Party.path_of(spot), _lap_of, hops])


## Anybody who sits may have a lap to offer. It stays with one for as long as that one sits.
func _look_for_lap() -> void:
	var seats: Dictionary[int, Seat] = {}
	if _own_seat:
		seats[Party.own_id()] = _own_seat
	for guest: Guest in Party.guests():
		if is_instance_valid(guest) and guest.body.state.seat:
			seats[guest.id] = guest.body.state.seat
	if seats == _seats_before:
		return
	var before: Dictionary[int, Seat] = _seats_before
	_seats_before = seats
	if _lap and seats.get(_lap_of) == before.get(_lap_of):
		return
	_lap = null
	_lap_of = 0
	_lap_in = LAP_AFTER
	for id: int in seats:
		_lap = seats[id].get_parent().find_child("CatLap", true, false) as CatSpot
		if _lap:
			_lap_of = id
			return


func _move() -> void:
	var next: CatSpot = _choose_spot()
	if not next:
		_move_in = RETRY_SECONDS
		return
	_settle_at(next)
	_tell_move(next, false)
	_unseen_move = true
	_move_in = randf_range(MOVE_GAP.x, MOVE_GAP.y)


func _choose_spot() -> CatSpot:
	var options: Array[CatSpot] = []
	var weights: PackedFloat32Array = PackedFloat32Array()
	for spot: CatSpot in _spots():
		var place: Vector3 = spot.global_position
		var eyes: Vector3 = Party.nearest_eyes(place)
		var is_here: bool = place.distance_to(global_position) < 0.3
		var is_close: bool = Vector2(place.x - eyes.x, place.z - eyes.z).length() < PRIVACY
		if not is_here and not is_close and spot.appeal() > 0.0 and _is_hidden(place):
			options.append(spot)
			weights.append(spot.appeal())
	if options.is_empty():
		return null
	return options[RandomNumberGenerator.new().rand_weighted(weights)]


func _spots() -> Array[CatSpot]:
	var spots: Array[CatSpot] = []
	for node: Node in get_tree().get_nodes_in_group(CatSpot.GROUP):
		spots.append(node as CatSpot)
	return spots


func _settle_at(spot: CatSpot) -> void:
	_spot = spot
	global_transform = spot.global_transform.orthonormalized()
	awake = 0.0


## Whether nobody can see this place, or anything close to it.
func _is_hidden(place: Vector3) -> bool:
	var camera: Camera3D = _camera()
	var side: Vector3 = camera.global_basis.x * 0.6
	var up: Vector3 = camera.global_basis.y * 0.5
	for offset: Vector3 in [Vector3.ZERO, side, -side, up, -up]:
		if camera.is_position_in_frustum(place + offset):
			return false
	return not Party.others_see(place)


func _is_noticed() -> bool:
	var camera: Camera3D = _camera()
	return camera.is_position_in_frustum(global_position) \
			and camera.global_position.distance_to(global_position) < 5.5


## Where the cat lies on a spot, or on somebody's lap.
func _place_on(spot: CatSpot) -> Transform3D:
	var place: Transform3D = spot.global_transform.orthonormalized()
	if spot != _lap or _lap_of == Party.own_id():
		return place
	var guest: Guest = Party.guest(_lap_of)
	var seat: Seat = guest.body.state.seat if guest else null
	var yaw: float = seat.facing_yaw() if seat else 0.0
	place.origin += Vector3(-sin(yaw) * ON_ROBE.y, ON_ROBE.x, -cos(yaw) * ON_ROBE.y)
	return place


func _appear_on_lap() -> void:
	global_transform = _place_on(_lap)
	_curl_up()


func _leap() -> void:
	_offer(_floor_use, false)
	_solid.set_deferred(&"disabled", true)
	_hop_to(_lap, _curl_up)


func _curl_up() -> void:
	_hopping = false
	if not _lap:
		# They got up in the meantime. Elsewhere, the host will say where it goes.
		if not Party.is_visiting():
			_hop_off()
		return
	on_lap = true
	_unseen_move = false
	_offer(_floor_use, false)
	var is_ours: bool = _lap_of == Party.own_id()
	_offer(_lap_use, is_ours)
	_solid.set_deferred(&"disabled", true)
	content = 1.0
	_strokes = 0
	_play_voice(chirp)
	if not is_ours:
		return
	Events.happened.emit(&"cat_on_lap")
	Events.remarked.emit(LAP_LINE)
	Events.hinted.emit(LAP_HINT)


func _hop_off() -> void:
	_lap_of = 0
	var spot: CatSpot = _nearest_spot()
	_tell_move(spot, true)
	_jump_down(spot)


func _jump_down(spot: CatSpot) -> void:
	on_lap = false
	_let_go()
	_offer(_lap_use, false)
	_spot = spot
	_hop_to(spot, _land)


## The only way anybody gets to see it travel: a single leap, without uncurling.
func _hop_to(spot: CatSpot, then: Callable) -> void:
	_hopping = true
	var from: Transform3D = global_transform
	var to: Transform3D = _place_on(spot)
	if _hop:
		_hop.kill()
	_hop = create_tween()
	_hop.tween_method(func(along: float) -> void:
		# Gathers itself, sails, and lands softly.
		global_transform = from.interpolate_with(to, smoothstep(0.0, 1.0, along))
		global_position.y += sin(smoothstep(0.0, 1.0, along) * PI) * HOP_HEIGHT, 0.0, 1.0, HOP_SECONDS)
	_hop.tween_callback(then)


## The two areas overlap, so the one not in use must not be in the way of the other.
func _offer(use: Interactable, offered: bool) -> void:
	use.enabled = offered
	use.collision_layer = Interactable.LAYER if offered else 0


func _nearest_spot() -> CatSpot:
	var nearest: CatSpot = null
	var best: float = INF
	for spot: CatSpot in _spots():
		var distance: float = spot.global_position.distance_to(global_position)
		if distance < best:
			nearest = spot
			best = distance
	return nearest


func _land() -> void:
	_hopping = false
	_offer(_floor_use, true)
	_solid.set_deferred(&"disabled", false)
	_land_sound.play()
	awake = AWAKE_SECONDS
	_flick = 1.0


# ---- Looking alive

## Follows drifting smoke with its eyes, and swats what comes too close.
func _watch(delta: float) -> void:
	var prey: SmokeShape = Gaze.nearest_smoke(get_tree(), _head.global_position, SMOKE_SIGHT)
	if prey:
		if awake <= 0.0:
			_play_voice(chirp)
		awake = maxf(awake, 2.5)
	var lively: float = smoothstep(0.0, 1.5, awake)
	var purring: bool = content > 0.55 and not prey
	if awake > 0.0 and not purring and _nuzzle <= 0.05:
		var target: Vector3 = prey.global_position if prey else Party.nearest_eyes(_head.global_position)
		Gaze.follow(_head, target, Vector2(1.15, 0.75), 5.0, delta)
	elif _nuzzle > 0.05:
		# Nose up, into the palm, and a little toward whoever it belongs to.
		Gaze.turn(_head, 0.25 * _hand_side(), -0.30, 5.0, delta)
	elif purring:
		Gaze.turn(_head, 0.18 * sin(_time * 0.6), -0.12, 2.5, delta)
	else:
		# Asleep, with its chin on its paws.
		Gaze.turn(_head, 0.12, 0.14, 2.5, delta)
	var raised: Vector3 = _head_rest + Vector3(0.0, 0.075, -0.015) * maxf(lively, content * 0.7)
	_head.position = _head.position.lerp(raised, 1.0 - exp(-4.0 * delta))
	_head.position.y += _nuzzle * 0.0025
	_show_eyes(delta, lively > 0.3 and not purring and _touch < 0.4, prey != null)
	if prey:
		_hunt(prey)
	_hunt_in -= delta


func _show_eyes(delta: float, open: bool, hunting: bool) -> void:
	_blink_in -= delta
	if _blink_in < -0.25:
		_blink_in = randf_range(2.5, 7.0)
	_lids = move_toward(_lids, 1.0 if open and _blink_in > 0.0 else 0.0, delta * 6.0)
	for lid: MeshInstance3D in _eyelids:
		lid.set_instance_shader_parameter("open", _lids)
	for pupil: Node3D in _pupils:
		pupil.scale.x = lerpf(pupil.scale.x, 2.3 if hunting else 1.0, 1.0 - exp(-6.0 * delta))


func _hunt(prey: SmokeShape) -> void:
	var toward: Vector3 = prey.global_position - _head.global_position
	if _hunt_in > 0.0 or _hopping or _stroke >= 0.0 or toward.length() > PAW_REACH:
		return
	_hunt_in = 2.2
	_paw_sound.play()
	prey.swat(toward.normalized() * 0.5 + global_basis.x * 0.4)
	if prey.is_mine:
		Events.happened.emit(&"cat_hunted")
		Events.remarked.emit(HUNT_LINES.pick_random())
	var reach: Vector3 = _paw_rest + _visual.to_local(prey.global_position).normalized() * 0.16 + Vector3.UP * 0.1
	var swipe: Tween = create_tween().set_trans(Tween.TRANS_SINE)
	swipe.tween_property(_paw, "position", reach, 0.12)
	swipe.tween_property(_paw, "position", reach + Vector3(0.12, 0.0, 0.03), 0.1)
	swipe.tween_property(_paw, "position", _paw_rest, 0.4)


func _breathe(delta: float) -> void:
	var rumble: float = sin(_time * 150.0) * 0.004 * content
	var breath: float = sin(_time * (1.5 + 0.5 * content)) * 0.022
	_torso.scale = Vector3(1.0 + breath * 0.5, 1.0 + breath + rumble - 0.03 * _touch * (1.0 - _arch), 1.0)
	# The hips come up under the hand, and the tail follows them.
	_torso.rotation.x = 0.11 * _arch
	_tail.position = _tail_rest + Vector3.UP * 0.03 * _arch
	_tail.rotation.z = 0.28 * _arch
	# The tip of the tail has opinions of its own.
	if randf() < delta * 0.22:
		_flick = 1.0
	_flick = move_toward(_flick, 0.0, delta * 1.1)
	_tail.rotation.y = sin(_flick * TAU) * 0.22 * _flick + sin(_time * 0.7) * 0.03


# ---- Being stroked

func _on_leaned_in() -> void:
	_strokes = 0
	Events.lean_described.emit(GREETING_LINES.pick_random())
	_stroke_in = FIRST_STROKE_AFTER


func _update_stroke(delta: float) -> void:
	if _stroke_in >= 0.0:
		_stroke_in -= delta
		if _stroke_in < 0.0:
			stroke()
	var camera: Transform3D = _camera().global_transform
	var touching: bool = false
	if _stroke >= 0.0:
		_stroke += delta
		touching = _move_hand(camera)
	elif _withdrawn < 1.0:
		_withdrawn = minf(_withdrawn + delta / WITHDRAW_SECONDS, 1.0)
		_hand.withdraw(_withdrawn, camera)
	if _their_stroke >= 0.0:
		touching = _enjoy_theirs(delta) or touching
	_feel(delta, touching)


## Somebody else's hand. One sees what it does to the cat.
func _enjoy_theirs(delta: float) -> bool:
	_their_stroke += delta
	var progress: float = (_their_stroke - REACH_SECONDS) / STROKE_SECONDS
	if progress >= 1.0:
		_their_stroke = -1.0
		content = minf(content + CONTENT_PER_STROKE, 1.0)
		return false
	if _stroke < 0.0:
		_along = clampf(progress, 0.0, 1.0)
	return progress > 0.0


## Reaches, perhaps scratches, then strokes. Returns whether the hand is on the cat.
func _move_hand(camera: Transform3D) -> bool:
	var after_reach: float = _stroke - REACH_SECONDS
	if after_reach < 0.0:
		_along = 0.0
		var start: Vector3 = _palm_place(0.0)
		_hand.reach_for(_stroke / REACH_SECONDS, _visual.to_global(start), _fur_normal(start), camera)
		return _stroke > REACH_SECONDS * 0.75
	var scratch: float = SCRATCH_SECONDS if _scratching else 0.0
	if after_reach < scratch:
		var place: Vector3 = _palm_place(0.0)
		# Small circles that begin and end where the hand rests.
		var size: float = SCRATCH_SIZE * sin(after_reach / scratch * PI)
		var turn: float = after_reach * TAU * 3.6
		place += Vector3(sin(turn), 0.0, cos(turn)) * size
		place.y = _fur_height(place.x, place.z)
		_hand.rest_on(_visual.to_global(place), _fur_normal(place), camera)
		return true
	var progress: float = minf((after_reach - scratch) / STROKE_SECONDS, 1.0)
	# Sets off gently, then keeps an even pace.
	_along = lerpf(progress, smoothstep(0.0, 1.0, progress), 0.6)
	var at: Vector3 = _palm_place(_along)
	var normal: Vector3 = _fur_normal(at)
	var leaving: float = smoothstep(0.88, 1.0, progress)
	_hand.rest_on(_visual.to_global(at) + normal * 0.03 * leaving, normal, camera)
	if progress >= 1.0:
		_finish_stroke()
	return leaving < 0.5


## What the hand does to the cat.
func _feel(delta: float, touching: bool) -> void:
	_touch = move_toward(_touch, 1.0 if touching else 0.0, delta * 4.0)
	var nuzzle: float = _touch * (1.0 - smoothstep(0.15, 0.5, _along))
	var arch: float = _touch * smoothstep(0.35, 0.85, _along)
	_nuzzle = lerpf(_nuzzle, nuzzle, 1.0 - exp(-9.0 * delta))
	_arch = lerpf(_arch, arch, 1.0 - exp(-6.0 * delta))
	# The ears fold back under the palm. They turn about where they meet the head.
	var fold: Basis = Basis(Vector3.RIGHT, -0.75 * _nuzzle)
	var root: Vector3 = Vector3(0.0, 0.072, -0.01)
	for i: int in _ears.size():
		var rest: Transform3D = _ear_rests[i]
		_ears[i].transform = Transform3D(fold * rest.basis, root + fold * (rest.origin - root))


## Which side of the cat the hand comes from: 1 is the cat's +X.
func _hand_side() -> float:
	return signf(_visual.to_local(_camera().global_transform * PettingHand.SHOULDER).x)


func _palm_place(along: float) -> Vector3:
	var x: float = STROKE_SIDE * _hand_side() * smoothstep(0.1, 0.5, along)
	var z: float = lerpf(STROKE_FROM, STROKE_TO, along)
	return Vector3(x, _fur_height(x, z), z)


## The top of the cat, in the space of its Visual. It is made of a few round shapes.
func _fur_height(x: float, z: float) -> float:
	var body: float = _dome(x, z, Vector3(0.0, 0.160, -0.04), Vector3(0.215, 0.165, 0.28))
	body = body * _torso.scale.y - z * sin(_torso.rotation.x)
	var head: float = _dome(x, z, _head.position + Vector3(0.0, 0.005, 0.0), Vector3(0.122, 0.100, 0.100))
	# The hand glides over the neck instead of dipping into it.
	var blend: float = clampf(0.5 + 0.5 * (head - body) / 0.08, 0.0, 1.0)
	return lerpf(body, head, blend) + 0.08 * blend * (1.0 - blend) + 0.004


func _dome(x: float, z: float, center: Vector3, radii: Vector3) -> float:
	var across: float = (x - center.x) / radii.x
	var along: float = (z - center.z) / radii.z
	return center.y + radii.y * sqrt(maxf(1.0 - across * across - along * along, 0.0))


func _fur_normal(place: Vector3) -> Vector3:
	var gap: float = 0.03
	var slope_x: float = _fur_height(place.x + gap, place.z) - _fur_height(place.x - gap, place.z)
	var slope_z: float = _fur_height(place.x, place.z + gap) - _fur_height(place.x, place.z - gap)
	return (_visual.global_basis * Vector3(-slope_x, 2.0 * gap, -slope_z)).normalized()


## Whether the button that started this is still down.
func _is_held() -> bool:
	return Input.is_action_pressed(&"use_item" if _lean.active else &"interact")


func _let_go() -> void:
	_queued = false
	_stroke_in = -1.0
	if _stroke >= 0.0:
		_stroke = -1.0
		_withdraw()


func _withdraw() -> void:
	_withdrawn = 0.0
	_hand.depart(_camera().global_transform)


func _finish_stroke() -> void:
	_stroke = -1.0
	content = minf(content + CONTENT_PER_STROKE, 1.0)
	Events.happened.emit(&"cat_petted")
	if _strokes == 1 and randf() < 0.35:
		_play_voice(meow)
	var enough: bool = _strokes >= ENOUGH_STROKES
	var line: String = ENOUGH_LINE if enough else STROKE_LINES.pick_random()
	if _lean.active:
		Events.lean_described.emit(line)
	elif enough or _strokes % 3 == 1:
		Events.remarked.emit(line)
	if enough:
		_withdraw()
		_end_audience()
	elif _queued or _is_held():
		_queued = false
		stroke()
	else:
		_withdraw()


func _end_audience() -> void:
	_strokes = 0
	_flick = 1.0
	_queued = false
	if not _lean.active:
		return
	await get_tree().create_timer(1.6, false).timeout
	if _lean.active:
		_lean.leave()


func _update_purr(delta: float) -> void:
	var goal: float = SILENT_DB
	if content > 0.05:
		goal = PURR_DB + linear_to_db(sqrt(content))
	_purr.volume_db = move_toward(_purr.volume_db, goal, delta * 30.0)
	var audible: bool = _purr.volume_db > SILENT_DB
	if audible and not _purr.playing:
		_purr.play()
	elif not audible and _purr.playing:
		_purr.stop()


func _play_voice(stream: AudioStream) -> void:
	_voice.stream = stream
	_voice.pitch_scale = randf_range(0.92, 1.06)
	_voice.play()


func _camera() -> Camera3D:
	return get_viewport().get_camera_3d()

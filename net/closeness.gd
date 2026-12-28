class_name Closeness
extends Node
## What Bliss Bombs do between two wizards who both took some: light flows from one to the other when
## they stand close, and they can hug. One asks, the other answers within a few seconds, and nobody is
## hugged who did not press the key. Everybody sees both.

## Somebody would like a hug, or no longer would.
signal changed

## Moves nothing about the trip: this is only how one knows who took some.
const EFFECT: StringName = &"halo"
## Less than this has worn off.
const ENOUGH: float = 0.03
## In the measures of whoever is concerned: how near one has to be to ask, where the light begins to
## flow, and where it is all there.
const REACH: float = 1.5
const FLOWS_FROM: float = 1.9
const FLOWS_BY: float = 1.0
## Two of about the same size.
const ALIKE: float = 0.8
## Not up or down the stairs.
const LEVEL: float = 0.35
const SECONDS_TO_DECIDE: float = 10.0
## An answer may still be under way.
const GRACE: float = 1.5
const REST_SECONDS: float = 20.0
## How long it lasts, with the way there and back, and how far apart the two stand.
const SECONDS: float = 4.0
const APART: float = 0.40
## How far each stands to their own right, so that heads pass each other.
const ASIDE: float = 0.085
const ASK: String = "Hug %s"
const WISH: String = "%s would like a hug.     [{join_in}]  Hug     [{not_now}]  Not now"
const OPEN_ARMS: String = "You open your arms. It is out of your hands now."
const NOT_NOW: String = "Not just now. Your arms close with dignity."
const REMARKS: Array[String] = [
	"You both smell of smoke and orange peel. It is perfect.",
	"Nobody says anything. Somebody's hat is in somebody's eye.",
	"Two robes, one large pocket of warmth.",
	"You hold on for one second longer than wizards usually do.",
]


## Two in each other's arms.
class Hug:
	var pair: Array[int]
	var left: float = SECONDS


## Who asks, or 0.
var wished_by: int = 0

var _wish_left: float = 0.0
## Whom the player has asked, or 0.
var _asked_of: int = 0
var _patience: float = 0.0
## Whose arms the player has agreed to.
var _agreed_to: int = 0
var _rests: float = 0.0
var _hugs: Array[Hug] = []
var _ribbons: Dictionary[Vector2i, LightRibbon] = {}


func _process(delta: float) -> void:
	_rests = maxf(_rests - delta, 0.0)
	if wished_by:
		_wish_left -= delta
		if _wish_left <= 0.0 or not can_hug(wished_by):
			reply(false)
	if _asked_of:
		_patience -= delta
		if _patience <= 0.0 or not Party.guest(_asked_of):
			_asked_of = 0
	for hug: Hug in _hugs.duplicate():
		hug.left -= delta
		if hug.left <= 0.0 or not hug.pair.all(_is_here):
			_part(hug)
	_let_flow(delta)


func _unhandled_input(event: InputEvent) -> void:
	if not wished_by or Party.in_menu or Party.circle.line():
		return
	if event.is_action_pressed(&"join_in"):
		get_viewport().set_input_as_handled()
		reply(true)
	elif event.is_action_pressed(&"not_now"):
		get_viewport().set_input_as_handled()
		reply(false)


## What the player should read about it, with the keys still in braces, or nothing.
func line() -> String:
	return WISH % Party.members[wished_by]["name"] if wished_by and Party.members.has(wished_by) else ""


## Whether the two are close enough, took some, and have nothing else to do.
func can_hug(id: int) -> bool:
	var guest: Guest = Party.guest(id)
	if not guest or not guest.visible or _rests > 0.0 or Trips.amount(EFFECT) < ENOUGH or _is_hugging(id) or _is_hugging(Party.own_id()):
		return false
	var player: Player = Party.own_player()
	var state: WizardState = guest.body.state
	if player.state != Player.State.WALKING or player.adrift or player.is_reading() or player.is_wading():
		return false
	if state.bliss < ENOUGH or not state.walking or state.adrift or state.reading:
		return false
	return minf(state.size, player.size) / maxf(state.size, player.size) > ALIKE \
			and absf(state.feet.y - player.global_position.y) < LEVEL * player.size \
			and state.feet.distance_to(player.global_position) < REACH * player.size


func ask(id: int) -> void:
	if wished_by == id:
		reply(true)
		return
	if _asked_of or not can_hug(id):
		return
	_asked_of = id
	_patience = SECONDS_TO_DECIDE + GRACE
	Events.remarked.emit(OPEN_ARMS)
	_asked.rpc_id(id)


func reply(yes: bool) -> void:
	var to: int = wished_by
	if not to:
		return
	wished_by = 0
	changed.emit()
	yes = yes and can_hug(to)
	if yes:
		_agreed_to = to
	if to in Party.members:
		_answered.rpc_id(to, yes)


## Nobody else is here any more.
func finish() -> void:
	for hug: Hug in _hugs.duplicate():
		_part(hug)
	for ribbon: LightRibbon in _ribbons.values():
		ribbon.queue_free()
	_ribbons.clear()
	wished_by = 0
	_asked_of = 0
	_agreed_to = 0
	_rests = 0.0
	changed.emit()


@rpc("any_peer", "call_remote", "reliable")
func _asked() -> void:
	var id: int = multiplayer.get_remote_sender_id()
	if not Party.guest(id):
		return
	if _asked_of == id:
		# Both at once. One of the two answers for both.
		if Party.own_id() < id:
			_asked_of = 0
			_agreed_to = id
			_answered.rpc_id(id, true)
		return
	if wished_by or not can_hug(id):
		_answered.rpc_id(id, false)
		return
	wished_by = id
	_wish_left = SECONDS_TO_DECIDE
	changed.emit()


@rpc("any_peer", "call_remote", "reliable")
func _answered(yes: bool) -> void:
	var id: int = multiplayer.get_remote_sender_id()
	if id != _asked_of:
		return
	_asked_of = 0
	if not yes or not can_hug(id):
		Events.remarked.emit(NOT_NOW)
		return
	var own: Vector3 = Party.own_player().global_position
	var other: Vector3 = Party.guest(id).body.state.feet
	for member: int in Party.members:
		if member != Party.own_id():
			_embraced.rpc_id(member, id, own, other)
	_begin(Party.own_id(), id, own, other)


## Whoever sends this holds somebody in their arms.
@rpc("any_peer", "call_remote", "reliable")
func _embraced(with: int, first: Vector3, second: Vector3) -> void:
	var from: int = multiplayer.get_remote_sender_id()
	if not Party.guest(from) or from == with or not _is_here(with) or not Shown.is_place(first) or not Shown.is_place(second) or first.distance_to(second) > REACH * 1.5:
		return
	if _is_hugging(from) or _is_hugging(with) or with == Party.own_id() and _agreed_to != from:
		return
	_begin(from, with, first, second)


func _begin(first: int, second: int, first_at: Vector3, second_at: Vector3) -> void:
	var hug: Hug = Hug.new()
	hug.pair = [first, second]
	_hugs.append(hug)
	var way: Vector3 = Vector3(second_at.x - first_at.x, 0.0, second_at.z - first_at.z).normalized()
	if way.is_zero_approx():
		way = Vector3.FORWARD
	var middle: Vector3 = (first_at + second_at) * 0.5
	var size: float = _body(first).state.size
	for id: int in hug.pair:
		var toward: Vector3 = way if id == first else -way
		var yaw: float = atan2(-toward.x, -toward.z)
		_body(id).embrace(yaw, _body(second if id == first else first))
		if id == Party.own_id():
			Party.own_player().embrace(middle + stand(toward) * size, yaw)
			_enjoy()
	Embrace.begin(Party.own_player().owner, middle, size)


## Where somebody who faces that way stands, from the middle between the two.
static func stand(toward: Vector3) -> Vector3:
	return toward.cross(Vector3.UP) * ASIDE - toward * APART * 0.5


func _enjoy() -> void:
	_agreed_to = 0
	_rests = REST_SECONDS
	Events.put_away_requested.emit()
	Trips.hurry_wave()
	Events.happened.emit(&"hugged")
	Events.remarked.emit(REMARKS.pick_random())


func _part(hug: Hug) -> void:
	_hugs.erase(hug)
	for id: int in hug.pair:
		if _is_here(id):
			_body(id).let_go()
		if id == Party.own_id() and Party.own_player():
			Party.own_player().let_go()


func _is_here(id: int) -> bool:
	return id == Party.own_id() and Party.own_player() != null or Party.guest(id) != null


func _is_hugging(id: int) -> bool:
	return _hugs.any(func(hug: Hug) -> bool: return id in hug.pair)


## The wizard as others see them, the player's own one too.
func _body(id: int) -> Reflection:
	return get_tree().get_first_node_in_group(Reflection.GROUP) as Reflection if id == Party.own_id() else Party.guest(id).body


# Ribbons of light

func _let_flow(delta: float) -> void:
	var here: Array[int] = []
	if Party.in_company() and Party.is_there:
		for id: int in Party.members:
			if _is_here(id):
				here.append(id)
	for i: int in here.size():
		for j: int in range(i + 1, here.size()):
			var pair: Vector2i = Vector2i(here[i], here[j])
			var flow: float = _flow(_body(pair.x).state, _body(pair.y).state)
			if flow > 0.0 and not _ribbons.has(pair):
				_ribbons[pair] = LightRibbon.new()
				add_child(_ribbons[pair])
	for pair: Vector2i in _ribbons.keys():
		var ribbon: LightRibbon = _ribbons[pair]
		var there: bool = pair.x in here and pair.y in here
		if there:
			var one: WizardState = _body(pair.x).state
			var other: WizardState = _body(pair.y).state
			ribbon.follow(one, other, _flow(one, other), delta)
		else:
			ribbon.fade(delta)
		if ribbon.is_gone():
			ribbon.queue_free()
			_ribbons.erase(pair)


## How much light flows between two, from 0 to 1.
func _flow(one: WizardState, other: WizardState) -> float:
	var size: float = maxf(one.size, other.size)
	if minf(one.size, other.size) / size < ALIKE:
		return 0.0
	return minf(one.bliss, other.bliss) * smoothstep(FLOWS_FROM, FLOWS_BY, one.eyes.distance_to(other.eyes) / size)

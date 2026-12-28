class_name TripCircle
extends Node
## Taking the same thing at the same time. Somebody offers it to everyone, everyone decides for
## themselves within half a minute, and then it floats to all who said yes at once. The host
## keeps the list; nobody is ever given anything they did not ask for.

## Something about the offer changed, so the line about it has to be written anew.
signal changed

enum Answer { OPEN, YES, NO }

const SECONDS_TO_DECIDE: float = 30.0
## An answer may be under way when the time is up.
const GRACE: float = 1.5
const INVITED: String = "%s offers %s.     [{join_in}]  Join in     [{not_now}]  Not now"
const JOINED: String = "%s, together. Waiting for the others."
const NOBODY: String = "Nobody joins in. It goes back to where it was, without hard feelings."
const CALLED_OFF: String = "The offer has gone home."
const TOO_BUSY: String = "Something is being offered already. Finish that thought first."

## What is on offer, or null.
var trip: TripData
## What the player said to it.
var answer: Answer = Answer.OPEN

## The number of whoever offers it.
var _host_of_it: int = 0
var _left: float = 0.0
## On the host: what everybody who was asked has said.
var _answers: Dictionary[int, Answer] = {}
var _plan: Dictionary = {}


func _process(delta: float) -> void:
	if not trip:
		return
	_left -= delta
	if Party.stage != Party.Stage.HOSTING:
		# The host's last word has got lost, or there is no host any more.
		if _left < -GRACE * 3.0:
			_forget()
		elif _left <= 0.0 and answer == Answer.OPEN:
			reply(false)
		return
	if _left <= 0.0 and answer == Answer.OPEN:
		reply(false)
	if _host_of_it not in Party.members:
		_call_off(CALLED_OFF)
		return
	for id: int in _answers.keys():
		if id not in Party.members:
			_answers.erase(id)
	if _left < -GRACE or Answer.OPEN not in _answers.values():
		_decide()


func _unhandled_input(event: InputEvent) -> void:
	if not trip or answer != Answer.OPEN or Party.in_menu:
		return
	if event.is_action_pressed(&"join_in"):
		get_viewport().set_input_as_handled()
		reply(true)
	elif event.is_action_pressed(&"not_now"):
		get_viewport().set_input_as_handled()
		reply(false)


## What the player should read about it, with the keys still in braces, or nothing.
func line() -> String:
	if not trip or answer == Answer.NO:
		return ""
	if answer == Answer.YES:
		return JOINED % trip.title
	return INVITED % [Party.members.get(_host_of_it, {"name": "Somebody"})["name"], trip.title]


## Offers this to everybody in the tower. To offer it is to say yes to it.
func offer(what: TripData) -> void:
	if trip:
		Events.remarked.emit(TOO_BUSY)
		return
	if not Party.in_company() or not Trips.offer(what):
		return
	var dose: Dose = _dose_of(what.id)
	if dose and not Party.guests().any(func(guest: Guest) -> bool: return is_instance_valid(guest) and dose.reaches(guest.body.state.eyes)):
		Events.remarked.emit(dose.why_nobody())
		return
	var plan: Dictionary = {}
	if what.effects.has(Breakthrough.EFFECT):
		plan = _breakthrough().make_plan()
	if Party.is_visiting():
		_wished.rpc_id(Party.HOST, what.id, plan)
	else:
		_open(Party.HOST, what.id, plan)


func reply(yes: bool) -> void:
	if not trip or answer != Answer.OPEN:
		return
	answer = Answer.YES if yes else Answer.NO
	changed.emit()
	if Party.is_visiting():
		_answered.rpc_id(Party.HOST, yes)
	else:
		_note_answer(Party.HOST, yes)


## Nobody else is here any more.
func finish() -> void:
	_forget()


func _forget() -> void:
	trip = null
	_answers.clear()
	_plan = {}
	changed.emit()


func _breakthrough() -> Breakthrough:
	return Party.own_player().find_child("Breakthrough", true, false) as Breakthrough


static func _find(id: StringName) -> TripData:
	for known: TripData in Trips.all:
		if known.id == id:
			return known
	return null


# On the host

@rpc("any_peer", "call_remote", "reliable")
func _wished(id: StringName, plan: Dictionary) -> void:
	var who: int = multiplayer.get_remote_sender_id()
	if Party.stage == Party.Stage.HOSTING and Party.members.has(who) and _find(id):
		if trip:
			_refused.rpc_id(who)
		else:
			_open(who, id, Breakthrough.checked_plan(plan))


@rpc("authority", "call_remote", "reliable")
func _refused() -> void:
	Events.remarked.emit(TOO_BUSY)


func _open(who: int, id: StringName, plan: Dictionary) -> void:
	_plan = plan
	_answers.clear()
	for member: int in Party.members:
		if member != who and not _is_reached(member, _dose_of(id)):
			continue
		_answers[member] = Answer.YES if member == who else Answer.OPEN
		if member != Party.HOST:
			_offered.rpc_id(member, who, id)
	if Party.HOST in _answers:
		_offered(who, id)
		return
	# Nothing to ask here, but the host counts all the same.
	trip = _find(id)
	answer = Answer.NO
	_host_of_it = who
	_left = SECONDS_TO_DECIDE
	changed.emit()


## Some things are only passed around where they are.
func _is_reached(member: int, dose: Dose) -> bool:
	if not dose:
		return true
	if member == Party.own_id():
		return dose.reaches(Party.own_player().head_position())
	var guest: Guest = Party.guest(member)
	return guest != null and dose.reaches(guest.body.state.eyes)


func _dose_of(id: StringName) -> Dose:
	for node: Node in get_tree().get_nodes_in_group(Dose.GROUP):
		if (node as Dose).trip.id == id:
			return node as Dose
	return null



@rpc("any_peer", "call_remote", "reliable")
func _answered(yes: bool) -> void:
	_note_answer(multiplayer.get_remote_sender_id(), yes)


func _note_answer(who: int, yes: bool) -> void:
	if trip and _answers.get(who, Answer.NO) == Answer.OPEN:
		_answers[who] = Answer.YES if yes else Answer.NO


func _decide() -> void:
	var takers: Array[int] = []
	for id: int in _answers:
		if _answers[id] == Answer.YES:
			takers.append(id)
	if takers.size() < 2 or _host_of_it not in takers:
		_call_off(NOBODY)
		return
	var what: StringName = trip.id
	var plan: Dictionary = _plan
	for id: int in Party.members:
		if id != Party.HOST:
			_begun.rpc_id(id, what, takers, plan)
	_begun(what, takers, plan)


func _call_off(why: String) -> void:
	for id: int in Party.members:
		if id != Party.HOST:
			_called_off.rpc_id(id, why)
	_called_off(why)


# On every computer, on the word of the host

@rpc("authority", "call_remote", "reliable")
func _offered(who: int, id: StringName) -> void:
	var what: TripData = _find(id)
	if not Party.is_there or not what:
		# Still on the stairs.
		if Party.is_visiting():
			_answered.rpc_id(Party.HOST, false)
		return
	trip = what
	answer = Answer.OPEN
	_host_of_it = who
	_left = SECONDS_TO_DECIDE
	if who == Party.own_id():
		answer = Answer.YES
	elif not Trips.offer(what):
		reply(false)
	changed.emit()


@rpc("authority", "call_remote", "reliable")
func _called_off(why: String) -> void:
	var cares: bool = trip != null and answer == Answer.YES
	_forget()
	if cares:
		Events.remarked.emit(why)


@rpc("authority", "call_remote", "reliable")
func _begun(id: StringName, takers: Array, plan: Dictionary) -> void:
	var wanted: bool = trip != null and trip.id == id and answer == Answer.YES
	_forget()
	if not Party.is_there:
		return
	var with: Array[Guest] = []
	for taker: Variant in takers:
		if taker is int and taker != Party.own_id() and Party.guest(taker as int):
			with.append(Party.guest(taker as int))
	var dose: Dose = _dose_of(id)
	if dose:
		dose.hand_out(with, wanted, Breakthrough.checked_plan(plan))

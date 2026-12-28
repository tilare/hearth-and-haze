class_name RavenPerch
extends Node3D
## Leave crumbs and the raven pays for them, with post or with something shiny.
## It also drops by unasked, to look at the empty bowl.

enum State { AWAY, ARRIVING, WAITING, EATING, PAYING, LEAVING }

const GROUP: StringName = &"raven_perch"
const CRUMBS_KEY: String = "raven_crumbs"
const PARCEL_KEY: String = "raven_parcel"
const GIFTS_KEY: String = "raven_gifts"
## Seconds until the first visit, and between later ones.
const FIRST_VISIT: float = 140.0
const VISIT_GAP: Vector2 = Vector2(420.0, 660.0)
## With a full bowl it comes sooner.
const HURRY: float = 2.5
const PATIENCE: float = 50.0
const LOOK_SECONDS: float = 2.0
const EAT_SECONDS: float = 5.5
const PAY_SECONDS: float = 1.4
const STAY_SECONDS: float = 30.0
const COMPLAINT: StringName = &"melody:ravens_complaint"
const STORM_WIND: float = 2.4

const CRUMB_LINES: Array[String] = [
	"Crumbs, tastefully arranged. Now to look as if you do not care.",
	"You leave crumbs. Somewhere out there, a small black head turns.",
]
const WAIT_LINES: Array[String] = [
	"The bowl is full. The rest is up to the sky.",
	"It will not come faster because you are standing here. Sit down somewhere.",
]
const STORM_LINE: String = "Not in this weather. Even the raven has limits, and a clean coat."

var state: State = State.AWAY
## How full the bowl is, from 0 to 1.
var crumbs: float = 0.0

var _visit_in: float = FIRST_VISIT
var _timer: float = 0.0
var _gifts: int = 0
## What lies on the tray: a letter, a trinket or nothing.
var _parcel: Resource

## Called by the lute, so it will want to complain first.
var _was_called: bool = false
## It pays once a visit, and takes no more crumbs after that.
var _has_paid: bool = false

@onready var _raven: Raven = $Raven
@onready var _talker: Talker = $Raven/Talker
@onready var _perch: Interactable = $Interactable
@onready var _tray: Interactable = $Tray
@onready var _crumb_pile: Node3D = %Crumbs
@onready var _envelope: Node3D = %Envelope
@onready var _pouch: Node3D = %Pouch
@onready var _caw: AudioStreamPlayer3D = %Caw
@onready var _crumb_sound: AudioStreamPlayer3D = %CrumbSound


func _ready() -> void:
	add_to_group(GROUP)
	_recall()
	Progress.saving.connect(_remember)
	Party.room.share(self, {&"become": [TYPE_INT, TYPE_FLOAT], &"parcel": [TYPE_STRING], &"feed": [], &"take": []},
			[&"become", &"parcel"])
	_perch.interacted.connect(_on_perch_used)
	_tray.interacted.connect(func() -> void: Party.room.ask(self, &"take"))
	_raven.landed.connect(_on_landed)
	_raven.departed.connect(_on_departed)
	Events.melody_played.connect(_on_melody_played)
	($Bump as Bump).bumped.connect(_on_bumped)
	Events.slow_changes_skipped.connect(func() -> void: _visit_in = 0.0)
	_show_parcel()
	_show_crumbs()


func _process(delta: float) -> void:
	_timer -= delta
	if Party.is_visiting():
		if state == State.EATING:
			crumbs = maxf(crumbs - delta / EAT_SECONDS, 0.0)
			_show_crumbs()
		_update_prompt()
		return
	match state:
		State.AWAY:
			_visit_in -= delta * (HURRY if crumbs > 0.0 else 1.0)
			if _visit_in <= 0.0 and is_fair_weather():
				call_raven()
		State.WAITING:
			_wait()
		State.EATING:
			crumbs = maxf(crumbs - delta / EAT_SECONDS, 0.0)
			_show_crumbs()
			if crumbs <= 0.0:
				_finish_eating()
		State.PAYING:
			if _timer <= 0.0:
				_pay()
	_update_prompt()


func is_fair_weather() -> bool:
	return Climate.air.lightning < 0.5 and Climate.air.wind < STORM_WIND


## Also used by the debug menu, whatever the weather.
func call_raven() -> void:
	if state == State.AWAY:
		_become(State.ARRIVING)
		_raven.arrive()


## The host's raven makes the decisions, all others follow it.
func _become(next: State) -> void:
	state = next
	_note_payment()
	Codex.set_state(&"raven_coming", state == State.ARRIVING)
	Party.room.tell(self, &"become", [next, crumbs])


func perform(action: StringName, args: Array, mine: bool) -> void:
	match action:
		&"become":
			_follow(clampi(args[0], 0, State.size() - 1) as State, clampf(args[1], 0.0, 1.0))
		&"parcel":
			_parcel = RavenPost.find(args[0])
			_show_parcel()
			_unwrap()
		&"feed":
			_feed(mine)
		&"take":
			_take_parcel(mine)


func _follow(next: State, left: float) -> void:
	crumbs = left
	_show_crumbs()
	_raven.pecking = next == State.EATING
	match next:
		State.ARRIVING:
			_raven.arrive()
		State.PAYING:
			_raven.ruffle()
		State.LEAVING:
			_go()
	state = next
	_note_payment()
	Codex.set_state(&"raven_coming", state == State.ARRIVING)


func _note_payment() -> void:
	if state == State.PAYING:
		_has_paid = true
	elif state == State.ARRIVING:
		_has_paid = false


## Two may offer crumbs at the same moment.
func may(action: StringName, _args: Array, _who: int) -> bool:
	return action != &"feed" or _takes_crumbs()


## Into an empty bowl, before it comes or while it still waits for them.
func _takes_crumbs() -> bool:
	return crumbs <= 0.0 and (not _is_here() or state == State.WAITING and not _has_paid)


## For somebody who comes in while it is here.
func shared_state() -> Dictionary:
	return {"here": _is_here(), "state": state, "crumbs": crumbs, "paid": _has_paid, "parcel": RavenPost.key_of(_parcel)}


func take_state(now: Dictionary) -> void:
	crumbs = clampf(now["crumbs"], 0.0, 1.0)
	_show_crumbs()
	_parcel = RavenPost.find(now["parcel"])
	_show_parcel()
	_has_paid = now["paid"]
	if now["here"]:
		state = now["state"]
		_raven.sit_down()
		_raven.pecking = state == State.EATING
		Codex.set_state(&"raven_here", true)
	elif now["state"] == State.ARRIVING:
		_follow(State.ARRIVING, crumbs)


func _on_bumped(_push: Vector3, _strength: float) -> void:
	if _is_here():
		_raven.ruffle()
		_caw.play()


func _recall() -> void:
	crumbs = float(Progress.recall(CRUMBS_KEY, 0.0))
	_gifts = int(Progress.recall(GIFTS_KEY, 0))
	_parcel = RavenPost.find(Progress.recall(PARCEL_KEY, ""))


func _remember() -> void:
	Progress.remember(CRUMBS_KEY, crumbs)
	Progress.remember(GIFTS_KEY, _gifts)
	Progress.remember(PARCEL_KEY, RavenPost.key_of(_parcel))


func _wait() -> void:
	if not is_fair_weather():
		_leave(&"storm")
	elif _talker.talking:
		return
	elif crumbs > 0.0 and _timer < PATIENCE - LOOK_SECONDS:
		_become(State.EATING)
		_raven.pecking = true
	elif _timer <= 0.0:
		_leave(&"goodbye")


func _on_landed() -> void:
	_timer = PATIENCE
	_caw.play()
	Codex.set_state(&"raven_coming", false)
	Codex.set_state(&"raven_here", true)
	Events.happened.emit(&"raven_landed")
	if Party.is_visiting():
		if state == State.ARRIVING:
			state = State.WAITING
		return
	_become(State.WAITING)
	if _was_called:
		_was_called = false
		_talker.say_about(COMPLAINT)
	elif _talker.has_listeners():
		_talker.say_about(&"dinner" if crumbs > 0.0 else &"empty_bowl")


## It comes at once, in any weather it can stand, to say that it does not sound like that.
func _on_melody_played(melody: MelodyData) -> void:
	if melody.moment() != COMPLAINT or Party.is_visiting():
		return
	if _is_here():
		_talker.say_about(COMPLAINT)
	elif state == State.ARRIVING or (state == State.AWAY and is_fair_weather()):
		_was_called = true
		call_raven()


func _on_perch_used() -> void:
	if _takes_crumbs():
		Party.room.ask(self, &"feed")
	elif not _is_here():
		Events.remarked.emit(WAIT_LINES.pick_random() if is_fair_weather() else STORM_LINE)
	else:
		_talker.say_about(&"chat")


func _is_here() -> bool:
	return state == State.WAITING or state == State.EATING or state == State.PAYING


func _feed(mine: bool) -> void:
	crumbs = 1.0
	_timer = PATIENCE
	_show_crumbs()
	_crumb_sound.play()
	if not mine:
		return
	Events.happened.emit(&"raven_fed")
	if _is_here():
		_talker.say_about(&"fed")
	else:
		Events.remarked.emit(CRUMB_LINES.pick_random())


func _finish_eating() -> void:
	_raven.pecking = false
	if _parcel:
		# Nobody has collected the last one.
		_become(State.WAITING)
		_timer = STAY_SECONDS
		_talker.say_about(&"uncollected")
		return
	_become(State.PAYING)
	_timer = PAY_SECONDS
	_raven.ruffle()


func _pay() -> void:
	_parcel = RavenPost.next(_gifts)
	_gifts += 1
	_show_parcel()
	Party.room.tell(self, &"parcel", [RavenPost.key_of(_parcel)])
	_unwrap()
	_talker.say_about(&"letter_gift" if _parcel is LetterData else &"trinket_gift")
	_become(State.WAITING)
	_timer = STAY_SECONDS


func _unwrap() -> void:
	var gift: Node3D = _envelope if _parcel is LetterData else _pouch
	gift.scale = Vector3.ONE * 0.1
	create_tween().tween_property(gift, "scale", Vector3.ONE, 0.4) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _leave(topic: StringName) -> void:
	state = State.LEAVING
	if _talker.has_listeners() and _talker.say_about(topic):
		await _talker.finished
	_become(State.LEAVING)
	_go()


func _go() -> void:
	_caw.play()
	Codex.set_state(&"raven_here", false)
	_raven.leave()


func _on_departed() -> void:
	state = State.AWAY
	_visit_in = randf_range(VISIT_GAP.x, VISIT_GAP.y)


## Letters and trinkets go to their places in the room whoever takes them.
func _take_parcel(mine: bool) -> void:
	var from: Vector3 = _envelope.global_position
	var opens: Callable = Callable()
	if _parcel is LetterData:
		opens = Events.letter_taken.emit.bind(_parcel as LetterData, from)
	elif _parcel is TrinketData:
		opens = Events.trinket_taken.emit.bind(_parcel as TrinketData, from)
	if opens.is_valid():
		if mine:
			opens.call()
		else:
			Party.shown.echo(opens)
	_parcel = null
	_show_parcel()


func _show_parcel() -> void:
	_envelope.visible = _parcel is LetterData
	_pouch.visible = _parcel is TrinketData
	_tray.enabled = _parcel != null
	_tray.prompt = "Take the letter" if _parcel is LetterData else "See what the raven left"


func _show_crumbs() -> void:
	_crumb_pile.visible = crumbs > 0.02
	_crumb_pile.scale = Vector3.ONE * lerpf(0.45, 1.0, crumbs)


func _update_prompt() -> void:
	if _is_here():
		_perch.prompt = "Offer the raven crumbs" if _takes_crumbs() else "Address the raven"
	else:
		_perch.prompt = "Leave crumbs for the raven" if crumbs <= 0.0 else "Wait for the raven"

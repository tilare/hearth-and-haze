class_name SharedRoom
extends Node
## Keeps one room the same on every computer. The host decides, everybody performs.
##
## A prop registers with share() and names its actions. Then
##   ask(prop, action, args)   something happens to the room: the host says when, and all perform it
##   tell(prop, action, args)  it already happened here, and the others follow
## and the prop has perform(action, args, mine). Only the one who did it gets remarks and moments
## for the Grimoire, hence `mine`. Alone, ask() is a plain call and tell() is nothing.
## Optional: may(action, args, who) refuses on the host; shared_state() and take_state(state) for
## what is not in the save; drift() and follow(state) for numbers that creep apart.
##
## What exists only once (seats, lute, rod, can, some close-ups) is claimed before it is used.

const DRIFT_SECONDS: float = 2.0
## Something claimed has this long to be really in use.
const CLAIM_SECONDS: float = 2.0
const LONGEST_TEXT: int = 400
const MOST_ENTRIES: int = 1000
const MOST_WAITING: int = 500

## The prop by its place in the room, which is the same everywhere.
var _props: Dictionary[String, Node] = {}
var _actions: Dictionary[String, Dictionary] = {}
## Actions that nobody but the host may bring about, by prop.
var _reserved: Dictionary[String, Array] = {}
var _claimable: Dictionary[String, Node] = {}
var _holders: Dictionary[String, int] = {}
## What the player wants to do as soon as the host agrees.
var _wishes: Dictionary[String, Callable] = {}
## Since when something of the player's own is not in use.
var _idle: Dictionary[String, float] = {}
## What arrived while the room was still being built.
var _waiting: Array[Array] = []
var _drift_in: float = DRIFT_SECONDS


func _ready() -> void:
	Events.slow_changes_skipped.connect(func() -> void:
		if Party.stage == Party.Stage.HOSTING:
			_to_visitors(_skip))


func _process(delta: float) -> void:
	if not Party.is_connected_up() or not Party.is_there:
		return
	_let_go_of_idle(delta)
	_drift_in -= delta
	if _drift_in <= 0.0 and Party.stage == Party.Stage.HOSTING:
		_drift_in = DRIFT_SECONDS
		_to_visitors(_drift, [_collect(&"drift")])


# Doing things

## `actions` says what each action needs: names with lists of types, such as {&"set": [TYPE_BOOL]}.
## Those in `reserved` are for the host alone, who runs whatever lives here.
func share(prop: Node, actions: Dictionary, reserved: Array[StringName] = []) -> void:
	var key: String = _key(prop)
	_props[key] = prop
	_actions[key] = actions
	_reserved[key] = reserved
	prop.tree_exited.connect(_forget.bind(key, prop))


func ask(prop: Node, action: StringName, args: Array = []) -> void:
	if not Party.is_connected_up():
		prop.call(&"perform", action, args, true)
	elif Party.stage == Party.Stage.HOSTING:
		_decide(_key(prop), action, args, Party.HOST, false)
	else:
		_asked.rpc_id(Party.HOST, _key(prop), action, args, false)


func tell(prop: Node, action: StringName, args: Array = []) -> void:
	if Party.stage == Party.Stage.HOSTING:
		_decide(_key(prop), action, args, Party.HOST, true)
	elif Party.is_visiting():
		_asked.rpc_id(Party.HOST, _key(prop), action, args, true)


@rpc("any_peer", "call_remote", "reliable")
func _asked(key: String, action: StringName, args: Array, done: bool) -> void:
	var who: int = multiplayer.get_remote_sender_id()
	if Party.stage == Party.Stage.HOSTING and Party.members.has(who) \
			and _makes_sense(key, action, args) and action not in _reserved[key]:
		_decide(key, action, args, who, done)


## On the host. `done` means that whoever sent it has performed it already.
func _decide(key: String, action: StringName, args: Array, who: int, done: bool) -> void:
	var prop: Node = _props.get(key)
	if not prop or prop.has_method(&"may") and not prop.call(&"may", action, args, who):
		return
	for id: int in Party.members:
		if id != Party.HOST and not (done and id == who):
			_perform.rpc_id(id, key, action, args, who)
	if not (done and who == Party.HOST):
		prop.call(&"perform", action, args, who == Party.HOST)


@rpc("authority", "call_remote", "reliable")
func _perform(key: String, action: StringName, args: Array, who: int) -> void:
	if not Party.is_there:
		_wait(_perform, [key, action, args, who])
	elif _props.has(key):
		_props[key].call(&"perform", action, args, who == Party.own_id())


## Another computer may send anything, so only what the prop expects gets through.
func _makes_sense(key: String, action: StringName, args: Array) -> bool:
	if not _actions.has(key) or not _actions[key].has(action):
		return false
	var types: Array = _actions[key][action]
	if args.size() != types.size():
		return false
	for index: int in args.size():
		var value: Variant = args[index]
		if typeof(value) != types[index]:
			return false
		if value is float and not is_finite(value as float) or value is Vector2 and not (value as Vector2).is_finite() \
				or value is Vector3 and not Shown.is_place(value as Vector3) or value is Transform3D and not (value as Transform3D).is_finite():
			return false
		if value is String and (value as String).length() > LONGEST_TEXT:
			return false
		if value is PackedStringArray and (value as PackedStringArray).size() > MOST_ENTRIES:
			return false
	return true


# The room as a whole

## What a visitor needs besides the save.
func snapshot() -> Dictionary:
	return {"states": _collect(&"shared_state"), "drift": _collect(&"drift"), "holders": _holders}


## A visitor's room has just been built.
func take(sent: Dictionary) -> void:
	_give_out(sent.get("states", {}), &"take_state")
	_give_out(sent.get("drift", {}), &"follow")
	var holders: Dictionary = sent.get("holders", {})
	for key: String in holders:
		_hold(key, holders[key])
	var late: Array[Array] = _waiting.duplicate()
	_waiting.clear()
	for entry: Array in late:
		(entry[0] as Callable).callv(entry[1] as Array)


func _collect(method: StringName) -> Dictionary:
	var all: Dictionary = {}
	for key: String in _props:
		if _props[key].has_method(method):
			all[key] = _props[key].call(method)
	return all


func _give_out(states: Dictionary, method: StringName) -> void:
	for key: String in states:
		if _props.has(key) and _props[key].has_method(method):
			_props[key].call(method, states[key])


@rpc("authority", "call_remote", "reliable")
func _drift(states: Dictionary) -> void:
	if Party.is_there:
		_give_out(states, &"follow")


@rpc("authority", "call_remote", "reliable")
func _skip() -> void:
	if Party.is_there:
		Events.slow_changes_skipped.emit()


# One of each

## A Seat, LeanIn or ItemHome that only one can use. It has is_used() and set_taken(taken).
func share_use(user: Node) -> void:
	var key: String = _key(user)
	_claimable[key] = user
	user.tree_exited.connect(_forget.bind(key, user))


## The number of the computer whose player is using this, or 0.
func holder_of(user: Node) -> int:
	return _holders.get(_key(user), 0)


## Calls `go` if nobody else is using this, as soon as that is certain.
func claim(user: Node, go: Callable) -> void:
	var key: String = _key(user)
	if not Party.is_connected_up() or _holders.get(key, 0) == Party.own_id():
		go.call()
		return
	if _holders.has(key):
		return
	_wishes[key] = go
	if Party.stage == Party.Stage.HOSTING:
		_grant(key, Party.HOST)
	else:
		_claimed.rpc_id(Party.HOST, key)


## The host opens the tower and may already be sitting somewhere.
func begin() -> void:
	for key: String in _claimable:
		if _claimable[key].call(&"is_used"):
			_holders[key] = Party.HOST


## Nobody else is here any more.
func finish() -> void:
	for key: String in _holders.keys():
		_free(key)
	_wishes.clear()
	_idle.clear()
	_waiting.clear()


## On the host: somebody left, and whatever they had floats home.
func release_all_of(id: int) -> void:
	for key: String in _holders.keys():
		if _holders[key] == id:
			_free(key)
			_to_visitors(_freed, [key])


@rpc("any_peer", "call_remote", "reliable")
func _claimed(key: String) -> void:
	var who: int = multiplayer.get_remote_sender_id()
	if Party.stage == Party.Stage.HOSTING and Party.members.has(who) and _claimable.has(key) and not _holders.has(key):
		_grant(key, who)


func _grant(key: String, who: int) -> void:
	_to_visitors(_hold, [key, who])
	_hold(key, who)


@rpc("authority", "call_remote", "reliable")
func _hold(key: String, who: int) -> void:
	if not Party.is_there and Party.is_visiting():
		_wait(_hold, [key, who])
		return
	_holders[key] = who
	var user: Node = _claimable.get(key)
	if who != Party.own_id():
		_wishes.erase(key)
		if user:
			user.call(&"set_taken", true)
		return
	_idle[key] = 0.0
	if _wishes.has(key):
		var go: Callable = _wishes[key]
		_wishes.erase(key)
		if go.is_valid():
			go.call()


@rpc("any_peer", "call_remote", "reliable")
func _let_go(key: String) -> void:
	var who: int = multiplayer.get_remote_sender_id()
	if Party.stage == Party.Stage.HOSTING and _holders.get(key, 0) == who:
		_free(key)
		_to_visitors(_freed, [key])


@rpc("authority", "call_remote", "reliable")
func _freed(key: String) -> void:
	if Party.is_there:
		_free(key)
	else:
		_wait(_freed, [key])


func _free(key: String) -> void:
	_holders.erase(key)
	_idle.erase(key)
	if _claimable.has(key):
		_claimable[key].call(&"set_taken", false)


## Watching is safer than waiting for a word: there are many ways to stop using something.
func _let_go_of_idle(delta: float) -> void:
	for key: String in _holders.keys():
		if _holders[key] != Party.own_id() or not _claimable.has(key):
			continue
		if _claimable[key].call(&"is_used"):
			# In use, and free at once when that ends.
			_idle[key] = CLAIM_SECONDS
			continue
		_idle[key] = _idle.get(key, 0.0) + delta
		if _idle[key] < CLAIM_SECONDS:
			continue
		_free(key)
		if Party.stage == Party.Stage.HOSTING:
			_to_visitors(_freed, [key])
		else:
			_let_go.rpc_id(Party.HOST, key)


# Little helpers

func _to_visitors(method: Callable, args: Array = []) -> void:
	for id: int in Party.members:
		if id != Party.HOST:
			Callable(self, &"rpc_id").callv([id, method.get_method()] + args)


func _wait(method: Callable, args: Array) -> void:
	if _waiting.size() < MOST_WAITING:
		_waiting.append([method, args])


## The way to it from the top of the scene. It also works while the room is still being put together.
func _key(node: Node) -> String:
	var top: Node = node
	while top.owner:
		top = top.owner
	return str(top.get_path_to(node)) if top != node else str(node.name)


## The next room may have moved in under the same name already.
func _forget(key: String, node: Node) -> void:
	if _props.get(key) == node:
		_props.erase(key)
		_actions.erase(key)
		_reserved.erase(key)
	if _claimable.get(key) == node:
		_claimable.erase(key)

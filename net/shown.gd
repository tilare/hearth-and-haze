class_name Shown
extends Node
## What wizards see and hear of each other in a single moment: a breath of smoke, a note, a spell,
## a stumble, a joint handed over. Whatever lasts (walking, sitting, holding) is in WizardState.
##
## Things that touch the room (steps, notes, melodies, bumps) are sent through Events again on
## the other computers, with `is_echo` set. Then furniture rattles and candles answer, but no
## remark appears and the Grimoire counts nothing, because somebody else did it.

const LONGEST_PATH: int = 200
## A wizard further from the middle than this is nowhere.
const FARTHEST: float = 40.0
const FASTEST: float = 20.0
## This often in a second is the most anybody can do anything.
const MOST_PER_SECOND: int = 40

## True while something is repeated here that another wizard did.
var is_echo: bool = false

var _sent: Dictionary[int, int] = {}
var _second: int = 0


func _ready() -> void:
	Events.bumped.connect(_on_bumped)
	Events.landed.connect(_on_landed)
	Events.melody_played.connect(_on_melody_played)
	Events.spell_requested.connect(_on_spell_requested)


## Does something as if another wizard had done it.
func echo(what: Callable) -> void:
	var before: bool = is_echo
	is_echo = true
	what.call()
	is_echo = before


# Sending

## A breath of smoke. Without an id it is a plain cloud.
func breathe(id: StringName, charge: float, tint: Color) -> void:
	_send(_breathed, [id, charge, tint])


func note(string: int, volume_db: float) -> void:
	_send(_played, [string, volume_db])


func _on_bumped(body: Node3D, place: Vector3, velocity: Vector3) -> void:
	if not is_echo:
		_send(_stumbled, [_path_of(body), place, velocity])


func _on_landed(place: Vector3, speed: float) -> void:
	if not is_echo:
		_send(_came_down, [place, speed])


func _on_melody_played(melody: MelodyData) -> void:
	if not is_echo:
		_send(_performed, [melody.id])


func _on_spell_requested(spell: StringName, target: Node3D, _landed: Callable) -> void:
	_send(_cast, [spell, target.global_position])


func _send(method: Callable, args: Array) -> void:
	if not Party.is_connected_up() or not Party.is_there:
		return
	for id: int in Party.members:
		if id != Party.own_id():
			Callable(self, &"rpc_id").callv([id, method.get_method()] + args)


func _path_of(node: Node) -> String:
	var player: Player = Party.own_player()
	return str(player.owner.get_path_to(node)) if player and player.owner and player.owner.is_ancestor_of(node) else ""


# Receiving

## Who sent this, or null if it is nobody, or too much.
func _sender() -> Guest:
	var id: int = multiplayer.get_remote_sender_id()
	var now: int = floori(Time.get_ticks_msec() / 1000.0)
	if now != _second:
		_second = now
		_sent.clear()
	_sent[id] = _sent.get(id, 0) + 1
	return Party.guest(id) if _sent[id] <= MOST_PER_SECOND else null


static func is_place(place: Vector3) -> bool:
	return place.is_finite() and place.length() < FARTHEST


@rpc("any_peer", "call_remote", "reliable")
func _breathed(id: StringName, charge: float, tint: Color) -> void:
	var guest: Guest = _sender()
	if guest and is_finite(charge):
		guest.breathe(id, clampf(charge, 0.0, 1.0), tint.clamp())


@rpc("any_peer", "call_remote", "unreliable")
func _played(string: int, volume_db: float) -> void:
	var guest: Guest = _sender()
	if not guest or string < 0 or string >= Lute.STRINGS or not is_finite(volume_db):
		return
	var lute: Lute = guest.hands.item as Lute
	if lute:
		echo(lute.ring.bind(string, clampf(volume_db, -40.0, 0.0)))


@rpc("any_peer", "call_remote", "reliable")
func _performed(id: StringName) -> void:
	if not _sender():
		return
	for file: String in ResourceLoader.list_directory(Lute.MELODIES_DIR):
		var melody: MelodyData = load(Lute.MELODIES_DIR.path_join(file)) as MelodyData
		if melody.id == id:
			echo(Events.melody_played.emit.bind(melody))


@rpc("any_peer", "call_remote", "reliable")
func _cast(spell: StringName, target: Vector3) -> void:
	var guest: Guest = _sender()
	if guest and spell in Wand.SPELLS and is_place(target):
		guest.hands.cast(spell, target)


@rpc("any_peer", "call_remote", "unreliable")
func _stumbled(path: String, place: Vector3, velocity: Vector3) -> void:
	if not _sender() or path.is_empty() or path.length() > LONGEST_PATH or not is_place(place) or not velocity.is_finite():
		return
	var body: Node3D = Party.own_player().owner.get_node_or_null(NodePath(path)) as Node3D
	if body:
		echo(Events.bumped.emit.bind(body, place, velocity.limit_length(FASTEST)))


@rpc("any_peer", "call_remote", "unreliable")
func _came_down(place: Vector3, speed: float) -> void:
	if _sender() and is_place(place) and is_finite(speed):
		echo(Events.landed.emit.bind(place, clampf(speed, 0.0, FASTEST)))


# Passing the joint

const ARMS_FULL: String = "%s has no hand free. The offer stands."
const PASSED: String = "You pass it on. This is the entire philosophy."
const RECEIVED: String = "%s hands you the joint, wordlessly, which says it best."

## Offers what is in the player's hand to somebody.
func pass_joint(to: int) -> void:
	var joint: Joint = _own_joint()
	if joint and not joint.is_finished():
		_offered.rpc_id(to, joint.left)


@rpc("any_peer", "call_remote", "reliable")
func _offered(left: float) -> void:
	var guest: Guest = _sender()
	var id: int = multiplayer.get_remote_sender_id()
	if not guest or not is_finite(left):
		return
	var table: ApothecaryTable = Party.own_player().owner.find_child("ApothecaryTable", true, false) as ApothecaryTable
	var takes: bool = table != null and _hands().is_free() and table.receive_joint(clampf(left, 0.05, 1.0), guest.hands.place_of_item())
	_answered.rpc_id(id, takes)
	if takes:
		guest.hands.give()
		for other: int in Party.members:
			if other != Party.own_id() and other != id:
				_handed_over.rpc_id(other, id)
		Events.remarked.emit(RECEIVED % guest.wizard_name)
		Events.happened.emit(&"joint_shared")


@rpc("any_peer", "call_remote", "reliable")
func _answered(taken: bool) -> void:
	var guest: Guest = _sender()
	var joint: Joint = _own_joint()
	if not guest or not joint:
		return
	if not taken:
		Events.remarked.emit(ARMS_FULL % guest.wizard_name)
		return
	guest.hands.expect(joint.global_transform)
	joint.give()
	Events.remarked.emit(PASSED)
	Events.happened.emit(&"joint_shared")


## Whoever sends this got a joint from somebody else, before the eyes of the player.
@rpc("any_peer", "call_remote", "reliable")
func _handed_over(from: int) -> void:
	var taker: Guest = _sender()
	var giver: Guest = Party.guest(from)
	if taker and giver and taker != giver:
		taker.hands.expect(giver.hands.place_of_item())
		giver.hands.give()


## Whether the player has one in hand that is worth passing on.
func has_joint() -> bool:
	var joint: Joint = _own_joint()
	return joint != null and not joint.raised and not joint.is_finished()


func _hands() -> Hands:
	return Party.own_player().get_node("Head/Camera/Hands") as Hands


func _own_joint() -> Joint:
	var hands: Hands = _hands()
	return hands.home.item as Joint if hands.home and hands.state == Hands.State.HOLDING else null

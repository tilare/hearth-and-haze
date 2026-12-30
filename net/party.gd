extends Node
## Up to four wizards in one tower. The host's room is the room; visitors bring themselves.
## This finds the others, checks who comes in, exchanges rooms and carries messages between
## the computers. Alone, it does nothing at all.
##
## A visit is a scene of its own: the room is built anew out of what the host has saved, and
## the own room is built anew afterwards. See Progress.visit().

enum Stage { ALONE, OPENING, HOSTING, SEARCHING, ENTERING, VISITING, LEAVING }

## The stage changed, or somebody came or went.
signal changed
## Something the player should know: why it did not work, or who came.
signal told(text: String)

const MOST: int = 4
const HOST: int = 1
## Change this whenever the messages between the computers change.
const PROTOCOL: int = 11
## Started with this, two windows on one computer find each other without Steam: dev/two.bat.
const TRIAL: String = "two-windows"
const TRIAL_PORT: int = 27183
## Nothing that could be mistaken for something else.
const LETTERS: String = "23456789ABCDEFGHJKLMNPQRSTUVWXYZ"
const CODE_LENGTH: int = 4
const LONGEST_NAME: int = 24
## How often everybody tells where they are.
const TELL_SECONDS: float = 0.05
## Silence this long means that somebody is gone.
const SILENCE_SECONDS: float = 15.0
const ENTER_SECONDS: float = 20.0
## Time for a last word before the line is cut.
const LAST_WORD_SECONDS: float = 0.4
const MAIN: String = "res://main.tscn"
const GUEST: String = "res://net/guest.tscn"
const COMMIT_FILES: Array[String] = ["res://.git/HEAD", "res://.godot/imported_version"]
## Half of what a wizard sees at once, corners included, with some to spare.
const SIGHT_ANGLE: float = 1.15
## Where visitors arrive: just inside the arch, looking at the room.
const DOORSTEP: Array[Vector3] = [Vector3(0.0, 0.02, -4.3), Vector3(-0.65, 0.02, -4.1), Vector3(0.6, 0.02, -3.9)]
const REFUSED_FULL: String = "The tower is full. Four wizards are the most it can bear."
const REFUSED_CODE: String = "That code opens nothing here."
const REFUSED_VERSION: String = "Your towers are of different versions. Update both with the launcher."
const HOST_GONE: String = "The tower has faded, and you are home again."
const SHOWN_OUT: String = "You were shown out, politely."
const LEFT: String = "Home again. Everything is where you left it."

var stage: Stage = Stage.ALONE
var code: String = ""
## Everybody in the tower by the number of their computer, the player included: "name" and "worn".
var members: Dictionary[int, Dictionary] = {}
## For tests: a port on this computer in place of Steam, and a version of one's own.
var link: PartyLink
var version_override: String = ""
## In the menu while the room carries on. Whoever asks for keys every frame has to ask this too.
var in_menu: bool = false
## Whether the player stands in the tower the others see. Not while the room is being built.
var is_there: bool = false
## Keeps the room the same for all.
var room: SharedRoom = SharedRoom.new()
## What wizards see and hear of each other.
var shown: Shown = Shown.new()
## Trips that several take at once.
var circle: TripCircle = TripCircle.new()
## Light and hugs between those who took Bliss Bombs.
var closeness: Closeness = Closeness.new()

var _guests: Dictionary[int, Guest] = {}
var _told_ago: float = 0.0
var _silent: Dictionary[int, float] = {}
## Those who came through the door and did not say yet who they are, and since when.
var _strangers: Dictionary[int, float] = {}
var _entering: float = 0.0
var _player: Player

@onready var _veil: Veil = Veil.new()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		say_goodbye()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_veil)
	room.name = "Room"
	add_child(room)
	shown.name = "Shown"
	add_child(shown)
	circle.name = "Circle"
	add_child(circle)
	closeness.name = "Closeness"
	add_child(closeness)
	room.share(Climate, Climate.ACTIONS)
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(_introduce)
	multiplayer.connection_failed.connect(func() -> void: _give_up("The way to the tower is blocked."))
	multiplayer.server_disconnected.connect(func() -> void: _on_host_gone(HOST_GONE))
	Events.clothes_changed.connect(_on_clothes_changed)
	Events.menu_opened.connect(func(open: bool) -> void: in_menu = open)


func _process(delta: float) -> void:
	if stage == Stage.ENTERING:
		_entering += delta
		if _entering > ENTER_SECONDS:
			_give_up("Nobody opened the door.")
		return
	if not is_connected_up():
		return
	_notice_silence(delta)
	_told_ago += delta
	if _told_ago >= TELL_SECONDS:
		_told_ago = 0.0
		_tell_where()


## Whether the tower is open to others, or somebody else's.
func is_connected_up() -> bool:
	return stage == Stage.HOSTING or stage == Stage.VISITING


## Whether anybody else is here, so the room cannot stop for one of them.
func in_company() -> bool:
	return stage == Stage.VISITING or members.size() > 1


func is_visiting() -> bool:
	return stage == Stage.VISITING


func guests() -> Array[Guest]:
	return _guests.values()


## Another wizard by the number of their computer, or null.
func guest(id: int) -> Guest:
	return _guests[id] if is_there and _guests.has(id) and is_instance_valid(_guests[id]) else null


func own_id() -> int:
	return multiplayer.get_unique_id() if is_connected_up() else HOST


# Opening and closing

func open_tower() -> void:
	if stage != Stage.ALONE:
		return
	_prepare_link()
	code = _new_code()
	_set_stage(Stage.OPENING)
	link.open(code)


## Joins the tower with this code. Lower case and spaces do no harm.
func visit(wanted: String) -> void:
	if stage != Stage.ALONE:
		return
	var tidy: String = tidy_code(wanted)
	if tidy.length() != CODE_LENGTH:
		told.emit("A code has four letters or numbers.")
		return
	_prepare_link()
	code = tidy
	_set_stage(Stage.SEARCHING)
	link.search(code)


static func tidy_code(typed: String) -> String:
	var tidy: String = ""
	for letter: String in typed.to_upper():
		if letter in LETTERS:
			tidy += letter
	return tidy.left(CODE_LENGTH)


## Closes the own tower, goes home from another, or stops trying.
func leave() -> void:
	match stage:
		Stage.HOSTING:
			_farewell.rpc(HOST_GONE)
			_set_stage(Stage.LEAVING)
			await get_tree().create_timer(LAST_WORD_SECONDS).timeout
			_hang_up()
		Stage.VISITING:
			_go_home(LEFT)
		Stage.OPENING, Stage.SEARCHING, Stage.ENTERING:
			_hang_up()


## The game is about to end, so there is no home to go to.
func say_goodbye() -> void:
	if stage == Stage.HOSTING:
		_farewell.rpc(HOST_GONE)
	elif stage != Stage.ALONE:
		_hang_up()


## The host asks somebody to go.
func show_out(id: int) -> void:
	if stage != Stage.HOSTING or id == HOST or not members.has(id):
		return
	_farewell.rpc_id(id, SHOWN_OUT)
	_cut_off(id)
	_forget(id)
	_tell_visitors_that(id)


func _prepare_link() -> void:
	if link:
		return
	if OS.is_debug_build() and TRIAL in OS.get_cmdline_user_args():
		var trial: LocalLink = LocalLink.new()
		trial.port = TRIAL_PORT
		trial.player_name = "Window %d" % (OS.get_process_id() % 100)
		link = trial
	else:
		link = SteamLink.new()
	add_child(link)
	listen_to_link()


## Also for tests, after putting another link in place.
func listen_to_link() -> void:
	link.opened.connect(_on_opened)
	link.found.connect(_on_found)
	link.failed.connect(_give_up)


func _new_code() -> String:
	var made: String = ""
	for index: int in CODE_LENGTH:
		made += LETTERS[randi() % LETTERS.length()]
	return made


func _set_stage(next: Stage) -> void:
	stage = next
	changed.emit()


func _on_opened(peer: MultiplayerPeer) -> void:
	if stage != Stage.OPENING:
		peer.close()
		return
	multiplayer.multiplayer_peer = peer
	members = {HOST: _about_me()}
	is_there = true
	_set_stage(Stage.HOSTING)
	room.begin()


func _on_found(peer: MultiplayerPeer) -> void:
	if stage != Stage.SEARCHING:
		peer.close()
		return
	_entering = 0.0
	_set_stage(Stage.ENTERING)
	multiplayer.multiplayer_peer = peer


## It did not work, and nothing has changed.
func _give_up(why: String) -> void:
	if stage in [Stage.OPENING, Stage.SEARCHING, Stage.ENTERING]:
		_hang_up()
		told.emit(why)


func _hang_up() -> void:
	if link:
		link.close()
	var peer: MultiplayerPeer = multiplayer.multiplayer_peer
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	if peer:
		peer.close()
	for guest: Guest in _guests.values():
		if is_instance_valid(guest):
			guest.queue_free()
	_guests.clear()
	members.clear()
	_strangers.clear()
	_silent.clear()
	is_there = false
	room.finish()
	circle.finish()
	closeness.finish()
	code = ""
	_set_stage(Stage.ALONE)


# Coming in

func _about_me() -> Dictionary:
	var called: String = link.own_name() if link else ""
	return {"name": _fit_name(called), "worn": Wardrobe.kept_now()}


func _fit_name(called: String) -> String:
	var fit: String = called.strip_escapes().strip_edges().left(LONGEST_NAME)
	return fit if fit else "A wizard"


## Never trust what another computer says about itself.
func _checked(about: Dictionary) -> Dictionary:
	var worn: Dictionary = {}
	var sent: Variant = about.get("worn", {})
	if sent is Dictionary:
		for slot: int in WizardClothing.Slot.size():
			worn[slot] = str((sent as Dictionary).get(slot, "")).left(40)
	return {"name": _fit_name(str(about.get("name", "")).left(200)), "worn": worn}


## The state of the project the game runs from, which has to be the same everywhere.
func version() -> String:
	if version_override:
		return version_override
	# An exported game has no history to ask, but a number.
	if OS.has_feature("template"):
		return "%d %s" % [PROTOCOL, ProjectSettings.get_setting("application/config/version")]
	var commit: String = ""
	for path: String in COMMIT_FILES:
		if commit.is_empty() and FileAccess.file_exists(path):
			commit = FileAccess.get_file_as_string(path).strip_edges()
			if commit.begins_with("ref: "):
				commit = _follow(commit.trim_prefix("ref: "))
	return "%d %s" % [PROTOCOL, commit.left(12)]


## Git keeps the commit of a branch in a file of its own, or in a list of all.
func _follow(branch: String) -> String:
	var path: String = "res://.git".path_join(branch)
	if FileAccess.file_exists(path):
		return FileAccess.get_file_as_string(path).strip_edges()
	for line: String in FileAccess.get_file_as_string("res://.git/packed-refs").split("\n"):
		if line.ends_with(" " + branch):
			return line.get_slice(" ", 0)
	return ""


func _on_peer_connected(id: int) -> void:
	if stage == Stage.HOSTING:
		_strangers[id] = 0.0


func _introduce() -> void:
	if stage == Stage.ENTERING:
		_knock.rpc_id(HOST, version(), code, _about_me())


@rpc("any_peer", "call_remote", "reliable")
func _knock(their_version: String, their_code: String, about: Dictionary) -> void:
	var id: int = multiplayer.get_remote_sender_id()
	if stage != Stage.HOSTING or members.has(id):
		return
	var refusal: String = ""
	if their_code != code:
		refusal = REFUSED_CODE
	elif their_version != version():
		refusal = REFUSED_VERSION
	elif members.size() >= MOST:
		refusal = REFUSED_FULL
	if refusal:
		_refuse.rpc_id(id, refusal)
		_cut_off(id)
		return
	_strangers.erase(id)
	var member: Dictionary = _checked(about)
	for other: int in members:
		if other != HOST:
			_meet.rpc_id(other, id, member)
	members[id] = member
	_silent[id] = 0.0
	_welcome.rpc_id(id, Progress.room_to_share(), members, room.snapshot())
	_receive_guest(id, true)
	told.emit("%s appears in a swirl of light." % member["name"])
	changed.emit()


@rpc("authority", "call_remote", "reliable")
func _refuse(why: String) -> void:
	_give_up(why)


@rpc("authority", "call_remote", "reliable")
func _welcome(theirs: Dictionary, present: Dictionary, now: Dictionary) -> void:
	if stage != Stage.ENTERING:
		return
	var met: Dictionary[int, Dictionary] = {}
	for id: int in present:
		met[id] = _checked(present[id])
	members = met
	_set_stage(Stage.VISITING)
	await _veil.close("Up the stairs, all two hundred of them.")
	if stage != Stage.VISITING:
		return
	_change_room(theirs)
	for id: int in members:
		_receive_guest(id)
	_silent = {HOST: 0.0}
	is_there = true
	room.take(now)
	changed.emit()
	Arrival.begin(_main(), own_player().global_position)
	await _veil.open()
	told.emit("You are in the tower of %s." % members[HOST]["name"])


@rpc("authority", "call_remote", "reliable")
func _meet(id: int, about: Dictionary) -> void:
	if stage != Stage.VISITING or members.size() >= MOST:
		return
	members[id] = _checked(about)
	_receive_guest(id, true)
	told.emit("%s appears in a swirl of light." % members[id]["name"])
	changed.emit()


# Going

@rpc("authority", "call_remote", "reliable")
func _part(id: int) -> void:
	_forget(id)


@rpc("authority", "call_remote", "reliable")
func _farewell(why: String) -> void:
	_on_host_gone(why)


func _on_host_gone(why: String) -> void:
	if stage == Stage.VISITING:
		_go_home(why)
	else:
		_give_up(why)


func _on_peer_disconnected(id: int) -> void:
	_strangers.erase(id)
	if stage == Stage.HOSTING and members.has(id):
		_forget(id)
		_tell_visitors_that(id)


func _tell_visitors_that(gone: int) -> void:
	for other: int in members:
		if other != HOST:
			_part.rpc_id(other, gone)


func _forget(id: int) -> void:
	if not members.has(id) or id == own_id():
		return
	var called: String = members[id]["name"]
	members.erase(id)
	_silent.erase(id)
	if _guests.has(id):
		if is_instance_valid(_guests[id]):
			_guests[id].queue_free()
		_guests.erase(id)
	if stage == Stage.HOSTING:
		room.release_all_of(id)
	told.emit("%s has gone home." % called)
	changed.emit()


## Hangs up on somebody as soon as the last word reached them.
func _cut_off(id: int) -> void:
	var peer: MultiplayerPeer = multiplayer.multiplayer_peer
	await get_tree().create_timer(LAST_WORD_SECONDS).timeout
	if stage == Stage.HOSTING and multiplayer.multiplayer_peer == peer and id in multiplayer.get_peers():
		peer.disconnect_peer(id)


## Somebody may vanish without a word, and somebody may stand in the door without one.
func _notice_silence(delta: float) -> void:
	for id: int in _silent.keys():
		_silent[id] += delta
		if _silent[id] < SILENCE_SECONDS:
			continue
		if stage == Stage.VISITING:
			_on_host_gone(HOST_GONE)
			return
		_cut_off(id)
		_forget(id)
		_tell_visitors_that(id)
	for id: int in _strangers.keys():
		_strangers[id] += delta
		if _strangers[id] > SILENCE_SECONDS:
			_strangers.erase(id)
			_cut_off(id)


func _go_home(why: String) -> void:
	is_there = false
	circle.finish()
	closeness.finish()
	_set_stage(Stage.LEAVING)
	await _veil.close(why)
	_hang_up()
	_change_room({})
	await _veil.open()
	told.emit(why)


## Forgets the whole tower with everything ever found in it, and begins again. Only alone.
func start_anew() -> void:
	if stage != Stage.ALONE:
		return
	_set_stage(Stage.LEAVING)
	await _veil.close("Once upon a time there was an empty tower.")
	_change_room({}, true)
	_set_stage(Stage.ALONE)
	await _veil.open()


## Builds the room anew: that of the host, or without one the own. No prop may be there while
## Progress changes sides, or it would write one room into the save of the other.
func _change_room(theirs: Dictionary, forgets: bool = false) -> void:
	Progress.save()
	var old: Node = _main()
	var was_current: bool = old != null and get_tree().current_scene == old
	_guests.clear()
	_player = null
	if old:
		old.get_parent().remove_child(old)
		old.free()
	get_tree().paused = false
	Events.menu_opened.emit(false)
	if theirs:
		Progress.visit(theirs)
	else:
		Progress.go_home()
	if forgets:
		Progress.forget_everything()
		Codex.seated_seconds = 0.0
	Climate.start_over()
	Trips.start_over()
	Codex.start_over()
	var next: Node = (load(MAIN) as PackedScene).instantiate()
	if theirs:
		var place: int = maxi(members.keys().find(own_id()) - 1, 0) % DOORSTEP.size()
		(next.get_node("Player") as Player).transform = Transform3D(Basis(Vector3.UP, PI), DOORSTEP[place])
	get_tree().root.add_child(next)
	if was_current:
		# Only now: with this set before, the title would play again.
		get_tree().current_scene = next


func _main() -> Node:
	var player: Player = own_player()
	return player.owner if player else null


func own_player() -> Player:
	if not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group(Player.GROUP) as Player
	return _player


## `arrives` is for whoever has only just come; the others were here before.
func _receive_guest(id: int, arrives: bool = false) -> void:
	var main: Node = _main()
	if id == own_id() or _guests.has(id) or not main:
		return
	var guest: Guest = (load(GUEST) as PackedScene).instantiate() as Guest
	_guests[id] = guest
	main.add_child(guest)
	guest.id = id
	guest.arrives = arrives
	guest.introduce(members[id]["name"], members[id]["worn"])


# Being there

func _tell_where() -> void:
	var player: Player = own_player()
	if not player or not is_there or members.size() < 2:
		return
	var body: Reflection = player.get_node("Reflection") as Reflection
	var state: WizardState = body.state
	var seat: String = str(_main().get_path_to(state.seat)) if state.seat else ""
	var held: String = str(_main().get_path_to(state.held)) if state.held else ""
	# One by one: whoever has not been let in yet sees nothing.
	for id: int in members:
		if id != own_id():
			_be_seen.rpc_id(id, Time.get_ticks_msec(), state.numbers(), state.flags(), seat, held, state.variety)


@rpc("any_peer", "call_remote", "unreliable_ordered")
func _be_seen(at: int, numbers: PackedFloat32Array, flags: int, seat: String, held: String, variety: String) -> void:
	var id: int = multiplayer.get_remote_sender_id()
	if not is_connected_up() or not members.has(id):
		return
	if _silent.has(id):
		_silent[id] = 0.0
	if not _guests.has(id) or not is_instance_valid(_guests[id]):
		return
	var state: WizardState = WizardState.new()
	if state.accept(numbers, flags, _find(seat) as Seat, _find(held) as ItemHome, variety):
		_guests[id].receive(at, state)


## Where the wizards' eyes are, the player's own first.
func heads() -> Array[Vector3]:
	var all: Array[Vector3] = []
	var player: Player = own_player()
	if player:
		all.append(player.head_position())
	for guest: Guest in _guests.values():
		if is_instance_valid(guest) and guest.visible:
			all.append(guest.body.state.eyes)
	return all


## The eyes that whatever is here would look at: those of the nearest wizard.
func nearest_eyes(place: Vector3) -> Vector3:
	var camera: Camera3D = get_viewport().get_camera_3d()
	var nearest: Vector3 = camera.global_position if camera else Vector3.ZERO
	for guest: Guest in _guests.values():
		if is_instance_valid(guest) and guest.visible and guest.body.state.eyes.distance_to(place) < nearest.distance_to(place):
			nearest = guest.body.state.eyes
	return nearest


## Whether another wizard might have this in view. Walls are not considered.
func others_see(place: Vector3) -> bool:
	for guest: Guest in _guests.values():
		if not is_instance_valid(guest) or not guest.visible:
			continue
		var toward: Vector3 = place - guest.hands.global_position
		if toward.length() < 0.6 or toward.angle_to(-guest.hands.global_basis.z) < SIGHT_ANGLE:
			return true
	return false


## The way to something in the room, which is the same on every computer.
func path_of(node: Node) -> String:
	var main: Node = _main()
	return str(main.get_path_to(node)) if main and node and main.is_ancestor_of(node) else ""


## Something in the room by its path, as another computer sent it.
func find(path: String) -> Node:
	return _find(path)


func _find(path: String) -> Node:
	return _main().get_node_or_null(NodePath(path)) if path and path.length() < 200 else null


func _on_clothes_changed(worn: Dictionary) -> void:
	if is_connected_up():
		members[own_id()]["worn"] = worn
		_dress.rpc(worn)


@rpc("any_peer", "call_remote", "reliable")
func _dress(worn: Dictionary) -> void:
	var id: int = multiplayer.get_remote_sender_id()
	if not is_connected_up() or not members.has(id):
		return
	members[id]["worn"] = _checked({"worn": worn})["worn"]
	if _guests.has(id) and is_instance_valid(_guests[id]):
		_guests[id].introduce(members[id]["name"], members[id]["worn"])


## A clock that is the same for everybody in the tower, but for the length of the road.
func shared_seconds() -> float:
	var now: float = Time.get_ticks_msec()
	if is_visiting() and _guests.has(1) and is_instance_valid(_guests[1]):
		now -= _guests[1].clock_ahead()
	return now / 1000.0


## Whether any wizard here is dancing.
func anyone_dances() -> bool:
	if Codex.holds(&"dancing"):
		return true
	for guest: Guest in _guests.values():
		if is_instance_valid(guest) and Emotes.is_dance(Emotes.name_of(guest.body.state.emote)):
			return true
	return false


## How others move the player aside who stands inside of them: a direction and how strongly.
func push_at(place: Vector3) -> Vector3:
	var push: Vector3 = Vector3.ZERO
	for guest: Guest in _guests.values():
		if is_instance_valid(guest):
			push += guest.push_at(place)
	return push

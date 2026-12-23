class_name SteamLink
extends PartyLink
## Steam finds the other computer and carries everything between the two, whatever routers are
## in the way. The add-on GodotSteam is spoken to by name, so the game also runs without it.
##
## The host makes a lobby nobody sees, with the code written on it, and a visitor asks Steam for
## the lobby with that code. If Steam does not find it, the code may still be on a friend.

## Valve's own test game. Steam shows it as "Spacewar".
const APP_ID: int = 480
const KEY: String = "hearth_haze_code"
const HOST_KEY: String = "hearth_haze_host"
const INVISIBLE: int = 3
const WORLDWIDE: int = 3
const EQUAL: int = 0
const SUCCESS: int = 1
const ALL_FRIENDS: int = 4
## A new lobby takes about a second until it can be found.
const TRIES: int = 8
const TRY_SECONDS: float = 1.5
const PATIENCE: float = 15.0

var _steam: Object
var _lobby: int = 0
var _code: String
var _tries: int = 0
var _next_try: float = 0.0
var _waiting: float = 0.0
var _searching: bool = false


static func is_possible() -> bool:
	return Engine.has_singleton(&"Steam") and ClassDB.class_exists(&"SteamMultiplayerPeer")


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(delta: float) -> void:
	if not _steam:
		return
	_steam.call(&"run_callbacks")
	if _waiting > 0.0:
		_waiting -= delta
		if _waiting <= 0.0:
			failed.emit("Steam does not answer. Is it online?")
	if not _searching:
		return
	_next_try -= delta
	if _next_try <= 0.0:
		if _tries >= TRIES:
			_searching = false
			failed.emit("No tower answers to %s." % _code)
			return
		_tries += 1
		_next_try = TRY_SECONDS
		if not _ask_friends():
			_ask_steam()


func open(code: String) -> void:
	if not _wake():
		return
	_code = code
	_waiting = PATIENCE
	_steam.call(&"createLobby", INVISIBLE, Party.MOST)


func search(code: String) -> void:
	if not _wake():
		return
	_code = code
	_tries = 0
	_next_try = 0.0
	_searching = true


func close() -> void:
	_searching = false
	_waiting = 0.0
	if _steam:
		_steam.call(&"clearRichPresence")
	if _steam and _lobby != 0:
		_steam.call(&"leaveLobby", _lobby)
	_lobby = 0


func own_name() -> String:
	return str(_steam.call(&"getPersonaName")) if _steam else ""


## Steam is only asked for once company is wanted, and then stays until the game ends.
func _wake() -> bool:
	if _steam:
		return true
	if not is_possible():
		failed.emit("The part of the game that talks to Steam is missing.")
		return false
	var steam: Object = Engine.get_singleton(&"Steam")
	var answer: Dictionary = steam.call(&"steamInitEx", APP_ID, false)
	if int(answer.get("status", 1)) != 0:
		failed.emit("Steam has to be running, and you signed in.")
		return false
	_steam = steam
	_steam.connect(&"lobby_created", _on_lobby_created)
	_steam.connect(&"lobby_match_list", _on_lobbies_listed)
	_steam.call(&"initRelayNetworkAccess")
	return true


func _on_lobby_created(result: int, lobby: int) -> void:
	if _waiting <= 0.0:
		# Too late: the door was closed again meanwhile.
		_steam.call(&"leaveLobby", lobby)
		return
	_waiting = 0.0
	if result != SUCCESS:
		failed.emit("Steam would not open the tower (%d)." % result)
		return
	_lobby = lobby
	_steam.call(&"setLobbyData", lobby, KEY, _code)
	_steam.call(&"setLobbyData", lobby, HOST_KEY, str(_steam.call(&"getSteamID")))
	_steam.call(&"setRichPresence", KEY, _code)
	var peer: MultiplayerPeer = ClassDB.instantiate(&"SteamMultiplayerPeer") as MultiplayerPeer
	if int(peer.call(&"create_host", 0)) != OK:
		failed.emit("Steam would not let anybody in.")
		return
	opened.emit(peer)


func _ask_steam() -> void:
	_steam.call(&"addRequestLobbyListDistanceFilter", WORLDWIDE)
	_steam.call(&"addRequestLobbyListStringFilter", KEY, _code, EQUAL)
	_steam.call(&"requestLobbyList")


func _on_lobbies_listed(lobbies: Array, _count: int = 0) -> void:
	for lobby: int in lobbies:
		var host: String = str(_steam.call(&"getLobbyData", lobby, HOST_KEY))
		if _searching and host.is_valid_int():
			_go_to(host.to_int())


## Friends who play the same game show each other what they are doing.
func _ask_friends() -> bool:
	for index: int in int(_steam.call(&"getFriendCount", ALL_FRIENDS)):
		var friend: int = _steam.call(&"getFriendByIndex", index, ALL_FRIENDS)
		if str(_steam.call(&"getFriendRichPresence", friend, KEY)) == _code:
			_go_to(friend)
			return true
	return false


func _go_to(host: int) -> void:
	_searching = false
	if host == int(_steam.call(&"getSteamID")):
		failed.emit("That is your own tower. Steam needs a second account to visit it.")
		return
	var peer: MultiplayerPeer = ClassDB.instantiate(&"SteamMultiplayerPeer") as MultiplayerPeer
	if int(peer.call(&"create_client", host, 0)) != OK:
		failed.emit("The tower was found, but the way there is blocked.")
		return
	found.emit(peer)

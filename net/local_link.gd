class_name LocalLink
extends PartyLink
## Towers on one and the same computer, for tests: one computer can only have one Steam account.

const ADDRESS: String = "127.0.0.1"

var port: int = 0
var player_name: String = "Somebody"


func open(_code: String) -> void:
	var peer: ENetMultiplayerPeer = ENetMultiplayerPeer.new()
	if peer.create_server(port, Party.MOST) != OK:
		failed.emit("Port %d is taken." % port)
		return
	opened.emit(peer)


func search(_code: String) -> void:
	var peer: ENetMultiplayerPeer = ENetMultiplayerPeer.new()
	if peer.create_client(ADDRESS, port) != OK:
		failed.emit("No way out through port %d." % port)
		return
	found.emit(peer)


func own_name() -> String:
	return player_name

class_name PartyLink
extends Node
## How the computers reach each other. SteamLink does it over Steam, LocalLink on one computer.

## The door is open: others can come through this peer.
signal opened(peer: MultiplayerPeer)
## The tower with this code was found. The peer is still connecting.
signal found(peer: MultiplayerPeer)
## In words for the player.
signal failed(why: String)


## Makes others able to find this computer by the code.
func open(_code: String) -> void:
	pass


## Looks for the tower with this code.
func search(_code: String) -> void:
	pass


func close() -> void:
	pass


## What the player is called.
func own_name() -> String:
	return ""

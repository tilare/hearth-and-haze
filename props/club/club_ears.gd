class_name ClubEars
extends Node
## Whoever is in the club hears nothing of the tower, and nobody in the tower hears the club but
## for its bass. Every sound with a place belongs to one of the two by where that place is; those
## on the other side go to a bus that is silent, until one can hear them again.

const ELSEWHERE: StringName = &"Elsewhere"
const LOOK_AFTER: float = 0.15

## On which side the player's ears are.
var inside: bool = false:
	set(value):
		if inside != value:
			inside = value
			_look_in = 0.0

## The bus each silenced sound came from, by its number: some are gone before they are heard again.
var _usual: Dictionary[int, StringName] = {}
var _look_in: float = 0.0


func _ready() -> void:
	get_tree().node_added.connect(_on_node_added)


func _process(delta: float) -> void:
	_look_in -= delta
	if _look_in > 0.0:
		return
	_look_in = LOOK_AFTER
	if not inside and _usual.is_empty() and not Party.heads().any(MouseClub.is_below):
		return
	for voice: Node in _everything().find_children("*", "AudioStreamPlayer3D", true, false):
		_sort(voice as AudioStreamPlayer3D)
	for number: int in _usual.keys():
		if not is_instance_id_valid(number):
			_usual.erase(number)


## The whole of the running scene, wherever it hangs.
func _everything() -> Node:
	var top: Node = self
	while top.get_parent() != get_tree().root:
		top = top.get_parent()
	return top


func _sort(voice: AudioStreamPlayer3D) -> void:
	var near: bool = MouseClub.is_below(voice.global_position) == inside
	if near and voice.bus == ELSEWHERE:
		voice.bus = _usual.get(voice.get_instance_id(), &"Effects")
		_usual.erase(voice.get_instance_id())
	elif not near and voice.bus != ELSEWHERE:
		_usual[voice.get_instance_id()] = voice.bus
		voice.bus = ELSEWHERE


## Something that begins right now, such as the ring of a bell, is sorted at once.
func _on_node_added(node: Node) -> void:
	if inside and node is AudioStreamPlayer3D:
		_look_in = 0.0

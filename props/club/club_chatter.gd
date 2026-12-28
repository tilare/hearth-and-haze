class_name ClubChatter
extends Node3D
## Somebody in the club who only talks: the one who keeps the coats, and the one in the washroom who
## has not been seen since Tuesday.

const ANSWERS_AFTER: float = 0.7

@export var topics: Array[StringName] = [&"chat"]
## One has to knock first.
@export var knocks: bool = false

@onready var _talker: Talker = $Talker
@onready var _use: Interactable = $Interactable
@onready var _mouse: ClubMouse = get_node_or_null(^"Mouse") as ClubMouse


func _ready() -> void:
	_use.interacted.connect(_on_used)


## Once a frame while the club is there.
func live(delta: float) -> void:
	if _mouse:
		_mouse.live(Party.nearest_eyes(_mouse.global_position), delta, _talker.mouth)


func _on_used() -> void:
	if knocks:
		($Knock as AudioStreamPlayer3D).play()
		await get_tree().create_timer(ANSWERS_AFTER, false).timeout
	_talker.say_about(topics.pick_random())

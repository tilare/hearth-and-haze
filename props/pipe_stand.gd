class_name PipeStand
extends Node3D
## The long pipe and its jars. Each jar packs the pipe with another smoke color.

## Matches the Jar interactables, left to right.
@export var weeds: Array[PipeweedData] = []

@onready var _home: ItemHome = %PipeHome
@onready var _pipe: LongPipe = _home.item as LongPipe
@onready var _jars: Node3D = %Jars
@onready var _pack_sound: AudioStreamPlayer3D = %PackSound


func _ready() -> void:
	var packed: int = int(Progress.recall("pipe_weed", weeds.find(_pipe.weed)))
	_pipe.weed = weeds[clampi(packed, 0, weeds.size() - 1)]
	Progress.saving.connect(func() -> void: Progress.remember("pipe_weed", weeds.find(_pipe.weed)))
	for index: int in weeds.size():
		var interactable: Interactable = get_node("Jar%d" % (index + 1)) as Interactable
		interactable.interacted.connect(_pack.bind(index))


func _pack(index: int) -> void:
	_pipe.weed = weeds[index]
	_pack_sound.play()
	Events.pipe_packed.emit(weeds[index])
	Events.remarked.emit("%s\n%s" % [weeds[index].title, weeds[index].remark])
	var jar: Node3D = _jars.get_child(index) as Node3D
	var hop: Tween = create_tween().set_trans(Tween.TRANS_QUAD)
	hop.tween_property(jar, "position:y", 0.05, 0.16).set_ease(Tween.EASE_OUT)
	hop.tween_property(jar, "position:y", 0.0, 0.2).set_ease(Tween.EASE_IN)
	hop.tween_property(jar, "position:y", 0.012, 0.07).set_ease(Tween.EASE_OUT)
	hop.tween_property(jar, "position:y", 0.0, 0.08).set_ease(Tween.EASE_IN)
	_home.request()

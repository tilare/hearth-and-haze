class_name PlaceholderProp
extends Node3D
## Stand-in behaviour: wobble and make a remark. Each prop gets its own script
## when its build stage arrives.

@export_multiline var remark: String

var _tween: Tween

@onready var _visual: Node3D = $Visual
@onready var _interactable: Interactable = $Interactable


func _ready() -> void:
	_interactable.interacted.connect(_on_interacted)


func _on_interacted() -> void:
	Events.remarked.emit(remark)
	if _tween:
		_tween.kill()
	_visual.scale = Vector3(1.04, 0.94, 1.04)
	_tween = create_tween()
	_tween.tween_property(_visual, "scale", Vector3.ONE, 0.7) \
			.set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)

extends CanvasLayer
## Frames per second in the corner, over every menu, so a setting shows at once what it costs.

@onready var _number: Label = %Number


func _ready() -> void:
	visible = Settings.show_fps
	Settings.changed.connect(func(_key: StringName) -> void: visible = Settings.show_fps)


func _process(_delta: float) -> void:
	if visible:
		_number.text = "%d fps" % int(Engine.get_frames_per_second())

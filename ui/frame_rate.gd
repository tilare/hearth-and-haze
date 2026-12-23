extends CanvasLayer
## Frames per second in the corner, over every menu, so a setting shows at once what it costs.

@onready var _number: Label = %Number


func _ready() -> void:
	visible = Settings.show_fps
	Settings.changed.connect(func(_key: StringName) -> void: visible = Settings.show_fps)


func _process(_delta: float) -> void:
	if visible:
		var drawn: int = int(Engine.get_frames_per_second())
		var shown: int = drawn * Graphics.shown_per_frame()
		_number.text = "%d fps" % drawn if shown == drawn else "%d fps, %d drawn" % [shown, drawn]

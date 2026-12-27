class_name ChronicleDrawing
extends Control
## A picture out of the Grimoire, redrawn by another book: in ink, quickly, and without asking.

const SHADER: Shader = preload("res://chronicle/ink_sketch.gdshader")

var drawn: float = 1.0:
	set(value):
		drawn = value
		(material as ShaderMaterial).set_shader_parameter("drawn", drawn)

var _picture: Texture2D


func _init() -> void:
	var ink: ShaderMaterial = ShaderMaterial.new()
	ink.shader = SHADER
	material = ink
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS


## What the player has not found yet is only an outline, as in the Grimoire.
func show_picture(id: StringName) -> void:
	_picture = null
	if id:
		_picture = load(ChronicleSpread.PICTURES_DIR.path_join("%s.png" % id)) as Texture2D
		var entry: CodexEntry = Codex.entry_by_id(id)
		(material as ShaderMaterial).set_shader_parameter("known", entry == null or Codex.is_found(entry))
	queue_redraw()


func _draw() -> void:
	if not _picture:
		return
	var measure: Vector2 = _picture.get_size()
	var fitted: Vector2 = measure * minf(size.x / measure.x, size.y / measure.y)
	draw_texture_rect(_picture, Rect2((size - fitted) * 0.5, fitted), false)

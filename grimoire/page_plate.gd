class_name PagePlate
extends Control
## A picture on a page: as large as fits, standing on the lower edge. It is an outline until found.

const PICTURES_DIR: String = "res://grimoire/pictures"
const SHADER: Shader = preload("res://grimoire/plate.gdshader")

## From an outline (0) to the whole picture (1).
var found: float = 1.0:
	set(value):
		found = value
		(material as ShaderMaterial).set_shader_parameter("found", found)

var _picture: Texture2D


func _init() -> void:
	var ink: ShaderMaterial = ShaderMaterial.new()
	ink.shader = SHADER
	material = ink
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS


static func path_of(entry: CodexEntry) -> String:
	return PICTURES_DIR.path_join("%s.png" % entry.id)


func show_picture(entry: CodexEntry) -> void:
	_picture = load(path_of(entry)) as Texture2D
	found = 1.0 if Codex.is_found(entry) else 0.0
	queue_redraw()


func _draw() -> void:
	if not _picture:
		return
	var measure: Vector2 = _picture.get_size()
	var drawn: Vector2 = measure * minf(size.x / measure.x, size.y / measure.y)
	draw_texture_rect(_picture, Rect2(Vector2((size.x - drawn.x) * 0.5, size.y - drawn.y), drawn), false)

class_name TubLeaves
extends Node3D
## Fallen leaves that float on the hot tub while the autumn wind blows, turn with the water and give way
## to whoever is in it.

const LEAVES: Array[Mesh] = [preload("res://assets/weather/leaf_maple.res"), preload("res://assets/weather/leaf_birch.res"),
		preload("res://assets/weather/leaf_oak.res"), preload("res://assets/weather/leaf_beech.res")]
const COLORS: Array[Color] = [Color(0.85, 0.47, 0.17), Color(0.69, 0.26, 0.18), Color(0.88, 0.66, 0.23)]
const SHADER: Shader = preload("res://climate/still_leaf.gdshader")
const MOST: int = 7
## How far from the middle they get, and how far they keep from a body.
const ROOM: float = 0.98
const MANNERS: float = 0.42

var _leaves: Array[MeshInstance3D] = []
var _at: Array[Vector2] = []
var _time: float = 0.0


func _ready() -> void:
	for index: int in MOST:
		var leaf: MeshInstance3D = MeshInstance3D.new()
		leaf.mesh = LEAVES[index % LEAVES.size()]
		var look: ShaderMaterial = ShaderMaterial.new()
		look.shader = SHADER
		look.set_shader_parameter("albedo", COLORS[index % COLORS.size()])
		leaf.material_override = look
		leaf.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(leaf)
		_leaves.append(leaf)
		_at.append(Vector2.from_angle(index * 2.399) * lerpf(0.30, 0.90, fposmod(index * 0.618, 1.0)))


## `level` is the height of the water, `stir` how much it moves, `bodies` who is in it (x, z).
func drift(delta: float, level: float, stir: float, bodies: Array[Vector2]) -> void:
	_time += delta
	for index: int in MOST:
		var there: float = clampf(Climate.leaf_litter * MOST - index, 0.0, 1.0)
		_leaves[index].visible = there > 0.01
		if there <= 0.01:
			continue
		var at: Vector2 = _at[index].rotated(delta * (0.05 + 0.25 * stir) * (1.2 - _at[index].length()))
		at += Vector2(sin(_time * 0.31 + index), cos(_time * 0.27 + index * 2.0)) * 0.012 * delta
		for body: Vector2 in bodies:
			var away: Vector2 = at - body
			if away.length() < MANNERS:
				at += away.normalized() * (MANNERS - away.length()) * minf(delta * 3.0, 1.0)
		at = at.limit_length(ROOM)
		_at[index] = at
		var leaf: MeshInstance3D = _leaves[index]
		leaf.position = Vector3(at.x, level + 0.012 + 0.005 * sin(_time * 1.7 + index * 1.3) + 0.012 * stir * sin(_time * 5.0 + index), at.y)
		leaf.rotation = Vector3(0.05 * sin(_time * 1.3 + index), index * 1.7 + _time * 0.06 * (1.0 if index % 2 else -1.0), 0.05 * sin(_time * 1.6 + index * 2.0))
		leaf.scale = Vector3.ONE * there * 0.95

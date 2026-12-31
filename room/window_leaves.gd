class_name WindowLeaves
extends Node3D
## In the autumn wind a leaf now and then sticks to the outside of the window, trembles there for a
## while, slides down a little and is blown away.

const LEAVES: Array[Mesh] = [preload("res://assets/weather/leaf_maple.res"), preload("res://assets/weather/leaf_beech.res")]
const COLORS: Array[Color] = [Color(0.85, 0.47, 0.17), Color(0.69, 0.26, 0.18), Color(0.88, 0.66, 0.23)]
const SHADER: Shader = preload("res://climate/still_leaf.gdshader")
## Seconds until the next one comes, how long it stays, and how long it takes to arrive and to go.
const GAP: Vector2 = Vector2(14.0, 60.0)
const STAY: Vector2 = Vector2(12.0, 45.0)
const FLIGHT: float = 0.55
## Where they stick: between bars and frame, outside of the glass.
const REACH: Vector4 = Vector4(0.18, 0.56, -0.60, 0.08)
const OUTSIDE: float = -0.022

var _leaves: Array[MeshInstance3D] = []
var _wait: Array[float] = []
var _age: Array[float] = []
var _stay: Array[float] = []
var _place: Array[Vector3] = []


func _ready() -> void:
	for index: int in LEAVES.size():
		var leaf: MeshInstance3D = MeshInstance3D.new()
		leaf.mesh = LEAVES[index]
		var look: ShaderMaterial = ShaderMaterial.new()
		look.shader = SHADER
		leaf.material_override = look
		leaf.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		leaf.hide()
		add_child(leaf)
		_leaves.append(leaf)
		_wait.append(randf_range(3.0, GAP.y * 0.6))
		_age.append(-1.0)
		_stay.append(0.0)
		_place.append(Vector3.ZERO)


func _process(delta: float) -> void:
	var air: WeatherData = Climate.seen_air
	for index: int in _leaves.size():
		if _age[index] < 0.0:
			_wait[index] -= delta * air.leaves
			if _wait[index] <= 0.0:
				stick(index)
			continue
		_age[index] += delta
		_move(index)


func stick(index: int) -> void:
	_wait[index] = randf_range(GAP.x, GAP.y)
	_stay[index] = randf_range(STAY.x, STAY.y)
	_age[index] = 0.0
	_place[index] = Vector3(randf_range(REACH.x, REACH.y) * (1.0 if index else -1.0), randf_range(REACH.z, REACH.w), OUTSIDE)
	(_leaves[index].material_override as ShaderMaterial).set_shader_parameter("albedo", COLORS.pick_random())
	_leaves[index].show()


func _move(index: int) -> void:
	var age: float = _age[index]
	var leaf: MeshInstance3D = _leaves[index]
	var gone: float = age - FLIGHT - _stay[index]
	if gone > FLIGHT or Trips.opened() > 0.3:
		_age[index] = -1.0
		leaf.hide()
		return
	var away: float = smoothstep(FLIGHT, 0.0, age) + smoothstep(0.0, FLIGHT, gone)
	var stuck: float = clampf(age - FLIGHT, 0.0, _stay[index])
	var tremble: float = sin(age * 23.0) * 0.05 * smoothstep(0.55, 1.0, Climate.gust)
	# It comes from one side and leaves on the other.
	var side: float = -1.0 if age < FLIGHT else 1.0
	leaf.position = _place[index] + Vector3(side * away * 0.9, away * 0.25 - stuck * 0.0022, -away * 0.8)
	leaf.basis = Basis(Vector3.BACK, index * 1.9 + _place[index].x * 9.0 + tremble) * Basis(Vector3.RIGHT, -PI * 0.5 + away * 2.5 + absf(tremble))

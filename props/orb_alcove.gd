class_name OrbAlcove
extends Node3D
## Lean in and the orb shows something that depends on the state of things.
## Click or scroll to look deeper.

const DATA_DIR: String = "res://visions/data"
const REVEAL_SECONDS: float = 1.5
const CLOUD_SECONDS: float = 0.55
const HUM_DB: float = -20.0
const HUM_CLOSE_DB: float = -18.0

var visions: Array[VisionData] = []
var current: VisionData

var _tween: Tween
var _scene: Node

@onready var _lean: LeanIn = $LeanIn
@onready var _material: ShaderMaterial = (%Orb as MeshInstance3D).material_override as ShaderMaterial
## One view has a small world of its own; the other looks at the real room.
@onready var _own_view: SubViewport = %OwnView
@onready var _live_view: SubViewport = %LiveView
@onready var _light: FlickerLight = %OrbLight
@onready var _hum: AudioStreamPlayer3D = %Hum
@onready var _shift_sound: AudioStreamPlayer3D = %ShiftSound


func _ready() -> void:
	for file: String in ResourceLoader.list_directory(DATA_DIR):
		visions.append(load(DATA_DIR.path_join(file)) as VisionData)
	_material.set_shader_parameter("clarity", 0.0)
	_hum.volume_db = HUM_DB
	_lean.entered.connect(_look.bind(REVEAL_SECONDS))
	_lean.left.connect(_on_left)
	_lean.confirmed.connect(_look_deeper)
	_lean.wheel_turned.connect(func(_step: int) -> void: _look_deeper())


func _process(delta: float) -> void:
	var goal: float = HUM_CLOSE_DB if _lean.active else HUM_DB
	_hum.volume_db = move_toward(_hum.volume_db, goal, 9.0 * delta)
	_light.intensity = move_toward(_light.intensity, 1.7 if _lean.active else 1.0, delta)


## Special visions that suit the moment come first, new ones before old ones.
func choose() -> VisionData:
	var possible: Array[VisionData] = visions.filter(func(vision: VisionData) -> bool:
		return vision != current and vision.is_possible())
	var fresh: Array[VisionData] = possible.filter(func(vision: VisionData) -> bool:
		return not Progress.has(vision.progress_id()))
	var special: Array[VisionData] = fresh.filter(func(vision: VisionData) -> bool: return vision.is_special())
	for choices: Array[VisionData] in [special, fresh, possible]:
		if not choices.is_empty():
			return choices.pick_random()
	return current


func _look_deeper() -> void:
	# Wait for the mist to clear before asking for more.
	if _tween and _tween.is_running():
		return
	_look(REVEAL_SECONDS)


func _look(seconds: float) -> void:
	if _tween:
		_tween.kill()
	_shift_sound.play()
	Events.lean_described.emit("...")
	_tween = create_tween()
	_tween.tween_method(_set_clarity, _clarity(), 0.0, CLOUD_SECONDS)
	_tween.tween_callback(func() -> void: _show_vision(choose()))
	_tween.tween_method(_set_clarity, 0.0, 1.0, seconds).set_trans(Tween.TRANS_SINE)


func _show_vision(vision: VisionData) -> void:
	_clear()
	current = vision
	_scene = vision.scene.instantiate()
	var view: SubViewport = _live_view if vision.live else _own_view
	view.add_child(_scene)
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_material.set_shader_parameter("scene", view.get_texture())
	Events.lean_described.emit(vision.text)
	Progress.discover(vision.progress_id())
	Events.happened.emit(&"vision:any")
	Events.happened.emit(StringName("vision:%s" % vision.id))


func _on_left() -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_method(_set_clarity, _clarity(), 0.0, CLOUD_SECONDS)
	_tween.tween_callback(_clear)


func _clear() -> void:
	for view: SubViewport in [_own_view, _live_view]:
		view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	if _scene:
		_scene.queue_free()
		_scene = null


func _clarity() -> float:
	return _material.get_shader_parameter("clarity")


func _set_clarity(value: float) -> void:
	_material.set_shader_parameter("clarity", value)

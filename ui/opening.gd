class_name Opening
extends CanvasLayer
## The first moment: the valley, the title, and then a slow glide backwards through the
## arch into the wizard's own eyes. Any key starts the glide, another one finishes it.
## It only plays when the game itself was launched, not when a script builds the scene.

signal finished

enum Stage { WAITING, SHOWING, GLIDING, DONE }

const FADE_SECONDS: float = 2.6
const TITLE_DELAY: float = 1.1
const TITLE_SECONDS: float = 2.2
const ASK_DELAY: float = 3.6
const GLIDE_SECONDS: float = 6.0
const LEAVE_SECONDS: float = 1.5
const TITLE_FOV: float = 62.0
## Waypoints from beyond the railing, below the roof, through the arch. The eyes come last.
const PATH: Array[Vector3] = [
	Vector3(-0.5, 2.15, -10.4), Vector3(-0.5, 1.95, -8.4), Vector3(-0.2, 1.8, -5.9), Vector3(-0.45, 1.72, -2.0),
]
const LOOK_AT: Vector3 = Vector3(-6.0, -4.0, -70.0)
## The first notes of a song the lute may discover. Seconds between them.
const NOTE_GAP: float = 0.62
const SEEN: String = "opening"
const FIRST_LINE: String = "A tower, a pipe, and no particular plans."
const LINES: Array[String] = [
	"Nothing is due today.",
	"The cat has been in charge. It went fine.",
	"Everything is where you left it, except the cat.",
	"The kettle remembers you.",
	"There is weather, and you are above most of it.",
	"The chair has kept your shape.",
]
const FIRST_HINT: String = "[{move_forward}] [{move_left}] [{move_back}] [{move_right}]  Wander        [{interact}]  Use things        [{grimoire}]  Grimoire        [Esc]  Everything else"

var stage: Stage = Stage.WAITING

var _time: float = 0.0
var _glide: float = 0.0
var _notes_played: int = 0
var _curve: Curve3D = Curve3D.new()
var _tween: Tween
var _title_material: ShaderMaterial

@export var player: Player
@export var hud: Hud
## The notes under the title, in order.
@export var notes: Array[AudioStream] = []

@onready var _camera: Camera3D = $Camera
@onready var _dark: ColorRect = %Dark
@onready var _title: Label = %Title
@onready var _line: Label = %Line
@onready var _ask: Label = %Ask
@onready var _sound: AudioStreamPlayer = %Notes


func _ready() -> void:
	hide()
	set_process(false)
	set_process_input(false)
	if owner and get_tree().current_scene == owner:
		begin()


func begin() -> void:
	stage = Stage.SHOWING
	show()
	set_process(true)
	set_process_input(true)
	# Everything the player owns holds still, and the room carries on.
	player.process_mode = Node.PROCESS_MODE_DISABLED
	hud.hide()
	_title_material = _title.material as ShaderMaterial
	_title_material.set_shader_parameter("shown", 0.0)
	_title_material.set_shader_parameter("gone", 0.0)
	_line.text = LINES.pick_random() if Progress.has(SEEN) else FIRST_LINE
	_line.modulate.a = 0.0
	_ask.modulate.a = 0.0
	_dark.color.a = 1.0
	for point: Vector3 in PATH:
		_curve.add_point(point)
	_curve.add_point(_eyes().origin)
	for index: int in range(1, _curve.point_count - 1):
		var along: Vector3 = (_curve.get_point_position(index + 1) - _curve.get_point_position(index - 1)) / 6.0
		_curve.set_point_in(index, -along)
		_curve.set_point_out(index, along)
	_camera.make_current()
	_place(0.0)
	_tween = create_tween().set_parallel()
	_tween.tween_property(_dark, "color:a", 0.0, FADE_SECONDS).set_trans(Tween.TRANS_SINE)
	_tween.tween_method(_show_title, 0.0, 1.0, TITLE_SECONDS).set_delay(TITLE_DELAY)
	_tween.tween_property(_line, "modulate:a", 1.0, 1.2).set_delay(TITLE_DELAY + 1.6)
	_tween.tween_property(_ask, "modulate:a", 1.0, 1.2).set_delay(ASK_DELAY)


func _process(delta: float) -> void:
	_time += delta
	if stage == Stage.SHOWING:
		_play_notes()
		_place(0.0)
		if _time > ASK_DELAY + 1.2:
			_ask.modulate.a = 0.65 + 0.35 * cos((_time - ASK_DELAY - 1.2) * 1.8)
		return
	_glide = minf(_glide + delta / GLIDE_SECONDS, 1.0)
	_place(_glide)
	if _glide >= 1.0:
		_finish()


## Nothing else hears a key until the wizard is back in their own head.
func _input(event: InputEvent) -> void:
	get_viewport().set_input_as_handled()
	var pressed: bool = event.is_pressed() and not event.is_echo() \
			and (event is InputEventKey or event is InputEventMouseButton)
	if not pressed:
		return
	if stage == Stage.SHOWING:
		_leave_title()
	elif stage == Stage.GLIDING and _glide > 0.08:
		_finish()


func _leave_title() -> void:
	stage = Stage.GLIDING
	if _tween:
		_tween.kill()
	_tween = create_tween().set_parallel()
	_tween.tween_property(_dark, "color:a", 0.0, 0.5)
	_tween.tween_method(func(gone: float) -> void: _title_material.set_shader_parameter("gone", gone), 0.0, 1.0, LEAVE_SECONDS)
	_tween.tween_property(_line, "modulate:a", 0.0, 0.7)
	_tween.tween_property(_ask, "modulate:a", 0.0, 0.3)


func _finish() -> void:
	stage = Stage.DONE
	set_process(false)
	set_process_input(false)
	if _tween:
		_tween.kill()
	hide()
	player.process_mode = Node.PROCESS_MODE_INHERIT
	(player.get_viewport_camera()).make_current()
	hud.show()
	if Progress.discover(SEEN):
		Events.hinted.emit(FIRST_HINT)
	finished.emit()


func _show_title(shown: float) -> void:
	_title_material.set_shader_parameter("shown", shown)


func _play_notes() -> void:
	if _notes_played < notes.size() and _time > TITLE_DELAY + 0.5 + NOTE_GAP * _notes_played:
		_sound.stream = notes[_notes_played]
		_sound.play()
		_notes_played += 1


func _eyes() -> Transform3D:
	return player.get_viewport_camera().global_transform


## From 0, out over the valley, to 1, in the wizard's head.
func _place(way: float) -> void:
	var eased: float = smoothstep(0.0, 1.0, way)
	var home: Transform3D = _eyes()
	var place: Vector3 = _curve.sample_baked(eased * _curve.get_baked_length(), true)
	# Breathing, more than drifting.
	var idle: float = 1.0 - eased
	place += Vector3(sin(_time * 0.21) * 0.14, sin(_time * 0.33) * 0.06, 0.0) * idle
	var outlook: Quaternion = Basis.looking_at(LOOK_AT - PATH[0]).get_rotation_quaternion()
	var turned: Quaternion = outlook.slerp(home.basis.get_rotation_quaternion(), smoothstep(0.25, 1.0, eased))
	_camera.global_transform = Transform3D(Basis(turned), place)
	_camera.fov = lerpf(TITLE_FOV, Settings.field_of_view, eased)

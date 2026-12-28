class_name ClubBooth
extends Node3D
## The small screen beside the DJ. Lean in, and there is YouTube on the left and the DJ's list on
## the right. A click on a video puts it on the list; the song that plays is never interrupted.

signal picked(film: String, title: String)

## All of the screen, and how much of it is the page.
const SIZE: Vector2i = Vector2i(2480, 1080)
const PAGE_WIDTH: float = 1920.0
const POINTER_SPEED: float = 1.25
const RATE: float = 1.0

@export var queue: ClubQueue

var _pointer: Vector2 = Vector2(960.0, 540.0)
## The list has to be drawn anew this often while a song runs.
var _draw_in: float = 0.0

@onready var _lean: LeanIn = $LeanIn
@onready var _page: ClubPage = $Page
@onready var _desk: SubViewport = $Desk
@onready var _view: ClubDesk = $Desk/View


func _ready() -> void:
	_desk.size = SIZE
	_view.queue = queue
	_view.closed.connect(_lean.leave)
	_page.picked.connect(func(film: String, title: String) -> void: picked.emit(film, title))
	_page.failed.connect(func() -> void: _view.note("The screen shows only dust. It cannot find the outside world from here."))
	queue.changed.connect(_view.refresh)
	_lean.entered.connect(_on_entered)
	_lean.left.connect(_on_left)
	var screen: StandardMaterial3D = StandardMaterial3D.new()
	screen.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	screen.albedo_texture = _desk.get_texture()
	screen.albedo_color = Color(1.30, 1.27, 1.33)
	screen.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	(%Screen as MeshInstance3D).material_override = screen


## The DJ's own music, which the screen names while nobody has asked for anything.
func use_beat(beat: ClubBeat) -> void:
	_view.beat = beat
	_view.refresh()


## Once a frame while the club is there.
func live(delta: float) -> void:
	_draw_in -= delta
	_view.show_page(_page.get_picture() if _lean.active and _page.ready_to_show else null)
	if _lean.active:
		_desk.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	elif _draw_in <= 0.0:
		_draw_in = RATE
		_desk.render_target_update_mode = SubViewport.UPDATE_ONCE
	if _lean.active or _draw_in == RATE:
		_view.show_time()


## The page is not kept once nobody is down here.
func rest() -> void:
	if _page.is_open() and not _lean.active:
		_page.shut()


func say(text: String) -> void:
	_view.note(text)


func _on_entered() -> void:
	_view.start(_page.is_possible())
	_page.open()
	_page.focus()
	Events.lean_described.emit("")
	_view.point_at(_pointer)


func _on_left() -> void:
	_page.close()
	_view.point_at(-Vector2.ONE)


## While leaning in, everything belongs to the screen, except the ways back. As with the magic
## lantern, letters have to reach the page even if they do something in the game.
func _input(event: InputEvent) -> void:
	if not _lean.active:
		return
	var key: InputEventKey = event as InputEventKey
	var button: InputEventMouseButton = event as InputEventMouseButton
	var motion: InputEventMouseMotion = event as InputEventMouseMotion
	var is_typed: bool = key != null and not event.is_action("pause")
	if motion:
		var way: Vector2 = motion.relative * POINTER_SPEED * Settings.mouse_sensitivity
		_pointer = (_pointer + way).clamp(Vector2.ZERO, Vector2(SIZE) - Vector2.ONE)
		_view.point_at(_pointer)
	if (event.is_action_pressed("put_away") and not is_typed) or event.is_action_pressed("pause"):
		_lean.leave()
	elif button and button.button_index == MOUSE_BUTTON_XBUTTON1:
		if button.pressed:
			_page.go_back()
	elif key and key.keycode == KEY_LEFT and key.alt_pressed:
		if key.pressed:
			_page.go_back()
	elif is_typed:
		_page.pass_on(event, _pointer)
	elif event is InputEventMouse and not event.is_action("put_away"):
		if _pointer.x < PAGE_WIDTH:
			_page.pass_on(event, _pointer)
		elif button and button.button_index == MOUSE_BUTTON_LEFT and button.pressed:
			_view.click(_pointer)
	get_viewport().set_input_as_handled()

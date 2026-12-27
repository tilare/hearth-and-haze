class_name Grimoire
extends Node3D
## The Grimoire of Idle Wisdom, a real book held up in front of the camera.
## G opens and closes it. The mouse moves a quill over it: a click on a picture shows it large on
## the right page, a click on a tab turns to that chapter, and so do the wheel, A and D.

enum State { CLOSED, OPENING, READING, CLOSING }

const OPEN_SECONDS: float = 0.85
const CLOSE_SECONDS: float = 0.6
const TURN_SECONDS: float = 0.5
const CURL: float = 1.1
const BULGE: float = 0.012
## How far below its reading position the book starts.
const DROP: float = 0.36
const PAGE: Vector2 = Vector2(0.18, 0.25)
const HINT: String = "[{use_item}]  Look closer        [Wheel]  Next chapter        [{put_away}]  Close"
## The open book with its tabs, from left to right and from top to bottom, and how much of the
## view it may fill.
const OUTSIDE: Rect2 = Rect2(-0.189, -0.136, 0.434, 0.272)
const FILLS: Vector2 = Vector2(0.96, 0.88)
## Leaves room for the hint below.
const RAISED: float = 0.006
## Tabs: how far the open one and the one pointed at stand out.
const TAB_OUT: float = 0.009
const TAB_POINTED: float = 0.004
const TAB_SIZE: Vector2 = Vector2(0.05, 0.0186)
const TAB_INK: Color = Color("f9e8c6")
const TAB_NEWS: Color = Color("ffc65c")
## The quill follows the mouse with a little weight.
const QUILL_RATE: float = 30.0
const QUILL_LEANS: float = 1.6

@export var player: Player

## In another wizard's hands: it opens and closes with theirs, and its pages stay out of reach.
var is_puppet: bool = false
var state: State = State.CLOSED

var _chapters: Array[GrimoireChapter] = []
## Which chapter is open, and which to turn to.
var _spread: int = 0
var _target: int = 0
## What was last looked at in each chapter.
var _chosen: Dictionary[int, CodexEntry] = {}
var _turning: bool = false
## From 0 (closed and out of view) to 1.
var _openness: float = 0.0
## Seconds of writing left, for the sound of the quill.
var _quill_time: float = 0.0
var _motion: Tween
## Left and right page on show, then the pair that prepares the next spread.
var _views: Array[PageView] = []
## Where the mouse points, in meters from the middle of the open book.
var _pointer: Vector2 = Vector2.ZERO
var _tip: Vector2 = Vector2.ZERO
var _pointed_tab: int = -1

@onready var _book: Node3D = %Book
@onready var _left_half: Node3D = %LeftHalf
@onready var _spine: Node3D = %Spine
@onready var _rest: Vector3 = _book.position
@onready var _left: ShaderMaterial = (%LeftPage as MeshInstance3D).material_override
@onready var _right: ShaderMaterial = (%RightPage as MeshInstance3D).material_override
@onready var _leaf: MeshInstance3D = %Leaf
@onready var _leaf_material: ShaderMaterial = _leaf.material_override
@onready var _left_stack: Node3D = %LeftStack
@onready var _right_stack: Node3D = %RightStack
@onready var _tabs: Array[Node] = %Tabs.get_children()
@onready var _quill: Node3D = %Quill
@onready var _open_sound: AudioStreamPlayer = %OpenSound
@onready var _close_sound: AudioStreamPlayer = %CloseSound
@onready var _turn_sound: AudioStreamPlayer = %TurnSound
@onready var _quill_sound: AudioStreamPlayer = %QuillSound


func _ready() -> void:
	_views.assign([%View1, %View2, %View3, %View4])
	for number: int in GrimoireChapter.count():
		_chapters.append(GrimoireChapter.new(number))
	_leaf.hide()
	_quill.hide()
	hide()
	# Shines only on what is before the player's own eyes.
	(%ReadingLight as Light3D).visible = not is_puppet
	if is_puppet:
		_name_tabs()
	set_process_input(not is_puppet)
	set_process_unhandled_input(not is_puppet)


func _process(delta: float) -> void:
	_quill_time = maxf(_quill_time - delta, 0.0)
	var writing: bool = _quill_time > 0.0
	if writing != _quill_sound.playing:
		_quill_sound.playing = writing
	if is_puppet:
		if visible:
			_pose()
		return
	if state == State.READING and player.adrift:
		close()
	if state != State.CLOSED:
		_pose()
		_move_tabs(delta)
		_move_quill(delta)


## Runs before the player and the pause menu see the event.
func _input(event: InputEvent) -> void:
	if state != State.READING and state != State.OPENING:
		return
	var motion: InputEventMouseMotion = event as InputEventMouseMotion
	if motion:
		_point(_pointer + motion.relative * Vector2(1.0, -1.0) * _meters_per_pixel())
	elif event.is_action_pressed("shape_previous") or event.is_action_pressed("move_right"):
		_go_to(_target + 1)
	elif event.is_action_pressed("shape_next") or event.is_action_pressed("move_left"):
		_go_to(_target - 1)
	elif event.is_action_pressed("move_back"):
		_choose_next(1)
	elif event.is_action_pressed("move_forward"):
		_choose_next(-1)
	elif event.is_action_pressed("use_item"):
		_press()
	elif (event.is_action_pressed("grimoire") or event.is_action_pressed("put_away")
			or event.is_action_pressed("pause") or event.is_action_pressed("interact")):
		close()
	else:
		return
	get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("grimoire"):
		open()


func is_open() -> bool:
	return state != State.CLOSED


## Only for another wizard's: shows it opening or closing.
func show_open(value: bool) -> void:
	state = State.READING if value else State.CLOSED
	if _motion:
		_motion.kill()
	if value:
		show()
	_move(1.0 if value else 0.0, OPEN_SECONDS if value else CLOSE_SECONDS)
	if not value:
		_motion.tween_callback(hide)


func open() -> void:
	if state != State.CLOSED or _turning or not player.can_read():
		return
	state = State.OPENING
	Events.reading_changed.emit(true)
	Events.happened.emit(&"read")
	Events.hinted.emit(HINT)
	_open_at_news()
	_target = _spread
	_pointer = Vector2(-PAGE.x * 0.25, 0.0)
	_tip = _pointer
	_show_pair(0, _spread)
	_left.set_shader_parameter("back_ink", _views[0].get_texture())
	_right.set_shader_parameter("front_ink", _views[1].get_texture())
	_show_thickness()
	_name_tabs()
	_pose()
	show()
	_open_sound.play()
	_move(1.0, OPEN_SECONDS)
	await _motion.finished
	state = State.READING
	_quill.show()
	_point(_pointer)
	if _target != _spread:
		_turn()
	else:
		_write_news()


func close() -> void:
	# Opening always finishes first, so the two never overlap.
	if state != State.READING:
		return
	state = State.CLOSING
	_quill_time = 0.0
	_quill.hide()
	_close_sound.play()
	Events.reading_changed.emit(false)
	_move(0.0, CLOSE_SECONDS)
	await _motion.finished
	state = State.CLOSED
	hide()
	for view: PageView in _views:
		view.stop_writing()
		view.render_target_update_mode = SubViewport.UPDATE_DISABLED


func _move(to: float, seconds: float) -> void:
	_motion = create_tween()
	_motion.tween_property(self, "_openness", to, seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


## Rises closed, then swings open. A little drift makes it feel held.
func _pose() -> void:
	var time: float = Time.get_ticks_msec() * 0.001
	var opened: float = smoothstep(0.35, 1.0, _openness)
	var place: Vector3 = _rest if is_puppet else _reading_place()
	_book.rotation.z = sin(time * 0.7) * 0.002
	_book.position.x = lerpf(-PAGE.x * 0.5, place.x, opened)
	_book.position.y = place.y - DROP * (1.0 - smoothstep(0.0, 0.6, _openness)) + sin(time * 1.1) * 0.0005
	_book.position.z = place.z
	var hinge: float = PI * (1.0 - opened)
	_left_half.rotation.y = hinge
	_spine.rotation.y = hinge * 0.5
	var bulge: float = BULGE * smoothstep(0.7, 1.0, _openness)
	_left.set_shader_parameter("bulge", bulge)
	_right.set_shader_parameter("bulge", bulge)


## As near as the view allows, whatever its width and shape.
func _reading_place() -> Vector3:
	var camera: Camera3D = player.get_viewport_camera()
	var window: Vector2 = camera.get_viewport().get_visible_rect().size
	var across: float = 2.0 * tan(deg_to_rad(camera.fov) * 0.5)
	var distance: float = maxf(OUTSIDE.size.y / (across * FILLS.y),
			OUTSIDE.size.x / (across * window.x / window.y * FILLS.x))
	return Vector3(-OUTSIDE.get_center().x, RAISED, -distance)


## How far the quill goes for a pixel of the mouse, so that it moves like a pointer on the screen.
func _meters_per_pixel() -> float:
	var camera: Camera3D = player.get_viewport_camera()
	return -_book.position.z * 2.0 * tan(deg_to_rad(camera.fov) * 0.5) / camera.get_viewport().get_visible_rect().size.y


## Opens at the newest picture nobody has looked at, or where the player left off.
func _open_at_news() -> void:
	for picture: CodexEntry in Codex.latest(Codex.entries.size()):
		if Codex.is_new(picture):
			_spread = GrimoireChapter.number_of(picture)
			_chosen[_spread] = picture
			return


func _go_to(number: int) -> void:
	_target = clampi(number, 0, _chapters.size() - 1)
	if state == State.READING and not _turning and _target != _spread:
		_turn()


## The one looked at last, or else the first there is something to say about.
func _chosen_in(number: int) -> CodexEntry:
	var pictures: Array[CodexEntry] = _chapters[number].pictures()
	if _chosen.get(number) in pictures:
		return _chosen[number]
	var found: Array[CodexEntry] = pictures.filter(Codex.is_found)
	if found:
		return found[0]
	return pictures[0] if pictures else null


func _choose(entry: CodexEntry) -> void:
	if state != State.READING or _turning or entry == _chosen_in(_spread):
		return
	_chosen[_spread] = entry
	_views[0].choose(entry)
	_quill_time = 0.0
	_turn_sound.pitch_scale = randf_range(1.5, 1.7)
	_turn_sound.play()
	var view: PageView = _views[1]
	await view.change_to(entry)
	if state == State.READING and not _turning and _chosen_in(_spread) == entry:
		_write_news()


func _choose_next(step: int) -> void:
	var pictures: Array[CodexEntry] = _chapters[_spread].pictures()
	if pictures:
		_choose(pictures[clampi(pictures.find(_chosen_in(_spread)) + step, 0, pictures.size() - 1)])


## Swings one leaf over, with the old page on one side and the new one on the other.
func _turn() -> void:
	_turning = true
	_quill_time = 0.0
	_views[0].stop_writing()
	_views[1].stop_writing()
	var next: int = _target
	var forward: bool = next > _spread
	_show_pair(2, next)
	# The new pages need a frame to lay out their text and another to be drawn.
	await get_tree().process_frame
	await get_tree().process_frame

	var new_left: ViewportTexture = _views[2].get_texture()
	var new_right: ViewportTexture = _views[3].get_texture()
	_leaf_material.set_shader_parameter("front_ink", _views[1].get_texture() if forward else new_right)
	_leaf_material.set_shader_parameter("back_ink", new_left if forward else _views[0].get_texture())
	_leaf_material.set_shader_parameter("curl", CURL if forward else -CURL)
	var from: float = 0.0 if forward else 1.0
	_set_turn(from)
	_leaf.show()
	if forward:
		_right.set_shader_parameter("front_ink", new_right)
	else:
		_left.set_shader_parameter("back_ink", new_left)
	_turn_sound.pitch_scale = randf_range(0.92, 1.12)
	_turn_sound.play()
	var tween: Tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_method(_set_turn, from, 1.0 - from, TURN_SECONDS)
	await tween.finished

	_left.set_shader_parameter("back_ink", new_left)
	_right.set_shader_parameter("front_ink", new_right)
	_leaf.hide()
	_views.assign([_views[2], _views[3], _views[0], _views[1]])
	_views[2].render_target_update_mode = SubViewport.UPDATE_DISABLED
	_views[3].render_target_update_mode = SubViewport.UPDATE_DISABLED
	_spread = next
	_show_thickness()
	_turning = false
	if state != State.READING:
		return
	_point(_pointer)
	if _target != _spread:
		_turn()
	else:
		_write_news()


## Writes whatever is new about the chosen picture. After that it is not new any more.
func _write_news() -> void:
	_quill_time = _views[1].write()
	_views[0].choose(_chosen_in(_spread))
	_name_tabs()


func _show_pair(first_view: int, number: int) -> void:
	var chosen: CodexEntry = _chosen_in(number)
	_views[first_view].show_chapter(_chapters[number], chosen)
	_views[first_view + 1].show_entry(chosen)
	for side: int in 2:
		_views[first_view + side].render_target_update_mode = SubViewport.UPDATE_ALWAYS


## The page blocks grow and shrink as the reader moves through the book.
func _show_thickness() -> void:
	var read: float = float(_spread) / (_chapters.size() - 1)
	_left_stack.scale.z = lerpf(0.35, 1.0, read)
	_right_stack.scale.z = lerpf(1.0, 0.35, read)


func _set_turn(amount: float) -> void:
	_leaf_material.set_shader_parameter("turn", amount)


func _name_tabs() -> void:
	for number: int in _tabs.size():
		var label: Label3D = _tabs[number].get_node("Name") as Label3D
		label.text = _chapters[number].title()
		label.modulate = TAB_NEWS if _chapters[number].has_news() else TAB_INK


func _move_tabs(delta: float) -> void:
	for number: int in _tabs.size():
		var out: float = TAB_OUT if number == _target else TAB_POINTED if number == _pointed_tab else 0.0
		var tab: Node3D = _tabs[number] as Node3D
		tab.position.x = lerpf(tab.position.x, PAGE.x + out, 1.0 - exp(-14.0 * delta))


## The quill cannot leave the book.
func _point(to: Vector2) -> void:
	_pointer = to.clamp(OUTSIDE.position, OUTSIDE.end)
	_pointed_tab = _tab_at(_pointer)
	var pointed: PagePicture = _picture_at(_pointer)
	for cell: PagePicture in _views[0].cells:
		cell.is_pointed_at = cell == pointed


func _press() -> void:
	if state != State.READING:
		return
	if _pointed_tab >= 0:
		_go_to(_pointed_tab)
		return
	var pointed: PagePicture = _picture_at(_pointer)
	if pointed and not _turning:
		_choose(pointed.entry)


func _tab_at(place: Vector2) -> int:
	if place.x > PAGE.x:
		for number: int in _tabs.size():
			if absf(place.y - (_tabs[number] as Node3D).position.y) < TAB_SIZE.y * 0.55:
				return number
	return -1


func _picture_at(place: Vector2) -> PagePicture:
	if place.x > 0.0 or place.x < -PAGE.x:
		return null
	return _views[0].picture_at(Vector2(1.0 + place.x / PAGE.x, 0.5 - place.y / PAGE.y))


## Its tip lies on the paper, exactly where the mouse points, and the feather trails behind.
func _move_quill(delta: float) -> void:
	var before: Vector2 = _tip
	_tip = _tip.lerp(_pointer, 1.0 - exp(-QUILL_RATE * delta))
	var speed: Vector2 = (_tip - before) / maxf(delta, 0.001)
	var depth: float = 0.001
	if absf(_tip.x) < PAGE.x:
		depth += BULGE * sin(PI * pow(absf(_tip.x) / PAGE.x, 0.55))
	_quill.position = Vector3(_tip.x, _tip.y, depth)
	var scratching: float = sin(Time.get_ticks_msec() * 0.03) * 0.03 if _quill_time > 0.0 else 0.0
	var lean: Vector3 = Vector3(clampf(speed.y * QUILL_LEANS * 0.2, -0.25, 0.25), 0.0,
			clampf(speed.x * QUILL_LEANS * 0.2, -0.25, 0.25) + scratching)
	_quill.rotation = _quill.rotation.lerp(lean, 1.0 - exp(-12.0 * delta))

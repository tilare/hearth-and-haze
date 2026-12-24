class_name Grimoire
extends Node3D
## The Grimoire of Idle Wisdom, a real book held up in front of the camera.
## G opens and closes it, the wheel turns pages, and A and D jump between sections.

enum State { CLOSED, OPENING, READING, CLOSING }

const OPEN_SECONDS: float = 0.85
const CLOSE_SECONDS: float = 0.6
const TURN_SECONDS: float = 0.5
const SECTION_TURN_SECONDS: float = 0.7
const CURL: float = 1.1
const BULGE: float = 0.012
## How far below its reading position the book starts.
const DROP: float = 0.36
const HALF_PAGE: float = 0.09
const HINT: String = "[Wheel]  Turn the page        [{move_left}] [{move_right}]  Next section        [{put_away}]  Close"

@export var player: Player

## In another wizard's hands: it opens and closes with theirs, and its pages stay out of reach.
var is_puppet: bool = false
var state: State = State.CLOSED

var _pages: Array[GrimoirePage] = []
## Which pair of pages is open, and which pair to turn to.
var _spread: int = 0
var _target: int = 0
var _turning: bool = false
## From 0 (closed and out of view) to 1.
var _openness: float = 0.0
## Seconds of writing left, for the sound of the quill.
var _quill_time: float = 0.0
var _motion: Tween
## Left and right page on show, then the pair that prepares the next spread.
var _views: Array[PageView] = []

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
@onready var _open_sound: AudioStreamPlayer = %OpenSound
@onready var _close_sound: AudioStreamPlayer = %CloseSound
@onready var _turn_sound: AudioStreamPlayer = %TurnSound
@onready var _quill_sound: AudioStreamPlayer = %QuillSound


func _ready() -> void:
	_views.assign([%View1, %View2, %View3, %View4])
	_leaf.hide()
	hide()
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


## Runs before the player and the pause menu see the event.
func _input(event: InputEvent) -> void:
	if state != State.READING and state != State.OPENING:
		return
	if event.is_action_pressed("shape_previous") or event.is_action_pressed("use_item"):
		_go_to(_target + 1, TURN_SECONDS)
	elif event.is_action_pressed("shape_next"):
		_go_to(_target - 1, TURN_SECONDS)
	elif event.is_action_pressed("move_right"):
		_go_to(_section_spread(1), SECTION_TURN_SECONDS)
	elif event.is_action_pressed("move_left"):
		_go_to(_section_spread(-1), SECTION_TURN_SECONDS)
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
	_pages = GrimoirePage.build_all()
	_spread = _first_spread()
	_target = _spread
	_show_pair(0, _spread)
	_left.set_shader_parameter("back_ink", _views[0].get_texture())
	_right.set_shader_parameter("front_ink", _views[1].get_texture())
	_show_thickness()
	_pose()
	show()
	_open_sound.play()
	_move(1.0, OPEN_SECONDS)
	await _motion.finished
	state = State.READING
	if _target != _spread:
		_turn(TURN_SECONDS)
	else:
		_write_news()


func close() -> void:
	# Opening always finishes first, so the two never overlap.
	if state != State.READING:
		return
	state = State.CLOSING
	_quill_time = 0.0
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
	_book.rotation.z = sin(time * 0.7) * 0.004
	_book.position.x = _rest.x - HALF_PAGE * (1.0 - opened)
	_book.position.y = _rest.y - DROP * (1.0 - smoothstep(0.0, 0.6, _openness)) + sin(time * 1.1) * 0.0008
	var hinge: float = PI * (1.0 - opened)
	_left_half.rotation.y = hinge
	_spine.rotation.y = hinge * 0.5
	var bulge: float = BULGE * smoothstep(0.7, 1.0, _openness)
	_left.set_shader_parameter("bulge", bulge)
	_right.set_shader_parameter("bulge", bulge)


## Opens at the first thing the player has not read, or where they left off.
func _first_spread() -> int:
	var unread: Array[CodexEntry] = Codex.unread()
	if not unread.is_empty():
		for index: int in _pages.size():
			if _pages[index].entries.has(unread[0]):
				return floori(index / 2.0)
	return _spread


## Start of the next (1) or previous (-1) section, seen from the current target.
func _section_spread(step: int) -> int:
	var spread: int = _target + step
	while spread > 0 and spread < _spread_count():
		if _pages[spread * 2].kind == GrimoirePage.Kind.SECTION:
			return spread
		spread += step
	return 0 if step < 0 else _target


func _spread_count() -> int:
	return floori(_pages.size() / 2.0)


func _go_to(spread: int, seconds: float) -> void:
	_target = clampi(spread, 0, _spread_count() - 1)
	if state == State.READING and not _turning and _target != _spread:
		_turn(seconds)


## Swings one leaf over, with the old page on one side and the new one on the other.
func _turn(seconds: float) -> void:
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
	tween.tween_method(_set_turn, from, 1.0 - from, seconds)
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
	if _target != _spread:
		_turn(TURN_SECONDS)
	else:
		_write_news()


## Writes whatever is new on the open pages, left one first.
func _write_news() -> void:
	var left_seconds: float = _views[0].write(0.0)
	_quill_time = left_seconds + _views[1].write(left_seconds)


func _show_pair(first_view: int, spread: int) -> void:
	for side: int in 2:
		var view: PageView = _views[first_view + side]
		view.show_page(_pages[spread * 2 + side], spread * 2 + side)
		view.render_target_update_mode = SubViewport.UPDATE_ALWAYS


## The page blocks grow and shrink as the reader moves through the book.
func _show_thickness() -> void:
	var read: float = float(_spread) / maxi(_spread_count() - 1, 1)
	_left_stack.scale.z = lerpf(0.35, 1.0, read)
	_right_stack.scale.z = lerpf(1.0, 0.35, read)


func _set_turn(amount: float) -> void:
	_leaf_material.set_shader_parameter("turn", amount)

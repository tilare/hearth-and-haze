class_name SelfTurningBook
extends Node3D
## A book that is still being written, by itself, about whoever lives here. It turns its own
## pages, and when somebody leans in it writes: what they did, what they are doing, and now
## and then what is about to happen. In that case it rustles loudly enough to be noticed.

const IDLE_SECONDS: Vector2 = Vector2(9.0, 20.0)
const TURN_SECONDS: float = 0.95
## Pages that go by in a hurry.
const HURRY_SECONDS: float = 0.6
const HURRY_GAP: float = 0.14
const HURRY_SHEETS: int = 3
const LOOK_SECONDS: float = 0.5
## It waits this long after the last word, then turns on without asking.
const PATIENCE: float = 24.0
## How long it holds open a page that somebody should come and read.
const NEWS_SECONDS: float = 45.0
const FORETELL_SECONDS: float = 0.5
const SECRETIVE: float = 0.22
const HIDDEN_SECONDS: float = 1.9
const REFUSALS: Array[String] = [
	"Not yet.", "Do you mind?", "I can feel you\nreading.", "It is only\na draft.", "Look at\nthe cat.",
]
const PAGE_KEY: String = "book_page"
const FIRST_PAGE: int = 211
## Lines one can leaf back to.
const MOST_HISTORY: int = 12

var _page: int = FIRST_PAGE
var _history: Array[ChronicleLine] = []
## Where in the history it is open.
var _at: int = 0
var _busy: bool = false
## A foretelling nobody has read yet.
var _is_news: bool = false
var _foretell_in: float = FORETELL_SECONDS
var _patience: float = 0.0
var _read_here: int = 0

@onready var _lean: LeanIn = $LeanIn
@onready var _chronicler: Chronicler = $Chronicler
## The spread that is open, and the one that is prepared for the next turn.
@onready var _open: ChronicleSpread = %SpreadA
@onready var _other: ChronicleSpread = %SpreadB
@onready var _left: ShaderMaterial = _paper(%Left)
@onready var _right: ShaderMaterial = _paper(%Right)
@onready var _sheets: Array[Node] = %Sheets.get_children()
@onready var _timer: Timer = %Timer
@onready var _flip_sound: AudioStreamPlayer3D = %FlipSound
@onready var _quill_sound: AudioStreamPlayer3D = %QuillSound


func _ready() -> void:
	_page = maxi(int(Progress.recall(PAGE_KEY, FIRST_PAGE)), FIRST_PAGE)
	Progress.saving.connect(func() -> void: Progress.remember(PAGE_KEY, _page))
	for sheet: Node3D in _sheets:
		sheet.hide()
	_left.set_shader_parameter("turn", 1.0)
	_history = [_chronicler.murmur()]
	_open.show_line(_history[0], _page, true)
	_lay(_left, _open)
	_lay(_right, _open)
	_lean.entered.connect(_on_entered)
	_lean.left.connect(_on_left)
	_lean.confirmed.connect(leaf.bind(1))
	_lean.wheel_turned.connect(leaf)
	_lean.side_pressed.connect(leaf)
	_timer.timeout.connect(_idle)
	($Bump as Bump).bumped.connect(func(_push: Vector3, _strength: float) -> void: _idle())
	_timer.start(IDLE_SECONDS.x)


func _process(delta: float) -> void:
	var is_scratching: bool = _open.is_writing() and not _busy
	if is_scratching != _quill_sound.playing:
		_quill_sound.playing = is_scratching
	_foretell_in -= delta
	if _foretell_in <= 0.0 and not _busy:
		_foretell_in = FORETELL_SECONDS
		_look_ahead()
	if _lean.active and not _busy and not _open.is_writing():
		_patience -= delta
		if _patience <= 0.0:
			_write_on()


## On to the next page, or back to one before. While it writes, it hurries up instead.
func leaf(step: int) -> void:
	if _busy:
		return
	if _open.is_writing():
		_open.finish()
	elif step > 0 and _at == _history.size() - 1:
		_write_on()
	elif _at + step >= 0:
		_at += step
		_patience = PATIENCE
		_turn(_history[_at], step)


func _on_entered() -> void:
	_timer.stop()
	_read_here = 0
	_patience = LOOK_SECONDS
	if _is_news:
		# It is open at the right place already.
		_is_news = false
		_patience = PATIENCE
		Events.happened.emit(&"foretold")


func _on_left() -> void:
	if _open.is_writing():
		_open.finish()
	_timer.start(randf_range(IDLE_SECONDS.x, IDLE_SECONDS.y))


func _write_on() -> void:
	_patience = PATIENCE
	_add(_chronicler.next_line())
	await _turn(_history[_at], 1, 1, true)
	_read_here += 1
	if _lean.active and _read_here > 2 and randf() < SECRETIVE:
		await get_tree().create_timer(1.1).timeout
		await cover()


## Leafing about, with nobody reading.
func _idle() -> void:
	if not _lean.active:
		if not _busy:
			_is_news = false
			_add(_chronicler.murmur())
			_turn(_history[_at], 1)
		_timer.start(randf_range(IDLE_SECONDS.x, IDLE_SECONDS.y))


func _look_ahead() -> void:
	var line: ChronicleLine = _chronicler.foretell()
	if not line:
		return
	_add(line)
	_is_news = not _lean.active
	_patience = PATIENCE
	if not _lean.active:
		_timer.start(NEWS_SECONDS)
	elif _open.is_writing():
		_open.finish()
	await _turn(line, 1, HURRY_SHEETS, true)
	if _lean.active:
		_is_news = false
		Events.happened.emit(&"foretold")


func _add(line: ChronicleLine) -> void:
	_history.append(line)
	if _history.size() > MOST_HISTORY:
		_history.pop_front()
	_at = _history.size() - 1


## Turns to a line, by one sheet or by several in a hurry.
func _turn(line: ChronicleLine, step: int, sheets: int = 1, writes: bool = false) -> void:
	_busy = true
	_page += 2 * sheets * step
	_other.show_line(line, _page, not writes)
	var is_forward: bool = step > 0
	var seconds: float = HURRY_SECONDS if sheets > 1 else TURN_SECONDS
	for index: int in sheets:
		var paper: ShaderMaterial = _paper(_sheets[index])
		paper.set_shader_parameter("front", (_open if is_forward else _other).get_texture())
		paper.set_shader_parameter("back", (_other if is_forward else _open).get_texture())
		paper.set_shader_parameter("front_scrawled", index > 0)
		paper.set_shader_parameter("back_scrawled", index < sheets - 1)
	# What lies below the sheet comes to light at once.
	_lay(_right if is_forward else _left, _other)
	for index: int in sheets:
		if index > 0:
			await get_tree().create_timer(HURRY_GAP).timeout
		_move_sheet(index, is_forward, seconds, sheets)
	await get_tree().create_timer(seconds).timeout
	_lay(_left if is_forward else _right, _other)
	for sheet: Node3D in _sheets:
		sheet.hide()
	var before: ChronicleSpread = _open
	_open = _other
	_other = before
	_busy = false
	if writes:
		_open.write()


## Puts the last page over what it is writing, for a moment.
func cover() -> void:
	if _busy or not _open.is_writing():
		return
	_busy = true
	_open.hold(true)
	_other.show_refusal(REFUSALS.pick_random())
	var paper: ShaderMaterial = _paper(_sheets[0])
	paper.set_shader_parameter("front", _other.get_texture())
	paper.set_shader_parameter("back", _open.get_texture())
	paper.set_shader_parameter("front_scrawled", false)
	paper.set_shader_parameter("back_scrawled", false)
	_move_sheet(0, false, HURRY_SECONDS, 1)
	await get_tree().create_timer(HURRY_SECONDS + HIDDEN_SECONDS).timeout
	_move_sheet(0, true, TURN_SECONDS, 1)
	await get_tree().create_timer(TURN_SECONDS).timeout
	(_sheets[0] as Node3D).hide()
	_open.hold(false)
	_busy = false


func _move_sheet(index: int, is_forward: bool, seconds: float, sheets: int) -> void:
	var paper: ShaderMaterial = _paper(_sheets[index])
	(_sheets[index] as Node3D).show()
	var from: float = 0.0 if is_forward else 1.0
	# The first to leave is on top on the right, and at the bottom on the left.
	var low: float = 0.0008 + 0.0008 * index
	var high: float = 0.0008 + 0.0008 * (sheets - 1 - index)
	paper.set_shader_parameter("turn", from)
	paper.set_shader_parameter("lift", high if is_forward else low)
	var tween: Tween = create_tween().set_parallel()
	tween.tween_property(paper, "shader_parameter/turn", 1.0 - from, seconds).set_trans(Tween.TRANS_SINE)
	tween.tween_property(paper, "shader_parameter/lift", low if is_forward else high, seconds)
	_flip_sound.pitch_scale = randf_range(0.92, 1.1) * (1.25 if sheets > 1 else 1.0)
	_flip_sound.play()


func _lay(paper: ShaderMaterial, spread: ChronicleSpread) -> void:
	paper.set_shader_parameter("front", spread.get_texture())
	paper.set_shader_parameter("back", spread.get_texture())


func _paper(sheet: Node) -> ShaderMaterial:
	return (sheet as MeshInstance3D).material_override as ShaderMaterial

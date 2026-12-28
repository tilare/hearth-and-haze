class_name TrinketShelf
extends Node3D
## Shows off what the raven brought, and keeps its letters in a rack.

const GROUP: StringName = &"trinket_shelf"
const BUTTONS_KEY: String = "raven_buttons"
const FLIGHT_SECONDS: float = 3.6
## Trinkets drift in through the arch rather than through the wall.
const ARCH: Vector3 = Vector3(0.0, 1.9, -5.4)
const EMPTY_TEXT: String = "Mostly empty. The raven has noticed, and is taking requests."
const TURN_SPEED: float = 0.9
const CHOSEN_LIFT: float = 0.03

var _shown: Array[TrinketData] = []
var _models: Dictionary[StringName, Node3D] = {}
var _index: int = 0
var _buttons: int = 0

@onready var _lean: LeanIn = $LeanIn
@onready var _slots: Node3D = %Slots
@onready var _button_pile: Node3D = %Buttons
@onready var _highlight: OmniLight3D = %Highlight
@onready var _sound: AudioStreamPlayer3D = %TrinketSound
@onready var _letter_home: ItemHome = %LetterHome
@onready var _letter: Letter = _letter_home.item as Letter
@onready var _rack: Interactable = $Rack
@onready var _envelopes: Node3D = %Envelopes


func _ready() -> void:
	add_to_group(GROUP)
	Party.room.share(self, {&"fill": [], &"empty": []}, [&"fill", &"empty"])
	_buttons = int(Progress.recall(BUTTONS_KEY, 0))
	Progress.saving.connect(func() -> void: Progress.remember(BUTTONS_KEY, _buttons))
	for trinket: TrinketData in RavenPost.trinkets():
		if Progress.has(trinket.progress_id()):
			_place(trinket)
	_show_buttons()
	_refresh_letters()
	_highlight.hide()
	_rack.interacted.connect(_letter_home.request)
	_letter_home.taken.connect(_on_letter_away)
	_letter_home.returned.connect(_refresh_letters)
	_lean.entered.connect(_describe)
	_lean.left.connect(_highlight.hide)
	_lean.wheel_turned.connect(_step)
	_lean.side_pressed.connect(_step)
	Events.letter_taken.connect(_on_letter_taken)
	Events.trinket_taken.connect(_on_trinket_taken)


## For the debug menu: everything the raven could ever bring.
func fill() -> void:
	Party.room.ask(self, &"fill")


## For the debug menu: the raven begins again.
func empty() -> void:
	Party.room.ask(self, &"empty")


func perform(action: StringName, _args: Array, mine: bool) -> void:
	if action == &"fill":
		_fill(mine)
	else:
		_empty()
	if _lean.active:
		_describe()
	if not _letter_home.is_away():
		_refresh_letters()


func _fill(mine: bool) -> void:
	for letter: LetterData in RavenPost.letters():
		Progress.discover(letter.progress_id())
	for trinket: TrinketData in RavenPost.trinkets():
		Progress.discover(trinket.progress_id())
		if not _models.has(trinket.id):
			_place(trinket)
	if mine:
		for moment: StringName in [&"letter", &"trinket", &"shelf_full"]:
			Events.happened.emit(moment)


func _empty() -> void:
	Progress.forget_all("letter/")
	Progress.forget_all("trinket/")
	for model: Node3D in _models.values():
		model.queue_free()
	_models.clear()
	_shown.clear()
	_index = 0


## Lifts and turns the trinket being looked at.
func _process(delta: float) -> void:
	for index: int in _shown.size():
		var model: Node3D = _models[_shown[index].id]
		if model.top_level:
			continue
		var chosen: bool = _lean.active and index == _index
		model.position.y = lerpf(model.position.y, CHOSEN_LIFT if chosen else 0.0, 1.0 - exp(-8.0 * delta))
		if chosen:
			model.rotation.y += delta * TURN_SPEED
			_highlight.global_position = to_global(to_local(model.global_position) + Vector3(0.0, 0.16, 0.16))


func _step(step: int) -> void:
	if not _shown.is_empty():
		_index = posmod(_index + step, _shown.size())
		_describe()


func _describe() -> void:
	_highlight.visible = not _shown.is_empty()
	if _shown.is_empty():
		Events.lean_described.emit(EMPTY_TEXT)
		return
	var trinket: TrinketData = _shown[_index]
	Events.lean_described.emit("[b]%s[/b]\n%s" % [trinket.title, trinket.text])


func _place(trinket: TrinketData) -> void:
	var slot: Node = _slots.get_child(_shown.size() % _slots.get_child_count())
	var model: Node3D = trinket.scene.instantiate() as Node3D
	slot.add_child(model)
	_models[trinket.id] = model
	_shown.append(trinket)
	# The shelf is read from left to right, whatever the order of arrival.
	_shown.sort_custom(func(a: TrinketData, b: TrinketData) -> bool: return _reading_order(a) < _reading_order(b))


func _reading_order(trinket: TrinketData) -> float:
	var place: Vector3 = (_models[trinket.id].get_parent() as Node3D).position
	return place.x - place.y * 10.0


func _on_trinket_taken(trinket: TrinketData, from: Vector3) -> void:
	_sound.play()
	Events.remarked.emit("%s.\n%s" % [trinket.title, trinket.text])
	Events.happened.emit(&"trinket")
	if trinket == RavenPost.BUTTON:
		_buttons += 1
		_show_buttons()
		return
	Progress.discover(trinket.progress_id())
	if _models.has(trinket.id):
		# It was still on the raven's tray when the menu behind F1 filled the shelf.
		return
	_place(trinket)
	_index = _shown.find(trinket)
	_drift_in(_models[trinket.id], from)
	if _shown.size() == _slots.get_child_count():
		Events.happened.emit(&"shelf_full")


func _drift_in(model: Node3D, from: Vector3) -> void:
	var path: Curve3D = Curve3D.new()
	path.add_point(from)
	path.add_point(ARCH, Vector3(-0.4, 0.0, -1.2), Vector3(-0.4, 0.2, 1.4))
	path.add_point((model.get_parent() as Node3D).global_position, global_basis.z * 1.2 + Vector3.UP * 0.3)
	model.top_level = true
	var drift: Tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	drift.tween_method(func(along: float) -> void:
		model.global_position = path.sample_baked(along * path.get_baked_length(), true)
		model.rotation.y = along * TAU * 2.0, 0.0, 1.0, FLIGHT_SECONDS)
	drift.tween_callback(func() -> void:
		model.top_level = false
		model.transform = Transform3D.IDENTITY)


func _show_buttons() -> void:
	for index: int in _button_pile.get_child_count():
		(_button_pile.get_child(index) as Node3D).visible = index < _buttons


## A new letter goes straight to the player's hand; later it lives in the rack.
func _on_letter_taken(letter: LetterData, from: Vector3) -> void:
	Progress.discover(letter.progress_id())
	if Party.shown.is_echo:
		# Somebody else reads it first.
		if not _letter_home.is_away():
			_refresh_letters()
		return
	_letter.refresh()
	_letter.show_letter(letter)
	Events.happened.emit(&"letter")
	if not _letter_home.is_away():
		_letter.global_position = from
		_letter_home.request()


func _on_letter_away() -> void:
	_letter.show()
	_rack.enabled = false


func _refresh_letters() -> void:
	_letter.refresh()
	# The loose sheet is folded away among the envelopes.
	_letter.hide()
	_rack.enabled = _letter.count() > 0
	for index: int in _envelopes.get_child_count():
		(_envelopes.get_child(index) as Node3D).visible = index < _letter.count()
	if _letter.count() > 0:
		_letter.show_letter(_letter.newest())

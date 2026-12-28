class_name Aquarium
extends Node3D
## A globe of water for whatever fish the valley gives up. Lean in to get to know them,
## and click to tap the glass, which they do not care for.

const GROUP: StringName = &"aquarium"
const FLIGHT_SECONDS: float = 3.6
const ARCH: Vector3 = Vector3(0.0, 1.9, -5.6)
const GATHER_SECONDS: float = 3.5
const SLOSH_SECONDS: float = 4.0
const MOST_SLOSH: float = 0.22
const EMPTY_TEXT: String = "Water, weed and a small drowned tower, all of it available.\nThe valley is down there. So is the rest of the furniture."
const COUNT_WORDS: Array[String] = ["", "", "There are two of them.", "There are three of them.", "There are four of them.", "There are five of them."]

## In order of arrival.
var fish: Array[Fish] = []

var _kinds: Array[CatchData] = []
var _index: int = 0
var _gather_left: float = 0.0
var _slosh: float = 0.0

@onready var _lean: LeanIn = $LeanIn
@onready var _water: Node3D = %Water
@onready var _glass: ShaderMaterial = (%Glass as MeshInstance3D).material_override
@onready var _top: ShaderMaterial = (%Top as MeshInstance3D).material_override
@onready var _surface: Node3D = %Surface
@onready var _bubble: Node3D = %Bubble
@onready var _light: OmniLight3D = %WaterLight
@onready var _splash: AudioStreamPlayer3D = %SplashSound
@onready var _tap: AudioStreamPlayer3D = %TapSound
@onready var _slosh_sound: AudioStreamPlayer3D = %SloshSound


func _ready() -> void:
	_bubble.hide()
	add_to_group(GROUP)
	Party.room.share(self, {&"tap": [TYPE_VECTOR3], &"fill": [], &"empty": []}, [&"fill", &"empty"])
	for data: CatchData in CatchLibrary.of_kind(CatchData.Kind.FISH):
		for index: int in Progress.count(data.count_key()):
			_add(data, Vector3(0.1 * index, 0.0, 0.18))
	Codex.set_state(&"fish", not fish.is_empty())
	Events.catch_landed.connect(_on_catch_landed)
	Events.note_played.connect(func(_string: int, _from: Vector3) -> void: _gather_left = GATHER_SECONDS)
	($Bump as Bump).bumped.connect(_on_bumped)
	_lean.entered.connect(_describe)
	_lean.wheel_turned.connect(_step)
	_lean.side_pressed.connect(_step)
	_lean.confirmed.connect(_on_tapped)


func _process(delta: float) -> void:
	_gather_left -= delta
	_slosh = maxf(_slosh - _slosh * delta * 3.0 / SLOSH_SECONDS - delta * 0.004, 0.0)
	for water: ShaderMaterial in [_glass, _top]:
		water.set_shader_parameter("slosh", _slosh)
	var seconds: float = Time.get_ticks_msec() / 1000.0
	_surface.rotation = Vector3(0.0, 0.0, sin(seconds * 7.0) * _slosh * 0.8)
	_light.light_energy = 0.80 + 0.05 * sin(seconds * 1.1) + 0.04 * sin(seconds * 1.9)
	_call_fish()


## The one being looked at comes to the glass. The lute brings all of them.
func _call_fish() -> void:
	var eyes: Vector3 = get_viewport().get_camera_3d().global_position
	var toward: Vector3 = _water.to_local(eyes)
	toward = Vector3(toward.x, 0.0, toward.z).normalized()
	var beside: Vector3 = toward.cross(Vector3.UP)
	var chosen: Fish = _chosen() if _lean.active else null
	for index: int in fish.size():
		if fish[index] == chosen:
			fish[index].called_to = toward * 0.26 + Vector3.UP * 0.02
		elif _gather_left > 0.0 and not chosen:
			fish[index].called_to = toward * 0.2 + beside * 0.09 * sin(index * 2.4) + Vector3.UP * 0.13 * cos(index * 1.7)
		else:
			fish[index].called_to = Vector3.INF


func _chosen() -> Fish:
	for one: Fish in fish:
		if one.data == _kinds[_index]:
			return one
	return null


func _step(step: int) -> void:
	if not _kinds.is_empty():
		_index = posmod(_index + step, _kinds.size())
		_describe()


func _describe() -> void:
	if not _lean.active:
		return
	if _kinds.is_empty():
		Events.lean_described.emit(EMPTY_TEXT)
		return
	var data: CatchData = _kinds[_index]
	var count: int = Progress.count(data.count_key())
	var text: String = "[b]%s[/b]\n%s" % [data.title, data.text]
	if count > 1:
		text += " " + COUNT_WORDS[mini(count, COUNT_WORDS.size() - 1)]
	Events.lean_described.emit(text)


func _on_tapped() -> void:
	Party.room.ask(self, &"tap", [_lean.global_position])


## For the debug menu: as many of every fish as there is room for.
func fill() -> void:
	Party.room.ask(self, &"fill")


## For the debug menu: nobody lives here any more.
func empty() -> void:
	Party.room.ask(self, &"empty")


func perform(action: StringName, args: Array, mine: bool) -> void:
	if action == &"fill":
		_fill(mine)
		return
	if action == &"empty":
		_empty()
		return
	_tap.play()
	for one: Fish in fish:
		one.startle(_water.to_local(args[0]))
	if mine:
		Events.happened.emit(&"glass_tapped")


func _fill(mine: bool) -> void:
	var added: int = 0
	for data: CatchData in CatchLibrary.of_kind(CatchData.Kind.FISH):
		while data.is_wanted():
			Progress.add_to_count(data.count_key())
			_add(data, Vector3(0.12, 0.0, 0.0).rotated(Vector3.UP, added * 2.4))
			added += 1
	if added == 0:
		return
	Codex.set_state(&"fish", true)
	_splash.play()
	_stir(MOST_SLOSH * 0.7, Vector3.RIGHT)
	if mine:
		Events.happened.emit(&"fish_kept")
		Events.happened.emit(&"globe_full")


func _empty() -> void:
	for data: CatchData in CatchLibrary.of_kind(CatchData.Kind.FISH):
		Progress.clear_count(data.count_key())
	for one: Fish in fish:
		one.queue_free()
	fish.clear()
	_kinds.clear()
	_index = 0
	Codex.set_state(&"fish", false)
	_splash.play()
	_stir(MOST_SLOSH * 0.7, Vector3.RIGHT)
	_describe()


func _on_bumped(push: Vector3, strength: float) -> void:
	_stir(MOST_SLOSH * clampf(strength, 0.3, 1.0), push)
	_slosh_sound.play()
	for one: Fish in fish:
		one.startle(_water.global_basis.orthonormalized().inverse() * -push)


func _stir(amount: float, push: Vector3) -> void:
	_slosh = maxf(_slosh, amount)
	var way: Vector3 = _water.global_basis.orthonormalized().inverse() * push
	for water: ShaderMaterial in [_glass, _top]:
		water.set_shader_parameter("slosh_way", Vector2(way.x, way.z).normalized())


func _on_catch_landed(data: CatchData, from: Vector3) -> void:
	if data.kind != CatchData.Kind.FISH:
		return
	# Counted at once, so quitting while it is in the air loses nothing.
	Progress.add_to_count(data.count_key())
	Codex.set_state(&"fish", true)
	_carry(data, from)
	Events.happened.emit(&"fish_kept")
	if CatchLibrary.of_kind(CatchData.Kind.FISH).all(
			func(other: CatchData) -> bool: return Progress.count(other.count_key()) > 0):
		Events.happened.emit(&"globe_full")


## It travels in a drop of water of its own.
func _carry(data: CatchData, from: Vector3) -> void:
	var drop: Node3D = _bubble.duplicate() as Node3D
	add_child(drop)
	drop.top_level = true
	drop.show()
	var passenger: Node3D = data.scene.instantiate() as Node3D
	drop.add_child(passenger)
	var body: Node3D = passenger.get_node("Model") as Node3D
	body.transform = Transform3D.IDENTITY.scaled(Vector3.ONE * 0.6)
	var goal: Vector3 = _water.to_global(Vector3(0.0, 0.32, 0.0))
	var path: Curve3D = Curve3D.new()
	path.add_point(from)
	path.add_point(ARCH, Vector3(0.0, 0.0, -1.2), Vector3(-0.3, 0.1, 1.2))
	path.add_point(goal, Vector3.UP * 1.0)
	var flight: Tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	flight.tween_method(func(along: float) -> void:
		var place: Vector3 = path.sample_baked(along * path.get_baked_length(), true)
		drop.global_position = place
		drop.scale = Vector3(1.0 + 0.06 * sin(along * 40.0), 1.0 - 0.06 * sin(along * 40.0), 1.0)
		drop.rotation.y = along * 5.0, 0.0, 1.0, FLIGHT_SECONDS)
	flight.tween_callback(func() -> void:
		drop.queue_free()
		# Unless the globe was emptied while it was in the air.
		if Progress.count(data.count_key()) == 0:
			return
		_splash.play()
		_stir(MOST_SLOSH * 0.7, Vector3.RIGHT)
		_add(data, Vector3(0.0, 0.2, 0.0)))


func _add(data: CatchData, at: Vector3) -> void:
	var one: Fish = HermitCrab.new() if data.walks else Fish.new()
	_water.add_child(one)
	fish.append(one)
	one.settle(data, at, fish)
	if data not in _kinds:
		_kinds.append(data)
		_index = _kinds.size() - 1
	_describe()

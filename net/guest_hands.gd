class_name GuestHands
extends Node3D
## What another wizard holds. This node is where their eyes are; the thing is a second one of the
## same scene, which the body (Reflection) puts into its hands. It shows whatever its owner's
## does and nothing more: it gives no buzz, makes no remark and waters no plant.

const BOOK: PackedScene = preload("res://grimoire/grimoire.tscn")
const WAND: PackedScene = preload("res://player/wand.tscn")
const ARRIVE_SECONDS: float = 0.55
const LEAVE_SECONDS: float = 0.8
const ARC: float = 0.12
## News that something is handed over may come this much before or after the rest, in milliseconds.
const NEWS_LASTS: int = 1500

var item: HeldItem
var book: Grimoire
var wand: Wand

var _home: ItemHome
## On its way from where it was, from 0 to 1.
var _arrived: float = 1.0
var _from: Transform3D
var _target: Node3D
## Handed over by somebody: where the next thing comes from, and when that was said.
var _expected: Transform3D
var _expected_at: int = -NEWS_LASTS
var _gave_at: int = -NEWS_LASTS


func _ready() -> void:
	top_level = true


## Called every frame before the body moves.
func update(state: WizardState, delta: float) -> void:
	global_transform = Transform3D(Basis.from_euler(Vector3(state.pitch, state.yaw, 0.0)), state.eyes)
	if state.held != _home or _home and not is_instance_valid(item):
		_let_go()
		if state.held:
			_take(state.held)
	if item:
		item.raised = state.raised
		if item is Joint and _just_gave():
			# Only the hand is still there.
			(item as Joint).hand_out()
		else:
			item.imitate(state.amount, state.variety)
		item.global_transform = global_transform * item.pose()
		_arrived = minf(_arrived + delta / ARRIVE_SECONDS, 1.0)
	if state.reading != (book != null and book.is_open()):
		_show_book(state.reading)
	if book:
		book.global_transform = global_transform
	if wand:
		wand.global_transform = global_transform


## Where the thing they hold is, or where it would be.
func place_of_item() -> Transform3D:
	return item.global_transform.orthonormalized() if is_instance_valid(item) else global_transform


## Somebody hands them something, which is here at the moment.
func expect(from: Transform3D) -> void:
	_expected = from.orthonormalized()
	_expected_at = Time.get_ticks_msec()
	if item and _arrived < 1.0:
		_from = _expected


## They hand on what they hold. It does not float home, for it is somebody else's now.
func give() -> void:
	_gave_at = Time.get_ticks_msec()


func _just_gave() -> bool:
	return Time.get_ticks_msec() - _gave_at < NEWS_LASTS


## Where the thing is right now, if it belongs there in the end.
func on_the_way(at: Transform3D) -> Transform3D:
	if _arrived >= 1.0:
		return at
	var weight: float = smoothstep(0.0, 1.0, _arrived)
	var between: Transform3D = _from.interpolate_with(at, weight)
	between.origin.y += sin(weight * PI) * ARC
	return between


func cast(spell: StringName, target: Vector3) -> void:
	if not wand:
		wand = WAND.instantiate() as Wand
		wand.is_puppet = true
		_make_own(wand)
		add_child(wand)
		_hide_arms(wand)
		_target = Node3D.new()
		_target.top_level = true
		add_child(_target)
	_target.global_position = target
	wand.cast(spell, _target, func() -> void: pass)


func _take(home: ItemHome) -> void:
	_home = home
	var path: String = home.item.scene_file_path
	if path.is_empty():
		return
	item = (load(path) as PackedScene).instantiate() as HeldItem
	item.is_puppet = true
	_make_own(item)
	if item is LongPipe:
		_shorten(item)
	add_child(item)
	item.set_held(true)
	_hide_arms(item)
	_from = _expected if Time.get_ticks_msec() - _expected_at < NEWS_LASTS else home.global_transform
	_arrived = 0.0


## It floats home by itself, as everything does here.
func _let_go() -> void:
	var gone: HeldItem = item
	var home: ItemHome = _home
	item = null
	_home = null
	if not is_instance_valid(gone):
		return
	gone.set_held(false)
	if not is_instance_valid(home) or not is_visible_in_tree() or gone is Joint and _just_gave():
		gone.queue_free()
		return
	gone.show()
	var from: Transform3D = gone.global_transform
	var flight: Tween = gone.create_tween()
	flight.tween_method(func(along: float) -> void:
		if not is_instance_valid(home):
			return
		var at: Transform3D = from.interpolate_with(home.global_transform, smoothstep(0.0, 1.0, along))
		at.origin.y += sin(along * PI) * ARC * 2.0
		gone.global_transform = at, 0.0, 1.0, LEAVE_SECONDS)
	flight.tween_callback(gone.queue_free)


func _show_book(open: bool) -> void:
	if not book:
		book = BOOK.instantiate() as Grimoire
		book.is_puppet = true
		_make_own(book)
		add_child(book)
		_hide_arms(book)
	book.show_open(open)


## The arms only tell the body how a thing is gripped.
static func _hide_arms(thing: Node) -> void:
	for node: Node in thing.find_children("*", "Node3D", true, false):
		if node is WizardArm or node is WizardOwnArm:
			(node as Node3D).hide()
			node.set_process(false)


## The stem is shorter than one's own, or no arm could reach the bowl. See HeldTwin.
static func _shorten(pipe: Node) -> void:
	for child: Node in pipe.get_children():
		var part: Node3D = child as Node3D
		if not part or part.name in HeldTwin.HANDS:
			continue
		part.position.z *= Reflection.PIPE_LENGTH
		if part.name.begins_with("Stem"):
			part.scale.z *= Reflection.PIPE_LENGTH


## Scenes share their materials, and two mugs would always be equally full.
static func _make_own(thing: Node) -> void:
	var own: Dictionary[Material, Material] = {}
	for node: Node in [thing] + thing.find_children("*", "GeometryInstance3D", true, false):
		var part: GeometryInstance3D = node as GeometryInstance3D
		if not part:
			continue
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if part.material_override:
			part.material_override = _own_of(part.material_override, own)
		if part is GPUParticles3D:
			var drops: GPUParticles3D = part as GPUParticles3D
			drops.process_material = _own_of(drops.process_material, own)


static func _own_of(shared: Material, own: Dictionary[Material, Material]) -> Material:
	if not shared:
		return null
	if not own.has(shared):
		own[shared] = shared.duplicate() as Material
	return own[shared]

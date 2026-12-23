class_name Wardrobe
extends Node3D
## Everything the wizard could wear, worn by nobody in the meantime. Lean in, choose a
## piece with A and D, go through what there is with the wheel, and click to put it on.
## More arrives by hook, by raven, or because of what the wizard has been through.

const GROUP: StringName = &"wardrobe"
const SAVE_KEY: String = "wearing"
const PIECES: PackedStringArray = ["Robe", "Robe trim", "Hat", "Hat trim", "Pants", "Boots"]
const OPEN_ANGLE: float = 1.62
## With something new inside the doors do not quite shut.
const AJAR_ANGLE: float = 0.20
const DOOR_SECONDS: float = 0.85
const TURN_PER_PIXEL: float = 0.006
const FLIGHT_SECONDS: float = 3.4
const ARCH: Vector3 = Vector3(0.0, 1.9, -5.6)
const LIGHT: float = 1.1
## The clothes wait behind the doors, small enough to clear them, and step out and grow
## once these are far enough open (in radians). They are turned out there, where nothing
## is in the way.
const STEPS_OUT: Vector2 = Vector2(0.75, 1.55)
const WAITING_AT: float = 0.030
const SHOWN_AT: float = 0.205
const WAITING_SCALE: float = 0.40
const SHOWN_SCALE: float = 0.53
## Where the eyes are for each piece: height and distance.
const VIEWS: PackedVector2Array = [
	Vector2(0.71, 1.23), Vector2(0.71, 1.09), Vector2(1.05, 1.20), Vector2(0.97, 1.00), Vector2(0.32, 1.08), Vector2(0.19, 1.00),
]
const VIEW_RATE: float = 6.0
const UNKNOWN: Color = Color("17121f")
const FULL_LINE: String = "There is something new in the wardrobe."

## By slot: what the wizard has on, and what is looked at.
var worn: Array[WizardGarment] = []
var chosen: PackedInt32Array = []
var piece: int = 0

var _open: float = 0.0
var _doors: Tween
var _turned: float = 0.0
var _turn_goal: float = 0.0

@onready var _lean: LeanIn = $LeanIn
@onready var _nobody: WizardBody = %Nobody
@onready var _left_door: Node3D = %LeftDoor
@onready var _right_door: Node3D = %RightDoor
@onready var _light: OmniLight3D = %Light
@onready var _motes: GPUParticles3D = %Motes
@onready var _door_sound: AudioStreamPlayer3D = %DoorSound
@onready var _flip_sound: AudioStreamPlayer3D = %FlipSound
@onready var _wear_sound: AudioStreamPlayer3D = %WearSound


func _ready() -> void:
	add_to_group(GROUP)
	_recall()
	_lean.entered.connect(_on_entered)
	_lean.left.connect(_on_left)
	_lean.wheel_turned.connect(_step)
	_lean.side_pressed.connect(_change_piece)
	_lean.confirmed.connect(_wear)
	_lean.looked.connect(func(motion: Vector2) -> void: _turn_goal += motion.x * TURN_PER_PIXEL)
	Events.catch_landed.connect(_on_catch_landed)
	Events.trinket_taken.connect(_on_trinket_taken)
	Events.codex_entry_found.connect(func(_entry: CodexEntry) -> void: _rest_doors())
	_place_doors(_resting_angle())


func _process(delta: float) -> void:
	if _nobody.visible:
		_turned = lerpf(_turned, _turn_goal, 1.0 - exp(-7.0 * delta))
		_nobody.rotation.y = PI + _turned
	if _lean.active:
		_lean.position = _lean.position.lerp(_view(), 1.0 - exp(-VIEW_RATE * delta))


func _view() -> Vector3:
	return Vector3(0.0, VIEWS[piece].x, VIEWS[piece].y)


## For the debug menu.
func find_all() -> void:
	for garment: WizardGarment in WizardGarment.all():
		if not garment.is_found():
			Progress.discover(garment.found_by)
	Events.remarked.emit(FULL_LINE)
	_rest_doors()


func looked_at() -> WizardGarment:
	return WizardGarment.of_slot(piece)[chosen[piece]]


func _recall() -> void:
	var kept: Dictionary = Progress.recall(SAVE_KEY, {})
	for slot: int in PIECES.size():
		var choices: Array[WizardGarment] = WizardGarment.of_slot(slot)
		var garment: WizardGarment = choices[0]
		for choice: WizardGarment in choices:
			if choice.id == StringName(str(kept.get(slot, ""))):
				garment = choice
		worn.append(garment)
		chosen.append(choices.find(garment))
	WizardClothes.wear(_outfit_with(null))


## What the wizard would look like with something else on.
func _outfit_with(garment: WizardGarment) -> WizardOutfit:
	var outfit: WizardOutfit = WizardClothes.FIRST_OUTFIT.duplicate() as WizardOutfit
	for each: WizardGarment in worn:
		each.put_on(outfit)
	if garment:
		garment.put_on(outfit)
	return outfit


func _on_entered() -> void:
	# Whatever is new comes first.
	for slot: int in PIECES.size():
		chosen[slot] = WizardGarment.of_slot(slot).find(worn[slot])
	for garment: WizardGarment in WizardGarment.all():
		if garment.is_new():
			piece = garment.slot
			chosen[piece] = WizardGarment.of_slot(piece).find(garment)
			break
	_turn_goal = 0.0
	_turned = -0.9
	_lean.position = _view()
	_move_doors(OPEN_ANGLE)
	_show_choice()


func _on_left() -> void:
	_rest_doors()


func _step(step: int) -> void:
	chosen[piece] = posmod(chosen[piece] + step, WizardGarment.of_slot(piece).size())
	_flip_sound.pitch_scale = randf_range(0.95, 1.15)
	_flip_sound.play()
	_show_choice()


func _change_piece(step: int) -> void:
	# What was only looked at goes back on its hook.
	chosen[piece] = WizardGarment.of_slot(piece).find(worn[piece])
	piece = posmod(piece + step, PIECES.size())
	_flip_sound.pitch_scale = 0.8
	_flip_sound.play()
	_show_choice()


func _wear() -> void:
	var garment: WizardGarment = looked_at()
	if not garment.is_found() or worn[piece] == garment:
		return
	worn[piece] = garment
	WizardClothes.wear(_outfit_with(null))
	var kept: Dictionary = {}
	for slot: int in worn.size():
		kept[slot] = String(worn[slot].id)
	Progress.remember(SAVE_KEY, kept)
	_wear_sound.play()
	_motes.restart()
	Events.happened.emit(&"dressed")
	if WizardGarment.all().all(func(each: WizardGarment) -> bool: return each.is_found()):
		Events.happened.emit(&"wardrobe_full")
	_show_choice()


func _show_choice() -> void:
	var garment: WizardGarment = looked_at()
	var outfit: WizardOutfit = _outfit_with(garment)
	if not garment.is_found():
		_hide_in_shadow(outfit)
	_nobody.show_outfit(outfit)
	_describe(garment)
	if garment.is_found() and garment.found_by:
		Progress.discover(garment.seen_id())


## A piece that was not found yet is only an outline.
func _hide_in_shadow(outfit: WizardOutfit) -> void:
	var shadow: WizardGarment = WizardGarment.new()
	shadow.slot = piece as WizardGarment.Slot
	for part: StringName in [&"color", &"shade", &"band", &"lining", &"metal", &"thread"]:
		shadow.set(part, UNKNOWN)
	shadow.put_on(outfit)


func _describe(garment: WizardGarment) -> void:
	var tabs: PackedStringArray = []
	for index: int in PIECES.size():
		tabs.append("[color=#ffd08a][b]%s[/b][/color]" % PIECES[index] if index == piece else "[color=#a893b0]%s[/color]" % PIECES[index])
	var found: bool = garment.is_found()
	var note: String = ""
	if worn[piece] == garment:
		note = "   [color=#8fe6dc]worn[/color]"
	elif garment.is_new():
		note = "   [color=#ffd08a]new[/color]"
	Events.lean_described.emit("[color=#a893b0]A[/color]   %s   [color=#a893b0]D[/color]\n[font_size=34]%s[/font_size]   %d / %d%s\n%s" % [
		"    ".join(tabs), garment.title if found else "Not here yet", chosen[piece] + 1,
		WizardGarment.of_slot(piece).size(), note, garment.text if found else "[i]%s[/i]" % garment.riddle])


func _on_catch_landed(data: CatchData, from: Vector3) -> void:
	if data.kind == CatchData.Kind.CLOTHES:
		Progress.discover(data.progress_id())
		_receive(data.scene, from)


func _on_trinket_taken(parcel: TrinketData, from: Vector3) -> void:
	if parcel.wearable:
		Events.remarked.emit("%s.\n%s" % [parcel.title, parcel.text])
		Progress.discover(parcel.progress_id())
		_receive(parcel.scene, from)


## It flies in through the arch, and the doors open for it.
func _receive(scene: PackedScene, from: Vector3) -> void:
	var model: Node3D = scene.instantiate() as Node3D
	add_child(model)
	model.top_level = true
	model.global_position = from
	var path: Curve3D = Curve3D.new()
	path.add_point(from)
	path.add_point(ARCH, Vector3(0.0, 0.0, -1.2), Vector3(0.0, 0.1, 1.4))
	path.add_point(to_global(Vector3(0.0, 1.0, 0.0)), global_basis.z * 1.5 + Vector3.UP * 0.3)
	var drift: Tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	drift.tween_method(func(along: float) -> void:
		model.global_position = path.sample_baked(along * path.get_baked_length(), true)
		model.rotation.y = along * TAU * 2.0, 0.0, 1.0, FLIGHT_SECONDS)
	drift.parallel().tween_callback(_move_doors.bind(OPEN_ANGLE)).set_delay(FLIGHT_SECONDS - DOOR_SECONDS - 0.4)
	drift.tween_callback(model.queue_free)
	drift.tween_callback(_wear_sound.play)
	drift.tween_interval(0.3)
	drift.tween_callback(_rest_doors)


func _resting_angle() -> float:
	return AJAR_ANGLE if WizardGarment.all().any(func(each: WizardGarment) -> bool: return each.is_new()) else 0.0


func _rest_doors() -> void:
	if not _lean.active:
		_move_doors(_resting_angle())


func _move_doors(angle: float) -> void:
	if is_equal_approx(angle, _open):
		return
	_door_sound.pitch_scale = 0.8 if angle > _open else 0.72
	_door_sound.play()
	if _doors:
		_doors.kill()
	_doors = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_doors.tween_method(_place_doors, _open, angle, DOOR_SECONDS)


func _place_doors(angle: float) -> void:
	_open = angle
	_left_door.rotation.y = -angle
	# Only one of them stands ajar; the other sets off once it is past that, without a jump.
	_right_door.rotation.y = maxf(inverse_lerp(AJAR_ANGLE, OPEN_ANGLE, angle), 0.0) * OPEN_ANGLE
	_nobody.visible = angle > 0.0
	_nobody.awake = angle > 0.0
	var out: float = smoothstep(STEPS_OUT.x, STEPS_OUT.y, angle)
	_nobody.position.z = lerpf(WAITING_AT, SHOWN_AT, out)
	_nobody.scale = Vector3.ONE * lerpf(WAITING_SCALE, SHOWN_SCALE, out)
	_light.visible = angle > 0.0
	_light.light_energy = LIGHT * clampf(angle / OPEN_ANGLE, 0.0, 1.0)

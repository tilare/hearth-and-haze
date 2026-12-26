class_name Wardrobe
extends Node3D
## Everything the wizard could wear, worn by nobody in the meantime. Lean in, choose a
## piece with A and D, go through what there is with the wheel, and click to put it on.
## All of it is there from the start.

## In the order of WizardClothing.Slot.
const PIECES: PackedStringArray = ["Robe", "Color", "Trim", "Hat", "Trinket", "Pants", "Boots"]
const OPEN_ANGLE: float = 1.62
const DOOR_SECONDS: float = 0.85
const TURN_PER_PIXEL: float = 0.006
const LIGHT: float = 1.1
## The clothes wait behind the doors, small enough to clear them, and step out and grow
## once these are far enough open (in radians). They are turned out there, where nothing
## is in the way.
const STEPS_OUT: Vector2 = Vector2(0.75, 1.55)
const WAITING_AT: float = 0.030
const SHOWN_AT: float = 0.205
const WAITING_SCALE: float = 0.44
const SHOWN_SCALE: float = 0.66
## Where the eyes are for each piece: height and distance.
const VIEWS: PackedVector2Array = [
	Vector2(0.92, 1.90), Vector2(0.92, 1.90), Vector2(0.72, 1.12), Vector2(1.28, 1.16), Vector2(1.42, 0.92), Vector2(0.46, 1.15),
	Vector2(0.25, 0.92),
]
const VIEW_RATE: float = 6.0
## Under this and its id a robe is remembered that was worn at least once.
const WORN_ID: String = "garment/%s"

## By slot: what the wizard has on, and what is looked at.
var worn: Array[WizardClothing] = []
var chosen: PackedInt32Array = []
var piece: int = 0
## In the bathing suit. What is in `worn` waits on the stool by the hot tub meanwhile.
var swims: bool = false

var _open: float = 0.0
var _doors: Tween
var _turned: float = 0.0
var _turn_goal: float = 0.0

@onready var _lean: LeanIn = $LeanIn
@onready var _nobody: WizardFigure = %Nobody
@onready var _left_door: Node3D = %LeftDoor
@onready var _right_door: Node3D = %RightDoor
@onready var _light: OmniLight3D = %Light
@onready var _motes: GPUParticles3D = %Motes
@onready var _door_sound: AudioStreamPlayer3D = %DoorSound
@onready var _flip_sound: AudioStreamPlayer3D = %FlipSound
@onready var _wear_sound: AudioStreamPlayer3D = %WearSound


## What the player has on right now, bathing suit included, as it is told to others.
static func kept_now() -> Dictionary:
	var kept: Dictionary = (Progress.recall(WizardClothing.SAVE_KEY, {}) as Dictionary).duplicate()
	if bool(Progress.recall(WizardClothing.SWIMWEAR_KEY, false)):
		kept[int(WizardClothing.Slot.ROBE)] = WizardClothing.SWIM_ID
	return kept


func _ready() -> void:
	_recall()
	_lean.entered.connect(_on_entered)
	_lean.left.connect(_on_left)
	_lean.wheel_turned.connect(_step)
	_lean.side_pressed.connect(_change_piece)
	_lean.confirmed.connect(_wear)
	_lean.looked.connect(func(motion: Vector2) -> void: _turn_goal += motion.x * TURN_PER_PIXEL)
	_place_doors(0.0)
	Events.swimwear_asked.connect(_change_for_the_tub)
	Codex.set_state(&"swimwear", swims)


func _process(delta: float) -> void:
	if _nobody.visible:
		_turned = lerpf(_turned, _turn_goal, 1.0 - exp(-7.0 * delta))
		_nobody.rotation.y = PI + _turned
	if _lean.active:
		_lean.position = _lean.position.lerp(_view(), 1.0 - exp(-VIEW_RATE * delta))


func _view() -> Vector3:
	return Vector3(0.0, VIEWS[piece].x, VIEWS[piece].y)


func looked_at() -> WizardClothing:
	return WizardClothing.of_slot(piece)[chosen[piece]]


func _recall() -> void:
	worn = WizardClothing.worn_from(Progress.recall(WizardClothing.SAVE_KEY, {}))
	swims = bool(Progress.recall(WizardClothing.SWIMWEAR_KEY, false))
	for slot: int in PIECES.size():
		chosen.append(WizardClothing.of_slot(slot).find(worn[slot]))
	_show_worn()


## On the player's own arms, and in the same colors on whoever stands in the mirror.
func _show_worn() -> void:
	var clothes: Array[WizardClothing] = worn.duplicate()
	if swims:
		clothes[WizardClothing.Slot.ROBE] = load(WizardClothing.SWIMWEAR) as WizardClothing
	WizardFigure.wear_own(clothes, get_tree())


func _change_for_the_tub() -> void:
	_set_swims(not swims)
	Events.clothes_changed.emit(kept_now())
	Events.happened.emit(&"swimwear_on" if swims else &"swimwear_off")


func _set_swims(value: bool) -> void:
	swims = value
	Progress.remember(WizardClothing.SWIMWEAR_KEY, swims)
	Codex.set_state(&"swimwear", swims)
	_show_worn()


func _on_entered() -> void:
	for slot: int in PIECES.size():
		chosen[slot] = WizardClothing.of_slot(slot).find(worn[slot])
	_turn_goal = 0.0
	_turned = -0.9
	_lean.position = _view()
	_move_doors(OPEN_ANGLE)
	_show_choice()


func _on_left() -> void:
	_move_doors(0.0)


func _step(step: int) -> void:
	chosen[piece] = posmod(chosen[piece] + step, WizardClothing.of_slot(piece).size())
	_flip_sound.pitch_scale = randf_range(0.95, 1.15)
	_flip_sound.play()
	_show_choice()


func _change_piece(step: int) -> void:
	# What was only looked at goes back on its hook.
	chosen[piece] = WizardClothing.of_slot(piece).find(worn[piece])
	piece = posmod(piece + step, PIECES.size())
	_flip_sound.pitch_scale = 0.8
	_flip_sound.play()
	_show_choice()


func _wear() -> void:
	var picked: WizardClothing = looked_at()
	if worn[piece] == picked and not swims:
		return
	worn[piece] = picked
	# Nobody tries on a coat over a bathing suit.
	_set_swims(false)
	var kept: Dictionary = WizardClothing.kept_from(worn)
	Progress.remember(WizardClothing.SAVE_KEY, kept)
	Events.clothes_changed.emit(kept)
	_wear_sound.play()
	_motes.restart()
	Events.happened.emit(&"dressed")
	_count_robes()
	_show_choice()


func _count_robes() -> void:
	Progress.discover(WORN_ID % worn[WizardClothing.Slot.ROBE].id)
	if WizardClothing.of_slot(WizardClothing.Slot.ROBE).all(func(each: WizardClothing) -> bool: return Progress.has(WORN_ID % each.id)):
		Events.happened.emit(&"every_robe")


func _show_choice() -> void:
	var picked: WizardClothing = looked_at()
	var clothes: Array[WizardClothing] = worn.duplicate()
	clothes[piece] = picked
	_nobody.wear(clothes)
	# Most robes would hide them.
	_nobody.has_robe = piece != WizardClothing.Slot.PANTS
	_describe(picked)


func _describe(picked: WizardClothing) -> void:
	var tabs: PackedStringArray = []
	for index: int in PIECES.size():
		tabs.append("[color=#ffd08a][b]%s[/b][/color]" % PIECES[index] if index == piece else "[color=#a893b0]%s[/color]" % PIECES[index])
	var note: String = "   [color=#8fe6dc]worn[/color]" if worn[piece] == picked else ""
	Events.lean_described.emit("[color=#a893b0]A[/color]   %s   [color=#a893b0]D[/color]\n[font_size=34]%s[/font_size]   %d / %d%s\n%s" % [
		"    ".join(tabs), picked.title, chosen[piece] + 1, WizardClothing.of_slot(piece).size(), note, picked.text])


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
	_right_door.rotation.y = angle
	_nobody.visible = angle > 0.0
	var out: float = smoothstep(STEPS_OUT.x, STEPS_OUT.y, angle)
	_nobody.position.z = lerpf(WAITING_AT, SHOWN_AT, out)
	_nobody.scale = Vector3.ONE * lerpf(WAITING_SCALE, SHOWN_SCALE, out)
	_light.visible = angle > 0.0
	_light.light_energy = LIGHT * clampf(angle / OPEN_ANGLE, 0.0, 1.0)

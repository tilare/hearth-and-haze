class_name Kitchen
extends Node3D
## The kitchen on the southwest wall. A tin floats over and pours leaf into the kettle, a spark
## from the wand lights the stove, the kettle takes its time and sings, and then it pours. The cabinet waits for food.

signal _stove_caught

enum Kettle { COLD, HEATING, SINGING, HOT }

const HEAT_SECONDS: float = 16.0
const SING_SECONDS: float = 28.0
## How long the tea stays hot once the kettle has stopped singing.
const HOT_SECONDS: float = 240.0
const POUR_SECONDS: float = 2.0
const MOVE_SECONDS: float = 0.7
const DOOR_SECONDS: float = 0.8
const DOOR_ANGLE: float = deg_to_rad(108.0)
## Glow of a stove with nothing to do, and what a burning one adds.
const EMBERS_LIGHT: float = 0.32
const FIRE_LIGHT: float = 0.8
const BARS_GLOW: Vector2 = Vector2(0.22, 1.0)
## The fire dies down to this under a finished kettle.
const LOW_FIRE: float = 0.45
const CATCH_SECONDS: float = 0.35
const BURN_DOWN_SECONDS: float = 9.0
const EMBER_SURFACE: String = "ember"
const FLOAT_SECONDS: float = 0.85
const FLOAT_ARC: float = 0.09
const TIP_SECONDS: float = 0.4
const SHAKE_SECONDS: float = 0.8
const CAP_LIFT: float = 0.07
const TIN_HEIGHT: float = 0.125
## The tin pours over the handle, from the side it came from. From the foot of the kettle.
const POUR_TILT: float = deg_to_rad(116.0)
const POUR_FROM: Vector3 = Vector3(0.125, 0.445, 0.035)
const LID_AWAY: Vector3 = Vector3(0.0, 0.05, -0.085)
const LID_LEAN: float = deg_to_rad(-72.0)
const SILENT_DB: float = -60.0
const WHISTLE_DB: float = -13.0
const SIMMER_DB: float = -9.0
const CUP_FILL_KEY: String = "teacup_fill"
const CUP_LEAF_KEY: String = "teacup_leaf"
const CABINET_KEY: String = "cabinet_open"
## How long the spark of somebody else needs to the stove.
const THEIR_SPARK_SECONDS: float = 1.1
const NO_LEAF_LINE: String = "Hot water is only tea that gave up. Choose a leaf first."
const FULL_LINE: String = "The cup is full. It is waiting for you to notice."
const SAME_LINE: String = "It already has some. Restraint is also an ingredient."
const SWAP_LINE: String = "A change of heart. The kettle does not judge. It whistles, but it does not judge."
const WAIT_LINES: Array[String] = [
	"You watch the kettle. The kettle notices, and slows down.",
	"Not yet. Tea is mostly waiting, with a drink at the end.",
	"It mutters. It has not reached its point.",
]
const SONG_LINE: String = "The kettle sings its only song."
const OPEN_LINES: Array[String] = [
	"Plates, a jar, and a great deal of potential.",
	"No food. A cobweb has moved in, and has been told that it is temporary.",
	"The cabinet is empty, in a hopeful way.",
]

## Matches the Tin interactables, left to right.
@export var teas: Array[TeaData] = []

var kettle: Kettle = Kettle.COLD
## The leaf in the kettle, or the last one.
var leaf: TeaData
var cabinet_open: bool = false

var _seconds: float = 0.0
var _heat: float = 0.0
var _busy: bool = false
## A tin is on its way, whoever sent it.
var _filling: bool = false
## How well the stove burns, and the first flare on top, from 0 to 1.
var _fire: float = 0.0
var _flare: float = 0.0
var _lighting: bool = false
var _lid_open: float = 0.0
var _bars: ShaderMaterial
var _bars_energy: float = 1.0
var _time: float = 0.0

@onready var _kettle_use: Interactable = $KettleUse
@onready var _cabinet_use: Interactable = $CabinetUse
@onready var _pot: Node3D = %Kettle
@onready var _lid: Node3D = %KettleLid
@onready var _pour_spot: Node3D = %PourSpot
@onready var _stream: MeshInstance3D = %TeaStream
@onready var _leaves: GPUParticles3D = %LeafFall
@onready var _tins: Node3D = %Tins
@onready var _cup_home: ItemHome = %CupHome
@onready var _cup: Teacup = _cup_home.item as Teacup
@onready var _steam: GPUParticles3D = %KettleSteam
@onready var _stove_light: FlickerLight = %StoveLight
@onready var _firebox: Node3D = %Firebox
@onready var _stove_sparks: GPUParticles3D = %StoveSparks
@onready var _stove_sound: AudioStreamPlayer3D = %StoveSound
@onready var _left_door: Node3D = %LeftDoor
@onready var _right_door: Node3D = %RightDoor
@onready var _whistle: AudioStreamPlayer3D = %Whistle
@onready var _simmer: AudioStreamPlayer3D = %Simmer
@onready var _pour_sound: AudioStreamPlayer3D = %PourSound
@onready var _tin_sound: AudioStreamPlayer3D = %TinSound
@onready var _leaf_sound: AudioStreamPlayer3D = %LeafSound
@onready var _lid_open_sound: AudioStreamPlayer3D = %LidOpenSound
@onready var _lid_close_sound: AudioStreamPlayer3D = %LidCloseSound
@onready var _door_sound: AudioStreamPlayer3D = %DoorSound
@onready var _pot_home: Transform3D = _pot.transform
@onready var _lid_home: Vector3 = _lid.position


func _ready() -> void:
	_stream.hide()
	_find_bars()
	for index: int in teas.size():
		var tin: Interactable = get_node("Tin%d" % (index + 1)) as Interactable
		tin.interacted.connect(_choose.bind(index))
	_kettle_use.interacted.connect(_use_kettle)
	_cabinet_use.interacted.connect(_use_cabinet)
	Events.slow_changes_skipped.connect(_skip)
	Progress.saving.connect(_remember)
	Party.room.share(self, {&"choose": [TYPE_INT], &"poured": [], &"cabinet": [TYPE_BOOL]})
	_recall()
	_whistle.volume_db = SILENT_DB
	_simmer.volume_db = SILENT_DB
	_enter(Kettle.COLD)


func _process(delta: float) -> void:
	_time += delta
	_seconds += delta
	match kettle:
		Kettle.HEATING:
			if _seconds >= HEAT_SECONDS and not _busy:
				_enter(Kettle.SINGING)
				Events.happened.emit(&"kettle_sang")
				Events.remarked.emit(SONG_LINE)
		Kettle.SINGING:
			if _seconds >= SING_SECONDS:
				_enter(Kettle.HOT)
		Kettle.HOT:
			if _seconds >= HOT_SECONDS and not _busy:
				_enter(Kettle.COLD)
	var goal: float = 0.0
	match kettle:
		Kettle.HEATING:
			goal = clampf(_seconds / HEAT_SECONDS, 0.0, 1.0) * 0.8
		Kettle.SINGING:
			goal = 1.0
		Kettle.HOT:
			goal = 0.35
	_heat = move_toward(_heat, goal, delta * 0.6)
	_steam.emitting = _heat > 0.3
	_steam.amount_ratio = clampf(_heat, 0.05, 1.0)
	_burn(delta)
	_place_lid()
	_fade(_whistle, WHISTLE_DB if kettle == Kettle.SINGING and not _busy else SILENT_DB, delta)
	_fade(_simmer, SIMMER_DB - 14.0 * (1.0 - _heat) if _heat > 0.1 else SILENT_DB, delta)


## The stove burns while the kettle needs it, then sinks back to embers.
func _burn(delta: float) -> void:
	var goal: float = 0.0
	if kettle == Kettle.HEATING or kettle == Kettle.SINGING:
		goal = 1.0
	elif kettle == Kettle.HOT:
		goal = LOW_FIRE
	_fire = move_toward(_fire, goal, delta / (CATCH_SECONDS if goal > _fire else BURN_DOWN_SECONDS))
	_stove_light.intensity = EMBERS_LIGHT + FIRE_LIGHT * _fire + _flare
	_bars.set_shader_parameter("emission_energy", _bars_energy * (lerpf(BARS_GLOW.x, BARS_GLOW.y, _fire) + _flare))


## The glowing bars are one surface of the stove. They get a material of their own.
func _find_bars() -> void:
	var stove: MeshInstance3D = $Visual/Stove as MeshInstance3D
	for surface: int in stove.mesh.get_surface_count():
		var material: ShaderMaterial = stove.get_active_material(surface) as ShaderMaterial
		if material and material.resource_path.get_file().get_basename() == EMBER_SURFACE:
			_bars = material.duplicate() as ShaderMaterial
			_bars_energy = float(material.get_shader_parameter("emission_energy"))
			stove.set_surface_override_material(surface, _bars)


func _light_stove() -> void:
	_lighting = false
	_stove_sound.play()
	_stove_sparks.restart()
	var flare: Tween = create_tween().set_trans(Tween.TRANS_SINE)
	flare.tween_property(self, "_flare", 0.9, 0.2).set_ease(Tween.EASE_OUT)
	flare.tween_property(self, "_flare", 0.0, 0.9).set_ease(Tween.EASE_IN_OUT)
	_stove_caught.emit()


func _fade(sound: AudioStreamPlayer3D, target: float, delta: float) -> void:
	# Rises from quiet to full in about a second, so it never startles.
	if target > SILENT_DB and not sound.playing:
		sound.volume_db = -38.0
		sound.play()
	sound.volume_db = move_toward(sound.volume_db, target, delta * (22.0 if target > SILENT_DB else 70.0))
	if target <= SILENT_DB and sound.volume_db <= SILENT_DB and sound.playing:
		sound.stop()


func _enter(next: Kettle) -> void:
	kettle = next
	_seconds = 0.0
	Codex.set_state(&"kettle_on", next == Kettle.HEATING or next == Kettle.SINGING)
	match next:
		Kettle.COLD:
			_kettle_use.prompt = "Put the kettle on"
		Kettle.HEATING:
			_kettle_use.prompt = "Watch the kettle"
		_:
			_name_pour()


func _name_pour() -> void:
	_kettle_use.prompt = "Pour the %s" % leaf.title


func _skip() -> void:
	if kettle == Kettle.HEATING:
		_seconds = HEAT_SECONDS
	elif kettle != Kettle.COLD:
		_seconds = HOT_SECONDS


func _choose(index: int) -> void:
	if _busy:
		return
	if kettle != Kettle.COLD and teas[index] == leaf:
		_tin_sound.play()
		Events.remarked.emit(SAME_LINE)
		return
	Party.room.ask(self, &"choose", [index])


func may(action: StringName, args: Array, _who: int) -> bool:
	return action != &"choose" or not _filling and int(args[0]) >= 0 and int(args[0]) < teas.size()


func perform(action: StringName, args: Array, mine: bool) -> void:
	match action:
		&"choose":
			_add_leaf(args[0], mine)
		&"poured":
			if kettle != Kettle.COLD:
				_enter(Kettle.HOT)
		&"cabinet":
			_move_doors(args[0], mine)


func shared_state() -> Dictionary:
	return {"kettle": kettle, "seconds": _seconds, "leaf": teas.find(leaf)}


func take_state(state: Dictionary) -> void:
	var index: int = state["leaf"]
	if index < 0 or index >= teas.size():
		return
	leaf = teas[index]
	_enter(clampi(state["kettle"], Kettle.COLD, Kettle.HOT) as Kettle)
	_seconds = state["seconds"]


## The tin takes off its cap, floats over and pours some leaf into the open kettle.
func _add_leaf(index: int, mine: bool) -> void:
	_filling = true
	while _busy:
		# The player is pouring a cup of their own.
		await get_tree().process_frame
	var tea: TeaData = teas[index]
	var brewing: bool = kettle != Kettle.COLD
	_tin_sound.play()
	_set_busy(true)
	if mine:
		Events.remarked.emit(SWAP_LINE if brewing else "%s\n%s" % [tea.title, tea.remark])
	(_leaves.process_material as ParticleProcessMaterial).color = tea.liquid.lerp(tea.tint, 0.4)
	var tin: Node3D = _tins.get_child(index) as Node3D
	var cap: Node3D = tin.get_node("Cap") as Node3D
	var home: Transform3D = tin.transform
	# The cap waits in the air above the empty place.
	cap.reparent(_tins)
	var cap_home: Vector3 = cap.position
	var opening: Tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	opening.tween_property(cap, "position:y", cap_home.y + CAP_LIFT, 0.35)
	var over: Transform3D = Transform3D(Basis(Vector3.BACK, POUR_TILT) * home.basis, _pot_home.origin + POUR_FROM)
	var level: Transform3D = Transform3D(home.basis, over.origin + Vector3(0.05, -0.04, 0.0))
	var flight: Tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	flight.tween_method(_float_tin.bind(tin, home, level), 0.0, 1.0, FLOAT_SECONDS).set_delay(0.12)
	flight.parallel().tween_callback(_lid_open_sound.play).set_delay(FLOAT_SECONDS * 0.55)
	flight.parallel().tween_property(self, "_lid_open", 1.0, 0.4).set_delay(FLOAT_SECONDS * 0.55)
	flight.tween_method(_tip_tin.bind(tin, level, over), 0.0, 1.0, TIP_SECONDS)
	await flight.finished
	if not brewing:
		_lighting = true
		if mine:
			Events.spell_requested.emit(Wand.EMBER, _firebox, _light_stove)
		else:
			create_tween().tween_callback(_light_stove).set_delay(THEIR_SPARK_SECONDS)
	_leaves.global_position = tin.to_global(Vector3.UP * TIN_HEIGHT)
	_leaves.emitting = true
	_leaf_sound.play()
	var shake: Tween = create_tween()
	shake.tween_method(func(time: float) -> void:
		var jolt: float = sin(time * 34.0) * (1.0 - time / SHAKE_SECONDS)
		tin.transform = Transform3D(Basis(Vector3.BACK, jolt * 0.09) * over.basis, over.origin + Vector3(0.0, absf(jolt) * 0.008, 0.0)),
			0.0, SHAKE_SECONDS, SHAKE_SECONDS)
	await shake.finished
	_leaves.emitting = false
	var back: Tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	back.tween_method(_tip_tin.bind(tin, over, level), 0.0, 1.0, TIP_SECONDS)
	back.parallel().tween_property(self, "_lid_open", 0.0, 0.42).set_ease(Tween.EASE_IN)
	back.tween_callback(_lid_close_sound.play)
	back.tween_method(_float_tin.bind(tin, level, home), 0.0, 1.0, FLOAT_SECONDS)
	back.tween_property(cap, "position:y", cap_home.y, 0.16).set_ease(Tween.EASE_IN)
	leaf = tea
	if _lighting:
		await _stove_caught
	if kettle == Kettle.COLD:
		_enter(Kettle.HEATING)
	elif kettle != Kettle.HEATING:
		# Changing the leaf never costs the wait again.
		_name_pour()
	await back.finished
	tin.transform = home
	cap.reparent(tin)
	_tin_sound.play()
	_filling = false
	_set_busy(false)


func _float_tin(along: float, tin: Node3D, from: Transform3D, to: Transform3D) -> void:
	tin.transform = from.interpolate_with(to, along)
	tin.position += Vector3(0.0, sin(along * PI) * FLOAT_ARC, sin(along * PI) * FLOAT_ARC * 0.8)


func _tip_tin(along: float, tin: Node3D, from: Transform3D, to: Transform3D) -> void:
	tin.transform = from.interpolate_with(to, along)


## The lid rises on its own and leans back under the handle.
func _place_lid() -> void:
	var rattle: float = maxf(sin(_time * 31.0) * sin(_time * 7.3), 0.0) * 0.006 * _heat * (1.0 - _lid_open)
	_lid.position = _lid_home + Vector3.UP * rattle + LID_AWAY * _lid_open
	_lid.rotation.x = LID_LEAN * _lid_open


func _use_kettle() -> void:
	if _busy:
		return
	match kettle:
		Kettle.COLD:
			if leaf:
				_choose(teas.find(leaf))
			else:
				Events.remarked.emit(NO_LEAF_LINE)
		Kettle.HEATING:
			Events.remarked.emit(WAIT_LINES.pick_random())
		_:
			_pour()


func _pour() -> void:
	if _cup.fill > 0.99 and _cup.tea == leaf:
		Events.remarked.emit(FULL_LINE)
		return
	_set_busy(true)
	var away: bool = _cup_home.is_away()
	# Also cancels an item that is waiting for the hand to be free.
	Events.put_away_requested.emit()
	if away:
		await _cup_home.returned
	_cup_home.interactable.enabled = false
	var over: Tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	over.tween_property(_pot, "transform", _pour_spot.transform, MOVE_SECONDS)
	await over.finished
	_cup.tea = leaf
	var falling: ShaderMaterial = _stream.material_override
	falling.set_shader_parameter("beer", leaf.liquid)
	falling.set_shader_parameter("glint", leaf.liquid.lerp(Color.WHITE, 0.5))
	_stream.show()
	_pour_sound.play()
	var filling: Tween = create_tween()
	filling.tween_property(_cup, "fill", 1.0, POUR_SECONDS)
	filling.parallel().tween_method(_cup.splash, 1.0, 0.5, POUR_SECONDS)
	await filling.finished
	_stream.hide()
	_pour_sound.stop()
	var back: Tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	back.tween_property(_pot, "transform", _pot_home, MOVE_SECONDS)
	Party.room.ask(self, &"poured")
	await back.finished
	_cup_home.request()
	_set_busy(false)


func _use_cabinet() -> void:
	Party.room.ask(self, &"cabinet", [not cabinet_open])


func _move_doors(open: bool, mine: bool) -> void:
	if open == cabinet_open:
		return
	cabinet_open = open
	_door_sound.pitch_scale = 1.0 if cabinet_open else 1.15
	_door_sound.play()
	var swing: Tween = create_tween().set_ease(Tween.EASE_IN_OUT if not cabinet_open else Tween.EASE_OUT)
	# Opens with a push and overshoots a little, closes evenly.
	swing.set_trans(Tween.TRANS_BACK if cabinet_open else Tween.TRANS_SINE)
	swing.tween_property(_left_door, "rotation:y", -DOOR_ANGLE if cabinet_open else 0.0, DOOR_SECONDS)
	swing.parallel().tween_property(_right_door, "rotation:y", DOOR_ANGLE if cabinet_open else 0.0, DOOR_SECONDS)
	_name_cabinet()
	if cabinet_open and mine:
		Events.remarked.emit(OPEN_LINES.pick_random())


func _name_cabinet() -> void:
	_cabinet_use.prompt = "Close the cabinet" if cabinet_open else "Open the cabinet"


func _set_busy(value: bool) -> void:
	_busy = value
	_kettle_use.enabled = not value
	for index: int in teas.size():
		(get_node("Tin%d" % (index + 1)) as Interactable).enabled = not value


func _recall() -> void:
	var index: int = int(Progress.recall(CUP_LEAF_KEY, -1))
	if index >= 0 and index < teas.size():
		_cup.tea = teas[index]
		_cup.fill = float(Progress.recall(CUP_FILL_KEY, 0.0))
	cabinet_open = bool(Progress.recall(CABINET_KEY, false))
	if cabinet_open:
		_left_door.rotation.y = -DOOR_ANGLE
		_right_door.rotation.y = DOOR_ANGLE
	_name_cabinet()


func _remember() -> void:
	Progress.remember(CUP_LEAF_KEY, teas.find(_cup.tea))
	Progress.remember(CUP_FILL_KEY, _cup.fill)
	Progress.remember(CABINET_KEY, cabinet_open)

class_name MoodyPlant
extends Node3D
## Wants water, but not too much; company, but not too eagerly. Treated well for about a
## day it blooms, and the flower takes on the color of the smoke blown at it.

const WATER_KEY: String = "plant_water"
const GROWTH_KEY: String = "plant_growth"
const FONDNESS_KEY: String = "plant_fondness"
const COLOR_KEY: String = "plant_color"

## Days until a full pot is dry, and until a happy plant blooms.
const DRY_DAYS: float = 1.1
const BLOOM_DAYS: float = 0.8
const POUR_RATE: float = 0.2
const THIRSTY: float = 0.22
const SOGGY: float = 0.95
const FULLEST: float = 1.2
const MUSIC_BOOST: float = 1.4
const DEFAULT_COLOR: Color = Color("a57ba8")
const SMOKE_REACH: float = 1.3
const DYE_RATE: float = 0.16
## Growth at which the bud shows and starts to open.
const BUD_AT: float = 0.45
const OPEN_AT: float = 0.88

const THIRSTY_LINES: Array[String] = [
	"It is lying down on the job. The job was standing up. It wants water.",
	"A leaf crunches. It was meant to be overheard.",
	"It is thirsty, and would rather wither than bring it up. It is doing both.",
]
const SOGGY_LINES: Array[String] = [
	"It has had enough to drink. You of all people should recognize the look.",
	"The soil makes a small wet noise. The plant pretends that was you.",
]
const DISTANT_LINES: Array[String] = [
	"It leans away from you. Only slightly. Enough.",
	"It is fine. It said it was fine. It said it in a tone.",
]
const FOND_LINES: Array[String] = [
	"It leans toward you, and will deny it.",
	"It has grown a little since you last looked. It was waiting for you to look.",
	"A leaf brushes your sleeve. By accident. Twice.",
]
const BLOOM_LINES: Array[String] = [
	"It is in bloom, and behaving as if this happens to everyone.",
	"The flower turns to follow you, very slowly, the way portraits do.",
	"It smells of warm evenings and being right all along.",
]
const BLOOMED_LINE: String = "The moody plant has bloomed. Do not make a fuss. Make a small fuss."

const SIP_SECONDS: float = 0.25

## Moisture of the soil. Above 1 it stands in water.
var water: float = 0.3
## From 0 (freshly potted) to 1 (in bloom).
var growth: float = 0.2
## From 0 (distant) to 1 (devoted).
var fondness: float = 0.2
var petal_color: Color = DEFAULT_COLOR

var _time: float = 0.0
var _droop: float = 0.0
var _lean: Vector3
var _bloomed: bool = false
var _music: bool = false
var _drinking: float = 0.0
## Poured, but not yet passed on to the others.
var _poured: float = 0.0
## Counts down from 1 after somebody walked into it.
var _shiver: float = 0.0
var _petal_material: ShaderMaterial
var _soil_material: ShaderMaterial
var _soil_dry: Color

@onready var _crown: Node3D = %Crown
@onready var _leaves: Node3D = %Leaves
@onready var _stem: Node3D = %Stem
@onready var _flower: Node3D = %Flower
@onready var _petals: Node3D = %Petals
@onready var _pollen: GPUParticles3D = %Pollen
@onready var _glow: OmniLight3D = %FlowerGlow
@onready var _bloom_sound: AudioStreamPlayer3D = %BloomSound


func _ready() -> void:
	_recall()
	Progress.saving.connect(_remember)
	Party.room.share(self, {&"water": [TYPE_FLOAT], &"visit": []})
	($Interactable as Interactable).interacted.connect(_on_checked)
	($Waterable as Waterable).watered.connect(_on_watered)
	($Bump as Bump).bumped.connect(func(_push: Vector3, _strength: float) -> void: _shiver = 1.0)
	Events.record_started.connect(func(_record: RecordData) -> void: _music = true)
	Events.record_stopped.connect(func() -> void: _music = false)
	Events.slow_changes_skipped.connect(_skip)
	for node: Node in _petals.find_children("*", "MeshInstance3D", true, false):
		var petal: MeshInstance3D = node as MeshInstance3D
		if not _petal_material:
			_petal_material = petal.material_override.duplicate() as ShaderMaterial
		petal.material_override = _petal_material
	var soil: MeshInstance3D = %Soil
	_soil_material = soil.material_override.duplicate() as ShaderMaterial
	soil.material_override = _soil_material
	_soil_dry = _soil_material.get_shader_parameter("albedo")
	_bloomed = growth >= 1.0
	Codex.set_state(&"plant_in_bloom", _bloomed)
	_droop = _wanted_droop()
	_show(0.0)


func _process(delta: float) -> void:
	_time += delta
	_drinking = maxf(_drinking - delta, 0.0)
	_shiver = maxf(_shiver - delta / 1.6, 0.0)
	_live(Climate.days(delta))
	_dye(delta)
	_show(delta)


func is_healthy() -> bool:
	return water > THIRSTY and water < SOGGY


func _recall() -> void:
	water = float(Progress.recall(WATER_KEY, water))
	growth = float(Progress.recall(GROWTH_KEY, growth))
	fondness = float(Progress.recall(FONDNESS_KEY, fondness))
	petal_color = Progress.recall(COLOR_KEY, petal_color)


func _remember() -> void:
	Progress.remember(WATER_KEY, water)
	Progress.remember(GROWTH_KEY, growth)
	Progress.remember(FONDNESS_KEY, fondness)
	Progress.remember(COLOR_KEY, petal_color)


## A neglected plant sulks but never dies. Nothing here does.
func _live(days: float) -> void:
	water = maxf(water - days / DRY_DAYS, 0.0)
	if is_healthy():
		growth = minf(growth + days / BLOOM_DAYS * (MUSIC_BOOST if _music else 1.0), 1.0)
		fondness = minf(fondness + days * 0.4, 1.0)
	else:
		fondness = maxf(fondness - days * 0.5, 0.0)
	if growth >= 1.0 and not _bloomed:
		_bloom()


func _bloom() -> void:
	_bloomed = true
	_bloom_sound.play()
	Codex.set_state(&"plant_in_bloom", true)
	Events.happened.emit(&"plant_bloomed")
	Events.remarked.emit(BLOOMED_LINE)


## Debug: as if a few days of good care had passed.
func _skip() -> void:
	water = maxf(water, 0.6)
	water = minf(water, 0.8)
	growth = 1.0


func _on_watered(seconds: float) -> void:
	_poured += seconds
	if _poured >= SIP_SECONDS or not Party.is_connected_up():
		Party.room.ask(self, &"water", [_poured])
		_poured = 0.0


func perform(action: StringName, args: Array, mine: bool) -> void:
	if action == &"visit":
		fondness = minf(fondness + 0.02, 1.0)
	else:
		_drink(clampf(args[0], 0.0, 1.0), mine)


func drift() -> Dictionary:
	return {"water": water, "growth": growth, "fondness": fondness, "color": petal_color}


func follow(state: Dictionary) -> void:
	water = clampf(state["water"], 0.0, FULLEST)
	growth = clampf(state["growth"], 0.0, 1.0)
	fondness = clampf(state["fondness"], 0.0, 1.0)
	petal_color = state["color"]


func _drink(seconds: float, mine: bool) -> void:
	if _drinking <= 0.0 and mine:
		Events.happened.emit(&"plant_watered")
	_drinking = 1.0
	var before: float = water
	water = minf(water + seconds * POUR_RATE, FULLEST)
	if water < SOGGY:
		fondness = minf(fondness + seconds * 0.06, 1.0)
	elif before < SOGGY and mine:
		Events.remarked.emit(SOGGY_LINES[0])


func _on_checked() -> void:
	Events.remarked.emit(_mood_lines().pick_random())
	Party.room.ask(self, &"visit")


func _mood_lines() -> Array[String]:
	if water <= THIRSTY:
		return THIRSTY_LINES
	if water >= SOGGY:
		return SOGGY_LINES
	if _bloomed:
		return BLOOM_LINES
	return FOND_LINES if fondness > 0.4 else DISTANT_LINES


## Smoke that drifts past leaves a little of its color behind.
func _dye(delta: float) -> void:
	for node: Node in get_tree().get_nodes_in_group(SmokeShape.SMOKE_GROUP):
		var smoke: SmokeShape = node as SmokeShape
		if not smoke.is_fading() and smoke.global_position.distance_to(_flower.global_position) < SMOKE_REACH:
			petal_color = petal_color.lerp(smoke.tint, 1.0 - exp(-DYE_RATE * delta))


func _wanted_droop() -> float:
	return maxf(1.0 - smoothstep(0.03, THIRSTY + 0.08, water), 0.6 * smoothstep(SOGGY, FULLEST, water))


func _show(delta: float) -> void:
	# It perks up while you watch it drink.
	_droop = lerpf(_droop, _wanted_droop(), 1.0 - exp(-0.9 * delta))
	var grown: float = smoothstep(0.0, 1.0, growth)
	_show_leaves(grown)
	_stem.scale = Vector3.ONE * lerpf(0.45, 1.0, grown)
	_stem.rotation.z = 0.5 * _droop + sin(_time * 0.5) * 0.02
	_show_flower()
	_lean_toward_player(delta)
	_soil_material.set_shader_parameter("albedo", _soil_dry.darkened(0.55 * clampf(water, 0.0, 1.0)))


func _show_leaves(grown: float) -> void:
	var count: int = _leaves.get_child_count()
	for index: int in count:
		var leaf: Node3D = _leaves.get_child(index) as Node3D
		# The outer leaves come first, then new ones between them.
		var turn: float = float(index) / count * 0.75
		var size: float = lerpf(0.0, 1.0, smoothstep(turn - 0.55, turn + 0.1, grown))
		leaf.visible = size > 0.03
		leaf.scale = Vector3.ONE * maxf(size, 0.03) * lerpf(0.62, 1.0, grown)
		var blade: Node3D = leaf.get_child(0) as Node3D
		var upright: float = blade.get_meta("tilt", 0.6)
		var sway: float = sin(_time * 0.8 + index * 1.9) * 0.03 * (1.0 + Climate.air.wind * 0.3)
		sway += sin(_time * 21.0 + index * 1.3) * 0.13 * _shiver * _shiver
		blade.rotation.x = upright + sway
		# The shader hangs it over the rim, so it never goes through the pot.
		var surface: MeshInstance3D = blade.get_child(0) as MeshInstance3D
		surface.set_instance_shader_parameter("wilt", _droop)
		surface.set_instance_shader_parameter("tilt", upright)
		surface.set_instance_shader_parameter("reach", leaf.scale.y)
		surface.set_instance_shader_parameter("over", 0.05 * (index % 5))


func _show_flower() -> void:
	var bud: float = smoothstep(BUD_AT, BUD_AT + 0.2, growth)
	var open: float = smoothstep(OPEN_AT, 1.0, growth) * (1.0 - 0.65 * _droop)
	_flower.visible = bud > 0.02
	_flower.scale = Vector3.ONE * maxf(bud, 0.02) * lerpf(0.7, 1.0, open)
	for index: int in _petals.get_child_count():
		var ring: float = float(index % 2)
		var wide: float = lerpf(1.25, 0.85, ring) + sin(_time * 0.9 + index) * 0.02
		var petal: Node3D = _petals.get_child(index).get_child(0) as Node3D
		petal.rotation.x = lerpf(0.06, wide, open)
	var night: float = Climate.look.stars
	_petal_material.set_shader_parameter("albedo", petal_color)
	_petal_material.set_shader_parameter("emission", petal_color)
	_petal_material.set_shader_parameter("emission_energy", open * lerpf(0.06, 0.5, night))
	_glow.visible = open > 0.3
	_glow.light_color = petal_color.lerp(Color.WHITE, 0.25)
	_glow.light_energy = open * lerpf(0.05, 0.55, night)
	_pollen.emitting = open > 0.6


func _lean_toward_player(delta: float) -> void:
	var toward: Vector3 = to_local(get_viewport().get_camera_3d().global_position)
	toward.y = 0.0
	var near: float = 1.0 - smoothstep(1.6, 4.0, toward.length())
	var feeling: float = remap(fondness, 0.0, 1.0, -0.13, 0.17) * near * (1.0 - _droop)
	_lean = _lean.lerp(toward.normalized() * feeling, 1.0 - exp(-0.8 * delta))
	# Tips the crown so its top moves along _lean.
	_crown.rotation = Vector3(_lean.z, 0.0, -_lean.x)

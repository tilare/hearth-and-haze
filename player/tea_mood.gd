class_name TeaMood
extends CanvasLayer
## What a cup of tea does: one mood at a time, deepening with every sip and wearing off
## by itself. The room learns about it from the state tea:<id>.

const WEAR_OFF_SECONDS: float = 300.0
const SOBER_SECONDS: float = 2.0
const CREEP_SECONDS: float = 3.0
const VIEW_STRENGTH: float = 0.42
const EXTRA_SPEED: float = 0.38
const EXTRA_JUMP: float = 0.14
## Below this nothing of it is noticeable.
const FAINT: float = 0.03
const EVERY_LEAF: StringName = &"every_leaf"
const TASTED: String = "tea/%s"

@export var player: Player

var tea: TeaData
## How deep the mood is, from 0 to 1.
var level: float = 0.0

var _shown: float = 0.0
var _sobering: bool = false

@onready var _view: ColorRect = %MoodView
@onready var _material: ShaderMaterial = _view.material
@onready var _motes: GPUParticles3D = %Motes
@onready var _sparks: GPUParticles3D = %Sparks


func _ready() -> void:
	_view.hide()
	Events.tea_sipped.connect(_on_sipped)
	Events.sober_requested.connect(func() -> void: _sobering = true)
	Events.stepped.connect(_on_stepped)
	Events.happened.connect(_on_happened)


func _process(delta: float) -> void:
	if tea:
		level = move_toward(level, 0.0, delta / (SOBER_SECONDS if _sobering else WEAR_OFF_SECONDS))
		if level <= 0.0:
			_end()
	var goal: float = smoothstep(0.0, 0.6, level)
	_shown = move_toward(_shown, goal, delta / (0.5 if _sobering else CREEP_SECONDS))
	_view.visible = _shown > FAINT * 0.2
	_material.set_shader_parameter("amount", _shown * VIEW_STRENGTH)
	var vigor: float = _shown * tea.vigor if tea else 0.0
	player.haste = 1.0 + vigor * EXTRA_SPEED
	player.spring = 1.0 + vigor * EXTRA_JUMP
	var motes: float = _shown * tea.motes if tea else 0.0
	_motes.emitting = motes > FAINT
	_motes.amount_ratio = clampf(motes, 0.05, 1.0)
	_motes.global_position = player.global_position + Vector3.UP * 1.3


func _on_sipped(sipped: TeaData, share: float) -> void:
	_sobering = false
	if tea != sipped:
		if tea:
			Codex.set_state(tea.state(), false)
			level *= 0.3
		tea = sipped
		Codex.set_state(tea.state(), true)
		_material.set_shader_parameter("tint", tea.tint)
	level = minf(level + share * 1.05, 1.0)


func _end() -> void:
	Codex.set_state(tea.state(), false)
	tea = null
	level = 0.0
	_sobering = false


func _on_stepped(place: Vector3) -> void:
	if tea and tea.vigor * _shown > 0.25:
		_sparks.global_position = place + Vector3.UP * 0.03
		_sparks.restart()


## Finished cups are counted by leaf, until every tin has been tried.
func _on_happened(moment: StringName) -> void:
	if not tea or moment != tea.state():
		return
	Progress.discover(TASTED % tea.id)
	for file: String in ResourceLoader.list_directory("res://tea/leaves"):
		if not Progress.has(TASTED % file.get_basename()):
			return
	Events.happened.emit(EVERY_LEAF)

class_name Fireplace
extends Node3D
## Lit by a spark from the wand and snuffed by a gust from it, or with water. Light,
## sound and embers follow the flames; the window frost listens to Events.fire_changed.

## The wind needs this long to lay the flames flat.
const GUST_SECONDS: float = 0.12
const EMBER_COOL_SECONDS: float = 25.0
const EMBER_GLOW: float = 1.6
## What is left of the heat of the embers as soon as the flames are gone.
const EMBER_AFTERGLOW: float = 0.55
const LOUD_DB: float = -10.0
const DOUSE_SECONDS: float = 0.6
## After the lullaby.
const DOZE_SECONDS: float = 100.0
const DOZE_INTENSITY: float = 0.3
const DOZING_PROMPT: String = "Snuff the sleeping fire"

const LIT_LINES: Array[String] = [
	"The fire returns, pretending it never left.",
	"Fwoomp. A technical term.",
	"The logs were just resting. Now they are resting, but on fire.",
	"You could have used a match. You will never use a match.",
]
const SNUFFED_LINES: Array[String] = [
	"The fire goes wherever fires go. Probably somewhere warm.",
	"Dark, cool, faintly smoky. Like you, on a good evening.",
	"The fire has been let off early.",
	"The window has noticed. Give it a minute.",
]

const WAKE_LINE: String = "The fire stretches, and pretends that it was only resting its embers."

@export var lit: bool = true

## How much fire there is, from 0 to 1.
var intensity: float = 0.0:
	set(value):
		intensity = maxf(value, 0.0)
		_apply_intensity()

## Wind on the flames, from 0 to 1.
var gust: float = 0.0:
	set(value):
		gust = value
		if is_node_ready():
			_flame_material.set_shader_parameter("gust", gust)

var _busy: bool = false
## Whether what happens to the fire is the player's own doing.
var _mine: bool = true
var _change: Tween
var _ember_heat: float = 0.0
var _doused: float = 0.0
var _doze: Tween
var _flame_material: ShaderMaterial
var _ember_material: ShaderMaterial

@onready var _interactable: Interactable = $Interactable
@onready var _flames: MeshInstance3D = %Flames
@onready var _kindling: Node3D = %Kindling
@onready var _light: FlickerLight = %FireLight
@onready var _sparks: GPUParticles3D = %Sparks
@onready var _burst: GPUParticles3D = %Burst
@onready var _smoke: GPUParticles3D = %Smoke
@onready var _crackle: AudioStreamPlayer3D = %Crackle
@onready var _ignite_sound: AudioStreamPlayer3D = %IgniteSound
@onready var _snuff_sound: AudioStreamPlayer3D = %SnuffSound
@onready var _douse_sound: AudioStreamPlayer3D = %DouseSound
@onready var _yawn_sound: AudioStreamPlayer3D = %YawnSound


func _ready() -> void:
	add_to_group(SmokeShape.HEARTH_GROUP)
	_flame_material = _flames.material_override as ShaderMaterial
	_ember_material = (%Embers as MeshInstance3D).material_override as ShaderMaterial
	_interactable.interacted.connect(toggle)
	($Waterable as Waterable).watered.connect(_on_watered)
	($Bump as Bump).bumped.connect(_on_bumped)
	Events.melody_played.connect(_on_melody_played)
	Events.slow_changes_skipped.connect(_wake)
	lit = bool(Progress.recall("fire_lit", lit))
	Progress.saving.connect(func() -> void: Progress.remember("fire_lit", lit))
	_ember_heat = 1.0 if lit else 0.0
	intensity = 1.0 if lit else 0.0
	Party.room.share(self, {&"light": [], &"snuff": [], &"drown": [], &"doze": []})
	_crackle.play()
	_finish(lit)


func _process(delta: float) -> void:
	var target: float = minf(intensity, 1.0)
	var rate: float = 1.0 if target > _ember_heat else 1.0 / EMBER_COOL_SECONDS
	_ember_heat = move_toward(_ember_heat, target, rate * delta)
	_ember_material.set_shader_parameter("emission_energy", EMBER_GLOW * _ember_heat * _ember_heat)


func fire_position() -> Vector3:
	return _flames.global_position + Vector3.UP * 0.3


func toggle() -> void:
	if _busy:
		return
	_begin()
	if lit:
		Events.spell_requested.emit(Wand.GUST, _kindling, Party.room.ask.bind(self, &"snuff"))
	else:
		Events.spell_requested.emit(Wand.SPARK, _kindling, Party.room.ask.bind(self, &"light"))


func perform(action: StringName, _args: Array, mine: bool) -> void:
	if action == &"doze":
		_fall_asleep()
		return
	if (action == &"light") == lit:
		# Somebody else was faster.
		_finish(lit)
		return
	_begin()
	_mine = mine
	match action:
		&"light":
			_catch_fire()
		&"snuff":
			_blow_out()
		&"drown":
			_drown()


func shared_state() -> Dictionary:
	return {"dozing": is_dozing()}


func take_state(state: Dictionary) -> void:
	if state["dozing"]:
		_fall_asleep()


## Nothing else may happen to the fire until _finish().
func _begin() -> void:
	if _doze:
		_doze.kill()
		_doze = null
	_busy = true
	_interactable.enabled = false


func is_dozing() -> bool:
	return _doze != null


func _on_melody_played(melody: MelodyData) -> void:
	if melody.id == &"lullaby" and not Party.shown.is_echo:
		Party.room.ask(self, &"doze")


func _fall_asleep() -> void:
	if not lit or _busy:
		return
	if _doze:
		_doze.kill()
	_yawn_sound.play()
	_interactable.prompt = DOZING_PROMPT
	# One long stretch, then down like a dog.
	_doze = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_doze.tween_property(self, "intensity", 1.45, 1.1)
	_doze.tween_property(self, "intensity", DOZE_INTENSITY, 2.6)
	_doze.tween_interval(DOZE_SECONDS)
	_doze.tween_callback(_wake)


func _wake() -> void:
	if not _doze:
		return
	_doze.kill()
	_doze = null
	_interactable.prompt = "Snuff the fire"
	create_tween().tween_property(self, "intensity", 1.0, 3.0).set_trans(Tween.TRANS_SINE)
	Events.remarked.emit(WAKE_LINE)


## A log shifts.
func _on_bumped(_push: Vector3, _strength: float) -> void:
	if lit and not _busy:
		_burst.restart()


## Water puts it out, the unmagical way.
func _on_watered(seconds: float) -> void:
	_doused = _doused + seconds if lit and not _busy else 0.0
	if _doused >= DOUSE_SECONDS:
		_doused = 0.0
		Party.room.ask(self, &"drown")


## A small flame in the kindling, then all of it at once, then it settles.
func _catch_fire() -> void:
	_ignite_sound.play()
	# What is left of the last smoke would hang in the new flames.
	_smoke.hide()
	_burst.restart()
	var tween: Tween = _new_change()
	tween.tween_property(self, "intensity", 0.3, 0.22).from(0.04).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "intensity", 1.28, 0.38).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self, "intensity", 1.0, 0.6).set_ease(Tween.EASE_IN_OUT)
	tween.tween_callback(_finish.bind(true))
	tween.tween_callback(_report.bind(LIT_LINES))


## The wind lays the flames flat; they flap, almost come back, and are gone.
func _blow_out() -> void:
	_snuff_sound.play()
	_burst.restart()
	var tween: Tween = _new_change()
	tween.tween_property(self, "gust", 1.0, GUST_SECONDS)
	tween.parallel().tween_property(self, "intensity", 0.8, GUST_SECONDS)
	tween.tween_property(self, "intensity", 0.38, 0.16)
	tween.tween_property(self, "intensity", 0.5, 0.10)
	tween.tween_property(self, "intensity", 0.0, 0.26)
	_end_dark(tween, SNUFFED_LINES)


func _drown() -> void:
	_douse_sound.play()
	var tween: Tween = _new_change()
	tween.tween_property(self, "intensity", 0.0, 0.7)
	_end_dark(tween, SNUFFED_LINES)


func _end_dark(tween: Tween, lines: Array[String]) -> void:
	tween.tween_callback(_smoke.show)
	tween.tween_callback(_smoke.restart)
	tween.tween_callback(func() -> void: create_tween().tween_property(self, "_ember_heat", EMBER_AFTERGLOW, 0.3))
	tween.tween_callback(set.bind("gust", 0.0))
	tween.tween_interval(0.15)
	tween.tween_callback(_finish.bind(false))
	tween.tween_callback(_report.bind(lines))


## The fire can only do one thing at a time.
func _new_change() -> Tween:
	if _change:
		_change.kill()
	gust = 0.0
	_change = create_tween().set_trans(Tween.TRANS_SINE)
	return _change


## Remarks and the Grimoire are for whoever did it.
func _report(lines: Array[String]) -> void:
	if _mine:
		Events.happened.emit(&"fire_lit" if lit else &"fire_out")
		Events.remarked.emit(lines.pick_random())


func _finish(now_lit: bool) -> void:
	lit = now_lit
	_busy = false
	_interactable.enabled = true
	_interactable.prompt = "Snuff the fire" if lit else "Light the fire"
	Events.fire_changed.emit(lit)


func _apply_intensity() -> void:
	if not is_node_ready():
		return
	_flames.visible = intensity > 0.01
	_flame_material.set_shader_parameter("intensity", intensity)
	# Light goes a little before the last flames do.
	_light.intensity = pow(intensity, 1.4)
	_sparks.emitting = intensity > 0.5
	_crackle.volume_db = linear_to_db(clampf(intensity, 0.0, 1.0)) + LOUD_DB

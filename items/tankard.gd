class_name Tankard
extends HeldItem
## Hold to drink. Empties over a few gulps; the keg refills it.
##
## The beer stays level while the mug does not, and swings after every movement. A shader
## bends it into place, from numbers that are worked out here and in Slosh.

const GULPS: float = 5.0
const GULP_SECONDS: float = 0.85
const BUZZ_PER_GULP: float = 0.07
## Heights of the beer. The bottom of the mug is thick.
const EMPTY_Y: float = 0.051
const FULL_Y: float = 0.131

## A fresh head settles to a thin layer, in about two minutes.
const FOAM_LEFT: float = 0.24
const SETTLE_SECONDS: float = 45.0
## Lace on the wood dries up more slowly.
const LACE_SECONDS: float = 240.0
## Beer in so small a mug swings about twice a second.
const SWING: float = 13.0
const SWING_DAMPING: float = 2.6

## Among mice the same gulp sounds far too large.
const GULP_DB: Vector2 = Vector2(0.0, 3.0)
const GULP_DB_BELOW: Vector2 = Vector2(-16.0, -14.0)
const SIGH_DB: Vector2 = Vector2(-6.0, 3.0)
const SIGH_DB_BELOW: Vector2 = Vector2(-20.0, -18.0)

const FINISHED_LINES: Array[String] = [
	"Empty. The tankard looks at you with quiet understanding.",
	"That was the good beer. They are all the good beer.",
	"You have hydrated, in the traditional sense.",
	"The bottom of the tankard. An underrated view.",
]

## From 0 (empty) to 1 (full).
var fill: float = 0.0:
	set(value):
		var before: float = fill
		fill = clampf(value, 0.0, 1.0)
		# Foam comes with the pouring, and a little goes with every gulp.
		foam = clampf(foam + maxf(fill - before, 0.0) * 1.3 - maxf(before - fill, 0.0) * 0.25, 0.0, 1.0)
		if is_node_ready():
			_show_fill()

## From 0 (flat) to 1 (just poured).
var foam: float = 0.0

var _gulp_timer: float = 0.0
var _mark: float = 0.0
var _sticks: float = 0.0
var _slosh: Slosh

@onready var _beer: Node3D = %Beer
@onready var _top: ShaderMaterial = (%BeerTop as MeshInstance3D).material_override
@onready var _lace: ShaderMaterial = (%Lace as MeshInstance3D).material_override
@onready var _gulp_sound: AudioStreamPlayer3D = %GulpSound
@onready var _sigh_sound: AudioStreamPlayer3D = %SighSound


func _ready() -> void:
	Events.slow_changes_skipped.connect(_settle.bind(1000.0))
	_slosh = Slosh.new(global_position, SWING, SWING_DAMPING)
	_show_fill()


func _process(delta: float) -> void:
	super(delta)
	if fill <= 0.0 and _sticks <= 0.0:
		return
	_slosh.move(global_position, minf(delta, 1.0 / 30.0))
	_settle(delta)
	_show_fill()


## Where a pour should land.
func beer_surface() -> Vector3:
	return _beer.global_position


func use() -> void:
	super()
	if fill <= 0.0:
		Events.remarked.emit("Empty. The keg is right there, being patient.")
		return
	raised = true
	_gulp_timer = 0.15


func stop_using() -> void:
	super()
	if raised:
		_lower()


## The mug tips further back as it empties.
func pose() -> Transform3D:
	var held_pose: Transform3D = super()
	var tip: float = deg_to_rad(38.0) * (1.0 - fill) * smoothstep(0.6, 1.0, lift)
	return held_pose * Transform3D(Basis(Vector3.RIGHT, tip), Vector3.ZERO)


func _held_process(delta: float) -> void:
	if not raised or lift < 1.0:
		return
	_gulp_timer -= delta
	if _gulp_timer > 0.0:
		return
	_gulp_timer = GULP_SECONDS
	_gulp_sound.pitch_scale = randf_range(0.92, 1.08)
	_play(_gulp_sound, GULP_DB, GULP_DB_BELOW)
	_slosh.stir = 1.0
	var after: float = maxf(roundf(fill * GULPS) - 1.0, 0.0) / GULPS
	create_tween().tween_property(self, "fill", after, GULP_SECONDS * 0.6)
	Events.buzz_added.emit(&"beer", BUZZ_PER_GULP)
	if is_zero_approx(after):
		_lower()
		Events.beer_finished.emit()
		Events.remarked.emit(FINISHED_LINES.pick_random())


func amount() -> float:
	return fill


func imitate(shown: float, _variety: String) -> void:
	if shown < fill - 0.02 and raised and not _gulp_sound.playing:
		_play(_gulp_sound, GULP_DB, GULP_DB_BELOW)
		_slosh.stir = 1.0
	if not is_equal_approx(shown, fill):
		fill = shown


func _lower() -> void:
	raised = false
	_play(_sigh_sound, SIGH_DB, SIGH_DB_BELOW)


## Loudness, and the most of it from close by.
func _play(sound: AudioStreamPlayer3D, usual: Vector2, below: Vector2) -> void:
	var loud: Vector2 = below if MouseClub.is_below(global_position) else usual
	sound.volume_db = loud.x
	sound.max_db = loud.y
	sound.play()


func _show_fill() -> void:
	var level: float = lerpf(EMPTY_Y, FULL_Y, fill)
	_beer.visible = fill > 0.01
	_beer.position.y = level
	if fill > 0.01:
		# Wherever the foam has been, some of it stays.
		var reached: float = level + 0.012 * foam
		if reached > _mark:
			_mark = reached
			_sticks = 1.0
	for material: ShaderMaterial in [_top, _lace]:
		_slosh.show_in(material, level)
	_top.set_shader_parameter("foam", foam)
	_lace.set_shader_parameter("mark", _mark)
	_lace.set_shader_parameter("sticks", _sticks)


func _settle(seconds: float) -> void:
	foam = FOAM_LEFT + (foam - FOAM_LEFT) * exp(-seconds / SETTLE_SECONDS) if foam > FOAM_LEFT else foam
	_sticks = maxf(_sticks - seconds / LACE_SECONDS, 0.0)
	if _sticks <= 0.0:
		_mark = 0.0

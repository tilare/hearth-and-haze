class_name Teacup
extends HeldItem
## Hold to sip. Each sip deepens the mood of the leaf that is in it.
##
## The tea stays level while the cup does not, like the beer in the tankard. Each leaf leaves
## its own petals on it, and its own light in it.

const LEAVES: String = "res://tea/leaves"
const SIPS: float = 5.0
const SIP_SECONDS: float = 1.15
const EMPTY_Y: float = 0.014
const FULL_Y: float = 0.080
## Tea in so narrow a cup swings faster than beer, and calms down sooner.
const SWING: float = 16.0
const SWING_DAMPING: float = 3.4
const EMPTY_LINES: Array[String] = [
	"Empty, apart from some leaves with opinions about the future.",
	"The cup is empty. The kettle is a short walk and a long wait away.",
]

## From 0 (empty) to 1 (full).
var fill: float = 0.0:
	set(value):
		fill = clampf(value, 0.0, 1.0)
		if is_node_ready():
			_show_tea()
## What is, or last was, in the cup.
var tea: TeaData:
	set(value):
		tea = value
		if is_node_ready():
			_show_tea()

var _sip_in: float = 0.0
var _slosh: Slosh

@onready var _surface: MeshInstance3D = %Tea
@onready var _liquid: ShaderMaterial = _surface.material_override
@onready var _dregs: Node3D = %Dregs
@onready var _steam: GPUParticles3D = %CupSteam
@onready var _sip_sound: AudioStreamPlayer3D = %SipSound


func _ready() -> void:
	_slosh = Slosh.new(global_position, SWING, SWING_DAMPING)
	_show_tea()


func _process(delta: float) -> void:
	super(delta)
	if fill <= 0.0:
		return
	_slosh.move(global_position, minf(delta, 1.0 / 30.0))
	_slosh.show_in(_liquid, _level())


func use() -> void:
	super()
	if fill <= 0.0:
		Events.remarked.emit(EMPTY_LINES.pick_random())
		return
	raised = true
	_sip_in = 0.15


func stop_using() -> void:
	super()
	raised = false


## Tips further back as it empties.
func pose() -> Transform3D:
	var tip: float = deg_to_rad(34.0) * (1.0 - fill) * smoothstep(0.6, 1.0, lift)
	return super() * Transform3D(Basis(Vector3.RIGHT, tip), Vector3.ZERO)


func _held_process(delta: float) -> void:
	# At the mouth, steam would only hide the tea.
	_steam.emitting = fill > 0.05 and not raised
	if not raised or lift < 1.0:
		return
	_sip_in -= delta
	if _sip_in > 0.0:
		return
	_sip_in = SIP_SECONDS
	_sip_sound.pitch_scale = randf_range(0.93, 1.08)
	_sip_sound.play()
	_slosh.stir = 1.0
	var after: float = maxf(roundf(fill * SIPS) - 1.0, 0.0) / SIPS
	create_tween().tween_property(self, "fill", after, SIP_SECONDS * 0.6)
	Events.tea_sipped.emit(tea, 1.0 / SIPS)
	if is_zero_approx(after):
		raised = false
		Events.happened.emit(tea.state())
		Events.remarked.emit(tea.finished)


func amount() -> float:
	return fill


func variety() -> String:
	return tea.resource_path.get_file().get_basename() if tea else ""


func imitate(shown: float, leaf: String) -> void:
	if leaf != variety() and "%s.tres" % leaf in ResourceLoader.list_directory(LEAVES):
		tea = load(LEAVES.path_join(leaf + ".tres")) as TeaData
	if shown < fill - 0.02 and raised and not _sip_sound.playing:
		_sip_sound.play()
		_slosh.stir = 1.0
	if not is_equal_approx(shown, fill):
		fill = shown


## Something fell into it.
func splash(strength: float) -> void:
	_slosh.stir = maxf(_slosh.stir, strength)


func _level() -> float:
	return lerpf(EMPTY_Y, FULL_Y, fill)


func _show_tea() -> void:
	_surface.visible = fill > 0.01
	_slosh.show_in(_liquid, _level())
	_dregs.visible = tea != null and fill < 0.2
	_steam.emitting = fill > 0.05
	if tea:
		_liquid.set_shader_parameter("liquid", tea.liquid)
		_liquid.set_shader_parameter("petal", tea.tint)
		_liquid.set_shader_parameter("glitter", tea.motes)
		_liquid.set_shader_parameter("fizz", tea.vigor)
		(_steam.process_material as ParticleProcessMaterial).color = tea.steam

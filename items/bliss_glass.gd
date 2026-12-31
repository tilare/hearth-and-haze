class_name BlissGlass
extends HeldItem
## A glass of water that somebody dropped a Bliss Bomb into. Hold to drink; the last gulp is the
## one that counts. BlissDose drops the tablet and begins the trip.

## The last gulp is gone.
signal emptied

const GULPS: float = 4.0
const GULP_SECONDS: float = 0.8
const EMPTY_Y: float = 0.0135
const FULL_Y: float = 0.098
const SWING: float = 15.0
const SWING_DAMPING: float = 3.0
## How much water waits for a tablet. The rest is soda.
const WAITING: float = 0.35
## How long the bubbles take to calm down, and what is left of them.
const FIZZ_SECONDS: float = 7.0
const FIZZ_LEFT: float = 0.22
const WATER_LINE: String = "Water. Sensible, but there is a mouse with a pair of tongs right there."
## From the bottom up, for every shape there is. They look different, and that is all.
const COLORS: Dictionary[StringName, Array] = {
	&"star": [Color("ff2f7c"), Color("7a3cf0"), Color("22d0cc")],
	&"moon": [Color("3a46e0"), Color("8f5cf2"), Color("d9b8ff")],
	&"heart": [Color("ff7a1f"), Color("ff4668"), Color("ff9ecb")],
	&"mushroom": [Color("1fae9c"), Color("35c878"), Color("f2f0a0")],
	&"toad": [Color("5fae1c"), Color("c6d62a"), Color("ff9f43")],
	&"cat": [Color("d9561a"), Color("ffb02e"), Color("ff6fae")],
}

## From 0 (empty) to 1 (full).
var fill: float = 1.0:
	set(value):
		fill = clampf(value, 0.0, 1.0)
		if is_node_ready():
			_show_drink()
## Which tablet is in it, or nothing yet.
var shape: StringName = &"":
	set(value):
		shape = value if COLORS.has(value) else &""
		if is_node_ready():
			_show_drink()
## From water to the finished drink, and how much it bubbles.
var mixed: float = 0.0
var fizz: float = 0.0
## Whether the straw is in it. Every finished drink has one.
var has_straw: bool = false:
	set(value):
		has_straw = value
		if is_node_ready():
			_straw.visible = value

var _gulp_in: float = 0.0
var _slosh: Slosh

@onready var _drink: MeshInstance3D = %Drink
@onready var _liquid: ShaderMaterial = _drink.material_override
@onready var _straw: MeshInstance3D = %Straw
@onready var _gulp_sound: AudioStreamPlayer3D = %GulpSound


func _ready() -> void:
	_slosh = Slosh.new(global_position, SWING, SWING_DAMPING)
	_show_drink()


func _process(delta: float) -> void:
	super(delta)
	if fill <= 0.0:
		return
	fizz = lerpf(minf(fizz, 1.0), FIZZ_LEFT if shape else 0.0, 1.0 - exp(-delta / FIZZ_SECONDS))
	_slosh.move(global_position, minf(delta, 1.0 / 30.0))
	_slosh.show_in(_liquid, level())
	_liquid.set_shader_parameter("dyed", mixed)
	_liquid.set_shader_parameter("fizz", fizz)


func level() -> float:
	return lerpf(EMPTY_Y, FULL_Y, fill)


func use() -> void:
	super()
	if fill <= 0.0:
		return
	if not shape:
		Events.remarked.emit(WATER_LINE)
		return
	raised = true
	_gulp_in = 0.15


func stop_using() -> void:
	super()
	raised = false


## Tips further back as it empties.
func pose() -> Transform3D:
	var tip: float = deg_to_rad(40.0) * (1.0 - fill) * smoothstep(0.6, 1.0, lift)
	return super() * Transform3D(Basis(Vector3.RIGHT, tip), Vector3.ZERO)


func _held_process(delta: float) -> void:
	if not raised or lift < 1.0 or fill <= 0.0:
		return
	_gulp_in -= delta
	if _gulp_in > 0.0:
		return
	_gulp_in = GULP_SECONDS
	_gulp()
	var after: float = maxf(roundf(fill * GULPS) - 1.0, 0.0) / GULPS
	create_tween().tween_property(self, "fill", after, GULP_SECONDS * 0.6)
	if is_zero_approx(after):
		raised = false
		emptied.emit()


func _gulp() -> void:
	_gulp_sound.pitch_scale = randf_range(1.05, 1.2)
	_gulp_sound.play()
	_slosh.stir = 1.0


func amount() -> float:
	return fill


func variety() -> String:
	return shape


func imitate(shown: float, kind: String) -> void:
	if StringName(kind) != shape:
		shape = StringName(kind)
		mixed = 1.0 if shape else 0.0
		has_straw = shape != &""
	if shown < fill - 0.02 and raised and not _gulp_sound.playing:
		_gulp()
	if not is_equal_approx(shown, fill):
		fill = shown


## Something fell into it.
func splash() -> void:
	_slosh.stir = 1.0


## Clear water again, as much as waits for a tablet.
func refill() -> void:
	shape = &""
	has_straw = false
	mixed = 0.0
	fizz = 0.0
	create_tween().tween_property(self, "fill", WAITING, 0.9).from(0.0).set_trans(Tween.TRANS_SINE)


func _show_drink() -> void:
	_drink.visible = fill > 0.01
	_slosh.show_in(_liquid, level())
	if shape:
		_liquid.set_shader_parameter("low", COLORS[shape][0])
		_liquid.set_shader_parameter("middle", COLORS[shape][1])
		_liquid.set_shader_parameter("high", COLORS[shape][2])

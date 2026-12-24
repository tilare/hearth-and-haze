class_name Joint
extends Smokable
## Burns down as it is smoked. Gives clouds and a buzz rather than shapes.
##
## The paper keeps its size: a shader takes away what has burnt, and the ember sits there.

const BURN_PER_DRAW: float = 0.16
const BUZZ_PER_DRAW: float = 0.12
const SMOKE_COLOR: Color = Color(0.86, 0.88, 0.84)
## Length of the paper beyond the filter, in meters.
const PAPER_LENGTH: float = 0.092
const PAPER_FROM: float = -0.027
const STUB: float = 0.18
## The twist at the end burns first.
const TIP: float = -0.131
const LIGHT_SECONDS: float = 0.5

const FINISHED_LINES: Array[String] = [
	"Down to the roach. It served with distinction.",
	"That one is done. You are, on balance, also done.",
	"Gone. Time is a flat circle, and so is the ashtray.",
]

## From 1 (freshly rolled) to 0 (finished).
var left: float = 0.0:
	set(value):
		left = clampf(value, 0.0, 1.0)
		if is_node_ready():
			_show_length()

## A joint that was just rolled is lit once it is in the hand.
var _lit: float = 0.0

@onready var _paper: ShaderMaterial = (%Paper as MeshInstance3D).material_override


func _ready() -> void:
	super()
	_show_length()


func _process(delta: float) -> void:
	super(delta)
	if left >= 0.999 and not held:
		_lit = 0.0
	else:
		_lit = move_toward(_lit, 1.0, delta / LIGHT_SECONDS)
	_paper.set_shader_parameter("heat", _ember_energy)
	_paper.set_shader_parameter("lit", _lit)
	_ember.visible = _lit > 0.0


func is_finished() -> bool:
	return left <= 0.01


func _held_process(delta: float) -> void:
	if raised and charge > 0.0 and charge < 1.0:
		left -= BURN_PER_DRAW * delta / FULL_DRAW_SECONDS


func amount() -> float:
	return left


func imitate(shown: float, _variety: String) -> void:
	left = shown


func _can_draw() -> bool:
	return not is_finished()


func _exhale(amount: float) -> void:
	tricks.exhale_cloud(amount, SMOKE_COLOR)
	Events.buzz_added.emit(&"joint", BUZZ_PER_DRAW * amount)
	if is_finished():
		_curl.emitting = false
		Events.joint_finished.emit()
		Events.remarked.emit(FINISHED_LINES.pick_random())
		await get_tree().create_timer(1.2, false).timeout
		if held and is_finished():
			Events.put_away_requested.emit()


func _show_length() -> void:
	var front: float = lerpf(PAPER_FROM - PAPER_LENGTH * STUB, TIP, left)
	_paper.set_shader_parameter("front", front)
	_ember.position.z = front
	_ember.scale = Vector3.ONE * maxf(_radius_at(front) * 0.97, 0.0015)
	_curl.position.z = front


## The same cone as joint_radius() in dev/props33/make.py.
func _radius_at(z: float) -> float:
	var along: float = (PAPER_FROM - z) / PAPER_LENGTH
	if along <= 1.0:
		return lerpf(0.0065, 0.0112, maxf(along, 0.0))
	return lerpf(0.0112, 0.0021, smoothstep(1.0, 1.075, along))

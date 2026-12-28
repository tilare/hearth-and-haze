class_name ClubSpeaker
extends Node3D
## One of the two stacks beside the stage: a tin, a cigar box and a thimble. Every beat pushes the paper
## of the cones out, the parts jolt one after another, and whatever somebody left on top hops.

## How far a cone comes out, in its own radius, and how much it trembles while the bass rings.
const PUNCH: float = 0.17
const TREMBLE: float = 0.035
const TREMBLE_RATE: float = 150.0
## How each part takes the blow: up, in meters, tilted back, in degrees, and swollen.
const LIFT: Array[float] = [0.0025, 0.0050, 0.0075]
const TILT: Array[float] = [0.4, -1.1, 2.2]
const SWELL: float = 0.022
## Each part is a spring of its own, so the blow runs up the stack.
const STIFFNESS: Array[float] = [900.0, 620.0, 420.0]
const DAMPING: Array[float] = [16.0, 13.0, 10.0]
const BLOW: Array[float] = [34.0, 26.0, 20.0]
## Bass has to rise by this much to count as a blow.
const RISES: float = 0.25
const GRAVITY: float = 0.75
const HOP: Vector2 = Vector2(0.055, 0.13)
const SPIN: float = 9.0
const DUST_FROM: float = 0.55

var _parts: Array[Node3D] = []
var _rest: Array[Vector3] = []
var _cones: Array[Node3D] = []
var _cone_rest: Array[Vector3] = []
var _push: Array[float] = [0.0, 0.0, 0.0]
var _speed: Array[float] = [0.0, 0.0, 0.0]
var _things: Array[Node3D] = []
var _thing_rest: Array[Vector3] = []
var _height: Array[float] = []
var _rise: Array[float] = []
var _bass: float = 0.0
var _out: float = 0.0

@onready var _dust: GPUParticles3D = $Dust


func _ready() -> void:
	for part: Node3D in [$Low, $Mid, $Top]:
		_parts.append(part)
		_rest.append(part.position)
	for cone: Node3D in [$Low/Cone, $Mid/ConeA, $Mid/ConeB]:
		_cones.append(cone)
		_cone_rest.append(cone.position)
	for thing: Node in $Loose.get_children():
		_things.append(thing as Node3D)
		_thing_rest.append((thing as Node3D).position)
		_height.append(0.0)
		_rise.append(0.0)


## Once a frame, with how hard the bass hits right now.
func live(bass: float, delta: float) -> void:
	var step: float = minf(delta, 1.0 / 30.0)
	var blow: float = bass - _bass
	if blow > RISES:
		_hit(bass)
	_bass = bass
	# Out at once, back like a breath.
	_out = maxf(bass, _out * exp(-9.0 * step))
	var tremble: float = sin(Time.get_ticks_msec() * 0.001 * TREMBLE_RATE) * TREMBLE * _out
	for index: int in _cones.size():
		var cone: Node3D = _cones[index]
		cone.position = _cone_rest[index] + Vector3.BACK * (_out * PUNCH - 0.05 + tremble) * cone.scale.x * (1.0 if index == 0 else 0.7)
	for index: int in _parts.size():
		_speed[index] += (-_push[index] * STIFFNESS[index] - _speed[index] * DAMPING[index]) * step
		_push[index] += _speed[index] * step
		var part: Node3D = _parts[index]
		var push: float = _push[index]
		var below: float = LIFT[index - 1] * maxf(_push[index - 1], 0.0) if index else 0.0
		part.position = _rest[index] + Vector3.UP * (LIFT[index] * maxf(push, 0.0) + below)
		part.rotation.x = deg_to_rad(-TILT[index] * push)
		part.scale = Vector3(1.0 + SWELL * push, 1.0 - SWELL * 0.6 * push, 1.0 + SWELL * push)
	_let_hop(step)


func _hit(strength: float) -> void:
	for index: int in _speed.size():
		_speed[index] += BLOW[index] * strength
	for index: int in _things.size():
		if _height[index] <= 0.001:
			_rise[index] = randf_range(HOP.x, HOP.y) * strength
	if strength > DUST_FROM:
		_dust.amount_ratio = remap(strength, DUST_FROM, 1.0, 0.4, 1.0)
		_dust.restart()


func _let_hop(step: float) -> void:
	for index: int in _things.size():
		_rise[index] -= GRAVITY * step
		_height[index] += _rise[index] * step
		if _height[index] <= 0.0:
			_height[index] = 0.0
			_rise[index] = maxf(-_rise[index] * 0.25 - 0.01, 0.0)
		else:
			_things[index].rotate_y(SPIN * step * (1.0 if index % 2 else -1.0))
		_things[index].position = _thing_rest[index] + Vector3.UP * (_height[index] + LIFT[1] * maxf(_push[1], 0.0))

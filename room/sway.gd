class_name Sway
extends Node3D
## Something that hangs. The origin is the nail; whatever hangs from it goes below.
## It swings in the air of the room, and further when pushed.

const GRAVITY: float = 9.8
const LARGEST_SWING: float = 1.1
## Air pushes less than a hand, and light things turn into the wind.
const AIR_PUSH: float = 7.0
## The player's head brushes against it this close to the weight, in meters.
const TOUCH_REACH: float = 0.38
const TOUCH_PUSH: float = 40.0
## A heavy landing shakes it through the beams.
const LANDING_REACH: float = 8.0
const LANDING_SWING: float = 0.16

## Meters from the nail to the middle of the weight.
@export var length: float = 0.4
## How far the wind moves it.
@export var lightness: float = 1.0
@export var damping: float = 0.9

## Swing around X and Z, in radians, and its speed.
var _swing: Vector2 = Vector2.ZERO
var _speed: Vector2 = Vector2.ZERO
var _rest: Basis
var _parent_basis: Basis
var _player: Player


func _ready() -> void:
	_rest = basis
	Events.landed.connect(_on_landed)
	_parent_basis = (get_parent() as Node3D).global_basis.orthonormalized()


func _process(delta: float) -> void:
	# Steady even when a frame takes long.
	var step: float = minf(delta, 0.05)
	var air: Vector3 = _parent_basis.inverse() * Wind.at(global_position + Vector3.DOWN * length)
	var push: Vector2 = Vector2(-air.z, air.x) * AIR_PUSH * lightness
	_brush(step)
	_speed += (push - _swing * GRAVITY / length - _speed * damping) * step
	_swing = (_swing + _speed * step).limit_length(LARGEST_SWING)
	basis = Basis(Vector3.RIGHT, _swing.x) * Basis(Vector3.BACK, _swing.y) * _rest


## Heads and hanging things: the hanging thing gives way.
func _brush(step: float) -> void:
	if not _player:
		_player = get_tree().get_first_node_in_group(Player.GROUP) as Player
		return
	_give_way(_player.head_position(), _player.velocity, step)
	for guest: Guest in Party.guests():
		if is_instance_valid(guest) and guest.visible:
			_give_way(guest.body.state.eyes, guest.body.state.velocity, step)


func _give_way(head: Vector3, velocity: Vector3, step: float) -> void:
	var weight: Vector3 = global_position - global_basis.orthonormalized().y * length
	var away: Vector3 = weight - head
	var overlap: float = TOUCH_REACH - away.length()
	if overlap <= 0.0:
		return
	away.y = 0.0
	nudge((away.normalized() * TOUCH_PUSH * overlap + velocity * 1.5) * step)


func _on_landed(place: Vector3, speed: float) -> void:
	var near: float = 1.0 - place.distance_to(global_position) / LANDING_REACH
	if near > 0.0:
		var turn: float = randf() * TAU
		_speed += Vector2(cos(turn), sin(turn)) * near * speed * LANDING_SWING


## Pushes it, as if something with this velocity (m/s, world space) brushed past.
func nudge(velocity: Vector3) -> void:
	var local: Vector3 = _parent_basis.inverse() * velocity
	_speed += Vector2(-local.z, local.x) / length

class_name Hands
extends Node3D
## Holds one item in front of the camera. Items float to the hand and back home.

enum State { EMPTY, TAKING, HOLDING, RETURNING }

const TAKE_SECONDS: float = 0.55
const RETURN_SECONDS: float = 0.8
const SWAY: float = 0.035
const MAX_SWAY: float = 0.1
## Radians of turn per meter of sway, so a held thing leans into the movement.
const SWAY_TURN: float = 1.7
## How far walking, and a landing, move what is in the hand.
const STRIDE_SWING: Vector2 = Vector2(0.007, 0.005)
const LANDING_WEIGHT: float = 0.55
## Its place is this far above or below: it is there again without crossing the floor.
const ELSEWHERE: float = 6.0

@export var tricks: SmokeTricks

var state: State = State.EMPTY
var home: ItemHome

var _pending: ItemHome
var _from: Transform3D
var _blend: float = 0.0
var _time: float = 0.0
var _sway: Vector2
var _last_look: Vector2
## Leaning in, reading or casting a spell, so the item waits out of view.
var _leaning: bool = false
var _reading: bool = false
var _casting: bool = false
## How far the item is lowered out of view, from 0 to 1.
var _lowered: float = 0.0
## Ignore the button until it is released, e.g. after clicking in a menu.
var _ignore_use: bool = false

@onready var _take_sound: AudioStreamPlayer = %TakeSound
@onready var _return_sound: AudioStreamPlayer = %ReturnSound


func _ready() -> void:
	Events.item_requested.connect(take)
	Events.put_away_requested.connect(put_away)
	Events.lean_changed.connect(func(lean: LeanIn) -> void: _leaning = lean != null)
	Events.reading_changed.connect(func(reading: bool) -> void: _reading = reading)
	Events.casting_changed.connect(func(casting: bool) -> void: _casting = casting)


func _unhandled_input(event: InputEvent) -> void:
	if state != State.HOLDING or _is_occupied():
		return
	if event.is_action_pressed("put_away"):
		put_away()
	elif event.is_action_pressed("shape_next"):
		home.item.scroll(1)
	elif event.is_action_pressed("shape_previous"):
		home.item.scroll(-1)
	elif event is InputEventKey:
		home.item.handle_key(event as InputEventKey)


func _process(delta: float) -> void:
	_update_sway(delta)
	_lowered = move_toward(_lowered, 1.0 if _is_occupied() else 0.0, delta * 3.0)
	if state == State.EMPTY:
		return
	var item: HeldItem = home.item
	match state:
		State.TAKING:
			_blend = minf(_blend + delta / TAKE_SECONDS, 1.0)
			item.global_transform = _arc(_from, _held_transform(item), 0.08)
			if _blend >= 1.0:
				state = State.HOLDING
		State.HOLDING:
			# Polled, so letting go is noticed even if it happened while paused.
			var down: bool = _is_using()
			if down != item.in_use:
				if down:
					item.use()
				else:
					item.stop_using()
			item.global_transform = _held_transform(item)
		State.RETURNING:
			_blend = 1.0 if _is_elsewhere() else minf(_blend + delta / RETURN_SECONDS, 1.0)
			item.global_transform = _arc(_from, home.global_transform, 0.25)
			if _blend >= 1.0:
				_arrive_home()


## Nothing in it, on its way to it, or in front of it.
func is_free() -> bool:
	return state == State.EMPTY and not _is_occupied()


func take(new_home: ItemHome) -> void:
	if new_home == home:
		return
	if state != State.EMPTY:
		_pending = new_home
		_send_home()
		return
	home = new_home
	state = State.TAKING
	_blend = 0.0
	home.give()
	_from = home.item.global_transform
	home.item.reparent(self)
	home.item.tricks = tricks
	home.item.set_held(true)
	_take_sound.play()
	Events.hinted.emit(home.item.hint)


## Empties the hand, also dropping any item waiting its turn.
func put_away() -> void:
	_pending = null
	_send_home()


func _send_home() -> void:
	if state != State.HOLDING and state != State.TAKING:
		return
	if home.item.in_use:
		home.item.stop_using()
	home.item.set_held(false)
	state = State.RETURNING
	_blend = 0.0
	_from = home.item.global_transform
	_return_sound.play()


func _arrive_home() -> void:
	var old: ItemHome = home
	home = null
	state = State.EMPTY
	old.receive()
	if _pending:
		var next: ItemHome = _pending
		_pending = null
		take(next)


func _held_transform(item: HeldItem) -> Transform3D:
	var breath: Vector3 = Vector3(sin(_time * 0.9) * 0.003, sin(_time * 1.8) * 0.004, 0.0)
	var loose: float = 1.0 - item.lift * 0.8
	var offset: Vector3 = Vector3(_sway.x, _sway.y, 0.0) * loose + breath
	var stride: Vector2 = tricks.player.stride()
	offset += Vector3(sin(stride.x + 0.6) * STRIDE_SWING.x, -sin(stride.x * 2.0) * STRIDE_SWING.y, 0.0) * stride.y * loose
	offset.y += tricks.player.dip() * LANDING_WEIGHT * loose
	var turn: Vector3 = Vector3(-_sway.y, _sway.x, -_sway.x * 0.6) * SWAY_TURN * loose
	offset += Vector3(0.0, -0.45, 0.1) * smoothstep(0.0, 1.0, _lowered)
	return global_transform * Transform3D(Basis.IDENTITY, offset) * _turned(item.pose(), turn)


## Leans the item without moving it off its place.
func _turned(pose: Transform3D, turn: Vector3) -> Transform3D:
	return Transform3D(Basis.from_euler(turn) * pose.basis, pose.origin)


func _is_occupied() -> bool:
	return _leaning or _reading or _casting


func _is_using() -> bool:
	var pressed: bool = Input.is_action_pressed("use_item")
	if _is_occupied() or Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
		_ignore_use = true
	elif not pressed:
		_ignore_use = false
	return pressed and not _ignore_use


func _arc(from: Transform3D, to: Transform3D, height: float) -> Transform3D:
	var weight: float = smoothstep(0.0, 1.0, _blend)
	var between: Transform3D = from.interpolate_with(to, weight)
	between.origin.y += sin(weight * PI) * height * tricks.player.size
	return between


func _is_elsewhere() -> bool:
	return absf(home.global_position.y - global_position.y) > ELSEWHERE


## Items trail slightly behind when looking around.
func _update_sway(delta: float) -> void:
	_time += delta
	var euler: Vector3 = global_basis.get_euler()
	var look: Vector2 = Vector2(euler.y, euler.x)
	var turned: Vector2 = Vector2(angle_difference(_last_look.x, look.x), look.y - _last_look.y)
	_last_look = look
	var target: Vector2 = Vector2(turned.x, -turned.y) * SWAY / maxf(delta, 0.001)
	_sway = _sway.lerp(target.limit_length(MAX_SWAY), 1.0 - exp(-7.0 * delta))

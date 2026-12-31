class_name Player
extends CharacterBody3D
## First-person movement: a slow, weighty stroll, and even slower sitting.
## The body moves in physics steps; the head turns every frame, uninterpolated.

enum State { WALKING, SITTING_DOWN, SEATED, GETTING_UP, LEANING_IN, LEANING, LEANING_OUT }

const WALK_SPEED: float = 2.1
const HURRY_SPEED: float = 3.5
const CROUCH_SPEED: float = 1.1
const ACCELERATION: float = 9.0
const DECELERATION: float = 11.0
const AIR_ACCELERATION: float = 3.0
## Reaches about 0.55 m: enough for a stool, then the table.
const JUMP_VELOCITY: float = 3.3
## Stairs: whatever is in this group is walked up without a jump, up to this height and this fast.
const STEPS: StringName = &"steps"
## Edges of a pool in this group can also be climbed from the water by walking on.
const WAY_OUT: StringName = &"way_out"
const STEP_HEIGHT: float = 0.34
const POOL_EDGE: float = 0.85
const CLIMB_SPEED: float = 2.0
const CLIMB_DEPTH: float = 0.16
## Leaning on the edge this long means wanting out.
const CLIMB_PATIENCE: float = 0.3
## Water slows down, and carries whoever is too small to stand in it.
const WADE_SPEED: float = 0.5
const WADE_JUMP: float = 3.7
const SINK_SPEED: float = 1.6
const FLOAT_EYES: float = 0.13
## Radians per pixel at sensitivity 1.
const MOUSE_SENSITIVITY: float = 0.0018
const MAX_PITCH: float = deg_to_rad(88.0)

## Slower than this into something is only leaning on it.
const BUMP_SPEED: float = 1.0
const BUMP_GAP: float = 0.35
## Falls slower than this are steps, not landings.
const LANDING_SPEED: float = 1.6
## The knees: how far a landing dips the view, and how it comes back up.
const DIP_PUSH: float = 0.16
const DIP_PULL: float = 130.0
const DIP_DAMPING: float = 17.0
const GROUP: StringName = &"player"

const STAND_HEIGHT: float = 1.7
const CROUCH_HEIGHT: float = 1.0
const EYE_DROP: float = 0.1
## How small the odd mushroom of Wisecaps makes the player, and how lightly the small fall.
## As small as whoever lives behind the small door.
const TINY_SIZE: float = 0.09
## Everything they do is as small as they are: steps, speed and jumps. Things fall a little faster
## than that, or a jump would take forever.
const TINY_SPEED: float = TINY_SIZE
const TINY_GRAVITY: float = 0.15
const TINY_JUMP: float = 0.116
## Ears so close to the floor hear their own feet far too well.
const TINY_STEP_DB: float = -20.0
const USUAL_STEP_DB: float = -6.0
const TINY_FOV: float = 13.0
## On Wisecaps the view widens by so many degrees, and that comes and goes by so many.
const DEPTH_FOV: Vector2 = Vector2(6.0, 6.5)
## This much of `shrink` is enough to be as small as possible.
const TINY_FROM: float = 0.75
## The size changes no faster than this many times over in a second.
const SHRINK_RATE: float = 2.6
## How slim the body gets. Slimmer than that, and it would slip through gaps nobody has checked.
const TINY_RADIUS: float = 0.05
## In the small house and the club, where all is known, somebody tiny is as slim as they look.
const SLIM_RADIUS: float = 0.028
## How far growing may push somebody aside, in one frame.
const SHOVES: Array[float] = [0.015, 0.04]
## How fast somebody is brought out who has no room to grow at all, and where that is done: in the tower.
const EDGE_SPEED: float = 0.9
const TOWER_RADIUS: float = 5.5
const CROUCH_RATE: float = 9.0
## Eyes of somebody who had to sit down on the floor, and how slowly that happens.
const ADRIFT_HEIGHT: float = 0.95
const ADRIFT_RATE: float = 1.6

const BOB_HEIGHT: float = 0.022
const BOB_WIDTH: float = 0.014
const BOB_STRIDE: float = 4.2

const SIT_SECONDS: float = 1.15
const GET_UP_SECONDS: float = 0.8
const LEAN_SECONDS: float = 0.55
const STRIDE: float = 1.45
const NORMAL_FOV: float = 75.0
## In somebody's arms the eyes come to rest over their shoulder.
const EMBRACE_RATE: float = 5.0
const EMBRACE_SPEED: float = 1.6
const NESTLE: Vector3 = Vector3(0.09, 0.04, 0.03)
const NESTLE_PITCH: float = -0.12
## Lounging slowly narrows the view, like settling in.
const LOUNGE_FOV: float = 68.0

var state: State = State.WALKING
var crouching: bool = false
## Whoever crouches by a toggle stays down until the next press.
var _stays_down: bool = false
## Elsewhere, on Toad Venom: the body sits on the floor and only the head turns.
var adrift: bool = false
var seat: Seat
var lean_in: LeanIn
## Extra head tilt in radians, set by the buzz.
var lean: Vector3

## Factors on walking speed and jumping, set by tea.
var haste: float = 1.0
var spring: float = 1.0

## Size compared to a sober wizard.
var size: float = 1.0
## Set where the ways are narrow, see SLIM_RADIUS.
var slim: bool = false
## Height of the water the feet are in, set by whatever holds the water.
var water_level: float = -INF

## In somebody's arms: where to stand and which way to face, and how much of it is there.
var _embraced: bool = false
var _embrace_at: Vector3
var _embrace_yaw: float = 0.0
var _embrace: float = 0.0
var _bob_phase: float = 0.0
var _bob_strength: float = 0.0
var _spawn: Transform3D
var _gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity"))
var _room_shape: CapsuleShape3D = CapsuleShape3D.new()

## Which way the seat faced a moment ago.
var _seat_yaw: float = 0.0
var _blend: float = 0.0
var _roll: float = 0.0
var _from_eye: Vector3
var _from_yaw: float
var _from_pitch: float
## Where the eyes return to after leaning in.
var _home_eye: Vector3
var _home_yaw: float
var _home_pitch: float
var _walked: float = 0.0
var _bumped_ago: float = BUMP_GAP
var _dip: float = 0.0
var _dip_speed: float = 0.0
## Holding the Grimoire open. The body stays where it is.
var _reading: bool = false
## What is left of a step: so much up, then so much ahead.
var _climb_up: float = 0.0
var _climb_over: float = 0.0
var _climb_way: Vector3
var _pushing: float = 0.0
var _on_steps: bool = false
## 1 while on the floor, and falling back to 0 after getting up from it.
var _rising: float = 0.0

@onready var _collider: CollisionShape3D = $Collider
@onready var _capsule: CapsuleShape3D = _collider.shape
@onready var _usual_radius: float = _capsule.radius
@onready var _head: Node3D = $Head
@onready var _camera: Camera3D = $Head/Camera
@onready var _usual_near: float = _camera.near
## What hangs before the eyes, and where. A camera itself cannot be scaled.
@onready var _before_eyes: Dictionary[Node3D, Transform3D] = _things_before_eyes()
@onready var _step_sound: AudioStreamPlayer3D = %StepSound


func _ready() -> void:
	add_to_group(GROUP)
	_spawn = global_transform
	Events.seat_requested.connect(sit)
	Events.lean_requested.connect(lean_to)
	Events.lean_ended.connect(stop_leaning)
	Events.reading_changed.connect(func(reading: bool) -> void: _reading = reading)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if _reading:
		return
	if state == State.SEATED and event.is_action_pressed("jump") and not adrift:
		var why: String = seat.stay.call() if seat.stay.is_valid() else ""
		if why:
			Events.remarked.emit(why)
		else:
			get_up()
		return
	if state == State.LEANING_IN or state == State.LEANING:
		if event.is_action_pressed("put_away") or event.is_action_pressed("interact"):
			stop_leaning()
		else:
			lean_in.handle_input(event)
		return
	var motion: InputEventMouseMotion = event as InputEventMouseMotion
	if not motion or Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return
	# The mouse moves the quill then.
	if _reading:
		return
	if (state == State.WALKING or state == State.SEATED) and not _embraced:
		var turn: Vector2 = motion.relative * MOUSE_SENSITIVITY * Settings.mouse_sensitivity
		_head.rotation.y = wrapf(_head.rotation.y - turn.x, -PI, PI)
		_head.rotation.x = clampf(_head.rotation.x - turn.y, -MAX_PITCH, MAX_PITCH)


func _physics_process(delta: float) -> void:
	if state != State.WALKING:
		return
	_update_size(delta)
	_update_height()

	if _embraced:
		_lean_in_arms(delta)
		return
	if _climb_over > 0.0:
		_climb(delta)
		return
	var steady: bool = is_on_floor()
	if is_wading():
		steady = _float(delta) or steady
	elif not steady:
		velocity.y -= _gravity * _tiny_scale(TINY_GRAVITY) * delta
	var jumps: bool = Input.is_action_just_pressed("jump") and not crouching and not _reading and not adrift and not Party.in_menu
	if steady and jumps:
		velocity.y = (WADE_JUMP if is_wading() else JUMP_VELOCITY) * spring * _tiny_scale(TINY_JUMP)

	var input: Vector2 = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	if _reading or adrift or Party.in_menu:
		input = Vector2.ZERO
	var heading: Basis = Basis(Vector3.UP, global_rotation.y + _head.rotation.y)
	var target: Vector3 = heading * Vector3(input.x, 0.0, input.y) * _target_speed()
	target += Party.push_at(global_position)
	var rate: float = AIR_ACCELERATION
	if steady:
		rate = DECELERATION if target.is_zero_approx() else ACCELERATION
	var flat: Vector3 = Vector3(velocity.x, 0.0, velocity.z).move_toward(target, rate * _tiny_scale(TINY_SPEED) * delta)
	velocity.x = flat.x
	velocity.z = flat.z
	if _finds_step(target, delta, jumps):
		return
	var before: Vector3 = velocity
	var in_air: bool = not is_on_floor()
	move_and_slide()
	if not is_wading():
		_notice_bumps(before, delta)
	# Going down stairs is not a landing, and water is soft.
	var soft: bool = is_wading() or (_on_steps and before.y > -JUMP_VELOCITY)
	if is_on_floor():
		_on_steps = _stands_on_steps()
	var fall: float = -before.y / _tiny_scale(TINY_JUMP)
	if in_air and is_on_floor() and fall > LANDING_SPEED and not soft:
		_dip_speed -= minf(fall, 8.0) * DIP_PUSH
		# Nothing in the room shakes when somebody that small comes down.
		if -before.y > LANDING_SPEED:
			Events.landed.emit(global_position, -before.y)
	_update_steps(delta)


func _process(delta: float) -> void:
	_update_fov(delta)
	if state == State.WALKING:
		_rising = 1.0 if adrift else move_toward(_rising, 0.0, delta * 0.3)
		var rate: float = lerpf(CROUCH_RATE, ADRIFT_RATE, _rising)
		_head.position.y = lerpf(_head.position.y, _eye_height(), 1.0 - exp(-rate * delta))
		if _embraced:
			var settles: float = 1.0 - exp(-EMBRACE_RATE * delta)
			_head.rotation.y = lerp_angle(_head.rotation.y, _embrace_yaw - global_rotation.y, settles)
			_head.rotation.x = lerpf(_head.rotation.x, NESTLE_PITCH, settles)
	elif lean_in:
		_update_leaning(delta)
	else:
		_update_seated(delta)
	_update_bob(delta)
	_camera.rotation = lean + Vector3(0.0, 0.0, _roll) + emotes().tilt
	_shrink_eyes()


## Hands, wand, book and mouth shrink toward the eyes: so they look the same to a tiny wizard,
## and do not reach through the floor.
func _shrink_eyes() -> void:
	if is_equal_approx(_camera.near, _usual_near * size):
		return
	_camera.near = _usual_near * size
	for thing: Node3D in _before_eyes:
		thing.transform = Transform3D(Basis.from_scale(Vector3.ONE * size), Vector3.ZERO) * _before_eyes[thing]


func _things_before_eyes() -> Dictionary[Node3D, Transform3D]:
	var things: Dictionary[Node3D, Transform3D] = {}
	for child: Node in $Head/Camera.get_children():
		if child is Node3D and not child is Interactor:
			things[child as Node3D] = (child as Node3D).transform
	return things


## Whatever one stands on turns, and the view with it.
func turn_along(angle: float) -> void:
	_head.rotation.y = wrapf(_head.rotation.y + angle, -PI, PI)


## The eyes in the measures of what hangs before them.
func view() -> Transform3D:
	return _camera.global_transform.scaled_local(Vector3.ONE * size)


## Whether the feet are under water.
func is_wading() -> bool:
	return state == State.WALKING and global_position.y < water_level - 0.05


## Sinking is slow, and the small are held up until their eyes are above water.
func _float(delta: float) -> bool:
	var above: float = minf(FLOAT_EYES, STAND_HEIGHT * size * 0.35)
	var lack: float = water_level + above - _eye_height() - global_position.y
	if lack > -0.01:
		velocity.y = move_toward(velocity.y, clampf(lack * 5.0, 0.0, 1.4), 24.0 * delta)
		return true
	if not is_on_floor():
		velocity.y = maxf(velocity.y - _gravity * 0.5 * delta, -SINK_SPEED)
	return false


## Something low enough in the way is climbed, if it is meant for that. The edge of a pool takes
## a moment of leaning on it, or a jump.
func _finds_step(target: Vector3, delta: float, jumps: bool) -> bool:
	var way: Vector3 = Vector3(target.x, 0.0, target.z).normalized()
	if way.is_zero_approx() or adrift or not (is_on_floor() or is_wading()):
		_pushing = 0.0
		return false
	var hit: KinematicCollision3D = KinematicCollision3D.new()
	if not test_move(global_transform, way * 0.06, hit):
		_pushing = 0.0
		return false
	var body: Node = hit.get_collider() as Node
	# Straight over it, even if one walks at it from the side.
	var over: Vector3 = -Vector3(hit.get_normal().x, 0.0, hit.get_normal().z).normalized()
	if not body or not body.is_in_group(STEPS) or absf(hit.get_normal().y) > 0.72 or over.dot(way) < 0.3:
		return false
	var highest: float = STEP_HEIGHT
	if is_wading():
		highest = POOL_EDGE
		_pushing += delta
		if not jumps and not (_pushing > CLIMB_PATIENCE and body.is_in_group(WAY_OUT)):
			return false
	var ahead: Vector3 = over * CLIMB_DEPTH
	if test_move(global_transform, Vector3.UP * highest):
		return false
	var above: Transform3D = global_transform.translated(Vector3.UP * highest)
	if test_move(above, ahead):
		return false
	var ground: KinematicCollision3D = KinematicCollision3D.new()
	if not test_move(above.translated(ahead), Vector3.DOWN * highest, ground):
		return false
	var rise: float = highest + ground.get_travel().y
	if rise < 0.02 or ground.get_normal().y < 0.4:
		return false
	_pushing = 0.0
	_climb_up = rise + 0.01
	_climb_over = CLIMB_DEPTH
	_climb_way = over
	velocity = Vector3.ZERO
	return true


func _climb(delta: float) -> void:
	var part: float = CLIMB_SPEED * delta
	if _climb_up > 0.0:
		move_and_collide(Vector3.UP * minf(part, _climb_up))
		_climb_up -= part
		return
	move_and_collide(_climb_way * minf(part, _climb_over))
	_climb_over -= part
	_on_steps = true
	if _climb_over <= 0.0:
		velocity = _climb_way * minf(_target_speed(), 1.2)


func _stands_on_steps() -> bool:
	for index: int in get_slide_collision_count():
		var body: Node = get_slide_collision(index).get_collider() as Node
		if body and body.is_in_group(STEPS):
			return true
	return false


## Whether the hands and eyes are free for the Grimoire.
func can_read() -> bool:
	return (state == State.WALKING or state == State.SEATED) and not adrift


## Hands empty, book closed, eyes away from any lens. What follows needs all of the head.
func set_adrift(value: bool) -> void:
	if adrift == value:
		return
	adrift = value
	if adrift:
		stop_leaning()
		Events.put_away_requested.emit()
	Events.adrift_changed.emit(adrift)


func sit(new_seat: Seat) -> void:
	if state != State.WALKING:
		return
	seat = new_seat
	_start_move(State.SITTING_DOWN)
	_climb_over = 0.0
	_collider.disabled = true
	velocity = Vector3.ZERO
	crouching = false
	_stays_down = false
	# The seat moves the body every frame, so interpolation would only add lag.
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	seat.occupied = true
	Events.seated_changed.emit(seat)


func get_up() -> void:
	if state != State.SEATED:
		return
	_start_move(State.GETTING_UP)
	seat.occupied = false
	Events.seated_changed.emit(null)


## Stands there and faces that way until let go of.
func embrace(at: Vector3, yaw: float) -> void:
	_embraced = true
	_embrace_at = at
	_embrace_yaw = yaw
	crouching = false
	_stays_down = false


func let_go() -> void:
	_embraced = false


func is_embraced() -> bool:
	return _embraced


func _lean_in_arms(delta: float) -> void:
	var way: Vector3 = (_embrace_at - global_position) * EMBRACE_RATE
	way = Vector3(way.x, 0.0, way.z).limit_length(EMBRACE_SPEED * size)
	velocity = Vector3(way.x, 0.0 if is_on_floor() else velocity.y - _gravity * _tiny_scale(TINY_GRAVITY) * delta, way.z)
	move_and_slide()


## Moves the eyes close to something while the body stays put.
func lean_to(target: LeanIn) -> void:
	if state != State.WALKING and not (state == State.SEATED and target.from_seat):
		Events.remarked.emit("Too comfortable to reach that from here.")
		return
	lean_in = target
	_start_move(State.LEANING_IN)
	_home_eye = _from_eye
	_home_yaw = _from_yaw
	_home_pitch = _from_pitch
	velocity = Vector3.ZERO
	lean_in.active = true
	Events.lean_changed.emit(lean_in)


func stop_leaning() -> void:
	if state != State.LEANING_IN and state != State.LEANING:
		return
	_start_move(State.LEANING_OUT)
	lean_in.active = false
	Events.lean_changed.emit(null)


func respawn() -> void:
	if lean_in:
		stop_leaning()
		_finish_leaning()
	if state != State.WALKING:
		if seat.occupied:
			seat.occupied = false
			Events.seated_changed.emit(null)
		_walk()
	global_transform = _spawn
	velocity = Vector3.ZERO
	_climb_over = 0.0
	_head.rotation = Vector3.ZERO
	reset_physics_interpolation()


## Somewhere else at once, unnoticed: speed, look and what is in the hand stay as they are.
func shift(way: Vector3) -> void:
	global_position += way
	reset_physics_interpolation()


func _start_move(new_state: State) -> void:
	state = new_state
	_blend = 0.0
	_from_eye = _head.global_position
	_from_yaw = _head.global_rotation.y
	_from_pitch = _head.rotation.x


func _update_seated(delta: float) -> void:
	var seconds: float = GET_UP_SECONDS if state == State.GETTING_UP else SIT_SECONDS
	_blend = minf(_blend + delta / seconds, 1.0)
	var weight: float = smoothstep(0.0, 1.0, _blend)
	var standing_eye: Vector3 = Vector3.UP * _eye_height()

	var settled: float = 1.0
	var eye: Vector3 = seat.eye.global_position
	match state:
		State.SITTING_DOWN:
			settled = weight
			eye = _from_eye.lerp(eye, weight)
			_set_look(lerp_angle(_from_yaw, seat.resting_yaw(), weight), lerpf(_from_pitch, seat.rest_pitch, weight))
		State.SEATED:
			var rest: float = seat.resting_yaw()
			var turned: float = angle_difference(_seat_yaw if seat.turns_along else rest, _head.global_rotation.y)
			_set_look(rest + clampf(turned, -seat.yaw_limit, seat.yaw_limit), _head.rotation.x)
		State.GETTING_UP:
			settled = 1.0 - weight
			eye = _from_eye.lerp(seat.exit.global_position + standing_eye, weight)

	_seat_yaw = seat.resting_yaw()
	global_position = eye - Vector3.UP * _head.position.y
	# Half the seat's tilt: enough to feel the sway, not enough to feel ill.
	_roll = seat.eye.global_basis.x.y * 0.5 * settled

	if _blend >= 1.0:
		if state == State.SITTING_DOWN:
			state = State.SEATED
		elif state == State.GETTING_UP:
			_walk()


func _update_leaning(delta: float) -> void:
	_blend = minf(_blend + delta / LEAN_SECONDS, 1.0)
	var weight: float = smoothstep(0.0, 1.0, _blend)
	var eye: Vector3 = _home_eye
	var yaw: float = _home_yaw
	var pitch: float = _home_pitch
	if state != State.LEANING_OUT:
		var view: Vector3 = lean_in.global_basis.get_euler()
		eye = lean_in.global_position
		yaw = view.y
		pitch = view.x
	_head.global_position = _from_eye.lerp(eye, weight)
	_set_look(lerp_angle(_from_yaw, yaw, weight), lerpf(_from_pitch, pitch, weight))
	if _blend < 1.0:
		return
	if state == State.LEANING_IN:
		state = State.LEANING
	elif state == State.LEANING_OUT:
		_finish_leaning()


## Back to standing, or to the chair.
func _finish_leaning() -> void:
	state = State.SEATED if seat else State.WALKING
	lean_in = null
	_head.position = Vector3(0.0, _head.position.y, 0.0)


func _update_fov(delta: float) -> void:
	var wide: float = TINY_FOV * Trips.amount(&"shrink")
	# What the player prefers, compared to the usual view.
	wide += Settings.field_of_view - NORMAL_FOV
	# The far side of the room comes and goes.
	wide += Trips.amount(&"depth") * Settings.head_sway * (DEPTH_FOV.x + DEPTH_FOV.y * sin(Time.get_ticks_msec() * 0.00023))
	var fov: float = NORMAL_FOV + wide
	var rate: float = 0.5
	if state == State.SEATED:
		fov = LOUNGE_FOV + wide
	elif lean_in:
		fov = NORMAL_FOV + wide if state == State.LEANING_OUT else lean_in.fov
		rate = 7.0
	_camera.fov = lerpf(_camera.fov, fov, 1.0 - exp(-rate * delta))


func get_viewport_camera() -> Camera3D:
	return _camera


func emotes() -> Emotes:
	return $Emotes as Emotes


## Whether the Grimoire is open before the eyes.
func is_reading() -> bool:
	return _reading


func tricks() -> SmokeTricks:
	return $Head/Camera/Mouth as SmokeTricks


## Where the eyes are, for things that hang in the way.
func head_position() -> Vector3:
	return _head.global_position


## How far along the current pair of steps the walk is, and how much it shows.
func stride() -> Vector2:
	return Vector2(_bob_phase * 0.5, _bob_strength)


func dip() -> float:
	return _dip


## Walking straight into something counts, brushing along it does not.
func _notice_bumps(before: Vector3, delta: float) -> void:
	_bumped_ago += delta
	if _bumped_ago < BUMP_GAP:
		return
	for index: int in get_slide_collision_count():
		var collision: KinematicCollision3D = get_slide_collision(index)
		var normal: Vector3 = collision.get_normal()
		var speed: float = -before.dot(normal)
		var body: Node3D = collision.get_collider() as Node3D
		if body and absf(normal.y) < 0.5 and speed > BUMP_SPEED:
			_bumped_ago = 0.0
			Events.bumped.emit(body, collision.get_position(), -normal * speed)
			return


## A footstep every stride.
func _update_steps(delta: float) -> void:
	if not is_on_floor():
		return
	_walked += Vector2(get_real_velocity().x, get_real_velocity().z).length() * delta
	if _walked > STRIDE * _tiny_scale(TINY_SPEED):
		_walked = 0.0
		if is_wading():
			return
		_step_sound.pitch_scale = lerpf(1.0, 1.5, inverse_lerp(1.0, TINY_SIZE, size))
		_step_sound.max_db = lerpf(USUAL_STEP_DB, TINY_STEP_DB, inverse_lerp(1.0, TINY_SIZE, size))
		_step_sound.play()
		Events.stepped.emit(global_position)


func _set_look(yaw: float, pitch: float) -> void:
	_head.rotation.y = wrapf(yaw - global_rotation.y, -PI, PI)
	_head.rotation.x = pitch


func _walk() -> void:
	state = State.WALKING
	seat = null
	_roll = 0.0
	_head.position.y = _eye_height()
	_collider.disabled = false
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_INHERIT
	reset_physics_interpolation()


func _target_speed() -> float:
	var speed: float = HURRY_SPEED if Input.is_action_pressed("hurry") else WALK_SPEED
	if crouching:
		speed = CROUCH_SPEED
	if is_wading():
		speed *= WADE_SPEED
	return speed * haste * _tiny_scale(TINY_SPEED)


## Blends from 1 at full size to `smallest` when tiny.
func _tiny_scale(smallest: float) -> float:
	return remap(size, TINY_SIZE, 1.0, smallest, 1.0)


func _eye_height() -> float:
	var height: float = CROUCH_HEIGHT if crouching or adrift else STAND_HEIGHT
	return minf(height - EYE_DROP, ADRIFT_HEIGHT if adrift else INF) * size


## Halving takes as long at any size, or the last bit would go by in a blink.
func _update_size(delta: float) -> void:
	var goal: float = pow(TINY_SIZE, smoothstep(0.0, TINY_FROM, Trips.amount(&"shrink")))
	size = exp(move_toward(log(size), log(goal), SHRINK_RATE * delta))


func _radius_for(some_size: float) -> float:
	return remap(some_size, TINY_SIZE, 1.0, _least_radius(), _usual_radius)


func _least_radius() -> float:
	return SLIM_RADIUS if slim else TINY_RADIUS


func _wants_to_crouch() -> bool:
	if not Settings.toggle_crouch:
		_stays_down = false
		return Input.is_action_pressed("crouch") and not Party.in_menu
	if not Party.in_menu:
		if Input.is_action_just_pressed("crouch"):
			_stays_down = not _stays_down
		elif Input.is_action_just_pressed("jump"):
			_stays_down = false
	return _stays_down


func _update_height() -> void:
	if _wants_to_crouch():
		crouching = true
	elif crouching and _has_room(STAND_HEIGHT * size):
		crouching = false
	var stature: float = CROUCH_HEIGHT if crouching else STAND_HEIGHT
	var height: float = maxf(stature * size, _radius_for(size) * 2.0 + 0.01)
	# Growing back waits until there is room, above and to the sides.
	if height > _capsule.height and not _has_room(height) and not _is_shoved_aside(height):
		size = minf(size, _size_of_body(stature))
		height = _capsule.height
		_edge_out()
	else:
		_capsule.radius = _radius_for(size)
	_capsule.height = height
	_collider.position.y = height * 0.5


## Whoever grows beside something is pushed away from it, a little at a time.
func _is_shoved_aside(height: float) -> bool:
	var here: Vector3 = global_position
	for far: float in SHOVES:
		for step: int in 8:
			global_position = here + Vector3.FORWARD.rotated(Vector3.UP, step * TAU / 8.0) * far
			if _has_room(height):
				return true
	global_position = here
	return false


## Between a cupboard and a wall no push is far enough: they are walked out toward the middle of the room.
func _edge_out() -> void:
	var flat: Vector3 = Vector3(global_position.x, 0.0, global_position.z)
	if flat.length() < TOWER_RADIUS and size < 1.0:
		move_and_collide(-flat.normalized() * EDGE_SPEED * get_physics_process_delta_time())


## The size that fits the body as it is.
func _size_of_body(stature: float) -> float:
	var by_radius: float = remap(_capsule.radius, _least_radius(), _usual_radius, TINY_SIZE, 1.0)
	return maxf(minf(by_radius, _capsule.height / stature), TINY_SIZE)


func _has_room(height: float) -> bool:
	# Slightly slimmer than the body, so touching a wall never blocks standing up.
	var slack: float = maxf(0.04 * size, 0.012)
	var radius: float = _radius_for(size)
	_room_shape.radius = radius - minf(slack * 0.75, radius * 0.4)
	_room_shape.height = maxf(height - slack, _room_shape.radius * 2.0)
	var query: PhysicsShapeQueryParameters3D = PhysicsShapeQueryParameters3D.new()
	query.shape = _room_shape
	query.transform = Transform3D(Basis.IDENTITY, global_position + Vector3.UP * (_room_shape.height * 0.5 + slack))
	query.collision_mask = collision_mask
	query.exclude = [get_rid()]
	return get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty()


func _update_bob(delta: float) -> void:
	var speed: float = 0.0
	if state == State.WALKING and is_on_floor():
		speed = Vector2(get_real_velocity().x, get_real_velocity().z).length() / _tiny_scale(TINY_SPEED)
	var bobbing: bool = Settings.head_bob and speed > 0.2
	_bob_strength = move_toward(_bob_strength, 1.0 if bobbing else 0.0, delta * 4.0)
	_bob_phase = fposmod(_bob_phase + speed * BOB_STRIDE * delta, TAU * 2.0)
	var step: float = minf(delta, 0.03)
	_dip_speed += (-_dip * DIP_PULL - _dip_speed * DIP_DAMPING) * step
	_dip += _dip_speed * step
	# Squared sines have no corners, so each step rolls into the next.
	var side: float = sin(_bob_phase * 0.5)
	var strength: float = smoothstep(0.0, 1.0, _bob_strength) * size
	_camera.position = Vector3(side * BOB_WIDTH, -side * side * BOB_HEIGHT, 0.0) * strength
	_camera.position += emotes().shift * size
	_embrace = move_toward(_embrace, 1.0 if _embraced else 0.0, delta * 1.3)
	_camera.position += NESTLE * smoothstep(0.0, 1.0, _embrace) * size
	if Settings.head_bob:
		_camera.position.y += _dip * size

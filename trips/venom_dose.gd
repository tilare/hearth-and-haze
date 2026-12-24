class_name VenomDose
extends Dose
## The flask comes to the player. Its brass toad wakes up, climbs out with the dipper, draws a
## thread of venom that snaps, holds out the drop, and goes back to being a stopper.

const COME_SECONDS: float = 0.75
const PULL_SECONDS: float = 0.95
const HOLD_SECONDS: float = 0.55
const GO_SECONDS: float = 0.8
## Out of the way of the eyes, but near them.
const AHEAD: float = 0.44
const BELOW: float = 0.15
## How far the flask comes along: it stays over its table.
const REACH: float = 0.60
const PULL_HEIGHT: float = 0.115
## The end of the dipper, from the foot of the stopper.
const TIP: float = -0.0585
## Where the venom stands in the flask.
const VENOM_TOP: float = 0.0455
const THREAD_RADIUS: float = 0.0042
const EYE_GLOW: float = 2.6

@export var flask: Node3D
@export var stopper: Node3D
@export var eyes: MeshInstance3D
@export var thread: MeshInstance3D

@onready var _stopper_home: Transform3D = stopper.transform
@onready var _flask_home: Transform3D = flask.transform
@onready var _glow: ShaderMaterial = eyes.material_override
@onready var _pull_sound: AudioStreamPlayer3D = $PullSound
@onready var _shut_sound: AudioStreamPlayer3D = $ShutSound


func _fetch_seconds() -> float:
	return COME_SECONDS + PULL_SECONDS + HOLD_SECONDS


func _fetch() -> void:
	_flask_home = flask.transform
	var near: Transform3D = _near_player()
	var coming: Tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	coming.tween_method(_float_flask.bind(_flask_home, near), 0.0, 1.0, COME_SECONDS)
	coming.parallel().tween_method(_open_eyes, 0.0, 1.0, 0.3).set_delay(COME_SECONDS * 0.6)
	await coming.finished
	_pull_sound.global_position = flask.global_position
	_pull_sound.play()
	var pulling: Tween = create_tween()
	pulling.tween_method(_pull, 0.0, 1.0, PULL_SECONDS)
	await pulling.finished
	thread.hide()
	morsel.show()
	var holding: Tween = create_tween()
	holding.tween_method(_hold_out, 0.0, 1.0, HOLD_SECONDS)
	await holding.finished
	# The drop is on its own from here; the flask sees to itself.
	_go_home(near)


## Between the table and the face, turned to it.
func _near_player() -> Transform3D:
	var parent: Node3D = flask.get_parent() as Node3D
	var camera: Camera3D = get_viewport().get_camera_3d()
	var home: Vector3 = parent.global_transform * _flask_home.origin
	var wish: Vector3 = camera.global_position - camera.global_basis.z * AHEAD + Vector3.DOWN * BELOW
	var place: Vector3 = home + (wish - home).limit_length(REACH)
	place.y = maxf(place.y, home.y + 0.06)
	var to_player: Vector3 = camera.global_position - place
	var facing: Basis = Basis(Vector3.UP, atan2(to_player.x, to_player.z))
	return parent.global_transform.affine_inverse() * Transform3D(facing, place)


func _float_flask(along: float, from: Transform3D, to: Transform3D) -> void:
	flask.transform = from.interpolate_with(to, along)
	flask.position.y += sin(along * PI) * 0.035


func _open_eyes(open: float) -> void:
	_glow.set_shader_parameter("emission_energy", EYE_GLOW * open)


func _pull(along: float) -> void:
	# It strains for a moment, pops out, and then climbs more and more slowly.
	var out: float = smoothstep(0.26, 1.0, along)
	out = 1.0 - (1.0 - out) * (1.0 - out)
	var strain: float = sin(along * 90.0) * (1.0 - smoothstep(0.2, 0.3, along))
	stopper.transform = _stopper_home * Transform3D(
			Basis.from_euler(Vector3(0.0, strain * 0.10 + sin(out * PI) * 0.5, strain * 0.05)), Vector3.UP * (PULL_HEIGHT * out))
	var bottom: float = VENOM_TOP
	var length: float = _stopper_home.origin.y + TIP + PULL_HEIGHT * out - bottom
	thread.visible = length > 0.004 and along < 0.9
	if thread.visible:
		var thin: float = THREAD_RADIUS * (1.0 - 0.8 * smoothstep(0.0, 0.10, length)) * (1.0 - smoothstep(0.80, 0.9, along) * 0.8)
		thread.transform = Transform3D(Basis.from_scale(Vector3(thin, length, thin)), Vector3(0.0, bottom, 0.0))
	_put_drop(smoothstep(0.5, 1.0, along), 0.0)
	morsel.visible = along > 0.5


## It leans over and lets the drop hang, which swells and trembles.
func _hold_out(along: float) -> void:
	var lean: float = smoothstep(0.0, 0.6, along)
	stopper.transform = _stopper_home * Transform3D(Basis(Vector3.RIGHT, -0.32 * lean),
			Vector3(0.0, PULL_HEIGHT + 0.006 * sin(along * PI), 0.022 * lean))
	_put_drop(1.0, sin(along * 26.0) * (1.0 - along))


func _put_drop(size: float, tremble: float) -> void:
	var tip: Vector3 = stopper.global_transform * Vector3(0.0, TIP - 0.012 * size, 0.0)
	var squeeze: float = 1.0 + tremble * 0.14
	morsel.global_transform = Transform3D(
			global_basis.orthonormalized() * Basis.from_scale(Vector3(1.0 / squeeze, squeeze, 1.0 / squeeze) * maxf(size, 0.02)), tip)


func _go_home(near: Transform3D) -> void:
	var there: Transform3D = stopper.transform
	var going: Tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	going.tween_method(func(along: float) -> void:
		stopper.transform = there.interpolate_with(Transform3D(_stopper_home.basis, _stopper_home.origin + Vector3.UP * PULL_HEIGHT * 0.8), along),
			0.0, 1.0, 0.3)
	going.tween_property(stopper, "transform", _stopper_home, 0.24).set_ease(Tween.EASE_IN)
	going.tween_callback(func() -> void:
		_shut_sound.global_position = flask.global_position
		_shut_sound.play())
	going.tween_method(_open_eyes, 1.0, 0.0, 0.4)
	going.parallel().tween_method(_float_flask.bind(near, _flask_home), 0.0, 1.0, GO_SECONDS)
	going.tween_callback(func() -> void: flask.transform = _flask_home)

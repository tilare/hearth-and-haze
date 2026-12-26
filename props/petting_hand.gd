class_name PettingHand
extends Node3D
## The wizard's left hand and arm, for stroking things. Palm down, fingers along -Z,
## the origin where the palm touches. The arm always runs back to the shoulder, so
## its open end is never in view.

## In the camera's space.
const SHOULDER: Vector3 = Vector3(-0.42, -0.52, 0.10)
const WAITING: Vector3 = Vector3(-0.36, -0.62, -0.22)
## How far the hand is raised halfway from one place to the next.
const ARC: float = 0.075
## From the wrist to the end of the sleeve, before it is stretched.
const ARM_LENGTH: float = WizardOwnArm.ARM_LENGTH * 0.78
## The hand turns this far inward at the wrist.
const WRIST_BEND: float = 0.22
## How much it stays level instead of following a slope.
const LEVELNESS: float = 0.3

## Where the current move began, in the camera's space.
var _from: Transform3D

@onready var _arm: WizardOwnArm = %Arm


func _ready() -> void:
	top_level = true
	hide()


## Remembers where the hand is, before it moves somewhere else.
func depart(camera: Transform3D) -> void:
	_from = camera.affine_inverse() * global_transform if visible else _waiting()
	show()


## Rests the hand on a surface, with the fingers pointing away from the shoulder.
func rest_on(point: Vector3, normal: Vector3, camera: Transform3D) -> void:
	_place(_on_surface(point, normal, camera), camera)


## Moves the hand through the air toward a surface. `along` runs from 0 to 1.
func reach_for(along: float, point: Vector3, normal: Vector3, camera: Transform3D) -> void:
	_travel(along, _on_surface(point, normal, camera), camera)


## Takes the hand out of view.
func withdraw(along: float, camera: Transform3D) -> void:
	_travel(along, camera * _waiting(), camera)
	visible = along < 1.0


func _travel(along: float, to: Transform3D, camera: Transform3D) -> void:
	var eased: float = smoothstep(0.0, 1.0, along)
	var pose: Transform3D = (camera * _from).orthonormalized().interpolate_with(to.orthonormalized(), eased)
	pose.origin += Vector3.UP * sin(eased * PI) * ARC
	_place(pose, camera)


func _waiting() -> Transform3D:
	return Transform3D(Basis(Vector3.RIGHT, 0.5), WAITING)


func _on_surface(point: Vector3, normal: Vector3, camera: Transform3D) -> Transform3D:
	var up: Vector3 = normal.lerp(Vector3.UP, LEVELNESS).normalized()
	var away: Vector3 = (point - camera * SHOULDER).slide(up)
	if away.length() < 0.01:
		away = (-camera.basis.z).slide(up)
	return Transform3D(Basis.looking_at(away.normalized(), up) * Basis(Vector3.UP, WRIST_BEND), point)


func _place(pose: Transform3D, camera: Transform3D) -> void:
	global_transform = pose
	# The arm always reaches back to the shoulder.
	var back: Vector3 = _arm.global_basis.inverse() * (camera * SHOULDER - _arm.wrist())
	if back.length() > 0.05:
		_arm.forearm = back
		_arm.stretch = maxf(back.length() - ARM_LENGTH, 0.0)
		_arm.arrange()

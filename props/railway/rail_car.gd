class_name RailCar
extends Node3D
## One car of the train. It stands on two axles, so it cuts the corners the way a real one does,
## and its wheels turn as far as it went. It faces +Z.

const WHEEL_RADIUS: float = 0.018

## Meters behind the middle of the engine.
@export var behind: float = 0.0
## Half the distance between the axles.
@export var axle: float = 0.04
@export var wheels: Array[Node3D] = []


## Puts it on a stretch of rails, so many meters along.
func stand(rails: PackedVector3Array, along: float, moved: float) -> void:
	var front: Vector3 = place_on(rails, along - behind + axle)
	var back: Vector3 = place_on(rails, along - behind - axle)
	var ahead: Vector3 = (front - back).normalized()
	transform = Transform3D(Basis(Vector3.UP.cross(ahead).normalized(), Vector3.UP, ahead).orthonormalized(), (front + back) * 0.5)
	for wheel: Node3D in wheels:
		wheel.rotate_object_local(Vector3.RIGHT, moved / WHEEL_RADIUS)


## The rails are a row of points a centimeter apart.
static func place_on(rails: PackedVector3Array, along: float) -> Vector3:
	var at: float = clampf(along * 100.0, 0.0, rails.size() - 1.001)
	var index: int = floori(at)
	return rails[index].lerp(rails[index + 1], at - index)


## Which way they lead there, evened out over a stretch as long as `span`, or every curve would
## turn a rider's head with a jerk.
static func way_on(rails: PackedVector3Array, along: float, span: float) -> Vector3:
	return (place_on(rails, along + span) - place_on(rails, along - span)).normalized()

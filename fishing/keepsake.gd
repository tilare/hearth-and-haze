class_name Keepsake
extends Node3D
## Where something from the end of the line ends up for good. Place it where the thing
## belongs, with the thing as its child. It is hidden until it was caught, and then
## floats here from the hook.

const GROUP: StringName = &"keepsakes"
const FLIGHT_SECONDS: float = 3.4
## Whatever belongs indoors comes in through the arch.
const ARCH: Vector3 = Vector3(0.0, 1.9, -5.6)

@export var data: CatchData
## What holds it on the wall, and has no business there without it.
@export var fitting: Node3D


func _ready() -> void:
	add_to_group(GROUP)
	visible = Progress.has(data.progress_id())
	if fitting:
		fitting.visible = visible
	Events.catch_landed.connect(_on_catch_landed)


func _on_catch_landed(caught: CatchData, from: Vector3) -> void:
	if caught != data or visible:
		return
	Progress.discover(data.progress_id())
	Events.happened.emit(&"keepsake")
	if CatchLibrary.of_kind(CatchData.Kind.KEEPSAKE).all(
			func(other: CatchData) -> bool: return not other.is_wanted()):
		Events.happened.emit(&"keepsakes_all")
	show()
	if fitting:
		fitting.show()
	_drift_in(from)


## For the debug menu: it is there at once. Says whether it was missing.
func add() -> bool:
	if visible:
		return false
	Progress.discover(data.progress_id())
	show()
	if fitting:
		fitting.show()
	return true


func _drift_in(from: Vector3) -> void:
	var rest: Transform3D = transform
	var goal: Vector3 = global_position
	var turned: Basis = global_basis
	var path: Curve3D = Curve3D.new()
	path.add_point(from)
	if goal.z > ARCH.z:
		path.add_point(ARCH, Vector3(0.0, 0.0, -1.2), Vector3(0.0, 0.1, 1.4))
	path.add_point(goal, Vector3.UP * 0.7)
	top_level = true
	var drift: Tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	drift.tween_method(func(along: float) -> void:
		var place: Vector3 = path.sample_baked(along * path.get_baked_length(), true)
		global_transform = Transform3D(turned.rotated(Vector3.UP, along * TAU * 2.0), place),
		0.0, 1.0, FLIGHT_SECONDS)
	drift.tween_callback(func() -> void:
		top_level = false
		transform = rest)

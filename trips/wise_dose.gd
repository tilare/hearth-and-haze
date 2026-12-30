class_name WiseDose
extends Dose
## The glass bell lifts itself off, the cap in front works itself out of the earth, and once it is on
## its way to the mouth the bell comes down again.

const LIFT_SECONDS: float = 0.75
const LIFT: Vector3 = Vector3(0.10, 0.27, -0.02)
const LEAN: float = -0.42
const PULL_SECONDS: float = 0.5
const PULL_HEIGHT: float = 0.05
## When the bell comes back, and how long that takes.
const WAITS: float = 1.0
const LOWER_SECONDS: float = 0.9

@export var bell: Node3D

@onready var _bell_home: Transform3D = bell.transform
@onready var _glass_sound: AudioStreamPlayer3D = $GlassSound


func _fetch_seconds() -> float:
	return LIFT_SECONDS + PULL_SECONDS


func _fetch() -> void:
	morsel.transform = _home
	morsel.show()
	_glass_sound.play()
	var lifting: Tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	lifting.tween_method(_lift, 0.0, 1.0, LIFT_SECONDS)
	await lifting.finished
	var pulling: Tween = create_tween()
	pulling.tween_method(_pull, 0.0, 1.0, PULL_SECONDS)
	await pulling.finished
	_lower()


## Straight up first, so that it clears the caps, and only then aside.
func _lift(along: float) -> void:
	var aside: float = smoothstep(0.55, 1.0, along)
	bell.transform = Transform3D(Basis(Vector3.BACK, LEAN * aside), _bell_home.origin + Vector3(LIFT.x * aside, LIFT.y * along, LIFT.z * aside))


func _pull(along: float) -> void:
	var out: float = smoothstep(0.35, 1.0, along)
	var wiggle: float = sin(along * 34.0) * (1.0 - out) * 0.16
	morsel.transform = Transform3D(Basis.from_euler(Vector3(wiggle, 0.0, wiggle * 0.7)) * _home.basis, _home.origin + Vector3.UP * PULL_HEIGHT * out)


func _lower() -> void:
	var lowering: Tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	lowering.tween_interval(WAITS)
	lowering.tween_method(_lift, 1.0, 0.0, LOWER_SECONDS)
	lowering.tween_callback(_glass_sound.play)

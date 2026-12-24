class_name TabDose
extends Dose
## One of the Prism Tabs in the tin comes loose and leaves an empty place. The tin remembers
## how many are left. After the last one it is full again, and nobody has ever seen how.

const LEFT_KEY: String = "prism_tabs"
const LOOSE_SECONDS: float = 0.55
const RISE: float = 0.05
const REFILLED_LINE: String = "The tin is full again. It would rather not say how."

@export var tabs: Node3D

## How many are in the tin.
var left: int:
	set(value):
		left = clampi(value, 0, tabs.get_child_count())
		# The nearest corner goes first, so the gap is in view.
		for index: int in tabs.get_child_count():
			(tabs.get_child(index) as Node3D).visible = index < left

@onready var _loose_sound: AudioStreamPlayer3D = $LooseSound


func _ready() -> void:
	super()
	left = int(Progress.recall(LEFT_KEY, tabs.get_child_count()))
	if left == 0:
		left = tabs.get_child_count()
	Progress.saving.connect(func() -> void: Progress.remember(LEFT_KEY, left))


func _fetch_seconds() -> float:
	return LOOSE_SECONDS


## It works itself loose, rises out of its place and shows itself from both sides.
func _fetch() -> void:
	var tab: Node3D = tabs.get_child(left - 1) as Node3D
	var place: Transform3D = global_transform.affine_inverse() * tab.global_transform
	morsel.transform = place
	_home = place
	left -= 1
	morsel.show()
	_loose_sound.play()
	var loose: Tween = create_tween().set_trans(Tween.TRANS_SINE)
	loose.tween_method(_wiggle.bind(place), 0.0, 1.0, LOOSE_SECONDS)
	await loose.finished


func _wiggle(along: float, place: Transform3D) -> void:
	var free: float = smoothstep(0.35, 1.0, along)
	var jolt: float = sin(along * 42.0) * (1.0 - free) * smoothstep(0.0, 0.15, along)
	var turned: Basis = Basis.from_euler(Vector3(jolt * 0.16 + free * 0.5, 0.0, jolt * 0.12))
	morsel.transform = Transform3D(turned * place.basis, place.origin + Vector3.UP * (free * RISE + absf(jolt) * 0.0012))


func _take_back() -> void:
	left += 1


func _on_trip_ended(ended: TripData) -> void:
	super(ended)
	if ended == trip and left == 0:
		left = tabs.get_child_count()
		Events.remarked.emit(REFILLED_LINE)

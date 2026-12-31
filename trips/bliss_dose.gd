class_name BlissDose
extends Dose
## The jar of Bliss Bombs on the bar of the club. Whoever asks gets one dropped into a glass by
## ClubFizzer, and has to drink all of it: the trip begins with the last gulp.

const SHAPES: Array[StringName] = [&"star", &"moon", &"heart", &"mushroom", &"toad", &"cat"]
const MODEL: String = "res://assets/models/wizard_props/bliss_%s.res"
const ASK: String = "Ask for a Bliss Bomb"
const TAKE: String = "Take the glass"
const NOBODY_HERE: String = "It is only passed around among those who are down here. There is nobody else."
const FALL_SECONDS: float = 0.16
const MIX_SECONDS: float = 1.8
const DISSOLVES: float = 1.5
## Time to put down an empty glass.
const PAUSE: float = 0.9
const FILLS_AFTER: float = 0.7

@export var glass_home: ItemHome
@export var fizzer: ClubFizzer

var _next: int = 0

@onready var _glass: BlissGlass = glass_home.item as BlissGlass
@onready var _model: MeshInstance3D = morsel as MeshInstance3D
@onready var _fizz: AudioStreamPlayer3D = $Fizz


func _ready() -> void:
	super()
	_next = randi() % SHAPES.size()
	_glass.fill = BlissGlass.WAITING
	_glass.emptied.connect(_on_emptied)
	glass_home.returned.connect(_on_returned)
	interactable.prompt = ASK


## Everybody drinks at their own pace, so nothing about it has to be shared but the offer.
func hand_out(_with: Array[Guest], for_player: bool, _plan: Dictionary) -> void:
	if for_player and interactable.enabled:
		take()


## Only those in the club are asked.
func reaches(eyes: Vector3) -> bool:
	return MouseClub.is_below(eyes)


func why_nobody() -> String:
	return NOBODY_HERE


func take(_plan: Dictionary = {}, _together: bool = false) -> void:
	if not Trips.offer(trip):
		return
	interactable.enabled = false
	if not _glass.shape:
		await _drop()
	interactable.prompt = TAKE
	# They may have walked off meanwhile.
	if not reaches(get_viewport().get_camera_3d().global_position):
		interactable.enabled = true
		return
	Events.item_requested.emit(glass_home)


## Another shape every time.
func _drop() -> void:
	var shape: StringName = SHAPES[_next]
	_next = (_next + 1 + randi() % (SHAPES.size() - 1)) % SHAPES.size()
	_model.mesh = load(MODEL % shape) as Mesh
	await fizzer.serve(_glass, shape, _fall.bind(shape))


## Out of the tongs, which are at `from`, and into the glass.
func _fall(from: Vector3, shape: StringName) -> void:
	morsel.transform = _home
	morsel.global_position = from
	morsel.show()
	var fall: Tween = create_tween()
	fall.tween_property(morsel, "global_position", _glass.to_global(Vector3.UP * _glass.level()), FALL_SECONDS) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await fall.finished
	_sound.play()
	_fizz.play()
	_glass.splash()
	_glass.shape = shape
	_glass.fizz = 1.0
	var mix: Tween = create_tween().set_parallel()
	mix.tween_property(_glass, "mixed", 1.0, MIX_SECONDS)
	mix.tween_property(morsel, "scale", Vector3.ONE * 0.05, DISSOLVES).set_trans(Tween.TRANS_SINE)
	mix.tween_property(morsel, "rotation:y", morsel.rotation.y + PI, DISSOLVES)
	# It goes along with the glass, which is pushed under the spout meanwhile.
	mix.tween_method(func(share: float) -> void:
		morsel.global_position = _glass.to_global(Vector3.UP * lerpf(BlissGlass.EMPTY_Y + 0.012, BlissGlass.EMPTY_Y, share)), 0.0, 1.0, DISSOLVES)
	await mix.finished
	morsel.hide()


func _on_emptied() -> void:
	if Trips.offer(trip):
		var again: bool = Trips.is_again(trip)
		Events.remarked.emit(trip.again_lines.pick_random() if again else trip.taken_line)
		Trips.begin(trip)
		Events.happened.emit(&"bliss_again" if again else &"bliss_taken")
	await get_tree().create_timer(PAUSE).timeout
	if _glass.held:
		Events.put_away_requested.emit()


func _on_returned() -> void:
	if _glass.fill < 0.02:
		await get_tree().create_timer(FILLS_AFTER).timeout
		_glass.refill()
	interactable.prompt = TAKE if _glass.shape else ASK
	interactable.enabled = true

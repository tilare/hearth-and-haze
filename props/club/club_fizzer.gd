class_name ClubFizzer
extends Node3D
## Whoever mixes the Bliss Bombs, and her soda fountain. Asked for one, she takes a tablet out of the jar,
## holds it up to the light, drops it into the glass, fills that with soda and pushes it across. In
## between she polishes. Origin on the counter, with the mouse at +X. Everybody has a fountain of their
## own, like the drink.

signal asked

const SECONDS: float = 4.8
const TONGS: String = "res://assets/models/wizard_props/mousecup_fizz_%s.res"
## Shares of the way through one drink. ClubMouse's shader moves the paws at the same times.
const HAS_TABLET: float = 0.15
const LETS_GO: float = 0.49
const UNDER_SPOUT: Vector2 = Vector2(0.52, 0.58)
const PULLS: Vector2 = Vector2(0.57, 0.61)
const POURS: Vector2 = Vector2(0.60, 0.82)
const RELEASES: Vector2 = Vector2(0.80, 0.85)
const GETS_STRAW: float = 0.88
const PUSHES: Vector2 = Vector2(0.91, 1.0)
## Where the glass stands when the tablet falls, and under the spout: WELL in dev/props36/make_fizz.py.
const DROPS_AT: Vector3 = Vector3(0.0, 0.0044, -0.012)
const WELL: Vector3 = Vector3(0.0, 0.0044, 0.010)
const TIP: Vector3 = Vector3(0.0, 0.0285, -0.012)
## Where the glass climbs onto the slab, on its way from the guest.
const SLAB: Vector2 = Vector2(-0.046, -0.038)
const LEVER_DOWN: float = deg_to_rad(-48.0)
## The beam of soda breaks off at the end of the pouring and falls.
const BREAKS_OFF: float = 0.03
## Close enough to be looked at while there is time for it.
const NOTICES: float = 0.45

@export var polishing: Mesh
@export var tongs: Mesh

var _share: float = -1.0
var _glass: BlissGlass
var _holding: Mesh
var _drop: Callable
var _from: Transform3D
var _straw_is_in: bool = false
var _poured: bool = false

@onready var _mouse: ClubMouse = $Mouse
@onready var _talker: Talker = $Talker
@onready var _use: Interactable = $Interactable
@onready var _lever: Node3D = $Lever
@onready var _spout: Node3D = $Spout
@onready var _stream: Node3D = $Spout/Stream
@onready var _soda: AudioStreamPlayer3D = $Soda
@onready var _slide: AudioStreamPlayer3D = $Slide


func _ready() -> void:
	_use.interacted.connect(asked.emit)
	_stream.hide()
	_mouse.hold(polishing, false)


func say(topic: StringName) -> void:
	_talker.say_about(topic)


func is_busy() -> bool:
	return _share >= 0.0


## Makes one and is done when the glass is back in its place. `drop` is called with where the tablet falls from.
func serve(glass: BlissGlass, shape: StringName, drop: Callable) -> void:
	if is_busy():
		return
	_glass = glass
	_drop = drop
	_holding = load(TONGS % shape) as Mesh
	_from = glass.transform
	_straw_is_in = false
	_poured = false
	_share = 0.0
	_mouse.work(0.0)
	_mouse.turn_to(ClubMouse.Dance.FIZZ)
	say(&"bliss")
	# Goes on even if whoever asked has left, when nobody calls live() any more.
	while is_busy():
		await get_tree().process_frame
		_mix(get_process_delta_time())


## Once a frame, by the bar.
func live(delta: float) -> void:
	_mouse.notices = NOTICES if not is_busy() or _share > PUSHES.x else 0.0
	_mouse.live(Party.nearest_eyes(_mouse.global_position), delta, _talker.mouth)


func _mix(delta: float) -> void:
	var before: float = _share
	_share = minf(_share + delta / SECONDS, 1.0)
	_mouse.work(_share)
	if _share < LETS_GO:
		_mouse.hold(_holding if _share > HAS_TABLET else tongs, false)
	elif before < LETS_GO:
		_mouse.hold(tongs, false)
		_drop.call(to_global(TIP))
	_move_glass()
	_pour(before)
	if _share >= GETS_STRAW and not _straw_is_in:
		_straw_is_in = true
		_glass.has_straw = true
		_mouse.hold(null, false)
	if before < PUSHES.x and _share >= PUSHES.x:
		_slide.play()
	if _share >= 1.0:
		_share = -1.0
		_glass.transform = _from
		_mouse.turn_to(ClubMouse.Dance.POLISH)
		_mouse.hold(polishing, false)


## From where it waits into her reach, under the spout, and back to the guest.
func _move_glass() -> void:
	var waits: Vector3 = to_local((_glass.get_parent() as Node3D).to_global(_from.origin))
	var place: Vector3 = waits.lerp(DROPS_AT, smoothstep(0.22, 0.38, _share))
	place = place.lerp(WELL, smoothstep(UNDER_SPOUT.x, UNDER_SPOUT.y, _share))
	# A push at first, then it slides out.
	var pushed: float = 1.0 - pow(1.0 - clampf(inverse_lerp(PUSHES.x, PUSHES.y, _share), 0.0, 1.0), 2.5)
	place = place.lerp(waits, pushed)
	# Up onto the slab before it gets to its edge.
	place.y = lerpf(waits.y, WELL.y, smoothstep(SLAB.x, SLAB.y, place.x))
	_glass.global_position = to_global(place)


func _pour(before: float) -> void:
	var pulled: float = smoothstep(PULLS.x, PULLS.y, _share) * (1.0 - smoothstep(RELEASES.x, RELEASES.y, _share))
	_lever.rotation.z = LEVER_DOWN * pulled
	if before < POURS.x and _share >= POURS.x:
		_soda.play()
	if _share < POURS.x or _poured:
		return
	_glass.fill = lerpf(BlissGlass.WAITING, 1.0, clampf(inverse_lerp(POURS.x, POURS.y, _share), 0.0, 1.0))
	_glass.fizz = 1.0
	_glass.splash()
	var depth: float = _spout.to_local(_glass.to_global(Vector3.UP * _glass.level())).y * -1.0
	var top: float = depth * clampf(inverse_lerp(POURS.y, POURS.y + BREAKS_OFF, _share), 0.0, 1.0)
	_stream.visible = true
	_stream.position.y = -top
	_stream.scale.y = maxf(depth - top, 0.001)
	if _share >= POURS.y + BREAKS_OFF:
		_poured = true
		_stream.hide()

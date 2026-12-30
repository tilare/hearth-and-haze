class_name StarWhale
extends Node3D
## Once in every Star Tincture, while the land lies in pieces, a whale made of stars comes up between
## the islands, passes over the tower, and swims away. Everything about it follows from how far the
## trip is, so whoever takes the tincture together sees it together. Alone, one never knows when.

const GROUP: StringName = &"star_whale"
const TINCTURE: StringName = &"star_tincture"
const SECONDS: float = 54.0
## When it sets out, as a share of the peak.
const WHEN: Vector2 = Vector2(0.30, 0.52)
const WHEN_TOGETHER: float = 0.40
## Its way: up from below, over the tower, off toward the other side. East and west may trade places.
const FROM: Vector3 = Vector3(-150.0, -74.0, -215.0)
const OVER: Vector3 = Vector3(-7.0, 19.0, -9.0)
const TO: Vector3 = Vector3(175.0, 46.0, 150.0)
## It is nearest at half of the way; the song begins before that.
const SINGS_AT: Array[float] = [0.24, 0.52]
const STROKE: float = 1.15
const NOTICED: float = 0.8

var _begins: float = -1.0
var _side: float = 1.0
var _along: float = -1.0
var _seen: float = 0.0
var _look: ShaderMaterial

@onready var _body: MeshInstance3D = %Body
@onready var _song: AudioStreamPlayer3D = %Song
@onready var _wake: GPUParticles3D = %Wake


func _ready() -> void:
	add_to_group(GROUP)
	hide()
	_look = _body.mesh.surface_get_material(0) as ShaderMaterial
	_wake.emitting = false
	Events.trip_peaked.connect(_on_trip_peaked)


func _on_trip_peaked(trip: TripData) -> void:
	_begins = -1.0
	_seen = 0.0
	if trip.id != TINCTURE:
		return
	_begins = WHEN_TOGETHER if Trips.is_together() else randf_range(WHEN.x, WHEN.y)
	_side = 1.0 if Trips.is_together() else [-1.0, 1.0].pick_random() as float


## How far on its way it is, from 0 to 1, or -1 while it is not about.
func along() -> float:
	if _begins < 0.0 or not Trips.current or Trips.current.id != TINCTURE or Trips.opened() <= 0.0:
		return -1.0
	var share: float = (Trips.peak_progress() - _begins) * Trips.current.peak_seconds / SECONDS
	return share if share >= 0.0 and share < 1.0 else -1.0


## Comes at once, for tests, pictures and F1.
func call_now() -> void:
	if Trips.current and Trips.current.id == TINCTURE:
		_begins = Trips.peak_progress()


func _process(delta: float) -> void:
	var before: float = _along
	_along = along()
	visible = _along >= 0.0
	_wake.emitting = visible and _along > 0.05 and _along < 0.93
	if not visible:
		return
	var place: Vector3 = _place(_along)
	var ahead: Vector3 = _place(_along + 0.01) - place
	# It leans over a little to have a look at whoever is down there.
	var lean: float = 0.42 * _side * smoothstep(0.30, 0.48, _along) * smoothstep(0.72, 0.55, _along)
	global_transform = Transform3D(Basis.looking_at(ahead) * Basis(Vector3.BACK, lean), place)
	_look.set_shader_parameter("beat", _along * SECONDS * STROKE)
	_look.set_shader_parameter("gathered", smoothstep(0.0, 0.10, _along) * smoothstep(1.0, 0.88, _along) * Trips.opened())
	for at: float in SINGS_AT:
		if before < at and _along >= at and before >= 0.0:
			_song.pitch_scale = 1.0 if at == SINGS_AT[0] else 0.84
			_song.play()
	_notice(delta, place)


func _place(share: float) -> Vector3:
	# At half its pace while it is near.
	var off: float = share * 2.0 - 1.0
	share = 0.5 + 0.5 * off * (0.45 + 0.55 * off * off)
	var pull: Vector3 = OVER * 2.0 - (FROM + TO) * 0.5
	var place: Vector3 = FROM.lerp(pull, share).lerp(pull.lerp(TO, share), share)
	return Vector3(place.x * _side, place.y, place.z)


func _notice(delta: float, place: Vector3) -> void:
	if _seen < 0.0 or _along < 0.2:
		return
	var camera: Camera3D = get_viewport().get_camera_3d()
	if camera and camera.is_position_in_frustum(place):
		_seen += delta
		if _seen >= NOTICED:
			_seen = -1.0
			Events.happened.emit(&"star_whale")

class_name GreatTree
extends Node3D
## Once in every trip on Wisecaps a very old tree stands in the room again: roots run in along the
## threads, the trunk winds up out of the rug, the crown fills the roof below the orrery. It is only
## light, one can walk through it, and it thins out before the eyes. Then it lets go of its leaves.
## Everything about it follows from how far the trip is, so whoever took it together sees it together.

const GROUP: StringName = &"great_tree"
const MOMENT: StringName = &"great_tree"
const SECONDS: float = 52.0
## When it begins, as a share of the peak. By then the edges between things have melted (LivingRoom).
const WHEN: Vector2 = Vector2(0.38, 0.46)
const WHEN_TOGETHER: float = 0.42
## Shares of its time: grown up, letting go, gone.
const STANDS: float = 0.42
const LETS_GO: float = 0.64
const NOTICED: float = 0.40
const LIGHT: float = 2.6
## Whoever is further away than this, or below, does not see it.
const SEEN_WITHIN: float = 11.0

@export var grove: Grove

var _begins: float = -1.0
var _along: float = -1.0
var _noticed: bool = false
var _look: ShaderMaterial
var _leaf_look: ShaderMaterial

@onready var _wood: MeshInstance3D = $Wood
@onready var _leaves: MeshInstance3D = $Leaves
@onready var _light: OmniLight3D = $Light
@onready var _sound: AudioStreamPlayer3D = $Sound


func _ready() -> void:
	add_to_group(GROUP)
	hide()
	_look = _wood.material_override as ShaderMaterial
	_leaf_look = _leaves.material_override as ShaderMaterial
	Events.trip_peaked.connect(_on_trip_peaked)


func _on_trip_peaked(trip: TripData) -> void:
	_noticed = false
	_begins = -1.0
	if trip.effects.has(&"grove"):
		_begins = WHEN_TOGETHER if Trips.is_together() else randf_range(WHEN.x, WHEN.y)


## How far it is, from 0 to 1, or -1 while it is not there.
func along() -> float:
	if _begins < 0.0 or not Trips.current or Trips.grown() <= 0.0:
		return -1.0
	var share: float = (Trips.peak_progress() - _begins) * Trips.current.peak_seconds / SECONDS
	return share if share >= 0.0 and share < 1.0 else -1.0


## Comes at once, for tests, pictures and F1.
func call_now() -> void:
	if Trips.current and Trips.current.effects.has(&"grove"):
		_begins = Trips.peak_progress()
		_noticed = false


func _process(_delta: float) -> void:
	var before: float = _along
	_along = along()
	visible = _along >= 0.0
	if not visible:
		if before >= 0.0:
			grove.called = 0.0
			_sound.stop()
		return
	if before < 0.0:
		_sound.play()
	var grown: float = smoothstep(0.0, STANDS, _along)
	var gone: float = smoothstep(LETS_GO, 1.0, _along)
	var strength: float = Trips.grown() * clampf(Settings.trip_intensity, 0.0, 1.0)
	for look: ShaderMaterial in [_look, _leaf_look]:
		look.set_shader_parameter("grown", grown)
		look.set_shader_parameter("gone", gone)
		look.set_shader_parameter("strength", strength)
	_light.light_energy = LIGHT * strength * smoothstep(0.1, 0.9, grown) * (1.0 - gone)
	grove.called = strength * smoothstep(0.0, 0.12, _along) * (1.0 - gone)
	if not _noticed and _along > NOTICED:
		_noticed = true
		var camera: Camera3D = get_viewport().get_camera_3d()
		if camera and camera.global_position.distance_to(global_position) < SEEN_WITHIN:
			Events.happened.emit(MOMENT)

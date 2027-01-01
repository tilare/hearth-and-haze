class_name Mirror
extends Node3D
## A tall mirror by the orb. It shows the room, and somebody who is mostly the player,
## and who has opinions. Trips reach what it shows as well.
##
## The picture is the room seen from where the player's eyes would be behind the glass.
## The glass is the near end of that view, so nothing behind the mirror gets in the way.
##
## It is a second look at the whole room, so it is only drawn when the glass can be seen,
## only as large as the glass appears, and in plainer air than the room itself.

const GLASS: Vector2 = Vector2(0.80, 1.74)
## The reflection has a layer of its own, which only this camera sees, and leaves out
## the hands and words that only the player sees.
const REFLECTION_LAYER: int = 6
const OWN_EYES_LAYER: int = 7
const FARTHEST: float = 10.0
const NEAREST: float = 0.04
## Height of the picture, compared to that of the glass on the screen.
const SHARPNESS: float = 1.04
## The sizes it is drawn in, compared to the window. Changing between them has a price, so
## it gets smaller only once the next size would do with room to spare.
const SIZES: PackedFloat32Array = [0.16, 0.24, 0.36, 0.52, 0.74, 1.0]
const SLACK: float = 0.85
const TALLEST: float = 2000.0
## The glass is 40 by 87, and so is every picture, or whole pixels would squeeze it.
const PROPORTION: Vector2i = Vector2i(40, 87)
## From this size on lamps cast their full shadows in it.
const SHADOWS_FROM: float = 0.5
const SHADOWS: Vector2i = Vector2i(512, 1024)
## Below this size nobody can make out the shadows of lamps in it. And in all but the largest, nobody sees that
## models are only as fine as so many pixels.
const PLAIN_BELOW: float = 0.3
const COARSER: float = 2.0
## One wide field of bounced light covers the tower and looks the same as four fine ones.
const BOUNCE_CELL: float = 0.2
## Whatever can hide the mirror completely. Things one can look through or past do not count.
const SOLID: Array[StringName] = [&"Fireplace", &"Armchair", &"OrbAlcove", &"Wardrobe", &"Shell", &"Floor", &"Roof"]
## Places on the glass, by column and row, that are looked for behind solid things.
const PLACES: Vector2i = Vector2i(3, 5)
## One line in this many is an insult, and never two in a row.
const INSULT_SHARE: float = 0.25
## The prompt stays this long, and then leaves the view to whoever is in it.
const PROMPT_SECONDS: float = 2.5
const CHAT: StringName = &"chat"
const INSULT: StringName = &"insult"
## Look, weather and settings change these while the game runs.
const COPIED: Array[StringName] = [
	&"ambient_light_color", &"ambient_light_energy", &"fog_light_color", &"fog_density",
	&"fog_sky_affect", &"sdfgi_enabled", &"ssao_enabled",
]

## Whether the picture is being drawn.
var watched: bool = false

var _was_rude: bool = false
var _room_air: Environment
var _air: Environment
var _looked_at: bool = false
var _size: int = SIZES.size() - 1
## The place on the glass that was in plain view last time.
var _seen_place: int = 0
var _prompt_left: float = 0.0

@onready var _view: SubViewport = %View
@onready var _eye: Camera3D = %MirrorEye
@onready var _glass: MeshInstance3D = %Glass
@onready var _material: ShaderMaterial = _glass.material_override
@onready var _use: Interactable = $Interactable
@onready var _prompt: String = _use.prompt
@onready var _talker: Talker = $Talker


func _ready() -> void:
	_use.interacted.connect(_on_addressed)
	Events.focus_changed.connect(_on_focus_changed)
	_material.set_shader_parameter("picture", _view.get_texture())
	Settings.quality_changed.connect(_fit)
	get_tree().root.size_changed.connect(_fit)
	_fit()


func _process(delta: float) -> void:
	if _looked_at:
		_prompt_left -= delta
		if _prompt_left <= 0.0:
			_use.prompt = ""
	_give_voice()
	var camera: Camera3D = get_viewport().get_camera_3d()
	watched = _is_watched_by(camera)
	_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS if watched else SubViewport.UPDATE_DISABLED
	if not watched:
		return
	_copy_air()
	_choose_size(camera)
	_place_eye(camera.global_position)
	_material.set_shader_parameter("facets", Trips.amount(&"geometry"))
	_material.set_shader_parameter("rings", Trips.amount(&"ripples"))
	_material.set_shader_parameter("wobble", Trips.amount(&"breathing"))


## From where the picture in the glass is seen.
func eye_position() -> Vector3:
	return _eye.global_position


## Where the eyes would be on the other side of the glass, looking out through it.
func _place_eye(eyes: Vector3) -> void:
	var frame: Transform3D = _glass.global_transform.orthonormalized()
	var local: Vector3 = frame.affine_inverse() * eyes
	var away: float = maxf(local.z, NEAREST)
	_eye.global_transform = frame * Transform3D(Basis.looking_at(Vector3.BACK), Vector3(local.x, local.y, -away))
	# The camera's right is the glass's left.
	_eye.set_frustum(GLASS.y, Vector2(local.x, -local.y), away, 1600.0)


func _is_watched_by(camera: Camera3D) -> bool:
	# Nothing is visible to anybody who is elsewhere.
	if not camera or camera.cull_mask == 0:
		return false
	var local: Vector3 = _glass.to_local(camera.global_position)
	if local.z < 0.02 or local.length() > FARTHEST:
		return false
	for plane: Plane in camera.get_frustum():
		if _corners().all(func(corner: Vector3) -> bool: return plane.is_point_over(corner)):
			return false
	return _is_in_plain_view(camera.global_position)


func _corners() -> Array[Vector3]:
	var corners: Array[Vector3] = []
	for corner: Vector2 in [Vector2(-0.5, -0.5), Vector2(0.5, -0.5), Vector2(-0.5, 0.5), Vector2(0.5, 0.5)]:
		corners.append(_glass.to_global(Vector3(corner.x * GLASS.x, corner.y * GLASS.y, 0.0)))
	return corners


## Whether any place on the glass can be seen past the furniture. It begins with the one
## that could be seen last time, so nearly always a single look is enough.
func _is_in_plain_view(eyes: Vector3) -> bool:
	var count: int = PLACES.x * PLACES.y
	for step: int in count:
		var place: int = (_seen_place + step) % count
		var share: Vector2 = Vector2(float(place % PLACES.x) / (PLACES.x - 1), floorf(float(place) / PLACES.x) / (PLACES.y - 1)) - Vector2(0.5, 0.5)
		if not _is_blocked(eyes, _glass.to_global(Vector3(share.x * GLASS.x * 0.96, share.y * GLASS.y * 0.96, 0.02))):
			_seen_place = place
			return true
	return false


func _is_blocked(eyes: Vector3, place: Vector3) -> bool:
	var ray: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(eyes, place, 1)
	var passed: Array[RID] = []
	# Past the aquarium there may still be a wall.
	for _step: int in 6:
		ray.exclude = passed
		var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(ray)
		if not hit:
			return false
		var thing: Node = hit.collider as Node
		if thing.name in SOLID or thing.get_parent().name in SOLID:
			return true
		passed.append(hit.rid)
	return false


## The picture has the air of the room, but no tone of its own: the view it ends up in
## adds that.
func _copy_air() -> void:
	if not _air:
		_room_air = get_viewport().find_world_3d().environment
		if not _room_air:
			return
		_air = _room_air.duplicate() as Environment
		_air.sky = _room_air.sky
		_air.tonemap_mode = Environment.TONE_MAPPER_LINEAR
		_air.tonemap_exposure = 1.0
		_air.glow_enabled = false
		# None of this can be told apart in the glass, and together it cost more than the room in it.
		_air.ssr_enabled = false
		_air.ssil_enabled = false
		_air.volumetric_fog_enabled = false
		# The view it ends up in is brightened already.
		_air.adjustment_enabled = false
		_air.sdfgi_cascades = 1
		_air.sdfgi_min_cell_size = BOUNCE_CELL
		_eye.environment = _air
	for property: StringName in COPIED:
		_air.set(property, _room_air.get(property))


## As sharp as the screen, however far away the glass is.
func _choose_size(camera: Camera3D) -> void:
	var nearest: float = INF
	for corner: Vector3 in _corners():
		nearest = minf(nearest, -camera.to_local(corner).z)
	# Straight ahead the glass may be closer than any of its corners.
	nearest = clampf(nearest, 0.05, maxf(camera.global_position.distance_to(_glass.global_position), 0.05))
	var needed: float = SHARPNESS * GLASS.y / (nearest * 2.0 * tan(deg_to_rad(camera.fov) * 0.5))
	var best: int = 0
	while best < SIZES.size() - 1 and SIZES[best] < needed:
		best += 1
	if best > _size or best < _size and needed < SIZES[_size - 1] * SLACK:
		_size = best
		_fit()


func _fit() -> void:
	var height: float = minf(get_tree().root.size.y * SHARPNESS * SIZES[_size], TALLEST)
	_view.size = PROPORTION * maxi(roundi(height / PROPORTION.y), 1)
	_view.scaling_3d_scale = Graphics.MIRROR_SCALE[Settings.mirror] if _size == SIZES.size() - 1 else 1.0
	_view.positional_shadow_atlas_size = SHADOWS.y if SIZES[_size] >= SHADOWS_FROM else (SHADOWS.x if SIZES[_size] >= PLAIN_BELOW else 0)
	_view.mesh_lod_threshold = COARSER if _size < SIZES.size() - 1 else 1.0


func _give_voice() -> void:
	var other: Reflection = get_tree().get_first_node_in_group(Reflection.GROUP) as Reflection
	if other:
		other.watched = watched
		other.speak(_talker.mouth, _talker.talking and _was_rude)


func _on_addressed() -> void:
	if not _was_rude and randf() < INSULT_SHARE and _talker.say_about(INSULT):
		_was_rude = true
		Events.happened.emit(&"mirror_insult")
		return
	_was_rude = false
	_talker.say_about(CHAT)


func _on_focus_changed(interactable: Interactable) -> void:
	var looked_at: bool = interactable == _use
	if looked_at == _looked_at:
		return
	_looked_at = looked_at
	_prompt_left = PROMPT_SECONDS
	_use.prompt = _prompt

class_name PassersBy
extends Node3D
## Now and then somebody crosses the valley: a dragon by day, a witch on a broom by night.
## They are on their way somewhere else. Whether anybody was looking is up to the player.

const GROUP: StringName = &"passers_by"
const DRAGON: StringName = &"dragon"
const WITCH: StringName = &"witch"
## Seconds between two of them.
const GAP: Vector2 = Vector2(200.0, 480.0)
## How long to wait when nobody would fly in this.
const RETRY: float = 45.0
const SECONDS: Dictionary[StringName, float] = {DRAGON: 46.0, WITCH: 44.0}
## Where a crossing begins and ends: to the side, and beyond the balcony. Somebody small has to
## pass much closer to be seen at all.
const SIDE: Dictionary[StringName, float] = {DRAGON: 330.0, WITCH: 120.0}
const FAR: Dictionary[StringName, Vector2] = {DRAGON: Vector2(-250.0, -190.0), WITCH: Vector2(-95.0, -75.0)}
## Its middle, as a distance from the tower and a height above the balcony.
const NEAR: Dictionary[StringName, Vector2] = {DRAGON: Vector2(150.0, 190.0), WITCH: Vector2(28.0, 40.0)}
const HEIGHT: Dictionary[StringName, Vector2] = {DRAGON: Vector2(16.0, 34.0), WITCH: Vector2(6.0, 12.0)}
## How much higher they are at the end, and how far they bob up and down.
const CLIMB: Dictionary[StringName, float] = {DRAGON: 14.0, WITCH: 6.0}
const BOB: Dictionary[StringName, float] = {DRAGON: 1.6, WITCH: 0.5}
## How long somebody has to be in plain view to have been seen.
const SEEN_SECONDS: float = 0.8
## The moon must stand about this high, as a sine, to be flown past.
const MOON_HEIGHT: Vector2 = Vector2(0.08, 0.5)
const EYES: Vector3 = Vector3(0.0, 1.6, -4.0)
const BEATS: float = 2.7
## The dragon is large even for one. The witch, whose model is three times life size, is as tall
## as anybody: a broom of three and a half meters.
const SIZE: Dictionary[StringName, float] = {DRAGON: 1.5, WITCH: 0.35}

## Who is out there now, or empty.
var who: StringName

var _next: float = 90.0
var _along: float = 0.0
var _from: Vector3
var _over: Vector3
var _to: Vector3
var _seen: float = 0.0
var _passed: bool = false
var _beat: float = 0.0
var _flapping: float = 1.0
var _wings: Array[ShaderMaterial] = []
## Their sights for the telescope move along with them.
var _sights: Dictionary[StringName, SightData] = {
	DRAGON: preload("res://stars/sights/dragon.tres"),
	WITCH: preload("res://stars/sights/witch.tres"),
}

@onready var _flyers: Dictionary[StringName, Node3D] = {DRAGON: %Dragon as Node3D, WITCH: %Witch as Node3D}
@onready var _fire: GPUParticles3D = %DragonFire
@onready var _sparks: GPUParticles3D = %WitchSparks
@onready var _calls: Dictionary[StringName, AudioStreamPlayer3D] = {
	DRAGON: %DragonCall as AudioStreamPlayer3D, WITCH: %WitchLaugh as AudioStreamPlayer3D}


func _ready() -> void:
	add_to_group(GROUP)
	_next = randf_range(80.0, 200.0)
	Party.room.share(self, {&"cross": [TYPE_STRING, TYPE_FLOAT, TYPE_VECTOR3, TYPE_VECTOR3, TYPE_VECTOR3]}, [&"cross"])
	_fire.emitting = false
	_sparks.emitting = false
	for flyer: Node3D in _flyers.values():
		flyer.hide()
	var body: Mesh = (%DragonBody as MeshInstance3D).mesh
	for index: int in body.get_surface_count():
		_wings.append(body.surface_get_material(index) as ShaderMaterial)


func _process(delta: float) -> void:
	if who:
		_fly(delta)
		return
	if Party.is_visiting():
		return
	_next -= delta
	if _next <= 0.0:
		var kind: StringName = _willing()
		_next = RETRY
		if kind:
			send(kind)


## Whoever would be out at this hour and in this weather, or nobody.
func _willing() -> StringName:
	var air: WeatherData = Climate.air
	if air.fog_on_sky > 0.45:
		return &""
	if Climate.look.stars > 0.5:
		return WITCH
	return DRAGON if air.wind < 3.0 and air.snow < 0.5 and air.lightning < 0.5 else &""


## Somebody sets out. A crossing that has begun is not interrupted.
func send(kind: StringName) -> void:
	if who:
		return
	var side: float = [-1.0, 1.0].pick_random()
	var high: Vector2 = HEIGHT[kind]
	var beyond: Vector2 = FAR[kind]
	var from: Vector3 = Vector3(SIDE[kind] * side, randf_range(high.x, high.y), randf_range(beyond.x, beyond.y))
	var to: Vector3 = Vector3(-SIDE[kind] * side, randf_range(high.x, high.y) + CLIMB[kind], randf_range(beyond.x, beyond.y))
	var angle: float = randf_range(-0.35, 0.35)
	var away: float = randf_range(NEAR[kind].x, NEAR[kind].y)
	var over: Vector3 = Vector3(sin(angle) * away, randf_range(high.x, high.y), -cos(angle) * away)
	var moon: Vector3 = _moon()
	if kind == WITCH and moon != Vector3.ZERO:
		over = EYES + moon * away
	_set_out(kind, 0.0, from, over, to)
	Party.room.tell(self, &"cross", _course())


## Everything about this crossing, for the others.
func _course() -> Array:
	return [String(who), _along, _from, _over, _to]


## Where they are now, for whoever looks up.
func whereabouts() -> Vector3:
	return _flyers[who].global_position if who else _over


func perform(_action: StringName, args: Array, _mine: bool) -> void:
	var kind: StringName = StringName(args[0] as String)
	if kind not in _flyers:
		return
	if who:
		_arrive()
	_set_out(kind, clampf(args[1], 0.0, 0.99), args[2], args[3], args[4])


func shared_state() -> Array:
	return _course()


func take_state(now: Array) -> void:
	perform(&"cross", now, false)


func _set_out(kind: StringName, along: float, from: Vector3, over: Vector3, to: Vector3) -> void:
	who = kind
	_along = along
	_seen = 0.0
	_passed = along > 0.47
	_from = from
	_over = over
	_to = to
	_flyers[kind].show()
	_fly(0.0)
	_flyers[kind].reset_physics_interpolation()
	_sparks.emitting = kind == WITCH
	Codex.set_state(_state(), true)


## The way to the moon if it can be seen from the balcony, otherwise zero.
func _moon() -> Vector3:
	var dome: StarDome = get_tree().get_first_node_in_group(StarDome.GROUP) as StarDome
	if not dome or Climate.air.overcast > 0.5:
		return Vector3.ZERO
	var way: Vector3 = dome.moon_direction()
	return way if way.y > MOON_HEIGHT.x and way.y < MOON_HEIGHT.y and way.z < -0.5 else Vector3.ZERO


func _place(along: float) -> Vector3:
	# A curve that goes through `_over` halfway.
	var pull: Vector3 = _over * 2.0 - (_from + _to) * 0.5
	return _from.lerp(pull, along).lerp(pull.lerp(_to, along), along)


func _fly(delta: float) -> void:
	_along += delta / SECONDS[who]
	if _along >= 1.0:
		_arrive()
		return
	var flyer: Node3D = _flyers[who]
	var place: Vector3 = _place(_along)
	var ahead: Vector3 = _place(_along + 0.01) - place
	var time: float = _along * SECONDS[who]
	place.y += sin(time * 0.9) * BOB[who]
	# They come out of the haze and go back into it.
	var grown: float = smoothstep(0.0, 0.07, _along) * smoothstep(1.0, 0.93, _along)
	var turn: Basis = Basis.looking_at(ahead) * Basis(Vector3.BACK, sin(time * 0.55) * 0.16)
	flyer.global_transform = Transform3D(turn.scaled(Vector3.ONE * SIZE[who] * maxf(grown, 0.01)), place)
	_sights[who].place = place
	if who == DRAGON:
		_flap(delta, time)
	if not _passed and _along >= 0.47:
		_passed = true
		_calls[who].play()
		Events.passer_near.emit(who)
	_notice(delta, place)


## A few strokes, then a glide. Once it breathes out, for no particular reason.
func _flap(delta: float, time: float) -> void:
	_flapping = lerpf(_flapping, 1.0 if sin(time * 0.75) > -0.35 else 0.12, 1.0 - exp(-2.5 * delta))
	_beat += delta * BEATS * lerpf(0.6, 1.0, _flapping)
	for wing: ShaderMaterial in _wings:
		wing.set_shader_parameter("beat", _beat)
		wing.set_shader_parameter("flap", 0.62 * _flapping)
	_fire.emitting = _along > 0.50 and _along < 0.54


func _notice(delta: float, place: Vector3) -> void:
	if _seen < 0.0:
		return
	var camera: Camera3D = get_viewport().get_camera_3d()
	if not camera or not camera.is_position_in_frustum(place) or not _in_plain_view(camera, place):
		return
	_seen += delta
	if _seen >= SEEN_SECONDS:
		_seen = -1.0
		Events.happened.emit(StringName("saw:%s" % who))


## Nothing solid in between, though window glass does not count.
func _in_plain_view(camera: Camera3D, place: Vector3) -> bool:
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(camera.global_position, place, 1)
	var hit: Dictionary = camera.get_world_3d().direct_space_state.intersect_ray(query)
	return hit.is_empty() or str((hit.collider as Node).get_path()).contains("/Window")


func _arrive() -> void:
	_flyers[who].hide()
	_fire.emitting = false
	_sparks.emitting = false
	Codex.set_state(_state(), false)
	who = &""
	_next = randf_range(GAP.x, GAP.y)


func _state() -> StringName:
	return StringName("passer:%s" % who)

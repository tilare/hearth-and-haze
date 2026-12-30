class_name SmokeShape
extends Node3D
## A drifting smoke shape. It slows down, rides the wind, swells and dissolves.
## Each kind adds its own way of moving.

enum Kind { PUFF, RING, LEAPFROG, SHIP, JELLYFISH, DRAGON }

const DRAG: float = 0.55
const SMOKE_GROUP: StringName = &"smoke"
const HEARTH_GROUP: StringName = &"hearth"
## Render layer lit by the magic lantern's SmokeLight.
const SMOKE_LAYER: int = 5
const HEARTH_REACH: float = 0.85
## Radius of the ring mesh at scale 1.
const RING_RADIUS: float = 0.2
## How much of any other shape counts, so catching a moving ship by the sail is enough.
const BODY_RADIUS: float = 0.24
## Glow in the warm room, and against the bright sky where the sun is behind the smoke.
const GLOW_INSIDE: float = 0.26
const GLOW_OUTSIDE: float = 0.6
const DRAGON_PUFF_AGE: float = 4.2
## Seconds until a cloud has become what it was going to be.
const FORM_SECONDS: float = 1.15
## Seconds in which smoke spreads and vanishes on the ward, and how much wider it gets.
const SPLAT_SECONDS: float = 1.1
const SPLAT_WIDTH: float = 1.3
## What a cloud, or any other shape, adds to the haze under the dome when it comes apart there.
const BECOMES_HAZE: float = 0.3
const HAZE_OF_PUFF: float = 0.04
const HAZE_OF_SHAPE: float = 0.08
## On Star Tincture smoke is a nebula: it goes up to the others, and takes its time.
const NEBULA_RISE: float = 0.30
const NEBULA_LASTS: float = 1.2
const HOOPS: Array[StringName] = [&"hoop_a", &"hoop_b"]

@export var kind: Kind = Kind.RING

var data: SmokeShapeData
## Blown by the player. What others blow teaches the player nothing.
var is_mine: bool = true
var tint: Color = Color.WHITE

var _age: float = 0.0
var _size: float = 1.0
var _velocity: Vector3
var _drift: Vector3
var _heading: float = 0.0
var _decay: float = 0.0
var _touched_fire: bool = false
var _puffed: bool = false
## The film it ran into, and since when.
var _film: SoapFilm
var _splat: float = 0.0
var _has_become_haze: bool = false
var _hoop_sides: Dictionary[int, float] = {}
var _material: ShaderMaterial

@onready var _model: Node3D = $Model
@onready var _wisps: GPUParticles3D = $Wisps


func _ready() -> void:
	add_to_group(SMOKE_GROUP)
	for node: Node in _model.find_children("*", "MeshInstance3D"):
		var mesh: MeshInstance3D = node as MeshInstance3D
		if not _material:
			_material = mesh.material_override.duplicate() as ShaderMaterial
			_material.set_shader_parameter("tint", tint)
			_material.set_shader_parameter("seed", randf() * 50.0)
		mesh.material_override = _material
		# So the beam of the magic lantern can light smoke and nothing else.
		mesh.set_layer_mask_value(SMOKE_LAYER, true)
	var wisp_material: ParticleProcessMaterial = _wisps.process_material.duplicate() as ParticleProcessMaterial
	wisp_material.color = tint
	_wisps.process_material = wisp_material


## Call after adding to the tree. `from` looks along its -Z.
func launch(from: Transform3D, charge: float) -> void:
	# Small wizards blow small smoke.
	var lungs: float = from.basis.x.length()
	_size = lerpf(data.sizes.x, data.sizes.y, charge) * lungs
	var forward: Vector3 = -from.basis.z.normalized()
	_velocity = forward * lerpf(data.speeds.x, data.speeds.y, charge) * lerpf(0.2, 1.0, lungs)
	_heading = atan2(-forward.x, -forward.z)
	global_position = from.origin
	match kind:
		Kind.RING, Kind.LEAPFROG, Kind.PUFF:
			global_basis = from.basis.orthonormalized()
		Kind.SHIP:
			# Turned to show its side.
			rotation = Vector3(0.0, _heading - deg_to_rad(68.0), 0.0)
		_:
			rotation = Vector3(0.0, _heading, 0.0)
	scale = Vector3.ONE * _size * 0.2
	_update_look()


func _process(delta: float) -> void:
	_age += delta
	_move(delta)
	_animate()
	_check_surroundings(delta)
	_update_look()
	if not _has_become_haze and _dissolve() > BECOMES_HAZE:
		_become_haze()
	if _dissolve() >= 1.0:
		queue_free()


## Opening of a ring in meters, or 0 for anything that cannot be flown through.
func hoop_radius() -> float:
	return RING_RADIUS * scale.x if kind == Kind.RING else 0.0


func is_fading() -> bool:
	return _dissolve() > 0.6


## Something took a swipe at it.
func swat(push: Vector3) -> void:
	_velocity += push
	_decay += 0.3


func _move(delta: float) -> void:
	_velocity *= exp(-DRAG * delta)
	_drift = _drift.lerp(Wind.at(global_position), 1.0 - exp(-1.4 * delta))
	if _film:
		_flatten(delta)
		return
	var own: Vector3 = Vector3.UP * (0.03 + NEBULA_RISE * Trips.opened() * smoothstep(1.0, 4.0, _age))
	match kind:
		Kind.SHIP:
			own += -global_basis.z.normalized() * 0.16 * smoothstep(0.5, 2.5, _age)
		Kind.JELLYFISH:
			own += Vector3.UP * (0.05 + 0.2 * maxf(0.0, sin(_age * 2.6 - 0.9)))
		Kind.DRAGON:
			var flying: float = smoothstep(0.6, 2.0, _age)
			_heading += 1.05 * flying * delta
			_velocity *= exp(-1.2 * flying * delta)
			own += Vector3(-sin(_heading), 0.25 * sin(_age * 1.7), -cos(_heading)) * 0.62 * flying
			rotation = Vector3(0.12 * sin(_age * 1.7), _heading, 0.32 * flying)
	var next: Vector3 = global_position + (_velocity + _drift + own) * delta
	_meet_films(next)
	if _film:
		return
	global_position = next
	var grown: float = 0.2 + 0.8 * (1.0 - pow(1.0 - minf(_age / 1.1, 1.0), 3.0))
	scale = Vector3.ONE * _size * grown * (1.0 + _age * 0.025)


## The ward across the arch and the dome over the tub let people through, but no smoke.
func _meet_films(next: Vector3) -> void:
	# A ring is thin, everything else reaches ahead of its middle.
	var depth: float = (0.05 if hoop_radius() > 0.0 else BODY_RADIUS * 0.6) * scale.x
	for node: Node in get_tree().get_nodes_in_group(SoapFilm.GROUP):
		var film: SoapFilm = node as SoapFilm
		if film.holds_back(global_position, next, depth):
			_film = film
			film.catch_smoke(film.touching_point(next), hoop_radius(), is_mine)
			return


## Under the dome over the tub nothing is lost.
func _become_haze() -> void:
	_has_become_haze = true
	var amount: float = (HAZE_OF_PUFF if kind == Kind.PUFF else HAZE_OF_SHAPE) * _size / data.sizes.y
	for node: Node in get_tree().get_nodes_in_group(SoapFilm.GROUP):
		var film: SoapFilm = node as SoapFilm
		if film.keeps(global_position):
			film.take_in(global_position, amount, tint)
			return


## Spreads out against the film and is gone.
func _flatten(delta: float) -> void:
	_splat += delta
	_velocity = Vector3.ZERO
	_drift = Vector3.ZERO
	_decay += delta / SPLAT_SECONDS
	scale += Vector3.ONE * _size * SPLAT_WIDTH * exp(-_splat * 3.0) * delta


func _animate() -> void:
	match kind:
		Kind.RING:
			_model.rotation = Vector3(sin(_age * 0.9) * 0.08, cos(_age * 0.7) * 0.08, 0.0)
		Kind.LEAPFROG:
			# Real vortex rings do this: the rear one shrinks, speeds up and slips through.
			for index: int in 2:
				var phase: float = _age * 1.5 + PI * index - 0.6
				_material.set_shader_parameter(HOOPS[index], Vector2(-0.19 * sin(phase), 1.0 - 0.36 * cos(phase)))
		Kind.SHIP:
			_model.rotation = Vector3(sin(_age * 1.3) * 0.1, 0.0, sin(_age * 0.9 + 1.0) * 0.13)
			_model.position.y = sin(_age * 1.3 + 0.8) * 0.02
		Kind.DRAGON:
			if _age > DRAGON_PUFF_AGE and not _puffed:
				_puffed = true
				(get_parent() as SmokeTricks).puff_from(self)
				if is_mine:
					Events.dragon_puffed.emit(self)


func _check_surroundings(delta: float) -> void:
	var travel: Vector3 = _velocity + _drift
	var reach: Vector3 = travel.normalized() * (0.12 * _size + travel.length() * delta)
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(global_position, global_position + reach, 1)
	var wall: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
	if wall and (wall["position"] as Vector3).y < lerpf(OpenSky.EDGE_FROM, OpenSky.CEILING_EDGE_TO, Trips.opened()):
		# Smoke flattens against a surface and comes apart.
		_velocity *= exp(-8.0 * delta)
		_decay += delta * 0.7
	# Strong wind shreds it sooner.
	_decay += maxf(_drift.length() - 0.3, 0.0) * 0.12 * delta
	if kind == Kind.PUFF:
		return

	if not _touched_fire:
		for node: Node in get_tree().get_nodes_in_group(HEARTH_GROUP):
			var hearth: Fireplace = node as Fireplace
			if hearth.lit and hearth.fire_position().distance_to(global_position) < HEARTH_REACH:
				_touched_fire = true
				_decay += 0.35
				if is_mine:
					Events.smoke_touched_fire.emit(self)
	_check_hoops()


## Detects flying through a ring: this shape crosses the ring's plane inside it.
func _check_hoops() -> void:
	for node: Node in get_tree().get_nodes_in_group(SMOKE_GROUP):
		var hoop: SmokeShape = node as SmokeShape
		if hoop == self or hoop.hoop_radius() <= 0.0 or hoop.is_fading():
			continue
		var offset: Vector3 = global_position - hoop.global_position
		var axis: Vector3 = hoop.global_basis.z.normalized()
		var side: float = offset.dot(axis)
		var key: int = hoop.get_instance_id()
		var before: float = _hoop_sides.get(key, side)
		_hoop_sides[key] = side
		var off_center: float = (offset - axis * side).length()
		# A ring only threads a bigger ring, so each pass counts once.
		var fits: bool = hoop_radius() < hoop.hoop_radius()
		var reach: float = hoop.hoop_radius()
		if kind != Kind.RING:
			reach += BODY_RADIUS * scale.x
		if before * side < 0.0 and fits and off_center < reach and is_mine:
			Events.smoke_threaded.emit(self, hoop)


func _dissolve() -> float:
	var lasts: float = data.lifetime * (1.0 + NEBULA_LASTS * Trips.opened())
	return smoothstep(lasts * 0.5, lasts, _age) + _decay


func _update_look() -> void:
	var dissolve: float = minf(_dissolve(), 1.0)
	_material.set_shader_parameter("age", _age)
	var outside: float = smoothstep(-5.2, -6.8, global_position.z)
	_material.set_shader_parameter("glow", lerpf(GLOW_INSIDE, GLOW_OUTSIDE, outside))
	_material.set_shader_parameter("dissolve", dissolve)
	_material.set_shader_parameter("form", smoothstep(0.0, 1.0, _age / FORM_SECONDS))
	_material.set_shader_parameter("bend", global_basis.inverse() * _drift * 0.35)
	_wisps.emitting = dissolve < 0.7
